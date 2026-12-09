#include <doctest.h>

#include <algorithm>
#include <array>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "fa/core/gif.h"

// stb_image's own GIF reader (compiled into fa_core, engine/core/src/image.cpp) as a second opinion on what the encoder writes.
// The signatures are those of the vendored header, which only image.cpp may include.
extern "C" {
unsigned char* stbi_load_gif_from_memory(unsigned char const* buffer, int len, int** delays, int* x, int* y, int* z,
                                         int* comp, int req_comp);
void stbi_image_free(void* retval_from_stbi_load);
}

using namespace fa;

namespace {

Image blank(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
    return img;
}

void put(Image& img, int x, int y, std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a = 255) {
    std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
    p[0] = r;
    p[1] = g;
    p[2] = b;
    p[3] = a;
}

std::array<int, 4> px(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
    return {p[0], p[1], p[2], p[3]};
}

// A few colours and a square that walks across a transparent canvas, so frames change in a small part, and the square
// leaves pixels (opaque -> transparent) behind it.
GifAnimation walking_square(int frames) {
    GifAnimation a;
    a.width = 20;
    a.height = 12;
    for (int f = 0; f < frames; ++f) {
        Image img = blank(a.width, a.height);
        for (int y = 0; y < 3; ++y)
            for (int x = 0; x < 4; ++x)
                put(img, 2 + f * 3 + x, 4 + y, std::uint8_t(60 * f + 20), 200, std::uint8_t(255 - 40 * f));
        put(img, 0, 11, 255, 0, 0);  // a pixel that stays
        a.frames.push_back(std::move(img));
        a.delaysMs.push_back(40 + 10 * f);
    }
    a.loopCount = 3;
    return a;
}

void expect_same(const GifAnimation& a, const GifAnimation& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    REQUIRE(a.frames.size() == b.frames.size());
    CHECK(a.delaysMs == b.delaysMs);
    for (std::size_t f = 0; f < a.frames.size(); ++f) {
        INFO("frame " << f);
        CHECK(a.frames[f].rgba == b.frames[f].rgba);
    }
}

// A GIF written by hand, so the reader is not tested only against our writer. The LZW stream carries every pixel as a literal
// code (a clear code first), which any reader must take. `extras` goes after the colour table.
class HandGif {
public:
    HandGif(int w, int h, std::vector<std::array<int, 3>> colours) : colours_(std::move(colours)) {
        add("GIF89a");
        add16(w);
        add16(h);
        int bits = 1;
        while ((1 << bits) < int(colours_.size())) ++bits;
        bytes_.push_back(std::uint8_t(0x80 | (bits - 1)));
        bytes_.push_back(0);
        bytes_.push_back(0);
        for (int i = 0; i < (1 << bits); ++i) {
            const auto c = i < int(colours_.size()) ? colours_[std::size_t(i)] : std::array<int, 3>{0, 0, 0};
            for (int v : c) bytes_.push_back(std::uint8_t(v));
        }
        minCode_ = std::max(2, bits);
    }
    void control(int disposal, int delayCs, int transparent) {
        bytes_.insert(bytes_.end(), {0x21, 0xF9, 4, std::uint8_t((disposal << 2) | (transparent >= 0 ? 1 : 0))});
        add16(delayCs);
        bytes_.push_back(std::uint8_t(transparent >= 0 ? transparent : 0));
        bytes_.push_back(0);
    }
    void picture(int x, int y, int w, int h, const std::vector<int>& indices, bool interlaced = false) {
        bytes_.push_back(0x2C);
        add16(x);
        add16(y);
        add16(w);
        add16(h);
        bytes_.push_back(interlaced ? 0x40 : 0);
        bytes_.push_back(std::uint8_t(minCode_));
        // literal codes; the code size grows exactly as a reader's table does (it adds an entry per code after the first)
        std::vector<std::uint8_t> packed;
        std::uint32_t bits = 0;
        int have = 0;
        auto put_code = [&](int code, int size) {
            bits |= std::uint32_t(code) << have;
            have += size;
            while (have >= 8) {
                packed.push_back(std::uint8_t(bits & 255));
                bits >>= 8;
                have -= 8;
            }
        };
        const int clear = 1 << minCode_;
        int size = minCode_ + 1, next = clear + 2;
        put_code(clear, size);
        bool first = true;
        for (int v : indices) {
            put_code(v, size);
            if (first) {
                first = false;
                continue;
            }
            if (next < 4096) ++next;
            if (next == (1 << size) && size < 12) ++size;
            if (next >= 4090) {  // keep the table from filling: start again
                put_code(clear, size);
                size = minCode_ + 1;
                next = clear + 2;
                first = true;
            }
        }
        put_code(clear + 1, size);
        if (have > 0) packed.push_back(std::uint8_t(bits & 255));
        for (std::size_t at = 0; at < packed.size(); at += 255) {
            const std::size_t len = std::min<std::size_t>(255, packed.size() - at);
            bytes_.push_back(std::uint8_t(len));
            bytes_.insert(bytes_.end(), packed.begin() + std::ptrdiff_t(at), packed.begin() + std::ptrdiff_t(at + len));
        }
        bytes_.push_back(0);
    }
    std::vector<std::uint8_t> finish() {
        auto out = bytes_;
        out.push_back(0x3B);
        return out;
    }
    void min_code(int m) { minCode_ = m; }  // the LZW minimum code size of the pictures added from now on

private:
    void add(const char* s) {
        for (; *s; ++s) bytes_.push_back(std::uint8_t(*s));
    }
    void add16(int v) {
        bytes_.push_back(std::uint8_t(v & 255));
        bytes_.push_back(std::uint8_t((v >> 8) & 255));
    }
    std::vector<std::array<int, 3>> colours_;
    std::vector<std::uint8_t> bytes_;
    int minCode_ = 2;
};

}  // namespace

