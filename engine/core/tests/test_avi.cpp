// AviWriter and AviReader: the file one writes is the file the other reads (frames, rate, audio), and a file that is cut,
// damaged or lies about its sizes gives an error or the frames it really has, never a crash or a huge allocation.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/avi.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempDir {
    stdfs::path dir;
    TempDir() {
        static int counter = 0;
        dir = stdfs::temp_directory_path() /
              ("fa_avi_test_" + std::to_string(++counter) + "_" +
               std::to_string(std::uint64_t(stdfs::file_time_type::clock::now().time_since_epoch().count())));
        stdfs::create_directories(dir);
    }
    ~TempDir() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string file(const std::string& name) const { return (dir / name).generic_string(); }
};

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

std::vector<std::uint8_t> slurp(const std::string& path) {
    std::ifstream in(fs::os_path(fs::path_from_utf8(path)), std::ios::binary);
    return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
}

// 6 frames of 64 x 48 at 25 fps, each a different red; stereo audio at 8000 Hz (a ramp the test can check) when `audio`.
constexpr int kFrames = 6, kRate = 8000;
std::vector<std::int16_t> write_avi(const std::string& path, bool audio) {
    AviWriter w;
    REQUIRE(w.begin(path, 64, 48, 25.0).ok());
    for (int i = 0; i < kFrames; ++i)
        REQUIRE(w.add_frame(encode_jpeg(flat(64, 48, std::uint8_t(40 * i + 20), 30, 30), 95)).ok());
    std::vector<std::int16_t> pcm;
    if (audio) {
        const std::size_t frames = std::size_t(kRate) * kFrames / 25;  // exactly the video's length
        for (std::size_t i = 0; i < frames; ++i) {
            pcm.push_back(std::int16_t(int(i % 2000) * 10 - 10000));
            pcm.push_back(std::int16_t(-int(i % 1000) * 7));
        }
        REQUIRE(w.finish(pcm.data(), frames, kRate).ok());
    } else {
        REQUIRE(w.finish(nullptr, 0, 0).ok());
    }
    return pcm;
}

std::size_t find_tag(const std::vector<std::uint8_t>& b, const char* t, std::size_t from = 0) {
    for (std::size_t i = from; i + 4 <= b.size(); ++i)
        if (std::memcmp(&b[i], t, 4) == 0) return i;
    return std::string::npos;
}
void put32(std::vector<std::uint8_t>& b, std::size_t at, std::uint32_t v) {
    REQUIRE((at <= b.size() && b.size() - at >= 4));  // also shows GCC the destination holds 4 bytes
    const std::uint8_t bytes[4] = {std::uint8_t(v), std::uint8_t(v >> 8), std::uint8_t(v >> 16), std::uint8_t(v >> 24)};
    std::memcpy(b.data() + at, bytes, 4);
}

}  // namespace

TEST_CASE("avi reader: a file AviWriter wrote reads back with its frames, rate and audio") {
    TempDir t;
    const std::string path = t.file("a.avi");
    const auto pcm = write_avi(path, true);
    auto avi = AviReader::open(path);
    REQUIRE(avi.ok());
    CHECK(avi->warnings().empty());
    const AviInfo& info = avi->info();
    CHECK(info.width == 64);
    CHECK(info.height == 48);
    CHECK(info.fps == doctest::Approx(25.0));
    CHECK(info.frameCount == kFrames);
    CHECK(info.duration == doctest::Approx(kFrames / 25.0));
    REQUIRE(info.hasAudio);
    CHECK(info.audioRate == kRate);
    CHECK(info.audioChannels == 2);
    CHECK(info.audioFrames == pcm.size() / 2);
    for (std::uint64_t i = 0; i < kFrames; ++i) {
        auto frame = avi->read_frame(i);
        REQUIRE(frame.ok());
        CHECK(frame->width == 64);
        CHECK(frame->height == 48);
        CHECK(int(frame->rgba[(24 * 64 + 32) * 4]) == doctest::Approx(40 * int(i) + 20).epsilon(0.1).scale(10));
    }
    CHECK_FALSE(avi->read_frame(kFrames).ok());
    auto audio = avi->read_audio();
    REQUIRE(audio.ok());
    CHECK(audio->rate == kRate);
    CHECK(audio->channels == 2);
    CHECK(audio->samples == pcm);
    auto half = avi->read_audio(0.1);  // 0.1 s at 8000 Hz
    REQUIRE(half.ok());
    CHECK(half->frames() == 800);
    CHECK(std::equal(half->samples.begin(), half->samples.end(), pcm.begin()));
}

