#include "fa/core/avi.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstring>
#include <filesystem>

#include "fa/core/fs.h"

namespace fa {

namespace {

void put16(std::vector<std::uint8_t>& b, std::uint32_t v) {
    b.push_back(std::uint8_t(v));
    b.push_back(std::uint8_t(v >> 8));
}
void put32(std::vector<std::uint8_t>& b, std::uint32_t v) {
    put16(b, v & 0xffff);
    put16(b, v >> 16);
}
void tag(std::vector<std::uint8_t>& b, const char* s) {
    for (int i = 0; i < 4; ++i) b.push_back(std::uint8_t(s[i]));
}
// A chunk "<tag><size><data>", padded to an even size.
void chunk(std::vector<std::uint8_t>& b, const char* t, const std::vector<std::uint8_t>& data) {
    tag(b, t);
    put32(b, std::uint32_t(data.size()));
    b.insert(b.end(), data.begin(), data.end());
    if (data.size() & 1) b.push_back(0);
}
void list(std::vector<std::uint8_t>& b, const char* type, const std::vector<std::uint8_t>& body) {
    tag(b, "LIST");
    put32(b, std::uint32_t(body.size() + 4));
    tag(b, type);
    b.insert(b.end(), body.begin(), body.end());
}

// ponytail: a classic AVI keeps every size in 32 bits, so a file tops out near 2 GB (about 3 minutes of 1080p60 at the
// ~10 MB/s our JPEG frames take). Upgrade path: OpenDML (AVIX RIFF extensions, 64-bit super index), or for .mp4 let ffmpeg
// read a JPEG sequence instead of the AVI, which has no such limit.
constexpr std::uint64_t kMaxFileBytes = 0x7ff00000;

}  // namespace

AviWriter::~AviWriter() {
    if (open_) {
        spool_.close();
        std::error_code ec;
        std::filesystem::remove(fs::os_path(spoolPath_), ec);
    }
}

Result<void> AviWriter::begin(const std::string& path, int width, int height, double fps) {
    if (width < 1 || height < 1 || !(fps > 0)) return make_error("AVI: the size and the frame rate must be above 0.");
    path_ = fs::is_absolute(path) ? path : fs::resolve(path).generic_string();
    spoolPath_ = path_ + ".frames.tmp";
    width_ = width;
    height_ = height;
    fps_ = fps;
    std::error_code ec;
    std::filesystem::create_directories(fs::os_path(std::filesystem::path(path_).parent_path()), ec);
    spool_.open(fs::os_path(spoolPath_), std::ios::binary | std::ios::trunc);
    if (!spool_) return make_error("Cannot write " + spoolPath_ + ".", "Check that the folder exists and is writable.");
    open_ = true;
    sizes_.clear();
    spooled_ = 0;
    hitLimit_ = false;
    return {};
}

Result<void> AviWriter::add_frame(const std::vector<std::uint8_t>& jpeg) {
    if (!open_) return make_error("AVI: begin() was not called.");
    if (jpeg.empty()) return make_error("AVI: an empty JPEG frame.");
    // Stop as soon as the file could no longer be written (frames, 32 bytes of chunk header and index each, and the
    // audio of 48 kHz stereo 16-bit those frames last), not after the whole run.
    const std::uint64_t frames = sizes_.size() + 1;
    const std::uint64_t audioReserve = std::uint64_t(double(frames) / fps_ * 192000.0);
    if (spooled_ + 8 + jpeg.size() + 1 + 32 * frames + audioReserve + 4096 > (limit_ ? limit_ : kMaxFileBytes)) {
        hitLimit_ = true;
        return make_error(
            "The video reached the 2 GB limit of an AVI file after " + std::to_string(sizes_.size()) + " frames (" +
                std::to_string(std::uint64_t(double(sizes_.size()) / fps_)) + " s).",
            "Record fewer frames or use a smaller --render-scale; about 3 minutes of 1080p at 60 fps fit.");
    }
    spooled_ += 8 + jpeg.size() + (jpeg.size() & 1);
    spool_.write(reinterpret_cast<const char*>(jpeg.data()), std::streamsize(jpeg.size()));
    if (!spool_) return make_error("Cannot write " + spoolPath_ + ": the disk may be full.");
    sizes_.push_back(std::uint32_t(jpeg.size()));
    return {};
}

Result<void> AviWriter::finish(const std::int16_t* pcm, std::size_t sampleFrames, int sampleRate) {
    if (!open_) return make_error("AVI: begin() was not called.");
    spool_.close();
    open_ = false;
    struct Cleanup {
        std::string path;
        ~Cleanup() {
            std::error_code ec;
            std::filesystem::remove(fs::os_path(path), ec);
        }
    } cleanup{spoolPath_};

    const bool audio = pcm && sampleFrames > 0 && sampleRate > 0;
    const std::uint32_t n = std::uint32_t(sizes_.size());
    const std::uint32_t scale = 1000, rate = std::uint32_t(std::lround(fps_ * 1000));
    std::uint32_t maxFrame = 0;
    std::uint64_t total = 0;  // bytes of all chunks of the movi list
    for (std::uint32_t s : sizes_) {
        maxFrame = std::max(maxFrame, s);
        total += 8 + s + (s & 1);
    }
    // Audio of frame i: sample frames [N * i / n, N * (i + 1) / n); the last frame takes the rest.
    auto slice = [&](std::uint32_t i, std::size_t& from, std::size_t& to) {
        from = std::size_t(std::uint64_t(sampleFrames) * i / n);
        to = i + 1 == n ? sampleFrames : std::size_t(std::uint64_t(sampleFrames) * (i + 1) / n);
    };
    if (audio && n > 0)
        for (std::uint32_t i = 0; i < n; ++i) {
            std::size_t from, to;
            slice(i, from, to);
            total += 8 + (to - from) * 4;  // 4 bytes a sample frame: always even
        }
    if (total + 32ull * n + 4096 > (limit_ ? limit_ : kMaxFileBytes))
        return make_error("The video would be larger than 2 GB, the limit of an AVI file.",
                          "Record fewer frames or use a smaller --render-scale.");

    std::vector<std::uint8_t> hdrl;
    {
        std::vector<std::uint8_t> avih;
        put32(avih, std::uint32_t(std::lround(1e6 / fps_)));  // microseconds per frame
        put32(avih, 0);                                       // max bytes per second (unknown)
        put32(avih, 0);                                       // padding granularity
        put32(avih, 0x10);                                    // AVIF_HASINDEX
        put32(avih, n);
        put32(avih, 0);                               // initial frames
        put32(avih, audio ? 2 : 1);                   // streams
        put32(avih, maxFrame + (audio ? 65536 : 0));  // suggested buffer
        put32(avih, std::uint32_t(width_));
        put32(avih, std::uint32_t(height_));
        for (int i = 0; i < 4; ++i) put32(avih, 0);
        chunk(hdrl, "avih", avih);

        std::vector<std::uint8_t> strl, strh, strf;
        tag(strh, "vids");
        tag(strh, "MJPG");
        put32(strh, 0);
        put16(strh, 0);
        put16(strh, 0);
        put32(strh, 0);  // flags, priority, language, initial
        put32(strh, scale);
        put32(strh, rate);
        put32(strh, 0);
        put32(strh, n);  // scale, rate, start, length
        put32(strh, maxFrame);
        put32(strh, 0xffffffffu);
        put32(strh, 0);  // buffer, quality, sample size
        put16(strh, 0);
        put16(strh, 0);
        put16(strh, std::uint32_t(width_));
        put16(strh, std::uint32_t(height_));
        chunk(strl, "strh", strh);
        put32(strf, 40);
        put32(strf, std::uint32_t(width_));
        put32(strf, std::uint32_t(height_));
        put16(strf, 1);
        put16(strf, 24);
        tag(strf, "MJPG");
        put32(strf, std::uint32_t(width_) * std::uint32_t(height_) * 3);
        put32(strf, 0);
        put32(strf, 0);
        put32(strf, 0);
        put32(strf, 0);
        chunk(strl, "strf", strf);
        list(hdrl, "strl", strl);
    }
    if (audio) {
        std::vector<std::uint8_t> strl, strh, strf;
        tag(strh, "auds");
        put32(strh, 0);  // handler: none for PCM
        put32(strh, 0);
        put16(strh, 0);
        put16(strh, 0);
        put32(strh, 0);
        put32(strh, 4);
        put32(strh, std::uint32_t(sampleRate) * 4);
        put32(strh, 0);
        put32(strh, std::uint32_t(sampleFrames));
        put32(strh, 0);
        put32(strh, 0xffffffffu);
        put32(strh, 4);
        put16(strh, 0);
        put16(strh, 0);
        put16(strh, 0);
        put16(strh, 0);
        chunk(strl, "strh", strh);
        put16(strf, 1);
        put16(strf, 2);
        put32(strf, std::uint32_t(sampleRate));  // WAVEFORMATEX: PCM, stereo
        put32(strf, std::uint32_t(sampleRate) * 4);
        put16(strf, 4);
        put16(strf, 16);
        chunk(strl, "strf", strf);
        list(hdrl, "strl", strl);
    }

    std::ifstream in(fs::os_path(spoolPath_), std::ios::binary);
    std::ofstream out(fs::os_path(path_), std::ios::binary | std::ios::trunc);
    if (!out)
        return make_error("Cannot write " + path_ + ".",
                          "Check that the folder is writable and the file is not open in a player.");
    const std::uint64_t moviBody = 4 + total;
    const std::uint64_t idxBytes = std::uint64_t(n) * 16 * (audio ? 2 : 1);
    const std::uint64_t riffSize = 4 + (8 + 4 + hdrl.size()) + (8 + moviBody) + (8 + idxBytes);
    std::vector<std::uint8_t> head;
    tag(head, "RIFF");
    put32(head, std::uint32_t(riffSize));
    tag(head, "AVI ");
    tag(head, "LIST");
    put32(head, std::uint32_t(hdrl.size() + 4));
    tag(head, "hdrl");
    head.insert(head.end(), hdrl.begin(), hdrl.end());
    tag(head, "LIST");
    put32(head, std::uint32_t(moviBody));
    tag(head, "movi");
    out.write(reinterpret_cast<const char*>(head.data()), std::streamsize(head.size()));

    std::vector<std::uint8_t> index;
    std::uint32_t offset = 4;  // from the 'movi' tag
    auto idx = [&](const char* id, std::uint32_t size) {
        tag(index, id);
        put32(index, 0x10);  // AVIIF_KEYFRAME: every JPEG is one (audio chunks too)
        put32(index, offset);
        put32(index, size);
        offset += 8 + size + (size & 1);
    };
    std::vector<std::uint8_t> buf;
    for (std::uint32_t i = 0; i < n; ++i) {
        buf.resize(sizes_[i]);
        in.read(reinterpret_cast<char*>(buf.data()), std::streamsize(buf.size()));
        if (!in) return make_error("Cannot read back " + spoolPath_ + ".");
        std::vector<std::uint8_t> c;
        chunk(c, "00dc", buf);
        out.write(reinterpret_cast<const char*>(c.data()), std::streamsize(c.size()));
        idx("00dc", sizes_[i]);
        if (audio) {
            std::size_t from, to;
            slice(i, from, to);
            std::vector<std::uint8_t> a;
            a.reserve((to - from) * 4);
            for (std::size_t k = from * 2; k < to * 2; ++k) put16(a, std::uint16_t(pcm[k]));
            std::vector<std::uint8_t> ac;
            chunk(ac, "01wb", a);
            out.write(reinterpret_cast<const char*>(ac.data()), std::streamsize(ac.size()));
            idx("01wb", std::uint32_t(a.size()));
        }
    }
    std::vector<std::uint8_t> tail;
    tag(tail, "idx1");
    put32(tail, std::uint32_t(index.size()));
    tail.insert(tail.end(), index.begin(), index.end());
    out.write(reinterpret_cast<const char*>(tail.data()), std::streamsize(tail.size()));
    out.close();
    if (!out) return make_error("Cannot write " + path_ + ": the disk may be full.");
    return {};
}

// ---- AviReader ----------------------------------------------------------------------------------------------------

namespace {

std::uint32_t get16(const std::uint8_t* p) { return std::uint32_t(p[0]) | (std::uint32_t(p[1]) << 8); }
std::uint32_t get32(const std::uint8_t* p) { return get16(p) | (get16(p + 2) << 16); }
bool is_tag(const std::uint8_t* p, const char* s) { return std::memcmp(p, s, 4) == 0; }
std::string tag_text(const std::uint8_t* p) {
    std::string t;
    for (int i = 0; i < 4; ++i) t.push_back(p[i] >= 32 && p[i] < 127 ? char(p[i]) : '?');
    return t;
}
bool tag_is_ci(const std::uint8_t* p, const char* lower) {
    for (int i = 0; i < 4; ++i)
        if (std::tolower(int(p[i])) != lower[i]) return false;
    return true;
}

constexpr std::size_t kMaxWarnings = 16;
// Most 'movi' lists read: a file has one per RIFF (classic AVI: one; OpenDML: one per gigabyte or so), so more means a damaged
// or hostile file whose 12-byte LIST chunks would each cost a list entry.
constexpr std::size_t kMaxMoviLists = 65536;
constexpr std::uint32_t kStreamless = 0xffffffffu;  // RIFF size of a stream written without knowing its length

struct Entry {
    std::uint64_t header = 0;  // file offset of the chunk header ("00dc", size); the data follows it
    std::uint32_t size = 0;    // bytes of data, without the pad byte
};

enum class ChunkKind { None, Video, Audio };

}  // namespace

struct AviReader::Impl {
    std::string name;
    ImportLimits limits;
    std::ifstream file;
    std::vector<std::uint8_t> mem;
    bool inMemory = false;
    std::uint64_t fileSize = 0;