TEST_CASE("gif: an animation round-trips (global and per-frame palettes), with delays and loop count") {
    const GifAnimation src = walking_square(5);
    for (GifPalette mode : {GifPalette::Global, GifPalette::PerFrame}) {
        INFO("palette " << (mode == GifPalette::Global ? "global" : "perFrame"));
        GifEncodeOptions opt;
        opt.palette = mode;
        opt.loop = 3;
        auto bytes = encode_gif(src, opt);
        REQUIRE(bytes.ok());
        CHECK(std::string(bytes->begin(), bytes->begin() + 6) == "GIF89a");
        CHECK(bytes->back() == 0x3B);
        auto back = decode_gif(*bytes);
        REQUIRE(back.ok());
        expect_same(src, *back);
        CHECK(back->loopCount == 3);
        // the same input gives the same bytes
        auto again = encode_gif(src, opt);
        REQUIRE(again.ok());
        CHECK(*again == *bytes);
    }
    GifEncodeOptions forever;
    auto bytes = encode_gif(src, forever);
    REQUIRE(bytes.ok());
    CHECK(decode_gif(*bytes)->loopCount == 0);
    forever.loop = -1;
    bytes = encode_gif(src, forever);
    REQUIRE(bytes.ok());
    CHECK(decode_gif(*bytes)->loopCount == -1);
}

TEST_CASE("gif: frames are cropped to what changed") {
    GifAnimation a;
    a.width = 64;
    a.height = 64;
    for (int f = 0; f < 3; ++f) {
        Image img = blank(64, 64);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x) put(img, x, y, 10, 20, 30);  // opaque background
        put(img, 5 + f, 7, 255, 255, 255);
        a.frames.push_back(std::move(img));
        a.delaysMs.push_back(100);
    }
    auto bytes = encode_gif(a);
    REQUIRE(bytes.ok());
    // frame 1 and 2 change a handful of pixels: the file is far smaller than three whole frames of the first one
    GifAnimation one = a;
    one.frames.resize(1);
    one.delaysMs.resize(1);
    auto single = encode_gif(one);
    REQUIRE(single.ok());
    CHECK(bytes->size() < single->size() + 120);
    auto back = decode_gif(*bytes);
    REQUIRE(back.ok());
    expect_same(a, *back);
}