TEST_CASE("avi writer: at its size limit it refuses the frame, and finish keeps the frames before") {
    TempDir t;
    const std::string path = (t.dir / "cut.avi").generic_string();
    AviWriter w;
    REQUIRE(w.begin(path, 64, 48, 25.0).ok());
    const auto jpeg = encode_jpeg(flat(64, 48, 200, 30, 30), 95);
    // Room for three frames, not four: each frame needs its chunk, its index entry and 1/25 s of the audio reserve (7680 bytes).
    w.set_size_limit(3 * (8 + jpeg.size() + 1) + 3 * 32 + 3 * 7680 + 4096 + 100);
    int added = 0;
    while (added < 10 && w.add_frame(jpeg).ok()) ++added;
    CHECK(added == 3);
    CHECK(w.hit_size_limit());
    CHECK(w.frame_count() == 3);
    // The sound of the whole run does not fit next to the three frames (the AVI would be over its limit); the part that goes with
    // the frames does, which is what a recording that was cut passes to finish.
    const int rate = 44100;
    std::vector<std::int16_t> pcm(std::size_t(rate) * 2 * 2, 1000);  // two seconds, stereo
    // Cap just over the video plus its own audio: 3 frames of 1/25 s.
    w.set_size_limit(3 * (8 + jpeg.size() + 1) + 3 * 32 + 3 * 7680 + 4096 + 100 + 3 * 8);
    const std::size_t kept = std::size_t(std::llround(3 / 25.0 * rate));
    REQUIRE(w.finish(pcm.data(), kept, rate).ok());
    auto r = AviReader::open(path);
    REQUIRE(r.ok());
    CHECK(r->info().frameCount == 3);
    CHECK(r->read_frame(2).ok());
    auto audio = r->read_audio();
    REQUIRE(audio.ok());
    CHECK(audio->frames() == kept);
}

TEST_CASE("avi writer: the sound of a whole run over the limit is refused by finish") {
    TempDir t;
    AviWriter w;
    REQUIRE(w.begin((t.dir / "over.avi").generic_string(), 64, 48, 25.0).ok());
    REQUIRE(w.add_frame(encode_jpeg(flat(64, 48, 200, 30, 30), 95)).ok());
    w.set_size_limit(40000);
    std::vector<std::int16_t> pcm(44100 * 2 * 2, 1000);
    CHECK_FALSE(w.finish(pcm.data(), 44100 * 2, 44100).ok());
}

TEST_CASE("avi reader: a video without audio, and the same file read from memory") {
    TempDir t;
    const std::string path = t.file("v.avi");
    write_avi(path, false);
    auto avi = AviReader::open_bytes(slurp(path));
    REQUIRE(avi.ok());
    CHECK(avi->info().frameCount == kFrames);
    CHECK_FALSE(avi->info().hasAudio);
    CHECK_FALSE(avi->read_audio().ok());
    CHECK(avi->read_frame(3).ok());
}