    AviInfo info;
    std::vector<std::string> warnings;
    std::vector<Entry> video, audio;
    int videoStream = -1, audioStream = -1;
    int audioBlock = 0;  // bytes of one sample frame
    bool truncated = false;
    bool capped = false;

    void warn(std::string text) {
        if (warnings.size() < kMaxWarnings)
            warnings.push_back(std::move(text));
        else if (warnings.size() == kMaxWarnings)
            warnings.push_back("More problems were found; they are not listed.");
    }

    bool read(std::uint64_t off, void* dst, std::size_t n) {
        if (n == 0) return true;
        if (off > fileSize || n > fileSize - off) return false;
        if (inMemory) {
            std::memcpy(dst, mem.data() + off, n);
            return true;
        }
        file.clear();
        file.seekg(std::streamoff(off));
        file.read(static_cast<char*>(dst), std::streamsize(n));
        return bool(file);
    }

    // Calls f(id, dataOffset, declaredSize, size, clipped) for each chunk of [p, end), `size` being the declared one cut to the
    // end of the range (`clipped`); f returns false to stop. A chunk is padded to an even size.
    template <class F>
    void each_chunk(std::uint64_t p, std::uint64_t end, F&& f) {
        while (p + 8 <= end) {
            std::uint8_t h[8];
            if (!read(p, h, 8)) break;
            const std::uint32_t declared = get32(h + 4);
            const std::uint64_t data = p + 8;
            std::uint64_t len = declared;
            bool clipped = false;
            if (data + len > end) {
                len = end - data;
                clipped = true;
            }
            if (!f(h, data, declared, len, clipped)) break;
            if (clipped) break;
            p = data + len + (len & 1);
        }
    }

