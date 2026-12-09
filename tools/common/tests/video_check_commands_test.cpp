// video.check and play.check (fa/tooling/video_check.h): the commands over the video_check library, on synthetic recordings
// (AviWriter), on a synthetic play session, with a stand-in `factoria` for the replay and, when an ffmpeg is found, the real one.
#include <doctest.h>

#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <functional>

#include "fa/core/avi.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_tools.h"
#include "fa/core/process.h"
#include "fa/render/fonts.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/video_check.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr int kW = 640, kH = 360;
constexpr double kFps = 10.0;
constexpr int kRate = 16000;

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Video Check",
  "id": "com.example.videocheck",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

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

// A scene that always moves: a blue backing with a square that travels along the bottom.
Image moving(int i) {
    Image im = flat(kW, kH, 60, 90, 130);
    fill_rect(im, 20 + (i * 11) % 500, 280, 60, 60, 240, 200, 60);
    return im;
}

// Writes `frames` frames and `seconds` of a quiet tone; returns the file's path.
std::string make_avi(const stdfs::path& file, int frames, const std::function<Image(int)>& frame, bool sound = true,
                     double level = 0.05) {
    stdfs::create_directories(file.parent_path());
    AviWriter w;
    REQUIRE(w.begin(fs::path_to_utf8(file), kW, kH, kFps).ok());
    for (int i = 0; i < frames; ++i) REQUIRE(w.add_frame(encode_jpeg(frame(i), 92)).ok());
    std::vector<std::int16_t> pcm;
    const std::size_t n = std::size_t(std::llround(double(frames) / kFps * kRate));
    if (sound) {
        pcm.resize(n * 2);
        for (std::size_t k = 0; k < n; ++k) {
            const auto s = std::int16_t(
                std::lround(level * std::sin(2.0 * 3.14159265358979 * 440.0 * double(k) / kRate) * 32767.0));
            pcm[k * 2] = s;
            pcm[k * 2 + 1] = s;
        }
    }
    REQUIRE(w.finish(sound ? pcm.data() : nullptr, sound ? n : 0, kRate).ok());
    return fs::path_to_utf8(file);
}

void write_png(const stdfs::path& file, const Image& im) {
    stdfs::create_directories(file.parent_path());
    const std::vector<std::uint8_t> bytes = encode_png(im);
    std::ofstream f(file, std::ios::binary);
    f.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
}

struct Project {
    testing::TempDir dir;
    CommandRegistry reg;
    Project() {
        write("factoria.json", kProject);
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        register_tooling_commands(reg, dir.str());
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir.path / rel).generic_string(), text).ok());
    }
    CommandResult call(const std::string& name, Json args) { return reg.call(name, args); }
    static std::string message(const CommandResult& r) { return r.error.value("message", std::string()); }
    static std::string hint(const CommandResult& r) { return r.error.value("hint", std::string()); }
};

// Puts the ffmpeg lookup of these commands back to the real machine when the test ends.
struct FfmpegOverride {
    explicit FfmpegOverride(const std::string& path) { set_video_check_ffmpeg(&path); }
    ~FfmpegOverride() { set_video_check_ffmpeg(nullptr); }
};

int count_kind(const Json& findings, const std::string& kind) {
    int n = 0;
    for (const Json& f : findings) n += f.value("kind", std::string()) == kind ? 1 : 0;
    return n;
}

const Json* first_of(const Json& findings, const std::string& kind) {
    for (const Json& f : findings)
        if (f.value("kind", std::string()) == kind) return &f;
    return nullptr;
}

}  // namespace

