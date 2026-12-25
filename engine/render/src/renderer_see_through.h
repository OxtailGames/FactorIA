// Seeing the real world through the eyes' pictures (M124; docs/design/XR.md, "Seeing through"): the alpha of the scene
// is how much it covers of the real world. Everything here is made the first time a frame sees through, so a game that
// never does pays nothing and keeps every shader and pipeline it has.
#pragma once

#include <array>
#include <vector>

#include "render_internal.h"

#include "fa/render/renderer.h"

namespace fa::render {

// The values of one RealSurface's draw.
struct SeeThroughSurface {
    Mat4 model;
    Mat4 viewProj;
    float shadows = -1.0f;  // below 0: a hole; else how dark a full shadow is
    Vec3 toSun{0, 1, 0};
    bool sun = false;
};

// The sun's shadows of the job, which a shadows surface reads: the block and the atlas of the mesh shaders.
struct SeeThroughShadows {
    const void* block = nullptr;
    std::size_t bytes = 0;
    gpu::View atlas;
    Vec3 toSun{0, 1, 0};
    bool sun = false;
};

// The values of one eye's test against the measured depth of the surroundings (real_depth::Picture).
struct SeeThroughDepth {
    std::shared_ptr<const real_depth::Picture> picture;
    int view = 0;                // which of the picture's two views, the eye's own
    Mat4 depthFromEye;           // from the eye's space to the depth camera's, both in world units
    Vec4 eyeRays, depthRays;     // the tangents of left, right, up, down
    float projZ = 0, projW = 0;  // the eye's projection: clip z = projZ * z + projW
    bool zeroToOne = false;
    float scale = 1.0f;  // world units per measured metre
};

class SeeThroughFx {
public:
    enum class Prog { Alpha, Surface, Compose, Real, Depth, Unpack, Count };

    // False when the program does not compile on this graphics backend (said once).
    bool ready(gpu::Device& device, Prog prog);
    // Alpha 1 wherever the pass's depth says something was drawn (the colour is kept).
    void cover(Gpu& gpu, const TargetFormat& format);
    // One part of a RealSurface's mesh, over what the mesh drew. `shadow` is the job's sun shadow block and atlas.
    void surface(Gpu& gpu, const TargetFormat& format, const SubMesh& part, bool mirrored, const SeeThroughSurface& s,
                 const void* shadowBlock, std::size_t shadowBytes, gpu::View shadowAtlas);

    // Turns a headset's own depth image into the pictures depth() reads (once per frame, outside any pass). The draws
    // it made (0: nothing to turn, or it was done).
    int unpack(Gpu& gpu, const real_depth::Picture& picture);
    // Lowers the colour and coverage of what the pass drew where the surroundings are nearer, and writes their depth.
    // The draws it made (0: nothing to draw with).
    int depth(Gpu& gpu, const TargetFormat& format, const SeeThroughDepth& d);
    // The image that keeps the scene's alpha of an eye, before the effects. Invalid when it cannot be made.
    Target* coverage(gpu::Device& device, int eye, int width, int height);
    Target* coverage(int eye) { return &coverage_[std::size_t(eye)]; }
    // An eye's picture in `dst`: the colour of `color` (linear light with `linear`) premultiplied by `cover`'s alpha.
    void compose(Gpu& gpu, Target& dst, gpu::View color, gpu::View cover, bool linear);
    // `eye` (premultiplied display values) into an sRGB image, which encodes what is written to it.
    void decode(Gpu& gpu, Target& dst, gpu::View eye);
    // The window's picture: the part `region` of `eye` over what stands for the real world (`picture` for
    // RealWorld::Picture).
    void real(Gpu& gpu, Target& dst, gpu::View eye, gpu::View picture, const SeeThrough& see, const Vec4& region);
    void free_targets(gpu::Device& device);

private:
    struct Entry {
        Prog prog;
        TargetFormat format;
        int variant;
        gpu::Pipeline pipeline;
    };
    gpu::Pipeline pipeline(gpu::Device& device, Prog prog, const TargetFormat& format, int variant);
    void compose_pass(Gpu& gpu, Target& dst, gpu::View color, gpu::View cover, bool linear, bool decodeEye);

    std::array<gpu::Shader, int(Prog::Count)> shaders_{};
    std::array<int, int(Prog::Count)> state_{};  // 0 not tried, 1 ready, -1 failed
    std::vector<Entry> pipelines_;
    std::array<Target, 2> coverage_{};
    // Each view's picture as an image, written in every frame that draws it.
    struct DepthImage {
        gpu::Image image;
        gpu::View view;
        int width = 0, height = 0;
        std::uint64_t writtenFrame = 0;
    };
    std::array<DepthImage, 2> depthImages_{};
    // The same of a headset's own image, drawn by unpack(): which picture it holds and in which frame it was drawn.
    std::array<Target, 2> unpacked_{};
    std::uint64_t unpackedSerial_ = 0, unpackedFrame_ = 0;
    gpu::View depth_image(Gpu& gpu, const real_depth::Picture& picture, int view);
};

}  // namespace fa::render