    ChunkKind classify(const std::uint8_t* id) const {
        if (id[0] < '0' || id[0] > '9' || id[1] < '0' || id[1] > '9') return ChunkKind::None;
        const int stream = (id[0] - '0') * 10 + (id[1] - '0');
        if (stream == videoStream && id[2] == 'd' && (id[3] == 'c' || id[3] == 'b')) return ChunkKind::Video;
        if (stream == audioStream && id[2] == 'w' && id[3] == 'b') return ChunkKind::Audio;
        return ChunkKind::None;
    }

    // Lists a chunk; false when the list of its stream is full.
    bool add(ChunkKind kind, std::uint64_t header, std::uint32_t size) {
        auto& list = kind == ChunkKind::Video ? video : audio;
        if (list.size() >= kMaxChunks) {
            if (!capped)
                warn("The file has more than " + std::to_string(kMaxChunks) + " chunks in a stream: only the first " +
                     std::to_string(kMaxChunks) + " are read.");
            capped = true;
            return false;
        }
        list.push_back({header, size});
        return true;
    }

    void parse_strl(std::uint64_t start, std::uint64_t end, int streamNo, std::string& unsupportedVideo, double& scale,
                    double& rate) {
        std::uint8_t strh[48] = {};
        bool haveHeader = false;
        std::uint8_t strf[64] = {};
        std::uint64_t strfLen = 0;
        each_chunk(start, end, [&](const std::uint8_t* id, std::uint64_t data, std::uint32_t, std::uint64_t len, bool) {
            if (is_tag(id, "strh") && len >= 48)
                haveHeader = read(data, strh, 48);
            else if (is_tag(id, "strf")) {
                strfLen = len;
                if (!read(data, strf, std::size_t(std::min<std::uint64_t>(len, sizeof strf)))) strfLen = 0;
            }
            return true;
        });
        if (!haveHeader) return;
        if (is_tag(strh, "vids") && videoStream < 0 && strfLen >= 40) {
            const std::uint8_t* compression = strf + 16;
            const bool mjpeg =
                tag_is_ci(compression, "mjpg") || tag_is_ci(compression, "jpeg") || tag_is_ci(compression, "dmb1") ||
                (get32(compression) == 0 && (tag_is_ci(strh + 4, "mjpg") || tag_is_ci(strh + 4, "jpeg")));
            if (!mjpeg) {
                if (unsupportedVideo.empty()) unsupportedVideo = tag_text(get32(compression) ? compression : strh + 4);
                return;
            }
            videoStream = streamNo;
            const std::int64_t w = std::int32_t(get32(strf + 4)), h = std::int32_t(get32(strf + 8));
            info.width = int(std::clamp<std::int64_t>(w, 0, 1 << 20));
            info.height = int(std::clamp<std::int64_t>(h < 0 ? -h : h, 0, 1 << 20));
            scale = double(get32(strh + 20));
            rate = double(get32(strh + 24));
        } else if (is_tag(strh, "auds") && audioStream < 0 && strfLen >= 16) {
            const std::uint32_t format = get16(strf), channels = get16(strf + 2), hz = get32(strf + 4),
                                bits = get16(strf + 14);
            if ((format != 1 && format != 0xfffe) || bits != 16 || channels < 1 || channels > 8 || hz < 800 ||
                hz > 384000) {
                warn("The audio stream is not 16-bit PCM (format " + std::to_string(format) + ", " +
                     std::to_string(bits) + " bits, " + std::to_string(channels) + " channels, " + std::to_string(hz) +
                     " Hz): the audio is ignored.");
                return;
            }
            audioStream = streamNo;
            info.audioRate = int(hz);
            info.audioChannels = int(channels);
            audioBlock = int(channels) * 2;
        }
    }