TEST_CASE("video.check: an .avi with a black second reports it with a picture, counts and the fix") {
    Project p;
    make_avi(p.dir.path / "out/trailer.avi", 60,
             [](int i) { return i >= 20 && i < 30 ? flat(kW, kH, 0, 0, 0) : moving(i); });
    CommandResult r = p.call("video.check", Json::object({{"path", "out/trailer.avi"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["verdict"] == "problems");
    CHECK(r.result["store"] == "youtube");
    CHECK(r.result["counts"]["black"] == 1);
    CHECK(r.result["findingCount"].get<int>() >= 1);
    REQUIRE(count_kind(r.result["findings"], "black") == 1);
    const Json& black = *first_of(r.result["findings"], "black");
    CHECK(black["t0"].get<double>() == doctest::Approx(2.0).epsilon(0.1));
    CHECK(black["t1"].get<double>() - black["t0"].get<double>() == doctest::Approx(1.0).epsilon(0.2));
    CHECK_FALSE(black["fix"].get<std::string>().empty());
    REQUIRE(black["picture"].is_string());
    CHECK(black["picture"].get<std::string>().rfind(".factoria/video-check/trailer/", 0) == 0);
    CHECK(stdfs::exists(p.dir.path / stdfs::path(black["picture"].get<std::string>())));
    CHECK(r.result["folder"] == ".factoria/video-check/trailer");
    CHECK(r.result["$image"]["mimeType"] == "image/png");
    CHECK(stdfs::exists(stdfs::path(r.result["$image"]["path"].get<std::string>())));

    // The same recording again gives the same findings, and the folder holds only this check's pictures.
    stdfs::create_directories(p.dir.path / ".factoria/video-check/trailer");
    write_png(p.dir.path / ".factoria/video-check/trailer/stale.png", moving(0));
    CommandResult again = p.call("video.check", Json::object({{"path", "out/trailer.avi"}}));
    REQUIRE(again.ok);
    CHECK(again.result["findings"] == r.result["findings"]);
    CHECK_FALSE(stdfs::exists(p.dir.path / ".factoria/video-check/trailer/stale.png"));
}

TEST_CASE("video.check: a clean recording is clean, `intended` silences a planned fade, `out` keeps the pictures where "
          "asked") {
    Project p;
    make_avi(p.dir.path / "clean.avi", 40, [](int i) { return moving(i); }, true, 0.16);
    CommandResult clean = p.call("video.check", Json::object({{"path", "clean.avi"}, {"store", "steam"}}));
    REQUIRE_MESSAGE(clean.ok, clean.error.dump());
    INFO(clean.result["findings"].dump());
    CHECK(clean.result["verdict"] == "clean");
    CHECK(clean.result["store"] == "steam");
    CHECK(clean.result["findings"].empty());
    CHECK(clean.result["counts"].empty());
    CHECK_FALSE(clean.result.contains("$image"));

    make_avi(p.dir.path / "fade.avi", 60, [](int i) { return i < 10 ? flat(kW, kH, 0, 0, 0) : moving(i); });
    CommandResult planned = p.call(
        "video.check",
        Json::object({{"path", "fade.avi"}, {"intended", Json::array({Json::object({{"t0", 0.0}, {"t1", 1.0}})})}}));
    REQUIRE(planned.ok);
    CHECK(count_kind(planned.result["findings"], "black") == 0);
    CommandResult unplanned = p.call("video.check", Json::object({{"path", "fade.avi"}, {"out", "reports/á vídeo"}}));
    REQUIRE_MESSAGE(unplanned.ok, unplanned.error.dump());
    REQUIRE(count_kind(unplanned.result["findings"], "black") == 1);
    const std::string picture = (*first_of(unplanned.result["findings"], "black"))["picture"].get<std::string>();
    CHECK(picture.rfind("reports/á vídeo/", 0) == 0);
    CHECK(stdfs::exists(p.dir.path / fs::path_from_utf8(picture)));
}

TEST_CASE("video.check: unreadable text is found and its picture is written") {
    Project p;
    auto tw = rasterize_text("Wishlist now on Steam", "", 40.0f);
    REQUIRE(tw.ok());
    const int tx = (kW - tw->width) / 2;
    make_avi(p.dir.path / "text.avi", 40, [tx](int i) {
        Image im = flat(kW, kH, 225, 225, 225);
        fill_rect(im, 20 + (i * 11) % 500, 280, 60, 60, 30, 30, 40);
        draw_text(im, "Wishlist now on Steam", tx, 140, 40.0f, 255, 255, 255);
        return im;
    });
    CommandResult r = p.call("video.check", Json::object({{"path", "text.avi"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(count_kind(r.result["findings"], "low_contrast") == 1);
    const Json& f = *first_of(r.result["findings"], "low_contrast");
    CHECK(f.contains("rect"));
    CHECK(stdfs::exists(p.dir.path / stdfs::path(f["picture"].get<std::string>())));
}

TEST_CASE("video.check: bad arguments are errors with the JSON pointer and a way out") {
    Project p;
    make_avi(p.dir.path / "a.avi", 20, [](int i) { return moving(i); });
    CommandResult store = p.call("video.check", Json::object({{"path", "a.avi"}, {"store", "yutube"}}));
    REQUIRE_FALSE(store.ok);
    CHECK(contains(Project::message(store), "/store"));
    CHECK(contains(Project::message(store), "youtube"));  // did you mean
    CHECK(contains(Project::hint(store), "broadcast"));

    CommandResult frames = p.call("video.check", Json::object({{"path", "a.avi"}, {"maxFrames", 0}}));
    REQUIRE_FALSE(frames.ok);
    CHECK(contains(Project::message(frames), "/maxFrames"));
    CHECK_FALSE(p.call("video.check", Json::object({{"path", "a.avi"}, {"maxFrames", 1e12}})).ok);
    CHECK_FALSE(p.call("video.check", Json::object({{"path", "a.avi"}, {"maxFrames", 2.5}})).ok);

    CommandResult range = p.call(
        "video.check",
        Json::object({{"path", "a.avi"}, {"intended", Json::array({Json::object({{"t0", 2.0}, {"t1", 1.0}})})}}));
    REQUIRE_FALSE(range.ok);
    CHECK(contains(Project::message(range), "/intended/0"));

    CommandResult key = p.call("video.check", Json::object({{"path", "a.avi"}, {"stor", "steam"}}));
    REQUIRE_FALSE(key.ok);
    CHECK(contains(Project::message(key), "/stor"));
    CHECK(contains(Project::hint(key), "store"));  // did you mean

    CommandResult none = p.call("video.check", Json::object({{"path", "missing.avi"}}));
    REQUIRE_FALSE(none.ok);
    CHECK(none.error["code"] == "not_found");
    CommandResult text = p.call("video.check", Json::object({{"path", "factoria.json"}}));
    REQUIRE_FALSE(text.ok);
    CHECK(contains(Project::message(text), "/path"));
    CHECK_FALSE(p.call("video.check", Json::object()).ok);
    // A path that leaves the project through `out` is refused before anything is read.
    CHECK_FALSE(p.call("video.check", Json::object({{"path", "a.avi"}, {"out", ".git/x"}})).ok);
    CHECK_FALSE(stdfs::exists(p.dir.path / ".factoria/video-check"));
}

TEST_CASE("video.check: an .mp4 without ffmpeg says how to get one and that an .avi needs none") {
    Project p;
    p.write("trailer.mp4", "not really a video");
    FfmpegOverride none("");
    CommandResult r = p.call("video.check", Json::object({{"path", "trailer.mp4"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "ffmpeg_not_found");
    CHECK(contains(Project::message(r), "trailer.mp4"));
    CHECK(contains(Project::hint(r), "factoria setup ffmpeg"));
    CHECK(contains(Project::hint(r), ".avi"));
    CHECK_FALSE(stdfs::exists(p.dir.path / ".factoria/video-check"));
}

TEST_CASE("video.check: an ffmpeg that cannot read the file is an error and leaves no temporary file") {
    auto ffmpeg = find_ffmpeg();
    if (!ffmpeg.ok()) {
        MESSAGE("ffmpeg was not found: the real conversion is not tested on this machine");
        return;
    }
    Project p;
    p.write("broken.mp4", std::string(2000, 'x'));
    CommandResult r = p.call("video.check", Json::object({{"path", "broken.mp4"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(Project::message(r), "broken.mp4"));
    std::error_code ec;
    if (stdfs::exists(p.dir.path / ".factoria/tmp", ec))
        for (const auto& e : stdfs::directory_iterator(p.dir.path / ".factoria/tmp"))
            CHECK_MESSAGE(false, e.path().string());
}

// Needs ffmpeg (FACTORIA_FFMPEG, PATH or `factoria setup ffmpeg`): skipped when there is none.
TEST_CASE("video.check: an .mp4 goes through ffmpeg, a black stretch is found, the temporary copy is deleted") {
    auto ffmpeg = find_ffmpeg();
    if (!ffmpeg.ok()) {
        MESSAGE("ffmpeg was not found: the real conversion is not tested on this machine");
        return;
    }
    Project p;
    const stdfs::path withSound = p.dir.path / "clip.mp4";
    const stdfs::path silent = p.dir.path / "silent.mp4";
    auto make = [&](const stdfs::path& out, bool audio) {
        ProcessOptions po;
        po.argv = {ffmpeg->path, "-nostdin", "-y",
                   "-loglevel",  "error",    "-f",
                   "lavfi",      "-i",       "color=c=black:s=320x180:r=10:d=2"};
        if (audio) {
            po.argv.insert(po.argv.end(),
                           {"-f", "lavfi", "-i", "sine=frequency=330:sample_rate=48000:duration=2", "-c:a", "aac"});
        }
        po.argv.insert(po.argv.end(), {"-c:v", "mpeg4", "-shortest", out.string()});
        po.timeoutSeconds = 120;
        auto run = run_process(po);
        return run.ok() && run->exitCode == 0 && stdfs::exists(out);
    };
    if (!make(withSound, true) || !make(silent, false)) {
        MESSAGE("this ffmpeg cannot make the test videos (mpeg4 + aac in mp4)");
        return;
    }
    for (const char* name : {"clip.mp4", "silent.mp4"}) {
        CommandResult r = p.call("video.check", Json::object({{"path", name}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        INFO(r.result.dump(2));
        CHECK(count_kind(r.result["findings"], "black") == 1);
        CHECK(r.result["duration"].get<double>() == doctest::Approx(2.0).epsilon(0.2));
        bool noted = false;
        for (const Json& n : r.result["notes"]) noted = noted || contains(n.get<std::string>(), "ffmpeg took");
        CHECK(noted);
        const Json& black = *first_of(r.result["findings"], "black");
        CHECK(stdfs::exists(p.dir.path / stdfs::path(black["picture"].get<std::string>())));
    }
    std::error_code ec;
    if (stdfs::exists(p.dir.path / ".factoria/tmp", ec))
        for (const auto& e : stdfs::directory_iterator(p.dir.path / ".factoria/tmp"))
            CHECK_MESSAGE(false, e.path().string());
}

namespace {

// A session with three pictures: a mark whose text is pale on pale, a phase that is fine, and the end of the run.
void make_session(Project& p, const std::string& name, bool withInput) {
    const stdfs::path dir = p.dir.path / ".factoria/sessions" / name;
    auto tw = rasterize_text("Wishlist now on Steam", "", 40.0f);
    REQUIRE(tw.ok());
    Image pale = flat(kW, kH, 225, 225, 225);
    fill_rect(pale, 40, 290, 60, 40, 30, 30, 40);
    draw_text(pale, "Wishlist now on Steam", (kW - tw->width) / 2, 140, 40.0f, 255, 255, 255);
    write_png(dir / "mark1.png", pale);
    write_png(dir / "phase1.png", moving(3));
    write_png(dir / "end.png", moving(7));
    Json s = Json::object(
        {{"scene", "scenes/main.scene.json"},
         {"frames", 120},
         {"fixedHz", 60},
         {"durationSec", 2.0},
         {"marks",
          Json::array(
              {Json::object({{"frame", 30}, {"time", 0.5}, {"note", "title card"}, {"screenshot", "mark1.png"}}),
               Json::object(
                   {{"frame", 40}, {"time", 0.7}, {"note", "escapes"}, {"screenshot", "../../../factoria.json"}})})},
         {"phases",
          Json::array({Json::object(
              {{"name", "scenes/main.scene.json"}, {"kind", "scene"}, {"time", 0.0}, {"screenshot", "phase1.png"}})})},
         {"endScreenshot", "end.png"},
         {"endedWhy", "the time was up"},
         {"auto", Json::object({{"seed", 7}})}});
    p.write(".factoria/sessions/" + name + "/session.json", s.dump());
    if (withInput) p.write(".factoria/sessions/" + name + "/input.json", R"({"frames":{}})");
}

}  // namespace

TEST_CASE("play.check: the pictures of a session are checked and a finding points at its mark") {
    Project p;
    make_session(p, "20260101-120000-auto", false);
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    INFO(r.result.dump(2));
    CHECK(r.result["session"] == "20260101-120000-auto");
    CHECK(r.result["verdict"] == "problems");
    const Json& shots = r.result["screenshots"];
    CHECK(shots["pictures"] == 3);  // the escaping name is skipped
    REQUIRE(count_kind(shots["findings"], "low_contrast") == 1);
    const Json& f = *first_of(shots["findings"], "low_contrast");
    CHECK(f["at"]["kind"] == "mark");
    CHECK(f["at"]["n"] == 1);
    CHECK(contains(f["at"]["label"].get<std::string>(), "title card"));
    CHECK(f["at"]["time"].get<double>() == doctest::Approx(0.5));
    CHECK(stdfs::exists(p.dir.path / stdfs::path(f["picture"].get<std::string>())));
    CHECK(contains(f["picture"].get<std::string>(), ".factoria/video-check/20260101-120000-auto/"));
    bool skipped = false;
    for (const Json& n : shots["notes"])
        skipped = skipped || contains(n.get<std::string>(), "not a file of the session's folder");
    CHECK(skipped);
    CHECK(r.result["$image"]["mimeType"] == "image/png");
    CHECK_FALSE(r.result.contains("replay"));

    // The default is the latest session.
    CommandResult latest = p.call("play.check", Json::object());
    REQUIRE(latest.ok);
    CHECK(latest.result["session"] == "20260101-120000-auto");
}

TEST_CASE("play.check: an unknown session names the close ones, a session without pictures and replay needs one or the "
          "other") {
    Project p;
    CommandResult none = p.call("play.check", Json::object());
    REQUIRE_FALSE(none.ok);
    CHECK(none.error["code"] == "not_found");

    make_session(p, "20260101-120000-auto", false);
    CommandResult typo = p.call("play.check", Json::object({{"session", "20260101-12000-auto"}}));
    REQUIRE_FALSE(typo.ok);
    CHECK(contains(Project::message(typo), "20260101-120000-auto"));

    p.write(".factoria/sessions/bare/session.json", R"({"frames":10,"fixedHz":60})");
    CommandResult bare = p.call("play.check", Json::object({{"session", "bare"}}));
    REQUIRE_FALSE(bare.ok);
    CHECK(contains(Project::hint(bare), "replay"));

    CommandResult noInput = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_FALSE(noInput.ok);
    CHECK(contains(Project::message(noInput), "/replay"));
    CHECK(contains(Project::message(noInput), "input.json"));
    CHECK_FALSE(p.call("play.check", Json::object({{"replay", "yes"}})).ok);
    CHECK_FALSE(p.call("play.check", Json::object({{"store", "nope"}})).ok);
}

namespace {

void set_env(const char* name, const char* value) {
#if defined(_WIN32)
    _putenv_s(name, value ? value : "");
#else
    if (value)
        setenv(name, value, 1);
    else
        unsetenv(name);
#endif
}

struct ScopedEnv {
    std::string name;
    ScopedEnv(const char* n, const std::string& v) : name(n) { set_env(n, v.c_str()); }
    ~ScopedEnv() { set_env(name.c_str(), nullptr); }
};

}  // namespace

TEST_CASE(
    "play.check: replay without a factoria executable keeps the pictures' result and says the replay is incomplete") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    ScopedEnv exe("FA_FACTORIA_EXE", (p.dir.path / "no_such_factoria").string());
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["verdict"] == "incomplete");
    CHECK(r.result["screenshots"]["findingCount"].get<int>() >= 1);
    REQUIRE(r.result["replay"].contains("error"));
    CHECK_FALSE(r.result["replay"]["error"]["hint"].get<std::string>().empty());
}

namespace {

// A stand-in `factoria run` that a replay can start: it writes its arguments to args.txt in its working directory, says
// "stub said hello" on stderr, copies $FA_TEST_AVI (when set) to the file after --record-video and exits with $FA_TEST_EXIT. A
// shell script on POSIX and a .cmd on Windows, so both of the ways run_process starts a program are used.
stdfs::path make_stub(Project& p) {
#if defined(_WIN32)
    const stdfs::path script = p.dir.path / "factoria_stub.cmd";
    std::ofstream f(script, std::ios::binary);
    f << "@echo off\r\necho %* > args.txt\r\necho stub said hello 1>&2\r\n:loop\r\nif \"%~1\"==\"\" goto done\r\n"
         "if \"%~1\"==\"--record-video\" if not \"%FA_TEST_AVI%\"==\"\" for %%I in (\"%~2\") do copy /Y "
         "\"%FA_TEST_AVI%\" \"%%~fI\" >nul\r\n"
         "shift\r\ngoto loop\r\n:done\r\nexit /b %FA_TEST_EXIT%\r\n";
#else
    const stdfs::path script = p.dir.path / "factoria";
    {
        std::ofstream f(script, std::ios::binary);
        f << "#!/bin/sh\necho \"$@\" > args.txt\necho stub said hello >&2\nwhile [ $# -gt 0 ]; do\n"
             "  if [ \"$1\" = \"--record-video\" ] && [ -n \"$FA_TEST_AVI\" ]; then cp \"$FA_TEST_AVI\" \"$2\"; fi\n  "
             "shift\ndone\n"
             "exit ${FA_TEST_EXIT:-0}\n";
    }
    stdfs::permissions(script, stdfs::perms::owner_all, stdfs::perm_options::add);
#endif
    return script;
}

// The path as the Windows `copy` of the .cmd stub wants it: backslashes (it reads "/" as the start of a switch).
std::string native_path(const std::string& p) {
    return fs::path_to_utf8(stdfs::path(fs::path_from_utf8(p)).make_preferred());
}

std::string read_args(Project& p) {
    std::ifstream in(p.dir.path / "args.txt");
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}

bool any_note_has(const Json& notes, const std::string& text) {
    for (const Json& n : notes)
        if (contains(n.get<std::string>(), text)) return true;
    return false;
}

void check_tmp_empty(Project& p) {
    std::error_code ec;
    if (stdfs::exists(p.dir.path / ".factoria/tmp", ec))
        for (const auto& e : stdfs::directory_iterator(p.dir.path / ".factoria/tmp"))
            CHECK_MESSAGE(false, fs::path_to_utf8(e.path()));
}

}  // namespace

TEST_CASE("play.check: replay runs the session's input headless with its frames, seed and a bounded size, and checks "
          "the recording") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    const std::string avi = make_avi(p.dir.path / "stand_in.avi", 120,
                                     [](int i) { return i >= 10 && i < 25 ? flat(kW, kH, 0, 0, 0) : moving(i); });
    const stdfs::path script = make_stub(p);
    ScopedEnv exe("FA_FACTORIA_EXE", fs::path_to_utf8(script));
    ScopedEnv recording("FA_TEST_AVI", native_path(avi));
    ScopedEnv code("FA_TEST_EXIT", "0");
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    INFO(r.result.dump(2));
    CHECK(r.result["verdict"] == "problems");
    const Json& replay = r.result["replay"];
    REQUIRE_FALSE(replay.contains("error"));
    CHECK(replay["replayedFrames"] == 120);
    CHECK(count_kind(replay["findings"], "black") == 1);
    CHECK(contains(replay["folder"].get<std::string>(), "/replay"));
    CHECK(stdfs::exists(p.dir.path /
                        stdfs::path((*first_of(replay["findings"], "black"))["picture"].get<std::string>())));
    CHECK_FALSE(any_note_has(replay["notes"], "exit code"));

    const std::string args = read_args(p);
    CHECK(contains(args, "run "));
    CHECK(contains(args, "--headless"));
    CHECK(contains(args, "--frames 120"));
    CHECK(contains(args, "--seed 7"));
    CHECK(contains(args, "--scene scenes/main.scene.json"));
    CHECK(contains(args, "--allow-script-errors"));
    CHECK(contains(args, "input.json"));
    CHECK_FALSE(contains(args, "--render-scale"));  // the default design size is 1280 wide already
    check_tmp_empty(p);
}

TEST_CASE(
    "play.check: a session with an absurd frame count is replayed up to the cap, and the note names the size of the "
    "recording") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    const std::string file = ".factoria/sessions/20260101-120000-auto/session.json";
    std::ifstream in(p.dir.path / file, std::ios::binary);
    Json session = Json::parse(std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
    in.close();
    session["frames"] = 1e300;  // casting this to int64 is undefined behaviour
    p.write(file, session.dump());
    const std::string avi = make_avi(p.dir.path / "stand_in.avi", 120, [](int i) { return moving(i); });
    const stdfs::path script = make_stub(p);
    ScopedEnv exe("FA_FACTORIA_EXE", fs::path_to_utf8(script));
    ScopedEnv recording("FA_TEST_AVI", native_path(avi));
    ScopedEnv code("FA_TEST_EXIT", "0");
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    INFO(r.result.dump(2));
    const Json& replay = r.result["replay"];
    REQUIRE_FALSE(replay.contains("error"));
    CHECK(contains(read_args(p), "--frames 36000"));
    CHECK(any_note_has(replay["notes"], "only the first 36000 are replayed"));
    CHECK(any_note_has(replay["notes"], "The recording is " + std::to_string(kW) + "x" + std::to_string(kH)));
    check_tmp_empty(p);
}

TEST_CASE("play.check: a replay that exits with a code but wrote its recording is checked, with the code and what it "
          "printed in the notes") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    const std::string avi = make_avi(p.dir.path / "stand_in.avi", 120,
                                     [](int i) { return i >= 10 && i < 25 ? flat(kW, kH, 0, 0, 0) : moving(i); });
    const stdfs::path script = make_stub(p);
    ScopedEnv exe("FA_FACTORIA_EXE", fs::path_to_utf8(script));
    ScopedEnv recording("FA_TEST_AVI", native_path(avi));
    for (const char* exitCode : {"1", "2"}) {
        ScopedEnv code("FA_TEST_EXIT", exitCode);
        CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        const Json& replay = r.result["replay"];
        INFO(r.result.dump(2));
        REQUIRE_FALSE(replay.contains("error"));
        CHECK(count_kind(replay["findings"], "black") == 1);
        CHECK(any_note_has(replay["notes"], std::string("exit code ") + exitCode));
        CHECK(any_note_has(replay["notes"], "stub said hello"));
        CHECK(r.result["verdict"] == "problems");
    }
    check_tmp_empty(p);
}

TEST_CASE(
    "play.check: a replay that wrote nothing is an error with what it printed, and the pictures' result is kept") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    const stdfs::path script = make_stub(p);
    ScopedEnv exe("FA_FACTORIA_EXE", fs::path_to_utf8(script));
    ScopedEnv recording("FA_TEST_AVI", "");
    ScopedEnv code("FA_TEST_EXIT", "1");
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    INFO(r.result.dump(2));
    CHECK(r.result["verdict"] == "incomplete");
    CHECK(r.result["screenshots"]["findingCount"].get<int>() >= 1);
    REQUIRE(r.result["replay"].contains("error"));
    const Json& error = r.result["replay"]["error"];
    CHECK(contains(error["message"].get<std::string>(), "exit code 1"));
    CHECK(contains(error["hint"].get<std::string>(), "stub said hello"));
    check_tmp_empty(p);
}

TEST_CASE("play.check: a wide design is drawn at 1280 px, a long session is cut to what an .avi holds, inputFile names "
          "the input") {
    Project p;
    Json project = Json::parse(kProject);
    project["display"]["width"] = 2560;
    project["display"]["height"] = 1440;
    p.write("factoria.json", project.dump());
    make_session(p, "20260101-120000-auto", false);
    // Rewrite the session: 20000 frames, an input file with another name, and a stale input.json that must not be used.
    Json s = Json::parse(std::ifstream(p.dir.path / ".factoria/sessions/20260101-120000-auto/session.json"));
    s["frames"] = 20000;
    s["inputFile"] = "recorded.json";
    p.write(".factoria/sessions/20260101-120000-auto/session.json", s.dump());
    p.write(".factoria/sessions/20260101-120000-auto/recorded.json", R"({"frames":{}})");
    const std::string avi = make_avi(p.dir.path / "stand_in.avi", 20, [](int i) { return moving(i); });
    const stdfs::path script = make_stub(p);
    ScopedEnv exe("FA_FACTORIA_EXE", fs::path_to_utf8(script));
    ScopedEnv recording("FA_TEST_AVI", native_path(avi));
    ScopedEnv code("FA_TEST_EXIT", "0");
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    INFO(r.result.dump(2));
    const std::string args = read_args(p);
    CHECK(contains(args, "--render-scale 0.500"));
    CHECK(contains(args, "recorded.json"));
    // 1280x720 at 0.25 bytes a pixel plus a frame of sound at 60 Hz: 1.8 GB / 233600 bytes.
    CHECK(contains(args, "--frames 7705"));
    const Json& replay = r.result["replay"];
    REQUIRE_FALSE(replay.contains("error"));
    CHECK(any_note_has(replay["notes"], "1280x720"));
    CHECK(any_note_has(replay["notes"], "only the first 7705"));
    CHECK(replay["replayedFrames"] == 20);  // what the recording holds, not what was asked
    CHECK(any_note_has(replay["notes"], "stopped early"));

    // An inputFile with a separator is not followed out of the session's folder: input.json is used (and is missing here).
    s["inputFile"] = "../../../factoria.json";
    p.write(".factoria/sessions/20260101-120000-auto/session.json", s.dump());
    CommandResult out = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_FALSE(out.ok);
    CHECK(contains(Project::message(out), "input.json"));
}

TEST_CASE("play.check: a session whose frames is not a number is an error with a pointer, not a crash") {
    Project p;
    make_session(p, "20260101-120000-auto", true);
    Json s = Json::parse(std::ifstream(p.dir.path / ".factoria/sessions/20260101-120000-auto/session.json"));
    s["frames"] = nullptr;
    p.write(".factoria/sessions/20260101-120000-auto/session.json", s.dump());
    CommandResult r = p.call("play.check", Json::object({{"session", "20260101-120000-auto"}, {"replay", true}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_argument");
    CHECK(contains(Project::message(r), "/frames"));
    // Without replay the pictures are still checked.
    CHECK(p.call("play.check", Json::object({{"session", "20260101-120000-auto"}})).ok);
}

TEST_CASE("video.check: the picture folder is named so that Windows keeps it as written") {
    Project p;
    make_avi(p.dir.path / "dots..avi", 10, [](int i) { return moving(i); });
    CommandResult dots = p.call("video.check", Json::object({{"path", "dots..avi"}}));
    REQUIRE_MESSAGE(dots.ok, dots.error.dump());
    CHECK(dots.result["folder"] == ".factoria/video-check/dots");  // no trailing dot
#if !defined(_WIN32)
    // A file with a device's name cannot be made on Windows; the folder of one is prefixed so it can be.
    for (const char* name : {"CON", "nul", "com3", "LPT9"}) {
        make_avi(p.dir.path / (std::string(name) + ".avi"), 10, [](int i) { return moving(i); });
        CommandResult r = p.call("video.check", Json::object({{"path", std::string(name) + ".avi"}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["folder"] == std::string(".factoria/video-check/_") + name);
    }
    make_avi(p.dir.path / "com10.avi", 10, [](int i) { return moving(i); });
    CHECK(p.call("video.check", Json::object({{"path", "com10.avi"}})).result["folder"] ==
          ".factoria/video-check/com10");
#endif
}

TEST_CASE("video.check and play.check: the commands declare what they may do") {
    Project p;
    const CommandInfo* video = p.reg.info("video.check");
    const CommandInfo* play = p.reg.info("play.check");
    REQUIRE(video != nullptr);
    REQUIRE(play != nullptr);
    CHECK(video->capabilitiesDeclared);
    CHECK(play->capabilitiesDeclared);
    CHECK_FALSE(video->readOnly);
    CHECK(video->description.size() < 1500);
    CHECK(play->description.size() < 1500);
}
