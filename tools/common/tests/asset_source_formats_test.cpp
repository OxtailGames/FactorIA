// The embedded source of an asset file in WAV, Ogg Vorbis, glTF and GLB (fa/tooling/asset_source.h): write, read and strip per
// format, other tools' metadata kept, damaged files refused with a teaching error, the Ogg still decoding to the same samples, the
// GLB chunk alignment, the by-name helper, and one generator per family writing the source of its file.
#include <doctest.h>

#include <algorithm>
#include <cstring>
#include <set>
#include <source_location>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "audio_test_wav.h"
#include "fa/audio/analysis.h"
#include "fa/audio/convert.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/image.h"
#include "fa/tooling/asset_source.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

using Bytes = std::vector<std::uint8_t>;

Bytes to_bytes(const std::string& s) { return Bytes(s.begin(), s.end()); }

Json source_of(const std::string& prompt) {
    return embedded_source_of(Json{{"origin", "generated"},
                                   {"ai", true},
                                   {"kind", "sound"},
                                   {"provider", "fake"},
                                   {"prompt", prompt},
                                   {"license", "CC0-1.0"},
                                   {"date", "2026-12-14"}},
                              nullptr);
}

std::uint32_t rd32(const Bytes& b, std::size_t at) {
    return std::uint32_t(b[at]) | (std::uint32_t(b[at + 1]) << 8) | (std::uint32_t(b[at + 2]) << 16) |
           (std::uint32_t(b[at + 3]) << 24);
}
void put32(Bytes& b, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) b.push_back(std::uint8_t(v >> (8 * i)));
}
void put_text(Bytes& b, const char* t) { b.insert(b.end(), t, t + std::strlen(t)); }

bool contains(const Bytes& b, const std::string& needle) {
    return std::search(b.begin(), b.end(), needle.begin(), needle.end()) != b.end();
}

// A refused call leaves the bytes as they were and says what is wrong and how to fix it.
template <class Fn>
void check_refused(const Bytes& bytes, Fn&& call, const char* mustSay = nullptr,
                   std::source_location at = std::source_location::current()) {
    INFO("refused at line " << at.line());
    Bytes copy = bytes;
    auto r = call(copy);
    REQUIRE_FALSE(r.ok());
    CHECK_FALSE(r.error().message.empty());
    CHECK_FALSE(r.error().hint.empty());
    if (mustSay) CHECK(r.error().message.find(mustSay) != std::string::npos);
    CHECK(copy == bytes);
}

// ---- WAV ------------------------------------------------------------------------------------------------------------

Bytes small_wav() { return to_bytes(sine_wav(0.05, -12.0)); }

// A LIST/INFO chunk of another tool (an ICMT comment and an odd-sized INAM), appended to the file like an editor does.
Bytes with_foreign_info(Bytes wav) {
    Bytes list;
    put_text(list, "INFO");
    put_text(list, "ICMT");
    put32(list, 6);
    put_text(list, "hello");
    list.push_back(0);  // the NUL is part of the 6 bytes
    put_text(list, "INAM");
    put32(list, 3);
    put_text(list, "ab");
    list.push_back(0);
    list.push_back(0);  // pad to even
    Bytes chunk;
    put_text(chunk, "LIST");
    put32(chunk, std::uint32_t(list.size()));
    chunk.insert(chunk.end(), list.begin(), list.end());
    wav.insert(wav.end(), chunk.begin(), chunk.end());
    const std::uint32_t riff = std::uint32_t(wav.size() - 8);
    for (int i = 0; i < 4; ++i) wav[4 + i] = std::uint8_t(riff >> (8 * i));
    return wav;
}

}  // namespace

TEST_CASE("wav source: write, read and strip round trip byte for byte, and the audio chunks stay the same") {
    const Bytes original = small_wav();
    Bytes wav = original;
    CHECK_FALSE(read_wav_source(wav).value().has_value());
    REQUIRE(write_wav_source(wav, source_of("a short blip")).ok());
    CHECK(wav.size() > original.size());
    CHECK(rd32(wav, 4) == wav.size() - 8);                                       // the RIFF size follows
    CHECK(wav.size() % 2 == 0);                                                  // chunks are padded to even sizes
    CHECK(std::equal(original.begin() + 12, original.end(), wav.begin() + 12));  // fmt and data are untouched
    auto read = read_wav_source(wav);
    REQUIRE(read.ok());
    REQUIRE(read->has_value());
    CHECK((**read)["provenance"]["prompt"] == "a short blip");
    CHECK((**read)["factoria"] == kAssetSourceFormat);

    auto stripped = strip_wav_source(wav);
    REQUIRE(stripped.ok());
    CHECK(*stripped);
    CHECK(wav == original);
    CHECK_FALSE(*strip_wav_source(wav));  // nothing left to strip
}

TEST_CASE("wav source: writing again replaces the source, an odd-sized one is padded, and the size field stays right") {
    Bytes wav = small_wav();
    REQUIRE(write_wav_source(wav, source_of("first")).ok());
    REQUIRE(write_wav_source(wav, source_of("second take, longer prompt")).ok());
    CHECK((**read_wav_source(wav))["provenance"]["prompt"] == "second take, longer prompt");
    CHECK(rd32(wav, 4) == wav.size() - 8);
    CHECK(wav.size() % 2 == 0);
    int count = 0;
    for (std::size_t i = 0; i + 4 <= wav.size(); ++i)
        if (std::memcmp(&wav[i], "FSRC", 4) == 0) ++count;
    CHECK(count == 1);
    for (const char* prompt : {"a", "ab", "abc", "abcd"}) {  // every length mod 2
        Bytes b = small_wav();
        REQUIRE(write_wav_source(b, source_of(prompt)).ok());
        CHECK(b.size() % 2 == 0);
        CHECK(rd32(b, 4) == b.size() - 8);
        CHECK((**read_wav_source(b))["provenance"]["prompt"] == prompt);
    }
}

