// Minimum, maximum and mean energy of the mid channel of a sound at several block sizes, so that a waveform of an hour is drawn
// at any zoom for the price of the pixels it covers. It keeps no copy of the samples: the caller hands them to each query.
#pragma once

#include <cstddef>
#include <vector>

namespace fa::editor {

// What a stretch of frames holds. `power` is the mean of the squares (its root is the RMS level).
struct WaveRange {
    float min = 0.0f, max = 0.0f, power = 0.0f;
    std::size_t frames = 0;  // 0: the stretch was empty
};

class WaveformPyramid {
public:
    static constexpr std::size_t kBlock = 256;  // frames of one entry of the first level
    static constexpr std::size_t kFan = 4;      // entries of a level that one of the next covers

    // One pass over `frames` interleaved frames of `channels`. Run it on the thread that renders the sound.
    void build(const float* samples, std::size_t frames, int channels);
    // [from, to) in frames, clamped to the sound. `samples` are the ones build() read. Exact: the ends that do not fill a
    // block are read from the samples.
    WaveRange range(const float* samples, std::size_t from, std::size_t to) const;
    std::size_t frames() const { return frames_; }
    int levels() const { return int(levels_.size()); }
    std::size_t bytes() const;
    // Samples and entries read by every range() so far: what a test counts.
    std::size_t reads() const { return reads_; }

private:
    struct Entry {
        float min, max, power;
    };
    std::vector<std::vector<Entry>> levels_;  // levels_[0] has one entry per kBlock frames (whole blocks only)
    std::size_t frames_ = 0;
    int channels_ = 1;
    mutable std::size_t reads_ = 0;
};

}  // namespace fa::editor