    void scan_movi(std::uint64_t start, std::uint64_t end, int depth, bool& stop) {
        each_chunk(
            start, end,
            [&](const std::uint8_t* id, std::uint64_t data, std::uint32_t declared, std::uint64_t len, bool clipped) {
                if (is_tag(id, "LIST")) {
                    std::uint8_t form[4];
                    if (len >= 4 && depth < 2 && read(data, form, 4) && is_tag(form, "rec ")) {
                        scan_movi(data + 4, data + len, depth + 1, stop);
                        return !stop;
                    }
                    return true;
                }
                if (is_tag(id, "JUNK") || (id[0] == 'i' && id[1] == 'x')) return true;
                const ChunkKind kind = classify(id);
                if (kind == ChunkKind::None) {
                    // Another stream's chunk (a second audio track, subtitles) is fine; anything else means a size field before it
                    // was wrong and what follows is not a chunk header.
                    if (id[0] >= '0' && id[0] <= '9' && id[1] >= '0' && id[1] <= '9' && std::isalpha(id[2]) &&
                        std::isalpha(id[3]))
                        return true;
                    warn("Unexpected chunk '" + tag_text(id) + "' at byte " + std::to_string(data - 8) +
                         " of the movi list (a damaged size field before it?): reading stopped there.");
                    stop = true;
                    return false;
                }
                if (clipped) {
                    truncated = true;
                    warn("The chunk at byte " + std::to_string(data - 8) + " declares " + std::to_string(declared) +
                         " bytes but only " + std::to_string(len) + " are left: reading stopped there.");
                    stop = true;
                    return false;
                }
                if (!add(kind, data - 8, std::uint32_t(len))) {
                    stop = true;
                    return false;
                }
                return true;
            });
    }