TEST_CASE("wav source: another tool's LIST/INFO chunks stay untouched, also after the source is stripped") {
    const Bytes foreign = with_foreign_info(small_wav());
    Bytes wav = foreign;
    CHECK_FALSE(read_wav_source(wav).value().has_value());
    REQUIRE(write_wav_source(wav, source_of("with foreign tags")).ok());
    CHECK(contains(wav, "ICMT"));
    CHECK(contains(wav, "hello"));
    CHECK(contains(wav, "INAM"));
    CHECK((**read_wav_source(wav))["provenance"]["prompt"] == "with foreign tags");
    CHECK(rd32(wav, 4) == wav.size() - 8);
    REQUIRE(*strip_wav_source(wav));
    CHECK(wav == foreign);  // the foreign chunks come back byte for byte

    // the source in the same LIST as the foreign sub-chunks (another tool rewrote the file around ours): only FSRC goes
    Bytes both = small_wav();
    {
        Bytes list;
        put_text(list, "INFO");
        put_text(list, "ICMT");
        put32(list, 4);
        put_text(list, "ok");
        list.push_back(0);
        list.push_back(0);
        const std::string json = source_of("inside").dump();
        put_text(list, "FSRC");
        put32(list, std::uint32_t(json.size() + 1));
        list.insert(list.end(), json.begin(), json.end());
        list.push_back(0);
        if (list.size() % 2) list.push_back(0);
        put_text(both, "LIST");
        put32(both, std::uint32_t(list.size()));
        both.insert(both.end(), list.begin(), list.end());
        const std::uint32_t riff = std::uint32_t(both.size() - 8);
        for (int i = 0; i < 4; ++i) both[4 + i] = std::uint8_t(riff >> (8 * i));
    }
    CHECK((**read_wav_source(both))["provenance"]["prompt"] == "inside");
    REQUIRE(*strip_wav_source(both));
    CHECK_FALSE(read_wav_source(both).value().has_value());
    CHECK(contains(both, "ICMT"));
    CHECK_FALSE(contains(both, "FSRC"));
    CHECK(rd32(both, 4) == both.size() - 8);
}

TEST_CASE("wav source: files that are not whole WAVs are refused with a teaching error and left alone") {
    const Bytes good = small_wav();
    const auto write = [](Bytes& b) { return write_wav_source(b, source_of("x")); };
    const auto strip = [](Bytes& b) { return strip_wav_source(b); };

    check_refused(Bytes{}, write);
    check_refused(to_bytes("this is not a wave file at all, just text"), write, "RIFF");
    Bytes truncated(good.begin(),
                    good.begin() + good.size() - 7);  // the data chunk and RIFF size say more than is there
    check_refused(truncated, write);
    check_refused(truncated, strip);
    Bytes shortHeader(good.begin(), good.begin() + 20);
    check_refused(shortHeader, write);
    Bytes wrongSize = good;  // RIFF size smaller than the file: trailing bytes nobody can place
    wrongSize[4] = std::uint8_t(wrongSize[4] - 4);
    check_refused(wrongSize, write);
    Bytes chunkPastEnd = good;  // the data chunk claims more than the file has
    for (std::size_t i = 12; i + 8 < chunkPastEnd.size(); ++i)
        if (std::memcmp(&chunkPastEnd[i], "data", 4) == 0) {
            chunkPastEnd[i + 4] = 0xff;
            chunkPastEnd[i + 5] = 0xff;
            chunkPastEnd[i + 6] = 0xff;
            break;
        }
    check_refused(chunkPastEnd, write);
    check_refused(chunkPastEnd, strip);
    Bytes rf64 = good;
    std::memcpy(rf64.data(), "RF64", 4);
    check_refused(rf64, write, "RF64");
    Bytes notWave = good;
    std::memcpy(notWave.data() + 8, "AVI ", 4);
    check_refused(notWave, write);
    // reading never goes past the end either
    for (std::size_t cut = 0; cut < good.size(); cut += 5) {
        Bytes part(good.begin(), good.begin() + cut);
        (void)read_wav_source(part);
    }
}

// ---- Ogg Vorbis -----------------------------------------------------------------------------------------------------