TEST_CASE("gif: transparency, below 50% alpha is transparent") {
    GifAnimation a;
    a.width = 3;
    a.height = 1;
    Image img = blank(3, 1);
    put(img, 0, 0, 255, 0, 0, 255);
    put(img, 1, 0, 0, 255, 0, 100);  // under 50%: transparent
    put(img, 2, 0, 0, 0, 255, 200);  // over: opaque
    a.frames.push_back(img);
    a.delaysMs.push_back(100);
    auto bytes = encode_gif(a);
    REQUIRE(bytes.ok());
    auto back = decode_gif(*bytes);
    REQUIRE(back.ok());
    CHECK(px(back->frames[0], 0, 0) == std::array<int, 4>{255, 0, 0, 255});
    CHECK(px(back->frames[0], 1, 0) == std::array<int, 4>{0, 0, 0, 0});
    CHECK(px(back->frames[0], 2, 0) == std::array<int, 4>{0, 0, 255, 255});
    // transparent: false ignores alpha
    GifEncodeOptions opaque;
    opaque.transparent = false;
    bytes = encode_gif(a, opaque);
    REQUIRE(bytes.ok());
    back = decode_gif(*bytes);
    REQUIRE(back.ok());
    CHECK(px(back->frames[0], 1, 0) == std::array<int, 4>{0, 255, 0, 255});
}

TEST_CASE("gif: a pixel that turns transparent again, frame after frame") {
    // opaque square, then a smaller one inside nothing else: the first frame's pixels must disappear
    GifAnimation a;
    a.width = 8;
    a.height = 8;
    for (int f = 0; f < 4; ++f) {
        Image img = blank(8, 8);
        if (f % 2 == 0)
            for (int y = 0; y < 8; ++y)
                for (int x = 0; x < 8; ++x) put(img, x, y, 200, 100, 50);
        else
            put(img, 3, 3, 1, 2, 3);
        a.frames.push_back(std::move(img));
        a.delaysMs.push_back(50);
    }
    for (GifPalette mode : {GifPalette::Global, GifPalette::PerFrame}) {
        GifEncodeOptions opt;
        opt.palette = mode;
        auto bytes = encode_gif(a, opt);
        REQUIRE(bytes.ok());
        auto back = decode_gif(*bytes);
        REQUIRE(back.ok());
        expect_same(a, *back);
    }
}

TEST_CASE("gif: a 1x1 picture") {
    GifAnimation a;
    a.width = 1;
    a.height = 1;
    Image img = blank(1, 1);
    put(img, 0, 0, 12, 34, 56);
    a.frames.push_back(img);
    a.delaysMs.push_back(0);
    auto bytes = encode_gif(a);
    REQUIRE(bytes.ok());
    auto back = decode_gif(*bytes);
    REQUIRE(back.ok());
    CHECK(back->width == 1);
    CHECK(px(back->frames[0], 0, 0) == std::array<int, 4>{12, 34, 56, 255});
    CHECK(back->delaysMs == std::vector<int>{0});
}

TEST_CASE("gif: more than 256 colours are cut to a palette that stays close") {
    GifAnimation a;
    a.width = 40;
    a.height = 30;
    Image img = blank(40, 30);
    for (int y = 0; y < 30; ++y)
        for (int x = 0; x < 40; ++x)
            put(img, x, y, std::uint8_t(x * 6), std::uint8_t(y * 8), std::uint8_t(x * y % 256));
    std::set<std::uint32_t> distinct;
    for (std::size_t i = 0; i < 1200; ++i)
        distinct.insert(std::uint32_t(img.rgba[i * 4]) | (std::uint32_t(img.rgba[i * 4 + 1]) << 8) |
                        (std::uint32_t(img.rgba[i * 4 + 2]) << 16));
    REQUIRE(distinct.size() > 600);
    a.frames.push_back(img);
    a.delaysMs.push_back(100);
    for (GifPalette mode : {GifPalette::Global, GifPalette::PerFrame}) {
        GifEncodeOptions opt;
        opt.palette = mode;
        auto bytes = encode_gif(a, opt);
        REQUIRE(bytes.ok());
        auto back = decode_gif(*bytes);
        REQUIRE(back.ok());
        std::set<std::uint32_t> after;
        long error = 0;
        for (std::size_t i = 0; i < 1200; ++i) {
            const std::uint8_t* q = &back->frames[0].rgba[i * 4];
            after.insert(std::uint32_t(q[0]) | (std::uint32_t(q[1]) << 8) | (std::uint32_t(q[2]) << 16));
            CHECK(q[3] == 255);
            for (int c = 0; c < 3; ++c) error += std::abs(int(q[c]) - int(img.rgba[i * 4 + std::size_t(c)]));
        }
        CHECK(after.size() <= 256);
        CHECK(error / (1200 * 3) < 20);  // mean error per channel, out of 255
    }
}