    // Takes the chunks of the first movi list from the idx1 index; false when the index does not describe this file.
    bool load_index(std::uint64_t moviTag, std::uint64_t idxData, std::uint64_t idxLen) {
        const std::uint64_t count = idxLen / 16;
        if (count == 0) return false;
        std::uint64_t base = 0;
        bool found = false;
        std::uint8_t e[16];
        for (std::uint64_t i = 0; i < std::min<std::uint64_t>(count, 64) && !found; ++i) {
            if (!read(idxData + i * 16, e, 16)) return false;
            if (classify(e) == ChunkKind::None) continue;
            // The offsets count from the 'movi' tag (the spec, and AviWriter); some files use offsets from the file start.
            for (const std::uint64_t candidate : {moviTag, std::uint64_t(0)}) {
                std::uint8_t c[8];
                if (read(candidate + get32(e + 8), c, 8) && std::memcmp(c, e, 4) == 0 &&
                    get32(c + 4) == get32(e + 12)) {
                    base = candidate;
                    found = true;
                    break;
                }
            }
            if (!found) return false;
        }
        if (!found) return false;
        std::vector<std::uint8_t> block;
        for (std::uint64_t i = 0; i < count;) {
            const std::uint64_t n = std::min<std::uint64_t>(count - i, 4096);
            block.resize(std::size_t(n) * 16);
            if (!read(idxData + i * 16, block.data(), block.size())) return false;
            for (std::uint64_t k = 0; k < n; ++k) {
                const std::uint8_t* q = block.data() + k * 16;
                const ChunkKind kind = classify(q);
                if (kind == ChunkKind::None) continue;
                const std::uint64_t header = base + get32(q + 8);
                const std::uint32_t size = get32(q + 12);
                if (header + 8 + size > fileSize) {
                    truncated = true;
                    warn("The index lists a chunk (byte " + std::to_string(header) + ", " + std::to_string(size) +
                         " bytes) beyond the end of the file: the chunks before it are read.");
                    return !video.empty();
                }
                if (!add(kind, header, size)) return true;
            }
            i += n;
        }
        return !video.empty();
    }