namespace {

std::uint32_t test_crc(const std::uint8_t* d,
                       std::size_t n) {  // Ogg's CRC-32 (0x04C11DB7, no reflection, init 0), bitwise
    std::uint32_t crc = 0;
    for (std::size_t i = 0; i < n; ++i) {
        crc ^= std::uint32_t(d[i]) << 24;
        for (int k = 0; k < 8; ++k) crc = (crc & 0x80000000u) ? (crc << 1) ^ 0x04C11DB7u : crc << 1;
    }
    return crc;
}

struct TestPage {
    std::size_t at = 0, size = 0;
    std::uint8_t flags = 0;
    std::uint32_t serial = 0, seq = 0;
    bool crcOk = false;
};

// Every page of the file, with its CRC checked on its own (not by the code under test).
std::vector<TestPage> walk_pages(const Bytes& b) {
    std::vector<TestPage> pages;
    std::size_t at = 0;
    while (at + 27 <= b.size()) {
        REQUIRE(std::memcmp(&b[at], "OggS", 4) == 0);
        const std::size_t segs = b[at + 26];
        REQUIRE(at + 27 + segs <= b.size());
        std::size_t body = 0;
        for (std::size_t i = 0; i < segs; ++i) body += b[at + 27 + i];
        TestPage p;
        p.at = at;
        p.size = 27 + segs + body;
        REQUIRE(at + p.size <= b.size());
        p.flags = b[at + 5];
        p.serial = rd32(b, at + 14);
        p.seq = rd32(b, at + 18);
        Bytes copy(b.begin() + std::ptrdiff_t(at), b.begin() + std::ptrdiff_t(at + p.size));
        const std::uint32_t stored = rd32(copy, 22);
        std::memset(&copy[22], 0, 4);
        p.crcOk = test_crc(copy.data(), copy.size()) == stored;
        pages.push_back(p);
        at += p.size;
    }
    CHECK(at == b.size());
    return pages;
}

// One page of whole packets, built independently of the code under test.
Bytes make_page(std::uint8_t flags, std::int64_t granule, std::uint32_t serial, std::uint32_t seq,
                const std::vector<Bytes>& packets) {
    Bytes lacing, body;
    for (const Bytes& p : packets) {
        std::size_t n = p.size();
        while (n >= 255) {
            lacing.push_back(255);
            n -= 255;
        }
        lacing.push_back(std::uint8_t(n));
        body.insert(body.end(), p.begin(), p.end());
    }
    Bytes page;
    put_text(page, "OggS");
    page.push_back(0);
    page.push_back(flags);
    for (int i = 0; i < 8; ++i) page.push_back(std::uint8_t(std::uint64_t(granule) >> (8 * i)));
    put32(page, serial);
    put32(page, seq);
    put32(page, 0);
    page.push_back(std::uint8_t(lacing.size()));
    page.insert(page.end(), lacing.begin(), lacing.end());
    page.insert(page.end(), body.begin(), body.end());
    const std::uint32_t crc = test_crc(page.data(), page.size());
    for (int i = 0; i < 4; ++i) page[22 + i] = std::uint8_t(crc >> (8 * i));
    return page;
}

Bytes small_ogg(double seconds = 0.3, int channels = 1) {
    auto ogg = encode_vorbis(to_bytes(sine_wav(seconds, -10.0, channels)), 0.4);
    REQUIRE(ogg.ok());
    return *ogg;
}

// The same file with a foreign comment (ARTIST=...) in its comment packet: page 2 is rebuilt by the test around a new packet.
Bytes with_artist_comment(const Bytes& ogg) {
    const auto pages = walk_pages(ogg);
    REQUIRE(pages.size() >= 3);
    const TestPage& hp = pages[1];
    const std::size_t segs = ogg[hp.at + 26];
    std::vector<std::size_t> packetSizes;
    std::size_t cur = 0;
    for (std::size_t i = 0; i < segs; ++i) {
        cur += ogg[hp.at + 27 + i];
        if (ogg[hp.at + 27 + i] < 255) {
            packetSizes.push_back(cur);
            cur = 0;
        }
    }
    REQUIRE(cur == 0);
    REQUIRE(packetSizes.size() == 2);  // the comment and the setup are whole on page 2 of a short file
    const std::size_t bodyAt = hp.at + 27 + segs;
    const Bytes comment(ogg.begin() + std::ptrdiff_t(bodyAt), ogg.begin() + std::ptrdiff_t(bodyAt + packetSizes[0]));
    const Bytes setup(ogg.begin() + std::ptrdiff_t(bodyAt + packetSizes[0]),
                      ogg.begin() + std::ptrdiff_t(bodyAt + packetSizes[0] + packetSizes[1]));
    const std::uint32_t vendorLen = rd32(comment, 7);
    Bytes fresh(comment.begin(), comment.begin() + 7 + 4 + vendorLen);
    put32(fresh, 1);
    const std::string artist = "ARTIST=Someone Else";
    put32(fresh, std::uint32_t(artist.size()));
    fresh.insert(fresh.end(), artist.begin(), artist.end());
    fresh.push_back(1);  // framing bit
    Bytes out(ogg.begin(), ogg.begin() + std::ptrdiff_t(hp.at));
    const Bytes page = make_page(0, 0, hp.serial, hp.seq, {fresh, setup});
    out.insert(out.end(), page.begin(), page.end());
    out.insert(out.end(), ogg.begin() + std::ptrdiff_t(hp.at + hp.size), ogg.end());
    return out;
}

void check_pages_valid(const Bytes& ogg) {
    const auto pages = walk_pages(ogg);
    REQUIRE(pages.size() >= 3);
    for (std::size_t i = 0; i < pages.size(); ++i) {
        INFO("page " << i);
        CHECK(pages[i].crcOk);
        CHECK(pages[i].seq == i);  // sequence numbers count up from 0 with no gap
        CHECK(pages[i].serial == pages[0].serial);
    }
    CHECK((pages.front().flags & 0x02) != 0);  // beginning of stream
    CHECK((pages.back().flags & 0x04) != 0);   // end of stream
}

}  // namespace