TEST_CASE("gif: busy pictures (the LZW table fills and restarts) round-trip exactly, and stb_image reads them too") {
    GifAnimation a;
    a.width = 96;
    a.height = 80;
    std::uint32_t s = 12345;
    for (int f = 0; f < 2; ++f) {
        Image img = blank(96, 80);
        for (int y = 0; y < 80; ++y)
            for (int x = 0; x < 96; ++x) {
                s = s * 1664525u + 1013904223u;
                const int v = int((s >> 16) % 200);  // 200 colours: all exact in one palette
                put(img, x, y, std::uint8_t(v), std::uint8_t(255 - v), std::uint8_t(v / 2));
            }
        a.frames.push_back(std::move(img));
        a.delaysMs.push_back(70);
    }
    auto bytes = encode_gif(a);
    REQUIRE(bytes.ok());
    auto back = decode_gif(*bytes);
    REQUIRE(back.ok());
    expect_same(a, *back);

    int* delays = nullptr;
    int w = 0, h = 0, frames = 0, comp = 0;
    unsigned char* theirs =
        stbi_load_gif_from_memory(bytes->data(), int(bytes->size()), &delays, &w, &h, &frames, &comp, 4);
    REQUIRE(theirs != nullptr);
    CHECK(w == 96);
    CHECK(h == 80);
    CHECK(frames == 2);
    for (int f = 0; f < frames; ++f)
        CHECK(std::equal(a.frames[std::size_t(f)].rgba.begin(), a.frames[std::size_t(f)].rgba.end(),
                         theirs + std::size_t(f) * 96 * 80 * 4));
    stbi_image_free(delays);
    stbi_image_free(theirs);
}

TEST_CASE("gif: the reader takes a hand-made file (disposal methods, local transparency, interlacing)") {
    // colours: 0 red, 1 green, 2 blue, 3 white
    const std::vector<std::array<int, 3>> palette = {{255, 0, 0}, {0, 255, 0}, {0, 0, 255}, {255, 255, 255}};
    {
        // frame 0 fills red; frame 1 (disposal 2 on the one before is NOT set) draws a green pixel; the pictures show over each other
        HandGif g(2, 2, palette);
        g.control(1, 10, -1);
        g.picture(0, 0, 2, 2, {0, 0, 0, 0});
        g.control(2, 20, 3);  // this one is disposed to the background afterwards; index 3 is transparent
        g.picture(1, 1, 1, 1, {1});
        g.control(0, 30, 3);
        g.picture(0, 0, 2, 2, {3, 3, 3, 3});  // all transparent: shows the canvas after the disposal above
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        REQUIRE(back->frames.size() == 3);
        CHECK(back->delaysMs == std::vector<int>{100, 200, 300});
        CHECK(back->loopCount == -1);
        CHECK(px(back->frames[0], 1, 1) == std::array<int, 4>{255, 0, 0, 255});
        CHECK(px(back->frames[1], 1, 1) == std::array<int, 4>{0, 255, 0, 255});
        CHECK(px(back->frames[1], 0, 0) == std::array<int, 4>{255, 0, 0, 255});
        // frame 1 was disposed to the background: its 1x1 rectangle is transparent now, the rest stays red
        CHECK(px(back->frames[2], 1, 1) == std::array<int, 4>{0, 0, 0, 0});
        CHECK(px(back->frames[2], 0, 0) == std::array<int, 4>{255, 0, 0, 255});
    }
    {
        // disposal 3: back to what the canvas held before the picture
        HandGif g(2, 1, palette);
        g.control(1, 10, -1);
        g.picture(0, 0, 2, 1, {0, 0});
        g.control(3, 10, -1);
        g.picture(0, 0, 1, 1, {2});
        g.control(0, 10, 3);
        g.picture(0, 0, 2, 1, {3, 3});
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        CHECK(px(back->frames[1], 0, 0) == std::array<int, 4>{0, 0, 255, 255});
        CHECK(px(back->frames[2], 0, 0) == std::array<int, 4>{255, 0, 0, 255});
    }
    {
        // interlaced: rows are stored 0, 4, 2, 6, 1, 3, 5, 7 for an 8-row picture; the stored row k is coloured k % 3
        HandGif g(1, 8, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 1, 8, {0, 1, 2, 0, 1, 2, 0, 1}, true);
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        const int storedAt[8] = {0, 4, 2, 5, 1, 6, 3, 7};  // row y holds the picture stored at this position
        const int colour[3][3] = {{255, 0, 0}, {0, 255, 0}, {0, 0, 255}};
        for (int y = 0; y < 8; ++y) {
            const int c = storedAt[y] % 3;
            CHECK(px(back->frames[0], 0, y) == std::array<int, 4>{colour[c][0], colour[c][1], colour[c][2], 255});
        }
    }
}