    Result<void> parse() {
        if (fileSize < 12)
            return make_error(
                name + " is too short to be an AVI file (" + std::to_string(fileSize) + " bytes).",
                "An AVI starts with 'RIFF', a size and 'AVI '. Was the recording interrupted before it was written?");
        std::uint8_t head[12];
        if (!read(0, head, 12) || !is_tag(head, "RIFF") || !is_tag(head + 8, "AVI "))
            return make_error(
                name + " is not an AVI file: it does not start with 'RIFF....AVI '.",
                "Only .avi files with Motion-JPEG video are read here, as `factoria run --headless --record-video "
                "out.avi` writes them; convert other containers with ffmpeg.");

        struct Movi {
            std::uint64_t tag, start, end;
        };
        std::vector<Movi> movis;
        bool moviCapped = false;
        std::uint64_t idxData = 0, idxLen = 0;
        bool haveIndex = false, haveHeaders = false;
        int riffNo = 0;
        std::string unsupportedVideo;
        double scale = 0, rate = 0, microsPerFrame = 0;
        int avihWidth = 0, avihHeight = 0;

        each_chunk(
            0, fileSize,
            [&](const std::uint8_t* id, std::uint64_t data, std::uint32_t declared, std::uint64_t len, bool clipped) {
                std::uint8_t form[4];
                if (!is_tag(id, "RIFF") || len < 4 || !read(data, form, 4)) {
                    warn("The " + std::to_string(fileSize - (data - 8)) + " bytes after byte " +
                         std::to_string(data - 8) + " are not a RIFF chunk: ignored.");
                    return false;
                }
                if (riffNo > 0 && !is_tag(form, "AVIX")) {
                    warn("A RIFF chunk of type '" + tag_text(form) + "' follows the AVI data: ignored.");
                    return false;
                }
                if (clipped && declared != kStreamless) truncated = true;
                const bool first = riffNo == 0;
                ++riffNo;
                each_chunk(
                    data + 4, data + len,
                    [&](const std::uint8_t* cid, std::uint64_t cdata, std::uint32_t, std::uint64_t clen,
                        bool cclipped) {
                        if (cclipped) truncated = true;
                        if (is_tag(cid, "LIST") && clen >= 4) {
                            std::uint8_t kind[4];
                            if (!read(cdata, kind, 4)) return false;
                            if (is_tag(kind, "hdrl") && first && !haveHeaders) {
                                haveHeaders = true;
                                int streamNo = 0;
                                each_chunk(cdata + 4, cdata + clen,
                                           [&](const std::uint8_t* hid, std::uint64_t hdata, std::uint32_t,
                                               std::uint64_t hlen, bool) {
                                               std::uint8_t avih[40];
                                               if (is_tag(hid, "avih") && hlen >= 40 && read(hdata, avih, 40)) {
                                                   microsPerFrame = double(get32(avih));
                                                   avihWidth = int(std::min<std::uint32_t>(get32(avih + 32), 1u << 20));
                                                   avihHeight =
                                                       int(std::min<std::uint32_t>(get32(avih + 36), 1u << 20));
                                               } else if (is_tag(hid, "LIST") && hlen >= 4) {
                                                   std::uint8_t sub[4];
                                                   if (read(hdata, sub, 4) && is_tag(sub, "strl"))
                                                       parse_strl(hdata + 4, hdata + hlen, streamNo++, unsupportedVideo,
                                                                  scale, rate);
                                               }
                                               return true;
                                           });
                            } else if (is_tag(kind, "movi")) {
                                if (movis.size() < kMaxMoviLists)
                                    movis.push_back({cdata, cdata + 4, cdata + clen});
                                else if (!moviCapped) {
                                    moviCapped = true;
                                    warn("The file has more than " + std::to_string(kMaxMoviLists) +
                                         " movi lists: only the first " + std::to_string(kMaxMoviLists) + " are read.");
                                }
                            }
                        } else if (is_tag(cid, "idx1") && first) {
                            haveIndex = true;
                            idxData = cdata;
                            idxLen = clen;
                        }
                        return true;
                    });
                return true;
            });

        if (videoStream < 0) {
            if (!unsupportedVideo.empty())
                return make_error(
                    name + ": the video stream uses the codec '" + unsupportedVideo +
                        "'; only Motion-JPEG (MJPG) video is read.",
                    "Record with `factoria run --headless --record-video out.avi` (Motion-JPEG), or convert the file "
                    "with ffmpeg: ffmpeg -i in.mov -c:v mjpeg -q:v 3 out.avi");
            return make_error(name + " has no video stream" + (haveHeaders ? "." : " (no hdrl header list was found)."),
                              "An AVI with video has a 'strl' header with a 'vids' stream in its 'hdrl' list.");
        }
        if (info.width <= 0 || info.height <= 0) {
            info.width = avihWidth;
            info.height = avihHeight;
        }
        if (info.width <= 0 || info.height <= 0)
            return make_error(name + ": the video header gives no frame size.", "The file's headers are damaged.");
        if (auto sized = check_image_size(limits, info.width, info.height, name); !sized) return sized.error();
        if (scale > 0 && rate > 0)
            info.fps = rate / scale;
        else if (microsPerFrame > 0)
            info.fps = 1e6 / microsPerFrame;
        if (!(info.fps >= 0.01 && info.fps <= 1000.0))
            return make_error(name + ": the frame rate in the header is not usable (" + std::to_string(info.fps) +
                                  " fps).",
                              "The file's headers are damaged; a frame rate between 0.01 and 1000 is read.");
        info.hasAudio = audioStream >= 0;

        for (std::size_t m = 0; m < movis.size(); ++m) {
            bool stop = false;
            if (m == 0 && haveIndex && load_index(movis[0].tag, idxData, idxLen)) continue;
            if (m == 0 && haveIndex) {
                video.clear();
                audio.clear();
                warn("The index (idx1) does not match the file: the chunks were found by reading the movi list.");
            }
            scan_movi(movis[m].start, movis[m].end, 0, stop);
            if (stop) break;
        }
        if (video.empty())
            return make_error(name + " has a video stream but no frames.",
                              "Was the recording interrupted before the first frame?");
        if (truncated)
            warn("The file ends early (a recording that was cut short?): the " + std::to_string(video.size()) +
                 " video frames before the cut are read" + (info.hasAudio ? " with their audio." : "."));
        info.frameCount = video.size();
        info.duration = double(video.size()) / info.fps;
        if (info.hasAudio) {
            std::uint64_t frames = 0;
            for (const Entry& e : audio) frames += e.size / std::uint64_t(audioBlock);
            info.audioFrames = frames;
            if (frames == 0) info.hasAudio = false;
        }
        return {};
    }