TEST_CASE("ogg source: write, read and strip round trip byte for byte, every page valid, the samples identical") {
    const Bytes original = small_ogg();
    check_pages_valid(original);
    auto before = decode_audio(original, ".ogg");
    REQUIRE(before.ok());

    Bytes ogg = original;
    CHECK_FALSE(read_ogg_source(ogg).value().has_value());
    REQUIRE(write_ogg_source(ogg, source_of("a vorbis sound")).ok());
    check_pages_valid(ogg);
    CHECK(contains(ogg, "FACTORIA_SOURCE="));
    auto read = read_ogg_source(ogg);
    REQUIRE(read.ok());
    REQUIRE(read->has_value());
    CHECK((**read)["provenance"]["prompt"] == "a vorbis sound");

    auto after = decode_audio(ogg, ".ogg");
    REQUIRE(after.ok());
    CHECK(after->channels == before->channels);
    CHECK(after->rate == before->rate);
    CHECK(after->samples == before->samples);  // the same samples, exactly

    REQUIRE(*strip_ogg_source(ogg));
    CHECK(ogg == original);
    CHECK_FALSE(*strip_ogg_source(ogg));
}

TEST_CASE("ogg source: a source that needs more header pages renumbers the later pages and recomputes their CRC") {
    const Bytes original = small_ogg(0.4, 2);
    const std::size_t pagesBefore = walk_pages(original).size();
    auto before = decode_audio(original, ".ogg");
    REQUIRE(before.ok());

    Json big = source_of("big");
    big["recipe"] = Json::object(
        {{"command", "assets.generate_sound"}, {"args", Json::object({{"text", std::string(60000, 'x')}})}});
    Bytes ogg = original;
    REQUIRE(write_ogg_source(ogg, big).ok());
    const auto pages = walk_pages(ogg);
    CHECK(pages.size() > pagesBefore);  // 60 KB do not fit the one header page of the engine's files
    check_pages_valid(ogg);
    auto after = decode_audio(ogg, ".ogg");
    REQUIRE(after.ok());
    CHECK(after->samples == before->samples);
    CHECK((**read_ogg_source(ogg))["recipe"]["args"]["text"].get<std::string>().size() == 60000);

    REQUIRE(*strip_ogg_source(ogg));
    CHECK(ogg == original);

    // a second write over a big one shrinks the headers again
    Bytes again = original;
    REQUIRE(write_ogg_source(again, big).ok());
    REQUIRE(write_ogg_source(again, source_of("small")).ok());
    check_pages_valid(again);
    CHECK((**read_ogg_source(again))["provenance"]["prompt"] == "small");
    REQUIRE(*strip_ogg_source(again));
    CHECK(again == original);
}

TEST_CASE("ogg source: another tool's comments stay, and the source is found whatever the case of its key") {
    const Bytes original = small_ogg();
    const Bytes foreign = with_artist_comment(original);
    check_pages_valid(foreign);
    CHECK(contains(foreign, "ARTIST=Someone Else"));

    Bytes ogg = foreign;
    REQUIRE(write_ogg_source(ogg, source_of("tagged")).ok());
    check_pages_valid(ogg);
    CHECK(contains(ogg, "ARTIST=Someone Else"));
    CHECK((**read_ogg_source(ogg))["provenance"]["prompt"] == "tagged");
    REQUIRE(*strip_ogg_source(ogg));
    CHECK(ogg == foreign);
    CHECK(contains(ogg, "ARTIST=Someone Else"));
    CHECK(decode_audio(ogg, ".ogg")->samples == decode_audio(original, ".ogg")->samples);
}

TEST_CASE("ogg source: Opus and damaged files are refused with a teaching error and left alone") {
    const Bytes good = small_ogg();
    const auto write = [](Bytes& b) { return write_ogg_source(b, source_of("x")); };
    const auto strip = [](Bytes& b) { return strip_ogg_source(b); };

    // an Ogg Opus file: the identification packet is OpusHead
    Bytes head;
    put_text(head, "OpusHead");
    head.push_back(1);
    head.push_back(1);
    head.push_back(0);
    head.push_back(0);
    put32(head, 48000);
    head.push_back(0);
    head.push_back(0);
    head.push_back(0);
    Bytes tags;
    put_text(tags, "OpusTags");
    put32(tags, 0);
    put32(tags, 0);
    Bytes opus = make_page(0x02, 0, 7, 0, {head});
    const Bytes second = make_page(0, 0, 7, 1, {tags});
    opus.insert(opus.end(), second.begin(), second.end());
    check_refused(opus, write, "not supported yet");
    check_refused(opus, strip, "not supported yet");
    CHECK_FALSE(read_ogg_source(opus).ok());

    check_refused(Bytes{}, write);
    check_refused(to_bytes("OggS but not really an ogg file, only text"), write);
    check_refused(Bytes(good.begin(), good.begin() + 20), write);
    check_refused(Bytes(good.begin(), good.begin() + 60), write);  // the headers end in the middle of the file
    check_refused(Bytes(good.begin(), good.begin() + 200), write);
    Bytes badCrc = good;  // one byte of the header page changed: its CRC no longer matches
    const auto pages = walk_pages(good);
    badCrc[pages[1].at + pages[1].size - 3] ^= 0x55;
    check_refused(badCrc, write, "checksum");
    Bytes badSeq = good;           // the second page claims to be number 5
    badSeq[pages[1].at + 18] = 5;  // (the CRC is wrong now too: either way the page is refused)
    check_refused(badSeq, write);
    Bytes notVorbis = good;
    notVorbis[pages[0].at + 28] = 9;  // the packet type of the identification header
    check_refused(notVorbis, write);
    for (std::size_t cut = 0; cut < good.size(); cut += 97) {  // reading never goes past the end
        Bytes part(good.begin(), good.begin() + std::ptrdiff_t(cut));
        (void)read_ogg_source(part);
    }
}

