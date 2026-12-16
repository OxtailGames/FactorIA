// The GPU side of the ocean's FFT detail (M109 W4b; the maths and the numbers are in ocean_fft.h, the shaders in shaders/ocean_fft.glsl and
// shaders/water_fft.glsl, the explanation for users in docs/rendering/RENDERING_3D_WATER.md, "FFT detail").
//
// One tile per frame, whatever the number of oceans and cameras: Renderer::Impl::plan_ocean_fft decides whether the frame has one (a visible ocean,
// a GPU with compute shaders, a quality tier that asks for it), makes the resources here and fills the ocean rows; the "ocean-fft" pass of the
// frame graph (the first of the first job) records the two compute passes: the rows (every row of the four packed spectra: h0, the clock, the
// transform along x, written to a storage buffer) and the columns (the transform along y, written to the tile image). The image is n wide and 2 n
// tall, rgba16f, read by the water program as view 7 (fragment) and view 11 (vertex).
//
// A GPU that cannot do it (no compute shaders, no storage image of rgba16f, a driver that refuses the programs) never makes a tile and the water
// is drawn as without this feature, the same pixels. support() says why.
#pragma once

#include <cstdint>
#include <string>

#include "ocean_fft.h"
#include "render_internal.h"

namespace fa::render {

class OceanFft {
public:
    OceanFft() = default;
    OceanFft(const OceanFft&) = delete;
    OceanFft& operator=(const OceanFft&) = delete;

    // The device can run the FFT (compute shaders AND a storage image of rgba16f that a compute shader writes and a fragment shader samples: a
    // backend with compute but no such image, as some GLES 3.1 drivers, answers false) and nothing switched it off (set_disabled). Cheap: it makes nothing
    // (the answer of the device is kept), so a frame without an ocean pays nothing for asking.
    bool available(Gpu& gpu);
    // The tile of `n` texels a side exists (the programs and their pipelines are made on the first call, the buffer and the image when `n`
    // changes). False (nothing else changes, and the FFT stays off for good: available() answers false from then on) when available() is false
    // or the driver refuses a program, a pipeline, the buffer or the image: the caller then clears the ocean rows of its frame, so a refusal is
    // known before the plan uses the tile.
    bool prepare(Gpu& gpu, int n);
    // Called once per frame, before the next one is planned: `asked` = the frame that ended prepared a tile (an ocean was in view), `wanted` =
    // the quality tier asks for a tile at all (ocean_fft_size > 0). The tile (up to 3 MB: image and buffer) is freed when the tier asks for none,
    // and after kIdleFrames frames in which no ocean asked; the programs stay, the next ocean makes the tile again.
    void end_frame(Gpu& gpu, bool asked, bool wanted);
    static constexpr int kIdleFrames = 120;
    // Records the two compute passes into `list`: the tile at `seconds` (the water clock) for the spectrum. The caller made sure of prepare().
    void record(Gpu& gpu, gpu::CommandList& list, const OceanFftSpectrum& spectrum, double seconds, float scale);
    // The sampled view of the tile (invalid until it exists).
    gpu::View view() const { return view_; }
    int size() const { return n_; }
    // Frees everything the GPU holds (the shaders, the pipelines, the buffer and the image).
    void release(Gpu& gpu);

    // Why there is no tile ("" while there is, or while nobody asked).
    const std::string& why() const { return why_; }
    // A test hook: the feature behaves as on a GPU without compute shaders (prepare() answers false).
    void set_disabled(bool off) { disabled_ = off; }
    bool disabled() const { return disabled_; }
    // The frames the passes were recorded for, and the last size.
    std::uint64_t runs() const { return runs_; }

private:
    bool make_shaders(Gpu& gpu);
    bool make_tile(Gpu& gpu, int n);
    void free_tile(Gpu& gpu);

    int support_ = 0;  // 0 not asked, 1 yes, -1 no (for good: the device does not change)
    std::string why_;
    bool disabled_ = false;
    gpu::Shader rows_{}, cols_{};
    int idleFrames_ = 0;  // frames in a row that no ocean asked for the tile
    int n_ = 0;
    gpu::Buffer buffer_{};
    gpu::View bufferView_{};
    gpu::Image image_{};
    gpu::View storageView_{}, view_{};
    std::uint64_t runs_ = 0;
};

}  // namespace fa::render
