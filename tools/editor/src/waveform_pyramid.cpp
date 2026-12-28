#include "waveform_pyramid.h"

#include <algorithm>

namespace fa::editor {

namespace {

float mid_at(const float* samples, std::size_t frame, int channels) {
    if (channels < 2) return samples[frame];
    return (samples[frame * std::size_t(channels)] + samples[frame * std::size_t(channels) + 1]) * 0.5f;
}

}  // namespace

void WaveformPyramid::build(const float* samples, std::size_t frames, int channels) {
    levels_.clear();
    frames_ = samples ? frames : 0;
    channels_ = std::max(1, channels);
    const std::size_t blocks = frames_ / kBlock;
    if (blocks == 0) return;
    std::vector<Entry> first(blocks);
    for (std::size_t b = 0; b < blocks; ++b) {
        float lo = mid_at(samples, b * kBlock, channels_), hi = lo;
        double sum = 0.0;
        for (std::size_t i = b * kBlock; i < (b + 1) * kBlock; ++i) {
            const float v = mid_at(samples, i, channels_);
            lo = std::min(lo, v);
            hi = std::max(hi, v);
            sum += double(v) * double(v);
        }
        first[b] = {lo, hi, float(sum / double(kBlock))};
    }
    levels_.push_back(std::move(first));
    while (levels_.back().size() >= kFan) {
        const std::vector<Entry>& below = levels_.back();
        std::vector<Entry> up(below.size() / kFan);
        for (std::size_t e = 0; e < up.size(); ++e) {
            Entry sum = below[e * kFan];
            double power = sum.power;
            for (std::size_t k = 1; k < kFan; ++k) {
                const Entry& b = below[e * kFan + k];
                sum.min = std::min(sum.min, b.min);
                sum.max = std::max(sum.max, b.max);
                power += b.power;
            }
            sum.power = float(power / double(kFan));
            up[e] = sum;
        }
        levels_.push_back(std::move(up));
    }
}

WaveRange WaveformPyramid::range(const float* samples, std::size_t from, std::size_t to) const {
    WaveRange out;
    to = std::min(to, frames_);
    if (!samples || from >= to) return out;
    float lo = 1e30f, hi = -1e30f;
    double sum = 0.0;
    std::size_t at = from;
    while (at < to) {
        if (at % kBlock == 0 && to - at >= kBlock && !levels_.empty() && at / kBlock < levels_[0].size()) {
            std::size_t level = 0, size = kBlock;
            while (level + 1 < levels_.size() && at % (size * kFan) == 0 && to - at >= size * kFan &&
                   at / (size * kFan) < levels_[level + 1].size()) {
                ++level;
                size *= kFan;
            }
            const Entry& e = levels_[level][at / size];
            lo = std::min(lo, e.min);
            hi = std::max(hi, e.max);
            sum += double(e.power) * double(size);
            at += size;
            ++reads_;
            continue;
        }
        const std::size_t next = std::min(to, (at / kBlock + 1) * kBlock);
        reads_ += next - at;
        for (; at < next; ++at) {
            const float v = mid_at(samples, at, channels_);
            lo = std::min(lo, v);
            hi = std::max(hi, v);
            sum += double(v) * double(v);
        }
    }
    out.min = lo;
    out.max = hi;
    out.frames = to - from;
    out.power = float(sum / double(out.frames));
    return out;
}

std::size_t WaveformPyramid::bytes() const {
    std::size_t n = 0;
    for (const std::vector<Entry>& l : levels_) n += l.capacity() * sizeof(Entry);
    return n;
}

}  // namespace fa::editor