TEST_CASE("gif: truncated and corrupt files are errors with a byte offset, never a crash") {
    auto bytes = encode_gif(walking_square(4));
    REQUIRE(bytes.ok());
    CHECK_FALSE(decode_gif(nullptr, 0).ok());
    CHECK_FALSE(decode_gif(std::vector<std::uint8_t>{}).ok());
    const std::string notGif = "GIF90a000000000000";
    auto wrong = decode_gif(reinterpret_cast<const std::uint8_t*>(notGif.data()), notGif.size(), {}, "x.gif");
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().message.find("x.gif") != std::string::npos);
    CHECK(wrong.error().message.find("byte 0") != std::string::npos);

    // every prefix: an error, or (cut after the last picture, before the trailer) the frames that are all there; never more frames
    for (std::size_t len = 0; len < bytes->size(); ++len) {
        auto r = decode_gif(bytes->data(), len);
        if (r.ok())
            CHECK(r->frames.size() <= 4);
        else
            CHECK(r.error().message.find("byte") != std::string::npos);
    }
    auto half = decode_gif(bytes->data(), bytes->size() / 2);
    REQUIRE_FALSE(half.ok());
    CHECK_FALSE(half.error().hint.empty());

    // flipped bytes: whatever comes out, it comes out
    std::uint32_t s = 99;
    for (int round = 0; round < 400; ++round) {
        std::vector<std::uint8_t> bad = *bytes;
        for (int k = 0; k < 3; ++k) {
            s = s * 1664525u + 1013904223u;
            bad[(s >> 8) % bad.size()] ^= std::uint8_t(1u << (s % 8));
        }
        auto r = decode_gif(bad);
        if (r.ok()) {
            CHECK(r->frames.size() == r->delaysMs.size());
            for (const Image& f : r->frames) CHECK(f.rgba.size() == std::size_t(r->width) * std::size_t(r->height) * 4);
        }
    }
}

TEST_CASE("gif: limits and bad arguments") {
    auto bytes = encode_gif(walking_square(3));
    REQUIRE(bytes.ok());
    ImportLimits tight;
    tight.maxImagePixels = 20 * 12 * 2;  // two frames of this canvas fit, three do not
    auto over = decode_gif(*bytes, tight, "walk.gif");
    REQUIRE_FALSE(over.ok());
    CHECK(over.error().message.find("walk.gif") != std::string::npos);

    GifAnimation none;
    CHECK_FALSE(encode_gif(none).ok());
    GifAnimation a = walking_square(2);
    a.delaysMs.pop_back();
    auto bad = encode_gif(a);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("delays") != std::string::npos);
    a = walking_square(2);
    a.frames[1] = blank(3, 3);
    bad = encode_gif(a);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("frame 1") != std::string::npos);
    a = walking_square(2);
    a.width = 70000;
    CHECK_FALSE(encode_gif(a).ok());
}

