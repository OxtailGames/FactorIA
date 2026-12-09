// AVI files with Motion-JPEG video and optional PCM audio: the video of a headless replay (`factoria run --headless
// --record-video out.avi`). No dependency: the frames are JPEGs (encode_jpeg), the container is plain RIFF, and every
// player and ffmpeg read it.
//
//   AviWriter w;
//   w.begin("out.avi", 1280, 720, 60.0);
//   for each frame: w.add_frame(encode_jpeg(image));
//   w.finish(pcm, sampleFrames, 44100);      // pcm: interleaved stereo int16; nullptr = no audio stream
//
// The frames wait in a spool file next to the output until finish(), which writes the final file with the audio cut into
// one slice per frame (interleaved, as players expect) and removes the spool.
//
// AviReader reads such a file back (and the AVIs of other tools that use the same parts of the format): Motion-JPEG video
// and 16-bit PCM audio, classic RIFF/AVI 1.0 and OpenDML (AVIX extension RIFFs after the first). The file is untrusted:
// the sizes and counts it declares are checked against the file and against ImportLimits before anything is allocated.
//
//   auto avi = AviReader::open("recording.avi");
//   for (std::uint64_t i = 0; i < avi->info().frameCount; ++i) { Image frame = avi->read_frame(i).value(); ... }
//   AviAudio pcm = avi->read_audio().value();
#pragma once

#include <cstdint>
#include <fstream>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

class AviWriter {
public:
    AviWriter() = default;
    ~AviWriter();
    AviWriter(const AviWriter&) = delete;
    AviWriter& operator=(const AviWriter&) = delete;

    // `path` is the final file (parent folders are created). fps > 0.
    Result<void> begin(const std::string& path, int width, int height, double fps);
    Result<void> add_frame(const std::vector<std::uint8_t>& jpeg);
    // Writes the file. `pcm` is `sampleFrames` stereo frames (2 int16 each) at `sampleRate`; nullptr or 0 = video only.
    Result<void> finish(const std::int16_t* pcm, std::size_t sampleFrames, int sampleRate);
    int frame_count() const { return int(sizes_.size()); }
    // True once add_frame refused a frame because the file would pass its size limit (not for any other failure): the frames
    // already added are intact, and finish() writes a valid file with them.
    bool hit_size_limit() const { return hitLimit_; }
    // Lowers the size limit (bytes of the whole file; the default is just under 2 GB). For tests, which cannot write 2 GB.
    void set_size_limit(std::uint64_t bytes) { limit_ = bytes; }

private:
    std::string path_, spoolPath_;
    int width_ = 0, height_ = 0;
    double fps_ = 0;
    std::ofstream spool_;
    std::vector<std::uint32_t> sizes_;  // JPEG byte count of each frame, in the spool
    std::uint64_t spooled_ = 0;  // bytes the chunks of the frames will take in the file (headers and padding included)
    bool open_ = false;
    bool hitLimit_ = false;
    std::uint64_t limit_ = 0;  // 0 = the default, kMaxFileBytes (avi.cpp)
};

// What the headers of an AVI say about its streams, completed with what the file really holds.
struct AviInfo {
    int width = 0,
        height = 0;  // pixels of a frame, from the header (a decoded frame has its own size, normally the same)
    double fps = 0;  // frames per second
    std::uint64_t frameCount =
        0;  // video chunks found in the file (a dropped frame, a zero-size chunk, counts: it repeats the one before)
    double duration = 0;  // frameCount / fps, in seconds
    bool hasAudio = false;
    int audioRate = 0, audioChannels = 0;
    std::uint64_t audioFrames = 0;  // sample frames (one sample per channel) found in the file
};

// All the PCM of a file: interleaved 16-bit samples, `channels` per frame (1 to 8).
struct AviAudio {
    int rate = 0, channels = 0;
    std::vector<std::int16_t> samples;
    std::uint64_t frames() const { return channels > 0 ? samples.size() / std::uint64_t(channels) : 0; }
};

class AviReader {
public:
    ~AviReader();
    AviReader(AviReader&&) noexcept;
    AviReader& operator=(AviReader&&) noexcept;
    AviReader(const AviReader&) = delete;
    AviReader& operator=(const AviReader&) = delete;

    // Opens `path` (UTF-8) and reads its headers and its index. The file stays open and is read frame by frame, so a long
    // recording costs no memory: only a list of (offset, size) per chunk (at most kMaxChunks per stream). The index (idx1) is
    // used when it matches the file, a linear scan of the movi lists otherwise (no index, a damaged one, a file cut short).
    // A file that ends early or has a damaged chunk gives the frames before the damage and a warning(); an error is a file
    // that is not an AVI, has no Motion-JPEG video stream or is over the ImportLimits (frame size). The audio stream is
    // optional: one that is not 16-bit PCM is ignored with a warning.
    static Result<AviReader> open(std::string_view path, const ImportLimits& limits = {});
    // The same for a file held in memory (a test, a fuzz target). `name` is how errors call the file.
    static Result<AviReader> open_bytes(std::vector<std::uint8_t> bytes, const ImportLimits& limits = {},
                                        std::string_view name = "the AVI file");

    // Most chunks listed per stream; a file with more is read up to there, with a warning (2^22: nine hours at 120 fps).
    static constexpr std::uint64_t kMaxChunks = std::uint64_t(1) << 22;

    const AviInfo& info() const;
    // What was wrong with the file and how much of it was read anyway ("the file ends early: ..."), in the order found.
    const std::vector<std::string>& warnings() const;

    // The JPEG bytes / the decoded picture of frame `index` (0 .. frameCount-1). A zero-size chunk gives the frame before it.
    Result<std::vector<std::uint8_t>> read_frame_jpeg(std::uint64_t index);
    Result<Image> read_frame(std::uint64_t index);
    // The PCM of the file, at most `maxSeconds` of it when > 0. An error when the file has no audio, or when the samples
    // would take more than ImportLimits::maxDecompressedBytes. Chunks that cannot be read end the audio there (a warning).
    Result<AviAudio> read_audio(double maxSeconds = 0.0);

private:
    struct Impl;
    AviReader();
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa
