// The embedded source (fa/tooling/asset_source.h) in WAV, OGG Vorbis, glTF and GLB files, and the by-file-name functions.
// Every reader walks the file with checked arithmetic: a length that points past the end is an error with the offset, never a read
// outside the bytes.
#include <algorithm>
#include <array>
#include <cstring>
#include <filesystem>
#include <format>
#include <fstream>
#include <string>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/tooling/asset_source.h"
#include "util.h"

namespace fa {

namespace {

using Bytes = std::vector<std::uint8_t>;

constexpr std::size_t kMaxSourceJson = std::size_t(1)
                                       << 20;  // 1 MiB of JSON: far above any record, below any chunk limit
constexpr std::uint64_t kMaxFileBytes = std::uint64_t(1) << 30;

std::uint32_t le32(std::span<const std::uint8_t> b, std::size_t at) {
    return std::uint32_t(b[at]) | (std::uint32_t(b[at + 1]) << 8) | (std::uint32_t(b[at + 2]) << 16) |
           (std::uint32_t(b[at + 3]) << 24);
}
void put_le32(Bytes& out, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out.push_back(static_cast<std::uint8_t>((v >> (8 * i)) & 255));
}
void set_le32(Bytes& out, std::size_t at, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out[at + std::size_t(i)] = static_cast<std::uint8_t>((v >> (8 * i)) & 255);
}
std::string_view text_of(std::span<const std::uint8_t> b, std::size_t from, std::size_t size) {
    return {reinterpret_cast<const char*>(b.data()) + from, size};
}

// The JSON text of a source that parse_embedded_source accepts, or the error (an invalid record is never written).
Result<std::string> source_text(const Json& source, std::string_view where) {
    std::string text = source.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (text.size() > kMaxSourceJson)
        return Error{std::format("{}: the embedded source is {} bytes of JSON, over the {} byte limit", where,
                                 text.size(), kMaxSourceJson),
                     "Keep the prompt, caption and recipe short, or leave the long text in assets.json only."};
    if (auto r = parse_embedded_source(text); !r) return r.error();
    return text;
}

Result<std::optional<Json>> parse_found(std::string_view text, std::string_view where) {
    auto j = parse_embedded_source(text);
    if (!j) return Error{std::string(where) + ": " + j.error().message, j.error().hint};
    return std::optional<Json>{*j};
}

// ---- WAV --------------------------------------------------------------------------------------------------------------

struct RiffChunk {
    std::size_t begin = 0;      // the id
    std::size_t dataBegin = 0;  // after id and size
    std::size_t size = 0;       // the size field
    std::size_t end = 0;        // after the pad byte
    char id[5] = {0, 0, 0, 0, 0};
};

constexpr std::size_t kRiffHeader = 12;

Result<std::vector<RiffChunk>> riff_chunks(std::span<const std::uint8_t> b) {
    const char* fixHint =
        "Pass the bytes of a complete .wav file; re-export a damaged one from the program that made it.";
    if (b.size() >= 4 && (std::memcmp(b.data(), "RF64", 4) == 0 || std::memcmp(b.data(), "BW64", 4) == 0))
        return Error{"WAV: an RF64 file (over 4 GB) cannot carry an embedded source",
                     "RIFF chunk sizes are 32 bits; split the recording or export it as a normal .wav."};
    if (b.size() < kRiffHeader || std::memcmp(b.data(), "RIFF", 4) != 0 || std::memcmp(b.data() + 8, "WAVE", 4) != 0)
        return Error{"not a WAV file (it does not start with RIFF....WAVE)", fixHint};
    if (std::uint64_t(b.size()) > std::uint64_t(0xFFFFFFFFu) + 8)
        return Error{"WAV: the file is over 4 GB, which RIFF sizes cannot describe", "Split the recording."};
    const std::uint64_t declared = std::uint64_t(le32(b, 4)) + 8;
    if (declared != b.size())
        return Error{
            std::format("WAV: the RIFF size field says the file is {} bytes, but it has {}", declared, b.size()),
            declared > b.size() ? "The file is cut short; record or export it again."
                                : "Bytes follow the RIFF data (or the size field is wrong); re-export the file."};
    std::vector<RiffChunk> out;
    std::size_t pos = kRiffHeader;
    while (pos < b.size()) {
        if (b.size() - pos < 8)
            return Error{std::format("WAV: {} stray bytes at offset {} are not a chunk header", b.size() - pos, pos),
                         fixHint};
        RiffChunk c;
        c.begin = pos;
        std::memcpy(c.id, b.data() + pos, 4);
        c.size = le32(b, pos + 4);
        c.dataBegin = pos + 8;
        if (c.size > b.size() - c.dataBegin)
            return Error{std::format("WAV: chunk '{}' at offset {} claims {} bytes but only {} follow",
                                     std::string_view(c.id, 4), pos, c.size, b.size() - c.dataBegin),
                         "The file is cut short or damaged; re-export it."};
        const std::size_t padded = c.size + (c.size & 1);
        if (padded > b.size() - c.dataBegin)
            return Error{std::format("WAV: chunk '{}' at offset {} has an odd size ({}) and no pad byte",
                                     std::string_view(c.id, 4), pos, c.size),
                         "RIFF pads every odd chunk to an even length; re-export the file."};
        c.end = c.dataBegin + padded;
        out.push_back(c);
        pos = c.end;
    }
    return out;
}

// Where the FSRC sub-chunks of a LIST/INFO chunk are, and whether other sub-chunks are in it. False for a list that is not a
// well-formed INFO list (another tool's chunk stays as it is: it is not ours to judge).
struct InfoScan {
    std::vector<RiffChunk> subs;
    bool valid = false;
};
InfoScan scan_info(std::span<const std::uint8_t> b, const RiffChunk& list) {
    InfoScan scan;
    if (std::memcmp(list.id, "LIST", 4) != 0 || list.size < 4 || std::memcmp(b.data() + list.dataBegin, "INFO", 4) != 0)
        return scan;
    const std::size_t end = list.dataBegin + list.size;
    std::size_t pos = list.dataBegin + 4;
    while (pos < end) {
        if (end - pos < 8) return scan;
        RiffChunk c;
        c.begin = pos;
        std::memcpy(c.id, b.data() + pos, 4);
        c.size = le32(b, pos + 4);
        c.dataBegin = pos + 8;
        if (c.size > end - c.dataBegin) return scan;
        c.end = c.dataBegin + c.size + (c.size & 1);
        if (c.end > end) c.end = end;  // the last sub-chunk of a list may lack its pad byte
        scan.subs.push_back(c);
        pos = c.end;
    }
    scan.valid = true;
    return scan;
}

bool has_fsrc(const InfoScan& scan) {
    return std::any_of(scan.subs.begin(), scan.subs.end(),
                       [](const RiffChunk& c) { return std::memcmp(c.id, "FSRC", 4) == 0; });
}

// The file without the FSRC sub-chunks (a LIST/INFO left with nothing goes), and whether there were any. RIFF size updated.
bool rebuild_without_source(const Bytes& b, const std::vector<RiffChunk>& chunks, Bytes& out) {
    out.assign(b.begin(), b.begin() + kRiffHeader);
    bool removed = false;
    for (const RiffChunk& c : chunks) {
        const InfoScan scan = scan_info(b, c);
        if (!scan.valid || !has_fsrc(scan)) {
            out.insert(out.end(), b.begin() + std::ptrdiff_t(c.begin), b.begin() + std::ptrdiff_t(c.end));
            continue;
        }
        removed = true;
        Bytes kept;
        for (const RiffChunk& s : scan.subs)
            if (std::memcmp(s.id, "FSRC", 4) != 0)
                kept.insert(kept.end(), b.begin() + std::ptrdiff_t(s.begin), b.begin() + std::ptrdiff_t(s.end));
        if (kept.empty()) continue;
        out.insert(out.end(), {'L', 'I', 'S', 'T'});
        put_le32(out, std::uint32_t(4 + kept.size()));
        out.insert(out.end(), {'I', 'N', 'F', 'O'});
        out.insert(out.end(), kept.begin(), kept.end());
        if (kept.size() & 1) out.push_back(0);  // a list is even by itself: 4 + kept.size() is odd only when kept is
    }
    set_le32(out, 4, std::uint32_t(out.size() - 8));
    return removed;
}

// ---- OGG --------------------------------------------------------------------------------------------------------------

const std::array<std::uint32_t, 256>& crc_table() {
    static const std::array<std::uint32_t, 256> table = [] {
        std::array<std::uint32_t, 256> t{};
        for (std::uint32_t i = 0; i < 256; ++i) {
            std::uint32_t r = i << 24;
            for (int k = 0; k < 8; ++k) r = (r & 0x80000000u) ? (r << 1) ^ 0x04C11DB7u : (r << 1);
            t[i] = r;
        }
        return t;
    }();
    return table;
}

// The CRC of a whole page whose CRC field (bytes 22..25) is read as zero.
std::uint32_t ogg_crc(std::span<const std::uint8_t> page) {
    const auto& table = crc_table();
    std::uint32_t crc = 0;
    for (std::size_t i = 0; i < page.size(); ++i) {
        const std::uint8_t byte = (i >= 22 && i < 26) ? 0 : page[i];
        crc = (crc << 8) ^ table[((crc >> 24) & 255) ^ byte];
    }
    return crc;
}

struct OggPage {
    std::size_t begin = 0, end = 0;
    std::size_t segsAt = 0;  // the lacing values
    std::size_t segs = 0;
    std::size_t bodyAt = 0;
    std::uint8_t flags = 0;
    std::uint32_t serial = 0, seq = 0;
};

// The page at `pos`; an error for a page that is not whole (or has no "OggS").
Result<OggPage> ogg_page_at(std::span<const std::uint8_t> b, std::size_t pos) {
    const char* hint = "The file is cut short or is not an Ogg file; re-export it from the program that made it.";
    if (b.size() - pos < 27 || std::memcmp(b.data() + pos, "OggS", 4) != 0)
        return Error{std::format("OGG: no page starts at offset {} (expected \"OggS\")", pos), hint};
    if (b[pos + 4] != 0)
        return Error{std::format("OGG: the page at offset {} has version {} (only 0 exists)", pos, int(b[pos + 4])),
                     hint};
    OggPage p;
    p.begin = pos;
    p.flags = b[pos + 5];
    p.serial = le32(b, pos + 14);
    p.seq = le32(b, pos + 18);
    p.segs = b[pos + 26];
    p.segsAt = pos + 27;
    if (b.size() - p.segsAt < p.segs)
        return Error{std::format("OGG: the page at offset {} is cut inside its segment table", pos), hint};
    std::size_t body = 0;
    for (std::size_t i = 0; i < p.segs; ++i) body += b[p.segsAt + i];
    p.bodyAt = p.segsAt + p.segs;
    if (body > b.size() - p.bodyAt)
        return Error{std::format("OGG: the page at offset {} claims {} bytes of data but only {} follow", pos, body,
                                 b.size() - p.bodyAt),
                     hint};
    p.end = p.bodyAt + body;
    return p;
}

struct OggHeaders {
    std::size_t firstEnd = 0;    // the end of the identification page
    std::size_t headersEnd = 0;  // the end of the last header page
    std::uint32_t serial = 0, firstSeq = 0;
    std::uint32_t headerPages = 0;  // pages from the start up to headersEnd
    Bytes comment, setup;           // the packets
};

Result<OggHeaders> parse_ogg_headers(std::span<const std::uint8_t> b) {
    OggHeaders h;
    auto first = ogg_page_at(b, 0);
    if (!first) return first.error();
    if (!(first->flags & 2) || first->segs == 0)
        return Error{"OGG: the first page is not the start of a stream (no BOS flag)", "Pass a whole .ogg file."};
    std::size_t idSize = 0;
    for (std::size_t i = 0; i < first->segs; ++i) idSize += b[first->segsAt + i];
    if (b[first->segsAt + first->segs - 1] == 255 || idSize < 7)
        return Error{"OGG: the first page does not hold one whole identification packet", "Pass a whole .ogg file."};
    if (std::memcmp(b.data() + first->bodyAt, "\x01vorbis", 7) != 0) {
        if (idSize >= 8 && std::memcmp(b.data() + first->bodyAt, "OpusHead", 8) == 0)
            return Error{
                "OGG: Ogg Opus (OpusTags) is not supported yet, so this file cannot carry an embedded source",
                "Only Ogg Vorbis (.ogg from the engine's encoder or libvorbis) is supported; keep the source in "
                "assets.json for this file."};
        return Error{"OGG: the stream is not Vorbis (its first packet is not a Vorbis identification header)",
                     "Only Ogg Vorbis can carry an embedded source; FLAC, Speex and Theora in Ogg are not supported."};
    }
    // exactly one packet on the page: its last lacing value ends it and no earlier one does
    for (std::size_t i = 0; i + 1 < first->segs; ++i)
        if (b[first->segsAt + i] != 255)
            return Error{"OGG: the first page holds more than the identification packet", "Pass a whole .ogg file."};
    h.serial = first->serial;
    h.firstSeq = first->seq;
    h.firstEnd = first->end;
    h.headerPages = 1;
    {
        const std::span<const std::uint8_t> page = b.subspan(first->begin, first->end - first->begin);
        if (ogg_crc(page) != le32(b, first->begin + 22))
            return Error{"OGG: the checksum of the first page is wrong", "The file is damaged; re-export it."};
    }

    Bytes partial;
    int done = 0;  // packets finished after the identification one: 1 comment, 2 setup
    std::size_t pos = first->end;
    std::uint32_t expectSeq = first->seq + 1;
    while (done < 2) {
        if (pos >= b.size())
            return Error{"OGG: the file ends before the setup header (the header packets are cut short)",
                         "The file is truncated; re-export it."};
        auto page = ogg_page_at(b, pos);
        if (!page) return page.error();
        if (page->serial != h.serial)
            return Error{std::format("OGG: the header pages are mixed with another stream (serial {} at offset {})",
                                     page->serial, pos),
                         "Multiplexed Ogg files (video with sound) are not supported."};
        if (page->seq != expectSeq)
            return Error{std::format("OGG: the page at offset {} has sequence number {}, expected {}", pos, page->seq,
                                     expectSeq),
                         "The file is damaged; re-export it."};
        if (ogg_crc(b.subspan(page->begin, page->end - page->begin)) != le32(b, page->begin + 22))
            return Error{std::format("OGG: the checksum of the page at offset {} is wrong", pos),
                         "The file is damaged; re-export it."};
        if (bool(page->flags & 1) != !partial.empty())
            return Error{std::format("OGG: the page at offset {} {} but the packet before it {}", pos,
                                     (page->flags & 1) ? "continues a packet" : "starts a packet",
                                     partial.empty() ? "was complete" : "was not"),
                         "The file is damaged; re-export it."};
        std::size_t at = page->bodyAt;
        for (std::size_t i = 0; i < page->segs; ++i) {
            const std::size_t len = b[page->segsAt + i];
            partial.insert(partial.end(), b.begin() + std::ptrdiff_t(at), b.begin() + std::ptrdiff_t(at + len));
            at += len;
            if (len < 255) {
                if (done == 0)
                    h.comment = std::move(partial);
                else
                    h.setup = std::move(partial);
                partial.clear();
                ++done;
                if (done == 2 && i + 1 != page->segs)
                    return Error{
                        std::format("OGG: audio data starts on the same page as the setup header (offset {})", pos),
                        "A Vorbis file starts its audio on a new page; this one breaks the spec. Re-encode it."};
            }
        }
        ++h.headerPages;
        ++expectSeq;
        pos = page->end;
    }
    h.headersEnd = pos;
    if (h.comment.size() < 7 || std::memcmp(h.comment.data(), "\x03vorbis", 7) != 0)
        return Error{"OGG: the second packet is not a Vorbis comment header", "The file is damaged; re-encode it."};
    if (h.setup.size() < 7 || std::memcmp(h.setup.data(), "\x05vorbis", 7) != 0)
        return Error{"OGG: the third packet is not a Vorbis setup header", "The file is damaged; re-encode it."};
    return h;
}

struct VorbisComments {
    Bytes vendor;                // the vendor string bytes
    std::vector<Bytes> entries;  // every "KEY=value" as stored
    Bytes tail;                  // what follows the comments (the framing byte)
};

Result<VorbisComments> parse_comments(const Bytes& packet) {
    const char* hint = "The file's comment header is damaged; re-encode the file.";
    VorbisComments c;
    std::size_t pos = 7;
    auto take32 = [&](std::uint32_t& v) {
        if (packet.size() - pos < 4) return false;
        v = le32(packet, pos);
        pos += 4;
        return true;
    };
    std::uint32_t n = 0;
    if (!take32(n) || n > packet.size() - pos)
        return Error{"OGG: the vendor string of the comment header runs past its end", hint};
    c.vendor.assign(packet.begin() + std::ptrdiff_t(pos), packet.begin() + std::ptrdiff_t(pos + n));
    pos += n;
    std::uint32_t count = 0;
    if (!take32(count)) return Error{"OGG: the comment header has no comment count", hint};
    for (std::uint32_t i = 0; i < count; ++i) {
        std::uint32_t len = 0;
        if (!take32(len) || len > packet.size() - pos)
            return Error{std::format("OGG: comment {} of the comment header runs past its end", i), hint};
        c.entries.emplace_back(packet.begin() + std::ptrdiff_t(pos), packet.begin() + std::ptrdiff_t(pos + len));
        pos += len;
    }
    if (pos >= packet.size() || !(packet[pos] & 1)) return Error{"OGG: the comment header lacks its framing bit", hint};
    c.tail.assign(packet.begin() + std::ptrdiff_t(pos), packet.end());
    return c;
}

bool is_source_comment(const Bytes& entry) {
    const std::size_t keyLen = std::strlen(kOggSourceKey);
    if (entry.size() <= keyLen || entry[keyLen] != '=') return false;
    for (std::size_t i = 0; i < keyLen; ++i) {
        char ch = char(entry[i]);
        if (ch >= 'a' && ch <= 'z') ch = char(ch - 'a' + 'A');
        if (ch != kOggSourceKey[i]) return false;
    }
    return true;
}

Bytes comment_packet(const VorbisComments& c) {
    Bytes out = {3, 'v', 'o', 'r', 'b', 'i', 's'};
    put_le32(out, std::uint32_t(c.vendor.size()));
    out.insert(out.end(), c.vendor.begin(), c.vendor.end());
    put_le32(out, std::uint32_t(c.entries.size()));
    for (const Bytes& e : c.entries) {
        put_le32(out, std::uint32_t(e.size()));
        out.insert(out.end(), e.begin(), e.end());
    }
    out.insert(out.end(), c.tail.begin(), c.tail.end());
    return out;
}

// Pages for whole header packets, laid out like the engine's encoder does: a packet joins the page being filled unless that would
// pass 255 segments or 8000 bytes of data (then the page is written first); a packet that alone needs more than 255 segments
// continues on the next page. A page where no packet ends has the granule position -1, the others 0.
class OggPaginator {
public:
    OggPaginator(std::uint32_t serial, std::uint32_t firstSeq) : serial_(serial), seq_(firstSeq) {}
    void add(const Bytes& packet) {
        const std::size_t segments = packet.size() / 255 + 1;
        if (!lacing_.empty() && (lacing_.size() + segments > 255 || body_.size() + packet.size() > 8000)) flush();
        std::size_t at = 0;
        for (std::size_t i = 0; i < segments; ++i) {
            if (lacing_.size() == 255) flush();
            const std::size_t len = i + 1 == segments ? packet.size() % 255 : 255;
            lacing_.push_back(static_cast<std::uint8_t>(len));
            body_.insert(body_.end(), packet.begin() + std::ptrdiff_t(at), packet.begin() + std::ptrdiff_t(at + len));
            at += len;
            if (len < 255) endsPacket_ = true;
        }
    }
    Bytes finish() {
        flush();
        return std::move(out_);
    }
    std::uint32_t pages() const { return pages_; }

private:
    void flush() {
        if (lacing_.empty()) return;
        const std::size_t start = out_.size();
        out_.insert(out_.end(), {'O', 'g', 'g', 'S', 0, std::uint8_t(continued_ ? 1 : 0)});
        const std::uint8_t g = endsPacket_ ? 0 : 255;
        for (int i = 0; i < 8; ++i) out_.push_back(g);
        put_le32(out_, serial_);
        put_le32(out_, seq_++);
        put_le32(out_, 0);
        out_.push_back(static_cast<std::uint8_t>(lacing_.size()));
        out_.insert(out_.end(), lacing_.begin(), lacing_.end());
        out_.insert(out_.end(), body_.begin(), body_.end());
        set_le32(out_, start + 22, ogg_crc(std::span<const std::uint8_t>(out_).subspan(start)));
        ++pages_;
        // the last segment of this page decides whether the next page continues a packet
        continued_ = lacing_.back() == 255;
        lacing_.clear();
        body_.clear();
        endsPacket_ = false;
    }
    std::uint32_t serial_, seq_;
    Bytes out_, lacing_, body_;
    bool endsPacket_ = false, continued_ = false;
    std::uint32_t pages_ = 0;
};

// The file with `comments` as its comment header: the identification page as it is, the new header pages, then every later page with
// its sequence number moved by the change in the page count (and its CRC again). An error for a later page that is cut short.
Result<void> ogg_replace_comments(Bytes& file, const OggHeaders& h, const VorbisComments& comments) {
    OggPaginator pager(h.serial, h.firstSeq + 1);
    pager.add(comment_packet(comments));
    pager.add(h.setup);
    const Bytes headerPages = pager.finish();
    const std::int64_t delta = std::int64_t(pager.pages()) - std::int64_t(h.headerPages - 1);
    Bytes out(file.begin(), file.begin() + std::ptrdiff_t(h.firstEnd));
    out.insert(out.end(), headerPages.begin(), headerPages.end());
    std::size_t pos = h.headersEnd;
    while (pos < file.size()) {
        auto page = ogg_page_at(file, pos);
        if (!page) return page.error();
        const std::size_t from = out.size();
        out.insert(out.end(), file.begin() + std::ptrdiff_t(page->begin), file.begin() + std::ptrdiff_t(page->end));
        if (delta != 0 && page->serial == h.serial) {
            set_le32(out, from + 18, static_cast<std::uint32_t>(std::int64_t(page->seq) + delta));
            set_le32(out, from + 22, ogg_crc(std::span<const std::uint8_t>(out).subspan(from)));
        }
        pos = page->end;
    }
    file = std::move(out);
    return {};
}

// ---- JSON text of glTF -----------------------------------------------------------------------------------------------

// How a JSON text was laid out, so that the file is written back the same way: compact or indented by 2 or 4 spaces, and the
// whitespace after the last bracket. A text none of those reproduces is written back indented by 2 when it has line breaks, else
// compact.
struct JsonLayout {
    int indent = -1;
    std::string suffix;
};
JsonLayout detect_layout(std::string_view text, const Json& parsed) {
    JsonLayout l;
    std::size_t end = text.size();
    while (end > 0 && (text[end - 1] == '\n' || text[end - 1] == '\r' || text[end - 1] == ' ' || text[end - 1] == '\0'))
        --end;
    l.suffix = std::string(text.substr(end));
    const std::string_view body = text.substr(0, end);
    for (int indent : {-1, 2, 4})
        if (parsed.dump(indent, ' ', false, Json::error_handler_t::replace) == body) {
            l.indent = indent;
            return l;
        }
    l.indent = body.find('\n') == std::string_view::npos ? -1 : 2;
    return l;
}

Result<Json> parse_gltf_json(std::string_view text, std::string_view where) {
    auto j = parse_json(text, where);
    if (!j) return Error{j.error().message, "The glTF JSON must parse; fix or re-export the file."};
    if (!j->is_object())
        return Error{std::string(where) + ": the glTF root is " + describe_json_value(*j) + ", expected an object",
                     "A glTF file is a JSON object with an \"asset\" member."};
    return *j;
}

// asset.extras.factoria of a parsed glTF: the object, or null when there is none.
const Json* gltf_source_node(const Json& root) {
    auto a = root.find("asset");
    if (a == root.end() || !a->is_object()) return nullptr;
    auto e = a->find("extras");
    if (e == a->end() || !e->is_object()) return nullptr;
    auto f = e->find("factoria");
    return f == e->end() ? nullptr : &*f;
}

Result<void> gltf_set_source(Json& root, const Json& source, std::string_view where) {
    auto a = root.find("asset");
    if (a == root.end() || !a->is_object())
        return Error{std::string(where) + ": the glTF has no \"asset\" object to put extras.factoria in",
                     "Every glTF has asset.version; the file is not a valid glTF."};
    auto e = a->find("extras");
    if (e != a->end() && !e->is_object())
        return Error{std::string(where) + "#/asset/extras: expected an object, got " + describe_json_value(*e),
                     "Make asset.extras an object (or remove it) so the source can sit next to it."};
    (*a)["extras"]["factoria"] = source;
    return {};
}

bool gltf_remove_source(Json& root) {
    auto a = root.find("asset");
    if (a == root.end() || !a->is_object()) return false;
    auto e = a->find("extras");
    if (e == a->end() || !e->is_object() || !e->contains("factoria")) return false;
    e->erase("factoria");
    if (e->empty()) a->erase("extras");
    return true;
}

Result<std::optional<Json>> gltf_read(std::string_view text, std::string_view where) {
    auto root = parse_gltf_json(text, where);
    if (!root) return root.error();
    const Json* node = gltf_source_node(*root);
    if (!node) return std::optional<Json>{};
    return parse_found(node->dump(-1, ' ', false, Json::error_handler_t::replace),
                       std::string(where) + " asset.extras.factoria");
}

// ---- GLB --------------------------------------------------------------------------------------------------------------

constexpr std::uint32_t kGlbJson = 0x4E4F534Au;

struct GlbParts {
    std::string jsonText;    // the JSON chunk without its padding
    std::size_t restAt = 0;  // the chunks after the JSON one
};

Result<GlbParts> glb_parts(std::span<const std::uint8_t> b) {
    const char* hint = "Pass the bytes of a complete .glb file; re-export a damaged one.";
    if (b.size() < 20 || std::memcmp(b.data(), "glTF", 4) != 0)
        return Error{"GLB: not a binary glTF (it does not start with \"glTF\")", hint};
    if (le32(b, 4) != 2) return Error{std::format("GLB: version {} (only glTF 2 exists)", le32(b, 4)), hint};
    if (le32(b, 8) != b.size())
        return Error{std::format("GLB: the header says the file is {} bytes, but it has {}", le32(b, 8), b.size()),
                     le32(b, 8) > b.size() ? "The file is cut short; re-export it."
                                           : "Bytes follow the GLB data; re-export it."};
    const std::uint32_t len = le32(b, 12);
    if (le32(b, 16) != kGlbJson) return Error{"GLB: the first chunk is not the JSON chunk", hint};
    if (len > b.size() - 20)
        return Error{std::format("GLB: the JSON chunk claims {} bytes but only {} follow", len, b.size() - 20), hint};
    if (len % 4 != 0)
        return Error{std::format("GLB: the JSON chunk is {} bytes, not a multiple of 4 as the format requires", len),
                     hint};
    // the chunks after it (BIN and extensions) are copied as they are: they must be whole, each starting on a 4-byte boundary
    for (std::size_t at = std::size_t(20) + len; at < b.size();) {
        if (b.size() - at < 8)
            return Error{std::format("GLB: {} stray bytes follow the last chunk", b.size() - at), hint};
        const std::uint64_t chunk = le32(b, at);
        if (chunk % 4 != 0 || chunk > b.size() - at - 8)
            return Error{
                std::format("GLB: the chunk at offset {} claims {} bytes, which the file does not have (or not "
                            "a multiple of 4)",
                            at, chunk),
                hint};
        at += 8 + std::size_t(chunk);
    }
    GlbParts p;
    std::size_t end = 20 + len;
    p.restAt = end;
    while (end > 20 && (b[end - 1] == ' ' || b[end - 1] == '\0')) --end;
    p.jsonText.assign(text_of(b, 20, end - 20));
    return p;
}

Result<void> glb_rebuild(Bytes& glb, const GlbParts& parts, const std::string& jsonText) {
    std::string text = jsonText;
    while (text.size() % 4) text.push_back(' ');
    const std::uint64_t total = std::uint64_t(20) + text.size() + (glb.size() - parts.restAt);
    if (total > 0xFFFFFFFFull)
        return Error{"GLB: the file would pass 4 GB, which a GLB length field cannot say", "Split the model."};
    Bytes out;
    out.reserve(std::size_t(total));
    out.insert(out.end(), {'g', 'l', 'T', 'F'});
    put_le32(out, 2);
    put_le32(out, std::uint32_t(total));
    put_le32(out, std::uint32_t(text.size()));
    put_le32(out, kGlbJson);
    out.insert(out.end(), text.begin(), text.end());
    out.insert(out.end(), glb.begin() + std::ptrdiff_t(parts.restAt), glb.end());
    glb = std::move(out);
    return {};
}

std::string dump_with(const Json& j, const JsonLayout& l) {
    return j.dump(l.indent, ' ', false, Json::error_handler_t::replace) + l.suffix;
}

}  // namespace

// ---- WAV --------------------------------------------------------------------------------------------------------------

Result<void> write_wav_source(Bytes& wav, const Json& source) {
    auto text = source_text(source, "WAV");
    if (!text) return text.error();
    auto chunks = riff_chunks(wav);
    if (!chunks) return chunks.error();
    Bytes base;
    rebuild_without_source(wav, *chunks, base);
    // LIST <size> INFO FSRC <size> <json> NUL [pad]
    const std::size_t sub = text->size() + 1;
    Bytes sub_chunk = {'F', 'S', 'R', 'C'};
    put_le32(sub_chunk, std::uint32_t(sub));
    sub_chunk.insert(sub_chunk.end(), text->begin(), text->end());
    sub_chunk.push_back(0);
    if (sub & 1) sub_chunk.push_back(0);
    const std::uint64_t total = std::uint64_t(base.size()) + 12 + sub_chunk.size();
    if (total - 8 > 0xFFFFFFFFull)
        return Error{"WAV: with the source the file would pass 4 GB, which RIFF sizes cannot describe",
                     "Split the recording."};
    base.insert(base.end(), {'L', 'I', 'S', 'T'});
    put_le32(base, std::uint32_t(4 + sub_chunk.size()));
    base.insert(base.end(), {'I', 'N', 'F', 'O'});
    base.insert(base.end(), sub_chunk.begin(), sub_chunk.end());
    set_le32(base, 4, std::uint32_t(base.size() - 8));
    wav = std::move(base);
    return {};
}

Result<std::optional<Json>> read_wav_source(std::span<const std::uint8_t> wav) {
    auto chunks = riff_chunks(wav);
    if (!chunks) return chunks.error();
    for (const RiffChunk& c : *chunks) {
        const InfoScan scan = scan_info(wav, c);
        if (!scan.valid) continue;
        for (const RiffChunk& s : scan.subs) {
            if (std::memcmp(s.id, "FSRC", 4) != 0) continue;
            std::size_t n = s.size;
            while (n > 0 && wav[s.dataBegin + n - 1] == 0) --n;
            return parse_found(text_of(wav, s.dataBegin, n), "WAV chunk LIST/INFO/FSRC");
        }
    }
    return std::optional<Json>{};
}

Result<bool> strip_wav_source(Bytes& wav) {
    auto chunks = riff_chunks(wav);
    if (!chunks) return chunks.error();
    Bytes out;
    if (!rebuild_without_source(wav, *chunks, out)) return false;
    wav = std::move(out);
    return true;
}

// ---- OGG --------------------------------------------------------------------------------------------------------------

Result<void> write_ogg_source(Bytes& ogg, const Json& source) {
    auto text = source_text(source, "OGG");
    if (!text) return text.error();
    auto h = parse_ogg_headers(ogg);
    if (!h) return h.error();
    auto comments = parse_comments(h->comment);
    if (!comments) return comments.error();
    std::erase_if(comments->entries, is_source_comment);
    const std::string entry = std::string(kOggSourceKey) + "=" + *text;
    comments->entries.emplace_back(entry.begin(), entry.end());
    return ogg_replace_comments(ogg, *h, *comments);
}

Result<std::optional<Json>> read_ogg_source(std::span<const std::uint8_t> ogg) {
    auto h = parse_ogg_headers(ogg);
    if (!h) return h.error();
    auto comments = parse_comments(h->comment);
    if (!comments) return comments.error();
    for (const Bytes& e : comments->entries) {
        if (!is_source_comment(e)) continue;
        const std::size_t skip = std::strlen(kOggSourceKey) + 1;
        return parse_found(text_of(e, skip, e.size() - skip), "OGG comment FACTORIA_SOURCE");
    }
    return std::optional<Json>{};
}

Result<bool> strip_ogg_source(Bytes& ogg) {
    auto h = parse_ogg_headers(ogg);
    if (!h) return h.error();
    auto comments = parse_comments(h->comment);
    if (!comments) return comments.error();
    const std::size_t before = comments->entries.size();
    std::erase_if(comments->entries, is_source_comment);
    if (comments->entries.size() == before) return false;
    if (auto r = ogg_replace_comments(ogg, *h, *comments); !r) return r.error();
    return true;
}

// ---- glTF -------------------------------------------------------------------------------------------------------------

Result<void> write_gltf_source(Bytes& gltf, const Json& source) {
    if (auto t = source_text(source, "glTF"); !t) return t.error();
    const std::string_view text(reinterpret_cast<const char*>(gltf.data()), gltf.size());
    auto root = parse_gltf_json(text, "glTF");
    if (!root) return root.error();
    const JsonLayout layout = detect_layout(text, *root);
    if (auto r = gltf_set_source(*root, source, "glTF"); !r) return r.error();
    const std::string out = dump_with(*root, layout);
    gltf.assign(out.begin(), out.end());
    return {};
}

Result<std::optional<Json>> read_gltf_source(std::span<const std::uint8_t> gltf) {
    return gltf_read(text_of(gltf, 0, gltf.size()), "glTF");
}

Result<bool> strip_gltf_source(Bytes& gltf) {
    const std::string_view text(reinterpret_cast<const char*>(gltf.data()), gltf.size());
    auto root = parse_gltf_json(text, "glTF");
    if (!root) return root.error();
    const JsonLayout layout = detect_layout(text, *root);
    if (!gltf_remove_source(*root)) return false;
    const std::string out = dump_with(*root, layout);
    gltf.assign(out.begin(), out.end());
    return true;
}

// ---- GLB --------------------------------------------------------------------------------------------------------------

Result<void> write_glb_source(Bytes& glb, const Json& source) {
    if (auto t = source_text(source, "GLB"); !t) return t.error();
    auto parts = glb_parts(glb);
    if (!parts) return parts.error();
    auto root = parse_gltf_json(parts->jsonText, "GLB JSON chunk");
    if (!root) return root.error();
    const JsonLayout layout = detect_layout(parts->jsonText, *root);
    if (auto r = gltf_set_source(*root, source, "GLB JSON chunk"); !r) return r.error();
    return glb_rebuild(glb, *parts, dump_with(*root, JsonLayout{layout.indent, ""}));
}

Result<std::optional<Json>> read_glb_source(std::span<const std::uint8_t> glb) {
    auto parts = glb_parts(glb);
    if (!parts) return parts.error();
    return gltf_read(parts->jsonText, "GLB JSON chunk");
}

Result<bool> strip_glb_source(Bytes& glb) {
    auto parts = glb_parts(glb);
    if (!parts) return parts.error();
    auto root = parse_gltf_json(parts->jsonText, "GLB JSON chunk");
    if (!root) return root.error();
    const JsonLayout layout = detect_layout(parts->jsonText, *root);
    if (!gltf_remove_source(*root)) return false;
    if (auto r = glb_rebuild(glb, *parts, dump_with(*root, JsonLayout{layout.indent, ""})); !r) return r.error();
    return true;
}

// ---- By file name -----------------------------------------------------------------------------------------------------

SourceFormat source_format_for(std::string_view pathOrExtension) {
    const std::size_t dot = pathOrExtension.rfind('.');
    const std::size_t slash = pathOrExtension.find_last_of("/\\");
    if (dot == std::string_view::npos || (slash != std::string_view::npos && slash > dot)) {
        // a bare extension without its dot ("png") is not accepted: say so by answering None
        return SourceFormat::None;
    }
    const std::string ext = to_lower(pathOrExtension.substr(dot));
    if (ext == ".png") return SourceFormat::Png;
    if (ext == ".wav") return SourceFormat::Wav;
    if (ext == ".ogg") return SourceFormat::Ogg;
    if (ext == ".gltf") return SourceFormat::Gltf;
    if (ext == ".glb") return SourceFormat::Glb;
    return SourceFormat::None;
}

Result<bool> write_source_for(std::string_view path, Bytes& bytes, const Json& source) {
    Result<void> r;
    switch (source_format_for(path)) {
        case SourceFormat::None: return false;
        case SourceFormat::Png: r = write_png_source(bytes, source); break;
        case SourceFormat::Wav: r = write_wav_source(bytes, source); break;
        case SourceFormat::Ogg: r = write_ogg_source(bytes, source); break;
        case SourceFormat::Gltf: r = write_gltf_source(bytes, source); break;
        case SourceFormat::Glb: r = write_glb_source(bytes, source); break;
    }
    if (!r) return Error{std::string(path) + ": " + r.error().message, r.error().hint};
    return true;
}

Result<std::optional<Json>> read_source_for(std::string_view path, std::span<const std::uint8_t> bytes) {
    Result<std::optional<Json>> r = std::optional<Json>{};
    switch (source_format_for(path)) {
        case SourceFormat::None: return std::optional<Json>{};
        case SourceFormat::Png: r = read_png_source(bytes); break;
        case SourceFormat::Wav: r = read_wav_source(bytes); break;
        case SourceFormat::Ogg: r = read_ogg_source(bytes); break;
        case SourceFormat::Gltf: r = read_gltf_source(bytes); break;
        case SourceFormat::Glb: r = read_glb_source(bytes); break;
    }
    if (!r) return Error{std::string(path) + ": " + r.error().message, r.error().hint};
    return r;
}

Result<bool> strip_source_for(std::string_view path, Bytes& bytes) {
    Result<bool> r = false;
    switch (source_format_for(path)) {
        case SourceFormat::None: return false;
        case SourceFormat::Png: r = strip_png_source(bytes); break;
        case SourceFormat::Wav: r = strip_wav_source(bytes); break;
        case SourceFormat::Ogg: r = strip_ogg_source(bytes); break;
        case SourceFormat::Gltf: r = strip_gltf_source(bytes); break;
        case SourceFormat::Glb: r = strip_glb_source(bytes); break;
    }
    if (!r) return Error{std::string(path) + ": " + r.error().message, r.error().hint};
    return r;
}

Result<bool> embed_source_in_bytes(std::string_view path, Bytes& bytes, const Json& provenance, const Json* recipe) {
    if (source_format_for(path) == SourceFormat::None) return false;
    return write_source_for(path, bytes, embedded_source_of(provenance, recipe));
}

Result<bool> embed_source_for(const std::filesystem::path& file, const Json& provenance, const Json* recipe) {
    const std::string name = fs::path_to_utf8(file);
    if (source_format_for(name) == SourceFormat::None) return false;
    std::error_code ec;
    const std::uintmax_t size = std::filesystem::file_size(file, ec);
    if (ec)
        return Error{name + ": cannot read the file to embed its source: " + ec.message(),
                     "Check that the file exists and is not open in another program."};
    if (size > kMaxFileBytes)
        return Error{std::format("{}: the file is {} bytes, over the 1 GiB limit for embedding a source", name, size),
                     "Keep the source of such a file in assets.json only."};
    auto text = tooling_detail::read_file(file);
    if (!text)
        return Error{name + ": cannot read the file to embed its source",
                     "Check that the file exists and is not open in another program."};
    Bytes bytes(text->begin(), text->end());
    text.reset();
    // Two copies of the file in memory at most: the size and the hash say whether the bytes changed, no third copy.
    const std::size_t sizeBefore = bytes.size();
    const std::string hashBefore = sha256_hex(bytes.data(), bytes.size());
    auto done = embed_source_in_bytes(name, bytes, provenance, recipe);
    if (!done) return done.error();
    if (bytes.size() == sizeBefore && sha256_hex(bytes.data(), bytes.size()) == hashBefore)
        return true;  // the file carries this very source already
    std::string err;
    if (!tooling_detail::write_file(file, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()),
                                    &err))
        return Error{name + ": cannot write the file with its source: " + err, "Check that the folder is writable."};
    return true;
}