namespace {

// The LZW data of the first picture of a GIF (its sub-blocks joined) and its minimum code size.
std::vector<std::uint8_t> first_lzw_data(const std::vector<std::uint8_t>& gif, int& minCode) {
    std::size_t pos = 13;
    if (gif[10] & 0x80) pos += (std::size_t(2) << (gif[10] & 7)) * 3;
    std::vector<std::uint8_t> data;
    while (pos < gif.size()) {
        const std::uint8_t kind = gif[pos++];
        if (kind == 0x21) {
            ++pos;
            while (gif[pos] != 0) pos += std::size_t(gif[pos]) + 1;
            ++pos;
        } else if (kind == 0x2C) {
            const int flags = gif[pos + 8];
            pos += 9;
            if (flags & 0x80) pos += (std::size_t(2) << (flags & 7)) * 3;
            minCode = gif[pos++];
            while (gif[pos] != 0) {
                data.insert(data.end(), gif.begin() + std::ptrdiff_t(pos + 1),
                            gif.begin() + std::ptrdiff_t(pos + 1 + gif[pos]));
                pos += std::size_t(gif[pos]) + 1;
            }
            return data;
        } else {
            break;
        }
    }
    return data;
}

// What a strict reader does: it widens its codes after every code it reads (the first one after a clear adds no entry) and needs
// the end code to be there, in the bits the writer wrote, with less than a byte of padding after it.
bool strict_reader_finds_end_code(const std::vector<std::uint8_t>& data, int minCode) {
    const int clear = 1 << minCode, eoi = clear + 1;
    int size = minCode + 1, next = eoi + 1;
    bool first = true;
    std::size_t bitPos = 0;
    const std::size_t total = data.size() * 8;
    for (;;) {
        if (bitPos + std::size_t(size) > total) return false;
        int code = 0;
        for (int b = 0; b < size; ++b)
            code |= ((data[(bitPos + std::size_t(b)) / 8] >> ((bitPos + std::size_t(b)) % 8)) & 1) << b;
        bitPos += std::size_t(size);
        if (code == eoi) return total - bitPos < 8;
        if (code == clear) {
            size = minCode + 1;
            next = eoi + 1;
            first = true;
            continue;
        }
        if (first) {
            first = false;
            continue;
        }
        if (next < 4096) {
            ++next;
            if (next == (1 << size) && size < 12) ++size;
        }
    }
}

}  // namespace

TEST_CASE("gif: the end code is written as wide as a strict reader reads it, for every picture length") {
    int checked = 0;
    for (int w = 1; w <= 700; ++w) {
        Image img = blank(w, 1);
        std::uint32_t s = std::uint32_t(w) * 2654435761u;
        for (int x = 0; x < w; ++x) {
            s = s * 1664525u + 1013904223u;
            const int v = int((s >> 24) % 5) * 50;  // a few colours: the table grows through every code size
            put(img, x, 0, std::uint8_t(v), std::uint8_t(255 - v), 7);
        }
        GifAnimation a;
        a.width = w;
        a.height = 1;
        a.frames.push_back(std::move(img));
        a.delaysMs.push_back(100);
        GifEncodeOptions options;
        options.loop = -1;
        auto bytes = encode_gif(a, options);
        REQUIRE(bytes.ok());
        int minCode = 0;
        const auto data = first_lzw_data(*bytes, minCode);
        INFO("width " << w);
        CHECK(strict_reader_finds_end_code(data, minCode));
        ++checked;
    }
    CHECK(checked == 700);
}