TEST_CASE("avi reader: a file cut short gives the frames it has and a warning") {
    TempDir t;
    const std::string path = t.file("cut.avi");
    write_avi(path, true);
    const auto whole = slurp(path);
    const std::size_t third =
        find_tag(whole, "00dc", find_tag(whole, "movi") + 4 + 2 * 8);  // the chunk of a later frame
    REQUIRE(third != std::string::npos);
    // Cut in the middle of a frame: the index at the end is gone, so the chunks are found by reading the list.
    std::vector<std::uint8_t> cut(whole.begin(), whole.begin() + std::ptrdiff_t(third + 20));
    auto avi = AviReader::open_bytes(cut);
    REQUIRE(avi.ok());
    CHECK(avi->info().frameCount >= 1);
    CHECK(avi->info().frameCount < kFrames);
    REQUIRE_FALSE(avi->warnings().empty());
    CHECK(avi->warnings().back().find("ends early") != std::string::npos);
    CHECK(avi->read_frame(0).ok());
    CHECK(avi->read_frame(avi->info().frameCount - 1).ok());
    // Cut before the first frame: nothing to read is an error that says so.
    std::vector<std::uint8_t> none(whole.begin(), whole.begin() + std::ptrdiff_t(find_tag(whole, "movi") + 4));
    auto empty = AviReader::open_bytes(none);
    REQUIRE_FALSE(empty.ok());
    CHECK(empty.error().message.find("no frames") != std::string::npos);
}

TEST_CASE("avi reader: a damaged chunk size stops the scan, or fails only that frame when the index is intact") {
    TempDir t;
    const std::string path = t.file("bad.avi");
    write_avi(path, false);
    const auto whole = slurp(path);
    const std::size_t movi = find_tag(whole, "movi");
    std::size_t third = movi + 4;
    for (int i = 0; i < 2; ++i)
        third += 8 + std::size_t(whole[third + 4] | (whole[third + 5] << 8) | (whole[third + 6] << 16)) +
                 (whole[third + 4] & 1);
    REQUIRE(std::memcmp(&whole[third], "00dc", 4) == 0);
    {  // no index (its tag turned into a JUNK chunk), the size of the third frame is far beyond the file
        auto b = whole;
        std::memcpy(&b[find_tag(b, "idx1")], "JUNK", 4);
        put32(b, third + 4, 0x7ffffff0u);
        auto avi = AviReader::open_bytes(b);
        REQUIRE(avi.ok());
        CHECK(avi->info().frameCount == 2);
        REQUIRE_FALSE(avi->warnings().empty());
        CHECK(avi->warnings()[0].find("reading stopped") != std::string::npos);
        CHECK(avi->read_frame(1).ok());
    }
    {  // no index, the size is wrong but inside the file: what follows is not a chunk header
        auto b = whole;
        std::memcpy(&b[find_tag(b, "idx1")], "JUNK", 4);
        put32(b, third + 4, 5);
        auto avi = AviReader::open_bytes(b);
        REQUIRE(avi.ok());
        CHECK(avi->info().frameCount == 3);
        REQUIRE_FALSE(avi->warnings().empty());
        CHECK(avi->read_frame(0).ok());
    }
    {  // the index is intact, the header of one frame is not: that frame is an error that names it, the others read
        auto b = whole;
        put32(b, third + 4, 0x7ffffff0u);
        auto avi = AviReader::open_bytes(b);
        REQUIRE(avi.ok());
        CHECK(avi->info().frameCount == kFrames);
        CHECK(avi->read_frame(1).ok());
        auto bad = avi->read_frame(2);
        REQUIRE_FALSE(bad.ok());
        CHECK(bad.error().message.find("frame 2") != std::string::npos);
        CHECK(avi->read_frame(4).ok());
    }
}