// ---- glTF and GLB ---------------------------------------------------------------------------------------------------

namespace {

Bytes make_glb(const std::string& json, const Bytes& bin = {1, 2, 3, 4, 5, 6, 7, 8}) {
    std::string j = json;
    while (j.size() % 4) j.push_back(' ');
    Bytes b;
    put_text(b, "glTF");
    put32(b, 2);
    put32(b, 0);
    put32(b, std::uint32_t(j.size()));
    put32(b, 0x4E4F534A);
    b.insert(b.end(), j.begin(), j.end());
    if (!bin.empty()) {
        put32(b, std::uint32_t(bin.size()));
        put32(b, 0x004E4942);
        b.insert(b.end(), bin.begin(), bin.end());
    }
    const std::uint32_t total = std::uint32_t(b.size());
    for (int i = 0; i < 4; ++i) b[8 + i] = std::uint8_t(total >> (8 * i));
    return b;
}

const char* kGltf =
    R"({"asset":{"version":"2.0","generator":"test"},"buffers":[{"byteLength":8}],"scenes":[{"nodes":[]}]})";

}  // namespace

TEST_CASE(
    "glb source: write, read and strip round trip byte for byte, the JSON chunk is 4-byte aligned, BIN untouched") {
    for (const char* json : {kGltf, "{\"asset\":{\"version\":\"2.0\"}}"}) {  // 98 and 28 bytes: both pad cases
        const Bytes original = make_glb(json);
        Bytes glb = original;
        CHECK_FALSE(read_glb_source(glb).value().has_value());
        REQUIRE(write_glb_source(glb, source_of("a model")).ok());
        CHECK(rd32(glb, 8) == glb.size());  // the length of the whole file
        const std::uint32_t jsonLen = rd32(glb, 12);
        CHECK(jsonLen % 4 == 0);
        CHECK(rd32(glb, 16) == 0x4E4F534A);
        const std::size_t binAt = 20 + jsonLen;
        REQUIRE(binAt + 16 == glb.size());  // the BIN chunk header and its 8 bytes
        CHECK(rd32(glb, binAt) == 8);
        CHECK(rd32(glb, binAt + 4) == 0x004E4942);
        CHECK(Bytes(glb.begin() + std::ptrdiff_t(binAt + 8), glb.end()) == Bytes{1, 2, 3, 4, 5, 6, 7, 8});
        const std::string text(glb.begin() + 20, glb.begin() + std::ptrdiff_t(20 + jsonLen));
        const std::size_t end = text.find_last_not_of(' ');
        auto parsed = parse_json(text.substr(0, end + 1), "glb json");
        REQUIRE(parsed.ok());  // the padding is spaces
        CHECK((*parsed)["asset"]["extras"]["factoria"]["provenance"]["prompt"] == "a model");
        auto read = read_glb_source(glb);
        REQUIRE(read.ok());
        REQUIRE(read->has_value());
        CHECK((**read)["provenance"]["prompt"] == "a model");

        REQUIRE(*strip_glb_source(glb));
        CHECK(glb == original);
        CHECK_FALSE(*strip_glb_source(glb));
    }
}

TEST_CASE(
    "glb source: other keys of asset.extras stay, a pretty-printed JSON keeps its layout, a GLB with no BIN works") {
    const std::string pretty =
        Json::parse(R"({"asset":{"version":"2.0","extras":{"mine":[1,2]}},"scenes":[]})").dump(2);
    const Bytes original = make_glb(pretty);
    Bytes glb = original;
    REQUIRE(write_glb_source(glb, source_of("pretty")).ok());
    CHECK(contains(glb, "\"mine\""));
    CHECK((**read_glb_source(glb))["provenance"]["prompt"] == "pretty");
    REQUIRE(*strip_glb_source(glb));
    CHECK(glb == original);  // extras.mine is still there, and so is the indentation
    CHECK(contains(glb, "\"mine\""));

    const Bytes noBin = make_glb(kGltf, {});
    Bytes b = noBin;
    REQUIRE(write_glb_source(b, source_of("no bin")).ok());
    CHECK(rd32(b, 8) == b.size());
    REQUIRE(*strip_glb_source(b));
    CHECK(b == noBin);
}

TEST_CASE("gltf source: the text file carries asset.extras.factoria and strips back to the same text") {
    for (const std::string& text :
         {std::string(kGltf), Json::parse(kGltf).dump(4) + "\n", Json::parse(kGltf).dump(2)}) {
        const Bytes original = to_bytes(text);
        Bytes gltf = original;
        CHECK_FALSE(read_gltf_source(gltf).value().has_value());
        REQUIRE(write_gltf_source(gltf, source_of("text gltf")).ok());
        auto parsed = parse_json(std::string(gltf.begin(), gltf.end()), "gltf");
        REQUIRE(parsed.ok());
        CHECK((*parsed)["asset"]["extras"]["factoria"]["provenance"]["prompt"] == "text gltf");
        CHECK((*parsed)["asset"]["generator"] == "test");
        CHECK((**read_gltf_source(gltf))["provenance"]["prompt"] == "text gltf");
        REQUIRE(*strip_gltf_source(gltf));
        CHECK(gltf == original);
    }
}