    // Reads the data of a listed chunk after checking that its header still says what the list says. `length` bytes of it
    // (at most the chunk's size): a caller that needs the start of a big chunk reads only that.
    Result<void> read_chunk(const Entry& e, std::uint8_t* dst, const char* what, std::uint64_t index,
                            std::uint64_t length = ~std::uint64_t(0)) {
        std::uint8_t h[8];
        if (!read(e.header, h, 8) || get32(h + 4) != e.size)
            return make_error(name + ": " + what + " " + std::to_string(index) + " (byte " + std::to_string(e.header) +
                                  ") does not match the file: its header is damaged or the file changed.",
                              "Record the video again, or open a copy that was not cut or edited.");
        if (!read(e.header + 8, dst, std::size_t(std::min<std::uint64_t>(length, e.size))))
            return make_error(name + ": " + what + " " + std::to_string(index) +
                              " cannot be read: the file ends early.");
        return {};
    }
};

AviReader::AviReader() = default;
AviReader::~AviReader() = default;
AviReader::AviReader(AviReader&&) noexcept = default;
AviReader& AviReader::operator=(AviReader&&) noexcept = default;

Result<AviReader> AviReader::open(std::string_view path, const ImportLimits& limits) {
    AviReader r;
    r.impl_ = std::make_unique<Impl>();
    Impl& I = *r.impl_;
    I.name = std::string(path);
    I.limits = limits;
    const auto os = fs::os_path(fs::path_from_utf8(path));
    std::error_code ec;
    const auto bytes = std::filesystem::file_size(os, ec);
    I.file.open(os, std::ios::binary);
    if (ec || !I.file)
        return make_error("Cannot read " + std::string(path) + ".",
                          "Check that the file exists and is not open for writing elsewhere.");
    I.fileSize = std::uint64_t(bytes);
    if (auto parsed = I.parse(); !parsed) return parsed.error();
    return r;
}

Result<AviReader> AviReader::open_bytes(std::vector<std::uint8_t> bytes, const ImportLimits& limits,
                                        std::string_view name) {
    AviReader r;
    r.impl_ = std::make_unique<Impl>();
    Impl& I = *r.impl_;
    I.name = std::string(name);
    I.limits = limits;
    I.inMemory = true;
    I.mem = std::move(bytes);
    I.fileSize = I.mem.size();
    if (auto parsed = I.parse(); !parsed) return parsed.error();
    return r;
}

const AviInfo& AviReader::info() const { return impl_->info; }
const std::vector<std::string>& AviReader::warnings() const { return impl_->warnings; }

Result<std::vector<std::uint8_t>> AviReader::read_frame_jpeg(std::uint64_t index) {
    Impl& I = *impl_;
    if (index >= I.video.size())
        return make_error(I.name + ": frame " + std::to_string(index) + " does not exist; the file has " +
                          std::to_string(I.video.size()) + " frames (0 to " + std::to_string(I.video.size() - 1) +
                          ").");
    std::uint64_t at = index;
    while (at > 0 && I.video[at].size == 0) --at;  // a dropped frame shows the one before it
    const Entry& e = I.video[at];
    if (e.size == 0) return make_error(I.name + ": frame " + std::to_string(index) + " has no picture data.");
    if (auto fits = check_import_limit(I.limits, ImportLimit::FileBytes, e.size, I.name,
                                       "a video frame of " + std::to_string(e.size) + " bytes");
        !fits)
        return fits.error();
    std::vector<std::uint8_t> jpeg(e.size);
    if (auto got = I.read_chunk(e, jpeg.data(), "frame", at); !got) return got.error();
    return jpeg;
}

Result<Image> AviReader::read_frame(std::uint64_t index) {
    auto jpeg = read_frame_jpeg(index);
    if (!jpeg) return jpeg.error();
    auto image =
        decode_image(jpeg->data(), jpeg->size(), impl_->limits, impl_->name + " frame " + std::to_string(index));
    if (!image)
        return make_error(image.error().message,
                          image.error().hint.empty()
                              ? "The frame is not a decodable JPEG: the recording may be damaged."
                              : image.error().hint);
    return image;
}

Result<AviAudio> AviReader::read_audio(double maxSeconds) {
    Impl& I = *impl_;
    if (!I.info.hasAudio)
        return make_error(I.name + " has no audio stream that can be read.", "Only 16-bit PCM audio is read.");
    const std::uint64_t block = std::uint64_t(I.audioBlock);
    std::uint64_t wanted = I.info.audioFrames;
    if (maxSeconds > 0)
        wanted = std::min<std::uint64_t>(wanted, std::uint64_t(std::min(maxSeconds, 1e7) * I.info.audioRate));
    const std::uint64_t bytes = wanted * block;
    if (auto fits =
            check_import_limit(I.limits, ImportLimit::DecompressedBytes, bytes, I.name,
                               std::to_string(wanted) + " sample frames of audio, " + std::to_string(bytes) + " bytes");
        !fits)
        return fits.error();
    AviAudio out;
    out.rate = I.info.audioRate;
    out.channels = I.info.audioChannels;
    out.samples.reserve(std::size_t(wanted) * std::size_t(out.channels));
    std::vector<std::uint8_t> buf;
    std::uint64_t index = 0;
    for (const Entry& e : I.audio) {
        if (out.frames() >= wanted) break;
        const std::uint64_t frames = std::min<std::uint64_t>(e.size / block, wanted - out.frames());
        // Only the samples that are used: a chunk may be far bigger than `wanted` (the bytes were checked above for `wanted`).
        const std::uint64_t need = frames * block;
        buf.resize(std::size_t(need));
        if (auto got = I.read_chunk(e, buf.data(), "audio chunk", index, need); !got) {
            I.warn(got.error().message + " The audio ends there.");
            break;
        }
        ++index;
        for (std::uint64_t k = 0; k < frames * std::uint64_t(out.channels); ++k)
            out.samples.push_back(std::int16_t(get16(buf.data() + k * 2)));
    }
    return out;
}

}  // namespace fa