TEST_CASE("gif: the reader forgives what browsers forgive (a picture past the canvas, data that ends early) and reads "
          "min code size 1") {
    const std::vector<std::array<int, 3>> palette = {{255, 0, 0}, {0, 255, 0}, {0, 0, 255}, {255, 255, 255}};
    {
        // a 3 x 3 picture at (1, 1) on a 2 x 2 canvas: only its first pixel is inside
        HandGif g(2, 2, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 2, 2, {0, 0, 0, 0});
        g.control(0, 10, -1);
        g.picture(1, 1, 3, 3, {2, 1, 1, 1, 1, 1, 1, 1, 1});
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        REQUIRE(back->frames.size() == 2);
        CHECK(px(back->frames[1], 1, 1) == std::array<int, 4>{0, 0, 255, 255});
        CHECK(px(back->frames[1], 0, 0) == std::array<int, 4>{255, 0, 0, 255});
        REQUIRE(back->warnings.size() == 1);
        CHECK(back->warnings[0].find("does not fit") != std::string::npos);
    }
    {
        // a picture wholly outside the canvas draws nothing
        HandGif g(2, 2, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 2, 2, {0, 0, 0, 0});
        g.control(2, 10, -1);
        g.picture(5, 5, 2, 2, {1, 1, 1, 1});
        g.control(0, 10, -1);
        g.picture(0, 0, 1, 1, {2});
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        REQUIRE(back->frames.size() == 3);
        CHECK(back->frames[1].rgba == back->frames[0].rgba);
        CHECK(back->warnings.size() == 1);
    }
    {
        // 4 pixels declared, 2 coded: the rest keeps what the canvas held, and the file says so
        HandGif g(2, 2, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 2, 2, {2, 1});
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        CHECK(px(back->frames[0], 0, 0) == std::array<int, 4>{0, 0, 255, 255});
        CHECK(px(back->frames[0], 1, 0) == std::array<int, 4>{0, 255, 0, 255});
        CHECK(px(back->frames[0], 0, 1) == std::array<int, 4>{0, 0, 0, 0});
        REQUIRE(back->warnings.size() == 1);
        CHECK(back->warnings[0].find("ends after 2 of 4") != std::string::npos);
    }
    {
        // LZW minimum code size 1 (two colours), below the format's 2: read by this decoder (no claim about browsers)
        HandGif g(2, 1, {{255, 0, 0}, {0, 255, 0}});
        g.min_code(1);
        g.control(0, 10, -1);
        g.picture(0, 0, 2, 1, {1, 0});
        auto back = decode_gif(g.finish());
        REQUIRE(back.ok());
        CHECK(px(back->frames[0], 0, 0) == std::array<int, 4>{0, 255, 0, 255});
        CHECK(px(back->frames[0], 1, 0) == std::array<int, 4>{255, 0, 0, 255});
        CHECK(back->warnings.empty());
    }
    {
        // a picture of 65535 x 65535 on a 1 x 1 canvas is refused before anything is decoded or allocated
        HandGif g(1, 1, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 65535, 65535, {0, 1, 2, 3});
        auto back = decode_gif(g.finish());
        REQUIRE_FALSE(back.ok());
        CHECK(back.error().message.find("maxImagePixels") != std::string::npos);
    }
    {
        // a picture under the limit but mostly outside the canvas: only its visible rows are decoded, from a long stream
        HandGif g(1, 1, palette);
        g.control(0, 10, -1);
        g.picture(0, 0, 4000, 4000, std::vector<int>(20000, 2));  // 5 rows of data; the canvas shows the first pixel
        ImportLimits limits;
        limits.maxImagePixels = std::uint64_t(1) << 24;
        const std::vector<std::uint8_t> bytes = g.finish();
        auto back = decode_gif(bytes, limits);
        REQUIRE(back.ok());
        REQUIRE(back->frames.size() == 1);
        CHECK(px(back->frames[0], 0, 0) == std::array<int, 4>{0, 0, 255, 255});
        REQUIRE(back->warnings.size() == 1);  // "does not fit" only: the one visible row was all there
        CHECK(back->warnings[0].find("does not fit") != std::string::npos);
    }
    {
        // a damaged code is still an error
        HandGif g(2, 1, palette);
        g.min_code(9);
        g.control(0, 10, -1);
        g.picture(0, 0, 2, 1, {0, 0});
        CHECK_FALSE(decode_gif(g.finish()).ok());
    }
}