TEST_CASE("glb and gltf source: malformed files are refused with a teaching error and left alone") {
    const Bytes good = make_glb(kGltf);
    const auto write = [](Bytes& b) { return write_glb_source(b, source_of("x")); };
    const auto strip = [](Bytes& b) { return strip_glb_source(b); };
    check_refused(Bytes{}, write);
    check_refused(to_bytes("not a glb at all, plainly text here"), write, "glTF");
    check_refused(Bytes(good.begin(), good.begin() + 10), write);
    check_refused(Bytes(good.begin(), good.begin() + 30), write);
    check_refused(Bytes(good.begin(), good.end() - 3), write);
    check_refused(Bytes(good.begin(), good.end() - 3), strip);
    Bytes badLength = good;  // the header says the file is longer than it is
    badLength[8] = std::uint8_t(badLength[8] + 8);
    check_refused(badLength, write);
    Bytes jsonPastEnd = good;
    jsonPastEnd[14] = 0xff;
    check_refused(jsonPastEnd, write);
    Bytes unaligned = good;  // a JSON chunk length that is not a multiple of 4
    unaligned[12] = std::uint8_t(unaligned[12] - 1);
    check_refused(unaligned, write);
    check_refused(make_glb("{this is not json"), write, "JSON");
    check_refused(make_glb(R"({"scenes":[]})"), write, "asset");  // no asset object
    check_refused(make_glb("[]"), write);
    Bytes version1 = good;
    version1[4] = 1;
    check_refused(version1, write);
    const auto writeText = [](Bytes& b) { return write_gltf_source(b, source_of("x")); };
    check_refused(to_bytes("{\"asset\": {"), writeText, "JSON");
    check_refused(to_bytes("{\"scenes\": []}"), writeText);
    for (std::size_t cut = 0; cut < good.size(); cut += 3) {  // reading never goes past the end
        Bytes part(good.begin(), good.begin() + std::ptrdiff_t(cut));
        (void)read_glb_source(part);
    }
}

TEST_CASE("an invalid source (an unknown licenseId) is refused by every format") {
    Json bad = source_of("x");
    bad["provenance"]["licenseId"] = "NOT-A-LICENSE";
    Bytes wav = small_wav(), ogg = small_ogg(), glb = make_glb(kGltf);
    const Bytes w0 = wav, o0 = ogg, g0 = glb;
    CHECK_FALSE(write_wav_source(wav, bad).ok());
    CHECK_FALSE(write_ogg_source(ogg, bad).ok());
    CHECK_FALSE(write_glb_source(glb, bad).ok());
    CHECK(wav == w0);
    CHECK(ogg == o0);
    CHECK(glb == g0);
}

// ---- by name --------------------------------------------------------------------------------------------------------

TEST_CASE("embed_source_for: the format comes from the extension, an unsupported file is a no-op without an error") {
    CHECK(source_format_for("a/b/hit.WAV") == SourceFormat::Wav);
    CHECK(source_format_for(".ogg") == SourceFormat::Ogg);
    CHECK(source_format_for("x.png") == SourceFormat::Png);
    CHECK(source_format_for("x.glb") == SourceFormat::Glb);
    CHECK(source_format_for("x.gltf") == SourceFormat::Gltf);
    CHECK(source_format_for("x.mp3") == SourceFormat::None);
    CHECK(source_format_for("x.opus") == SourceFormat::None);
    CHECK(source_format_for("x.txt") == SourceFormat::None);
    CHECK(source_format_for("noextension") == SourceFormat::None);

    TempDir dir;
    const Json prov =
        Json{{"origin", "generated"}, {"ai", false}, {"kind", "sound"}, {"date", "2026-12-14"}, {"notes", "n"}};
    write_all(dir.path / "a.mp3", "not touched");
    auto skipped = embed_source_for(dir.path / "a.mp3", prov);
    REQUIRE(skipped.ok());
    CHECK_FALSE(*skipped);
    CHECK(read_all(dir.path / "a.mp3") == "not touched");
    auto missing = embed_source_for(dir.path / "missing.wav", prov);
    CHECK_FALSE(missing.ok());

    const std::string wav = sine_wav(0.05, -10.0);
    write_all(dir.path / "a.wav", wav);
    auto done = embed_source_for(dir.path / "a.wav", prov);
    REQUIRE(done.ok());
    CHECK(*done);
    const std::string once = read_all(dir.path / "a.wav");
    CHECK(once.size() > wav.size());
    CHECK(*embed_source_for(dir.path / "a.wav", prov));
    CHECK(read_all(dir.path / "a.wav") == once);  // the same source again changes nothing

    write_all(dir.path / "b.wav", "RIFF not a wave");  // a damaged file keeps its bytes and the error says so
    auto bad = embed_source_for(dir.path / "b.wav", prov);
    CHECK_FALSE(bad.ok());
    CHECK(read_all(dir.path / "b.wav") == "RIFF not a wave");

    Bytes bytes = to_bytes(wav);
    CHECK(*embed_source_in_bytes("x/y.wav", bytes, prov));
    CHECK_FALSE(*embed_source_in_bytes("x/y.txt", bytes, prov));
    auto mp3 = strip_source_for("x.mp3", bytes);
    REQUIRE(mp3.ok());
    CHECK_FALSE(*mp3);
}

