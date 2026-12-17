// A power-of-two complex FFT in doubles, shared by the beat tracker (analysis_beats.cpp) and the viseme analysis
// (visemes_bands.cpp). Internal to engine/audio: not installed, not part of the public headers.
#pragma once

#include <vector>

namespace fa::audio_detail {

class Fft {
public:
    // `n` must be a power of two (>= 2). The tables are built here, so a transform allocates nothing.
    explicit Fft(int n);
    int size() const { return n_; }
    // In place, forward (e^-i...), unnormalised. `re` and `im` point at `size()` values each.
    void forward(double* re, double* im) const;

private:
    int n_;
    std::vector<double> cos_, sin_;
    std::vector<int> rev_;
};

}  // namespace fa::audio_detail