// ---- Finding a source without reading the file ------------------------------------------------------------------------

namespace {

// Ranges of a file, read with a seek each: the probe never holds more than a block of it.
class RangeReader {
public:
    explicit RangeReader(const std::filesystem::path& file) : in_(file, std::ios::binary) {
        std::error_code ec;
        size_ = std::filesystem::file_size(file, ec);
        ok_ = in_.is_open() && !ec;
    }
    bool ok() const { return ok_; }
    std::uint64_t size() const { return size_; }
    bool read(std::uint64_t at, void* dst, std::size_t n) {
        if (at > size_ || n > size_ - at) return false;
        in_.clear();
        in_.seekg(static_cast<std::streamoff>(at));
        in_.read(static_cast<char*>(dst), static_cast<std::streamsize>(n));
        return static_cast<std::size_t>(in_.gcount()) == n;
    }
    // Whether [at, at + n) holds `marker`; blocks of 1 MiB that overlap by the marker's length. Unreadable counts as "maybe".
    bool contains(std::uint64_t at, std::uint64_t n, std::string_view marker) {
        if (at > size_ || n > size_ - at) return true;
        constexpr std::size_t kBlock = std::size_t(1) << 20;
        std::string buf;
        std::uint64_t pos = at;
        const std::uint64_t end = at + n;
        while (pos < end) {
            const std::size_t take = static_cast<std::size_t>(std::min<std::uint64_t>(kBlock, end - pos));
            buf.resize(take);
            if (!read(pos, buf.data(), take)) return true;
            if (buf.find(marker) != std::string::npos) return true;
            if (pos + take >= end) break;
            pos += take - (marker.size() - 1);  // a marker cut by the block edge is whole in the next block
        }
        return false;
    }

private:
    std::ifstream in_;
    std::uint64_t size_ = 0;
    bool ok_ = false;
};

std::uint32_t be32_of(const std::uint8_t* p) {
    return (std::uint32_t(p[0]) << 24) | (std::uint32_t(p[1]) << 16) | (std::uint32_t(p[2]) << 8) | std::uint32_t(p[3]);
}
std::uint32_t le32_of(const std::uint8_t* p) {
    return std::uint32_t(p[0]) | (std::uint32_t(p[1]) << 8) | (std::uint32_t(p[2]) << 16) | (std::uint32_t(p[3]) << 24);
}

// The word every embedded source has in its JSON ("factoria":"assetSource/1"), written without the slash so an escaped one matches too.
constexpr std::string_view kSourceMarker = "assetSource";
constexpr int kMaxProbeChunks = 200000;  // a safety net far above any real file; past it the full read decides

bool png_may_carry_source(RangeReader& f) {
    static const std::uint8_t sig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    std::uint8_t head[8];
    if (!f.read(0, head, 8) || std::memcmp(head, sig, 8) != 0) return true;
    std::uint64_t pos = 8;
    for (int i = 0; i < kMaxProbeChunks; ++i) {
        if (!f.read(pos, head, 8)) return true;
        const std::uint64_t len = be32_of(head);
        const std::string_view type(reinterpret_cast<const char*>(head + 4), 4);
        if (len + 4 > f.size() - pos - 8) return true;  // not whole: the full read says so
        if (type == "tEXt" || type == "iTXt" || type == "zTXt") {
            char key[16];
            const std::size_t n = static_cast<std::size_t>(std::min<std::uint64_t>(len, sizeof key));
            if (!f.read(pos + 8, key, n)) return true;
            const std::string_view want(kPngSourceKey);
            if (n > want.size() && std::string_view(key, want.size()) == want && key[want.size()] == '\0') return true;
        }
        if (type == "IEND") return false;
        pos += 12 + len;
        if (pos >= f.size()) return true;  // no IEND
    }
    return true;
}

bool wav_may_carry_source(RangeReader& f) {
    std::uint8_t head[12];
    if (!f.read(0, head, 12) || std::memcmp(head, "RIFF", 4) != 0 || std::memcmp(head + 8, "WAVE", 4) != 0) return true;
    std::uint64_t pos = 12;
    for (int i = 0; i < kMaxProbeChunks && pos + 8 <= f.size(); ++i) {
        std::uint8_t ch[8];
        if (!f.read(pos, ch, 8)) return true;
        const std::uint64_t size = le32_of(ch + 4);
        if (size > f.size() - pos - 8) return true;
        if (std::memcmp(ch, "LIST", 4) == 0) {
            std::uint8_t form[4];
            if (size >= 4 && f.read(pos + 8, form, 4) && std::memcmp(form, "INFO", 4) == 0) {
                std::uint64_t sub = pos + 12;
                const std::uint64_t listEnd = pos + 8 + size;
                for (int j = 0; j < kMaxProbeChunks && sub + 8 <= listEnd; ++j) {
                    std::uint8_t sh[8];
                    if (!f.read(sub, sh, 8)) return true;
                    if (std::memcmp(sh, "FSRC", 4) == 0) return true;
                    sub += 8 + std::uint64_t(le32_of(sh + 4)) + (le32_of(sh + 4) & 1);
                }
            }
        }
        pos += 8 + size + (size & 1);
    }
    return pos < f.size();  // bytes left that are no chunk: the file is damaged, and the full read says so
}

bool ogg_may_carry_source(RangeReader& f) {
    // The comment header is the second packet: it ends in the first pages. 8 MiB hold any real header; a file whose second packet
    // is longer is read in full.
    const std::size_t take = static_cast<std::size_t>(std::min<std::uint64_t>(f.size(), std::uint64_t(8) << 20));
    Bytes prefix(take);
    if (!f.read(0, prefix.data(), take)) return true;
    std::size_t pos = 0;
    int packet = 0;
    Bytes comment;
    while (pos < prefix.size()) {
        auto page = ogg_page_at(prefix, pos);
        if (!page.ok()) return true;
        std::size_t at = page->bodyAt;
        for (std::size_t i = 0; i < page->segs; ++i) {
            const std::uint8_t lace = prefix[page->segsAt + i];
            if (packet == 1)
                comment.insert(comment.end(), prefix.begin() + static_cast<std::ptrdiff_t>(at),
                               prefix.begin() + static_cast<std::ptrdiff_t>(at + lace));
            at += lace;
            if (lace < 255) {
                if (packet == 1) {
                    const std::string_view text(reinterpret_cast<const char*>(comment.data()), comment.size());
                    return text.find(kSourceMarker) != std::string_view::npos;
                }
                ++packet;
            }
        }
        pos = page->end;
    }
    return true;  // the second packet did not end inside what was read
}

bool glb_may_carry_source(RangeReader& f) {
    std::uint8_t head[20];
    if (!f.read(0, head, 20) || std::memcmp(head, "glTF", 4) != 0 || std::memcmp(head + 16, "JSON", 4) != 0)
        return true;
    return f.contains(20, le32_of(head + 12), kSourceMarker);
}

}  // namespace

Result<bool> file_may_carry_source(const std::filesystem::path& file) {
    const SourceFormat format = source_format_for(fs::path_to_utf8(file));
    if (format == SourceFormat::None) return false;
    RangeReader f(file);
    if (!f.ok())
        return Error{fs::path_to_utf8(file) + ": cannot open the file to look for an embedded source",
                     "Check that the file exists and is not open in another program."};
    switch (format) {
        case SourceFormat::Png: return png_may_carry_source(f);
        case SourceFormat::Wav: return wav_may_carry_source(f);
        case SourceFormat::Ogg: return ogg_may_carry_source(f);
        case SourceFormat::Glb: return glb_may_carry_source(f);
        case SourceFormat::Gltf: return f.contains(0, f.size(), kSourceMarker);
        case SourceFormat::None: break;
    }
    return false;
}

}  // namespace fa