TEST_CASE("file_may_carry_source: false only for a file whose structure shows no source, true for a damaged one") {
    TempDir dir;
    const auto put = [&](const std::string& name, const Bytes& bytes) {
        write_all(dir.path / name, std::string(bytes.begin(), bytes.end()));
        auto r = file_may_carry_source(dir.path / name);
        REQUIRE_MESSAGE(r.ok(), name);
        return *r;
    };
    const Bytes png = to_bytes(png_string(make_image(4, 4, {1, 2, 3, 255})));
    {
        Bytes with = png;
        REQUIRE(write_source_for("a.png", with, source_of("p")).ok());
        CHECK_FALSE(put("plain.png", png));
        CHECK(put("with.png", with));
        CHECK(put("cut.png", Bytes(with.begin(), with.begin() + static_cast<std::ptrdiff_t>(with.size() - 20))));
        CHECK(put("junk.png", to_bytes("not a png at all")));
    }
    {
        Bytes with = small_wav();
        REQUIRE(write_source_for("a.wav", with, source_of("w")).ok());
        CHECK_FALSE(put("plain.wav", small_wav()));
        CHECK_FALSE(put("foreign.wav", with_foreign_info(small_wav())));  // another tool's INFO chunks are no source
        CHECK(put("with.wav", with));
        CHECK(put("junk.wav", to_bytes("RIFF not a wave")));
    }
    {
        Bytes with = small_ogg();
        REQUIRE(write_source_for("a.ogg", with, source_of("o")).ok());
        CHECK_FALSE(put("plain.ogg", small_ogg()));
        CHECK(put("with.ogg", with));
        CHECK(put("junk.ogg", to_bytes("OggS but then nothing useful")));
    }
    {
        Bytes with = make_glb(kGltf);
        REQUIRE(write_source_for("a.glb", with, source_of("g")).ok());
        CHECK_FALSE(put("plain.glb", make_glb(kGltf)));
        CHECK(put("with.glb", with));
        Bytes text = to_bytes(kGltf);
        REQUIRE(write_source_for("a.gltf", text, source_of("t")).ok());
        CHECK_FALSE(put("plain.gltf", to_bytes(kGltf)));
        CHECK(put("with.gltf", text));
    }
    CHECK_FALSE(put("a.mp3", to_bytes("assetSource")));  // a format that cannot carry one
    CHECK_FALSE(file_may_carry_source(dir.path / "missing.png").ok());
}

// ---- generators -----------------------------------------------------------------------------------------------------

namespace {

Json embedded_in_file(const AssetsProject& p, const std::string& rel) {
    const Bytes bytes = to_bytes(read_all(p.file(rel)));
    auto read = read_source_for(rel, bytes);
    REQUIRE(read.ok());
    REQUIRE(read->has_value());
    return **read;
}

// The source a file carries says what assets.json says about it.
void check_matches_manifest(const AssetsProject& p, const std::string& rel) {
    const Json embedded = embedded_in_file(p, rel);
    const Json prov = p.manifest()["assets"][rel]["provenance"];
    CHECK(embedded["factoria"] == kAssetSourceFormat);
    CHECK(embedded["provenance"]["provider"] == prov["provider"]);
    CHECK_FALSE(
        embedded["provenance"].contains("date"));  // the date stays in assets.json: it would make every bake differ
    CHECK(embedded["provenance"]["origin"] == prov["origin"]);
    CHECK(embedded["recipe"] == prov["recipe"]);
}

}  // namespace

TEST_CASE("generators: a synthesised WAV carries its source, and the size the command reports is the file's") {
    AssetsProject p;
    const Json r = p.ok("assets.synth_sound", {{"path", "assets/audio/hit.wav"}, {"preset", "hit"}, {"seed", 5}});
    check_matches_manifest(p, "assets/audio/hit.wav");
    CHECK(r["bytes"].get<std::uint64_t>() == read_all(p.file("assets/audio/hit.wav")).size());
    const std::string wav = read_all(p.file("assets/audio/hit.wav"));
    CHECK(measure_loudness({reinterpret_cast<const std::uint8_t*>(wav.data()), wav.size()}, ".wav").ok());
}

TEST_CASE("generators: sfx.render writes the source into a WAV and into an Ogg") {
    AssetsProject p;
    write_all(p.file("assets/audio/blip.sfx.json"),
              R"({"format": "factoria.sfx/1", "doc": "test blip", "length": 0.15, "layers": [
    {"oscillators": [{"wave": "square", "duty": 0.25}], "pitch": {"note": "A4"}, "amp": {"attack": 0.002, "decay": 0.1, "sustain": 0}}]})");
    p.ok("sfx.render", {{"path", "assets/audio/blip.sfx.json"}, {"picture", false}});
    check_matches_manifest(p, "assets/audio/blip.wav");
    p.ok("sfx.render", {{"path", "assets/audio/blip.sfx.json"}, {"out", "assets/audio/blip.ogg"}, {"picture", false}});
    check_matches_manifest(p, "assets/audio/blip.ogg");
    const Bytes ogg = to_bytes(read_all(p.file("assets/audio/blip.ogg")));
    CHECK(decode_audio(ogg, ".ogg").ok());
    check_pages_valid(ogg);
}

TEST_CASE("generators: audio.bake carries its source, and baking an unchanged document writes nothing again") {
    AssetsProject p;
    write_all(p.file("assets/raw/door.wav"), sine_wav(1.0, -20.0));
    write_all(p.file("assets/audio/door.audio.json"),
              R"({"format": "factoria.audio/1", "doc": "test door", "source": "assets/raw/door.wav", "steps": [
    {"type": "trim", "start": 0.2, "end": 0.8}, {"type": "normalize", "target": -6}]})");
    p.ok("audio.bake", {{"path", "assets/audio/door.audio.json"}});
    check_matches_manifest(p, "assets/audio/door.wav");
    const std::string first = read_all(p.file("assets/audio/door.wav"));
    // forced again: the sound is the same, so the file (source included) is too
    const Json again = p.ok("audio.bake", {{"path", "assets/audio/door.audio.json"}, {"force", true}});
    CHECK(again["count"] == 1);
    CHECK(read_all(p.file("assets/audio/door.wav")) == first);
    CHECK(p.ok("audio.bake", {})["count"] == 0);
}