TEST_CASE("avi reader: a huge declared count or size allocates nothing and reads what the file has") {
    TempDir t;
    const std::string path = t.file("huge.avi");
    write_avi(path, true);
    auto b = slurp(path);
    const std::size_t avih = find_tag(b, "avih");
    put32(b, avih + 8 + 16, 0xffffffffu);  // total frames
    put32(b, avih + 8 + 24, 0xffffffffu);  // suggested buffer size
    const std::size_t strh = find_tag(b, "strh");
    put32(b, strh + 8 + 32, 0xffffffffu);            // length in frames
    put32(b, 4, 0xffffffffu);                        // RIFF size of a stream of unknown length
    put32(b, find_tag(b, "movi") - 4, 0xffffffffu);  // and of its movi list
    {
        auto avi = AviReader::open_bytes(b);
        REQUIRE(avi.ok());
        CHECK(avi->info().frameCount == kFrames);
        CHECK(avi->info().audioFrames > 0);
        CHECK(avi->read_frame(kFrames - 1).ok());
    }
    {  // the idx1 chunk claims 4 GB of entries
        auto c = b;
        put32(c, find_tag(c, "idx1") + 4, 0xffffffffu);
        auto avi = AviReader::open_bytes(c);
        REQUIRE(avi.ok());
        CHECK(avi->info().frameCount == kFrames);
    }
    {  // a frame size over the import limit is refused before any frame is decoded
        ImportLimits small;
        small.maxImagePixels = 1000;
        auto avi = AviReader::open_bytes(b, small);
        REQUIRE_FALSE(avi.ok());
        CHECK(avi.error().message.find("maxImagePixels") != std::string::npos);
    }
    {  // audio over the decompressed-bytes limit is an error naming the limit; the video still reads
        ImportLimits small;
        small.maxDecompressedBytes = 1000;
        auto avi = AviReader::open_bytes(b, small);
        REQUIRE(avi.ok());
        auto audio = avi->read_audio();
        REQUIRE_FALSE(audio.ok());
        CHECK(audio.error().message.find("maxDecompressedBytes") != std::string::npos);
        CHECK(avi->read_audio(0.01).ok());  // 80 sample frames, 320 bytes: within 1000
    }
}

TEST_CASE("avi reader: a file that is not an AVI, or not Motion-JPEG, is an error that says what to do") {
    CHECK_FALSE(AviReader::open_bytes({}).ok());
    CHECK_FALSE(AviReader::open_bytes(std::vector<std::uint8_t>(40, 0)).ok());
    auto text = AviReader::open_bytes({'h', 'e', 'l', 'l', 'o', ' ', 'w', 'o', 'r', 'l', 'd', '!', '!', '!', '!', '!'});
    REQUIRE_FALSE(text.ok());
    CHECK_FALSE(text.error().hint.empty());
    CHECK_FALSE(AviReader::open("no/such/folder/x.avi").ok());

    TempDir t;
    const std::string path = t.file("codec.avi");
    write_avi(path, false);
    auto b = slurp(path);
    for (std::size_t at = find_tag(b, "MJPG"); at != std::string::npos; at = find_tag(b, "MJPG", at + 4))
        std::memcpy(&b[at], "H264", 4);
    auto avi = AviReader::open_bytes(b);
    REQUIRE_FALSE(avi.ok());
    CHECK(avi.error().message.find("H264") != std::string::npos);
    CHECK(avi.error().hint.find("ffmpeg") != std::string::npos);
}

TEST_CASE("avi reader: every cut and every flipped byte of a small file is an error or frames, never a crash") {
    TempDir t;
    const std::string path = t.file("fuzz.avi");
    write_avi(path, true);
    const auto whole = slurp(path);
    // Cuts at a spread of lengths.
    for (std::size_t n = 0; n < whole.size(); n += 97) {
        auto avi = AviReader::open_bytes(std::vector<std::uint8_t>(whole.begin(), whole.begin() + std::ptrdiff_t(n)));
        if (avi.ok())
            for (std::uint64_t i = 0; i < avi->info().frameCount; ++i) (void)avi->read_frame(i);
    }
    // The first 1200 bytes (the headers) with every byte replaced by 0xff, one at a time.
    for (std::size_t at = 0; at < std::min<std::size_t>(1200, whole.size()); ++at) {
        auto b = whole;
        b[at] = 0xff;
        auto avi = AviReader::open_bytes(std::move(b));
        if (avi.ok()) {
            (void)avi->read_frame(0);
            (void)avi->read_audio();
        }
    }
}