TEST_CASE("generators: model.bake carries its source in the GLB") {
    AssetsProject p;
    write_all(
        p.file("assets/models/crate.model.json"),
        R"({"format":"factoria.model/1","nodes":[{"op":"rounded_box","size":[1,1,1],"radius":0.05,"position":[0,0.5,0]}]})");
    p.ok("model.bake", Json{{"path", "assets/models/crate.model.json"}});
    check_matches_manifest(p, "assets/models/crate.glb");
    Bytes glb = to_bytes(read_all(p.file("assets/models/crate.glb")));
    CHECK(rd32(glb, 8) == glb.size());
    CHECK(rd32(glb, 12) % 4 == 0);
    const Bytes withSource = glb;
    REQUIRE(*strip_glb_source(glb));
    CHECK(glb.size() < withSource.size());
    // baking again with nothing changed leaves the file as it is
    const std::string before = read_all(p.file("assets/models/crate.glb"));
    p.ok("model.bake", Json{{"path", "assets/models/crate.model.json"}, {"force", true}});
    CHECK(read_all(p.file("assets/models/crate.glb")) == before);
}

TEST_CASE("generators: a texture PNG carries both its recipe and its source") {
    AssetsProject p;
    p.ok("assets.generate_texture",
         {{"path", "assets/t/paper.png"}, {"preset", "paper"}, {"width", 16}, {"height", 16}});
    check_matches_manifest(p, "assets/t/paper.png");
    const Bytes png = to_bytes(read_all(p.file("assets/t/paper.png")));
    CHECK(contains(png, "factoria.recipe"));
    CHECK(contains(png, "factoria.source"));
    CHECK(decode_image(png.data(), png.size()).ok());
}

TEST_CASE("generators: two bakes on different days are the same bytes, the date stays in assets.json only") {
    // The recorded date is today's: the same record with another date gives the same file, in every format.
    const Json monday = Json{{"origin", "generated"}, {"kind", "sound"}, {"provider", "fake"}, {"date", "2026-12-14"}};
    Json friday = monday;
    friday["date"] = "2026-12-18";
    TempDir dir;
    const std::string wav = sine_wav(0.05, -10.0);
    const std::string png = png_string(make_image(2, 2, {9, 9, 9, 255}));
    for (const auto& [name, base] : {std::pair<std::string, std::string>{"a.wav", wav}, {"a.png", png}}) {
        write_all(dir.path / ("m_" + name), base);
        write_all(dir.path / ("f_" + name), base);
        REQUIRE(*embed_source_for(dir.path / ("m_" + name), monday));
        REQUIRE(*embed_source_for(dir.path / ("f_" + name), friday));
        CHECK(read_all(dir.path / ("m_" + name)) == read_all(dir.path / ("f_" + name)));
    }
    AssetsProject p;
    p.ok("assets.synth_sound", {{"path", "assets/audio/hit.wav"}, {"preset", "hit"}, {"seed", 5}});
    const std::string first = read_all(p.file("assets/audio/hit.wav"));
    // the maker records today's date in assets.json; make that record say another day and write the source again
    {
        assets_detail::ProjectRootGuard root(p.dir);
        REQUIRE(
            assets::update_entry("assets/audio/hit.wav", [](Json& e) { e["provenance"]["date"] = "2020-01-02"; }).ok());
    }
    assets_detail::embed_recorded_source(p.dir, "assets/audio/hit.wav");
    CHECK(read_all(p.file("assets/audio/hit.wav")) == first);
}

TEST_CASE("generators: a source that cannot be written is a warning in the command's result, the file stays") {
    AssetsProject p;
    std::set<std::string> already;
    for (const CommandInfo* c : p.registry.list()) already.insert(c->name);
    CommandInfo info;
    info.name = "test.make_broken_wav";
    info.summary = "Write a damaged WAV and record it.";
    info.description = "Test command.";
    info.readOnly = false;
    info.category = "assets";
    p.registry.add(info, [&](const Json&) {
        write_all(p.file("assets/bad.wav"), "RIFF not a wave");
        {
            assets_detail::ProjectRootGuard root(p.dir);
            (void)assets::update_entry("assets/bad.wav",
                                       [](Json& e) { e["provenance"] = Json{{"origin", "generated"}}; });
        }
        assets_detail::embed_recorded_source(p.dir, "assets/bad.wav");
        return Json::object({{"path", "assets/bad.wav"}});
    });
    assets_detail::wrap_embed_warnings(p.registry, already);
    const Json r = p.ok("test.make_broken_wav", Json::object());
    CHECK(has_warning(r, "assets/bad.wav does not carry its source"));
    CHECK(has_warning(r, "assets.json has the record"));
    CHECK(read_all(p.file("assets/bad.wav")) == "RIFF not a wave");
    // a healthy file adds no warning
    const Json fine = p.ok("assets.synth_sound", {{"path", "assets/audio/hit.wav"}, {"preset", "hit"}, {"seed", 5}});
    CHECK_FALSE(fine.contains("warnings"));
}
