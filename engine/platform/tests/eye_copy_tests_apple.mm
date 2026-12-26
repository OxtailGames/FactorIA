// The copy of the engine's eye pictures into a system compositor's textures (src/xr/eye_copy_apple.mm; visionOS's
// Compositor Services, which this Mac stands for with textures of the same formats): colour, alpha and depth read back.
#import <Metal/Metal.h>

#include <doctest.h>

#include <array>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "xr/eye_copy.h"

using namespace fa;
namespace eye_copy = fa::xr::eye_copy;

namespace {

constexpr int kSide = 8;
constexpr float kEngineNear = 0.1f, kEngineFar = 100.0f;
constexpr float kNear = 0.25f, kFar = 50.0f;  // the compositor's own range
constexpr float kDrawn = 0.9f;                // the engine's depth of what the left half shows

// The picture of one eye, RGBA8 as the engine keeps it: a grey or a red, lighter in the top half. Its alpha is 0, which
// an opaque material may leave behind.
std::array<u8, 4> pixel_of(int eye, int y) {
    const u8 v = y < kSide / 2 ? 188 : 100;
    return eye == 0 ? std::array<u8, 4>{v, v, v, 0} : std::array<u8, 4>{v, 0, 0, 0};
}

id<MTLTexture> source(id<MTLDevice> device, MTLPixelFormat format, const void* bytes) {
    MTLTextureDescriptor* d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:format
                                                                                width:kSide
                                                                               height:kSide
                                                                            mipmapped:NO];
    d.storageMode = MTLStorageModeShared;
    d.usage = MTLTextureUsageShaderRead;
    id<MTLTexture> texture = [device newTextureWithDescriptor:d];
    [texture replaceRegion:MTLRegionMake2D(0, 0, kSide, kSide) mipmapLevel:0 withBytes:bytes bytesPerRow:kSide * 4];
    return texture;
}

id<MTLTexture> target(id<MTLDevice> device, MTLPixelFormat format, int slices) {
    MTLTextureDescriptor* d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:format
                                                                                width:kSide
                                                                               height:kSide
                                                                            mipmapped:NO];
    if (slices > 1) {
        d.textureType = MTLTextureType2DArray;
        d.arrayLength = static_cast<NSUInteger>(slices);
    }
    d.storageMode = MTLStorageModePrivate;
    d.usage = MTLTextureUsageRenderTarget;
    return [device newTextureWithDescriptor:d];
}

struct Read {
    std::vector<u8> color;     // BGRA8
    std::vector<float> depth;  // reverse-Z
};

struct Case {
    bool layered = false, mixed = false, depth = true, picture = true;
    bool covered = false;  // the alpha is the coverage: 255 in the top left, 128 under it, 0 where nothing is drawn
};

std::array<Read, 2> run(id<MTLDevice> device, id<MTLCommandQueue> queue, eye_copy::Copier& copier, const Case& c) {
    std::array<id<MTLTexture>, 2> pictures{}, depths{};
    for (int eye = 0; eye < 2; ++eye) {
        std::vector<u8> rgba;
        std::vector<float> d;
        for (int y = 0; y < kSide; ++y)
            for (int x = 0; x < kSide; ++x) {
                std::array<u8, 4> p = pixel_of(eye, y);
                if (c.covered) {
                    const int a = x >= kSide / 2 ? 0 : y < kSide / 2 ? 255 : 128;
                    for (int i = 0; i < 3; ++i) p[static_cast<std::size_t>(i)] = static_cast<u8>(p[i] * a / 255);
                    p[3] = static_cast<u8>(a);
                }
                rgba.insert(rgba.end(), p.begin(), p.end());
                d.push_back(x < kSide / 2 ? kDrawn : 1.0f);  // the right half: nothing drawn
            }
        pictures[static_cast<std::size_t>(eye)] = source(device, MTLPixelFormatRGBA8Unorm, rgba.data());
        depths[static_cast<std::size_t>(eye)] = source(device, MTLPixelFormatR32Float, d.data());
    }

    std::array<id<MTLTexture>, 2> color{}, depth{};
    eye_copy::Targets targets;
    targets.nearZ = kNear;
    targets.farZ = kFar;
    targets.mixed = c.mixed;
    for (u32 i = 0; i < (c.layered ? 1u : 2u); ++i) {
        color[i] = target(device, MTLPixelFormatBGRA8Unorm_sRGB, c.layered ? 2 : 1);
        depth[i] = target(device, MTLPixelFormatDepth32Float, c.layered ? 2 : 1);
        targets.color[i] = (__bridge void*)color[i];
        targets.depth[i] = (__bridge void*)depth[i];
    }
    for (u32 i = 0; i < 2; ++i)
        targets.views[i] = {c.layered ? 0u : i, c.layered ? i : 0u, 0.0, 0.0, double(kSide), double(kSide)};

    xr::EyeImages images;
    for (std::size_t i = 0; i < 2; ++i) {
        if (c.picture) images.color[i] = (__bridge const void*)pictures[i];
        if (c.picture && c.depth) images.depth[i] = (__bridge const void*)depths[i];
    }
    images.covered = c.covered;
    images.nearZ = kEngineNear;
    images.farZ = kEngineFar;

    id<MTLCommandBuffer> commands = [queue commandBuffer];
    std::string error;
    const bool encoded = copier.encode((__bridge void*)commands, targets, images, error);
    CHECK_MESSAGE(encoded, error);

    const NSUInteger row = kSide * 4, size = row * kSide;
    std::array<id<MTLBuffer>, 2> colorBytes{}, depthBytes{};
    id<MTLBlitCommandEncoder> blit = [commands blitCommandEncoder];
    for (std::size_t i = 0; i < 2; ++i) {
        const std::size_t texture = c.layered ? 0 : i;
        const NSUInteger slice = c.layered ? i : 0;
        colorBytes[i] = [device newBufferWithLength:size options:MTLResourceStorageModeShared];
        depthBytes[i] = [device newBufferWithLength:size options:MTLResourceStorageModeShared];
        for (int part = 0; part < 2; ++part)
            [blit copyFromTexture:part == 0 ? color[texture] : depth[texture]
                             sourceSlice:slice
                             sourceLevel:0
                            sourceOrigin:MTLOriginMake(0, 0, 0)
                              sourceSize:MTLSizeMake(kSide, kSide, 1)
                                toBuffer:part == 0 ? colorBytes[i] : depthBytes[i]
                       destinationOffset:0
                  destinationBytesPerRow:row
                destinationBytesPerImage:size];
    }
    [blit endEncoding];
    [commands commit];
    [commands waitUntilCompleted];
    REQUIRE(commands.status == MTLCommandBufferStatusCompleted);

    std::array<Read, 2> out;
    for (std::size_t i = 0; i < 2; ++i) {
        const u8* bytes = static_cast<const u8*>(colorBytes[i].contents);
        out[i].color.assign(bytes, bytes + size);
        out[i].depth.resize(kSide * kSide);
        std::memcpy(out[i].depth.data(), depthBytes[i].contents, size);
    }
    return out;
}

// The compositor's reverse-Z value of a point `distance` metres away.
float reverse_z(float distance) { return kNear * (kFar - distance) / (distance * (kFar - kNear)); }

}  // namespace

TEST_CASE("eye copy: colour, the room's alpha and the compositor's depth, in slices and in textures of their own") {
    @autoreleasepool {
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) {
            MESSAGE("no Metal device: the copy of the eyes is not checked");
            return;
        }
        id<MTLCommandQueue> queue = [device newCommandQueue];
        eye_copy::Copier copier((__bridge void*)device);
        const float drawn = reverse_z(kEngineNear * kEngineFar / (kEngineFar - kDrawn * (kEngineFar - kEngineNear)));
        const float flat = reverse_z(eye_copy::kFlatDistance);

        for (int bits = 0; bits < 16; ++bits) {
            const Case c{(bits & 1) != 0, (bits & 2) != 0, (bits & 4) == 0, (bits & 8) == 0};
            CAPTURE(c.layered);
            CAPTURE(c.mixed);
            CAPTURE(c.depth);
            CAPTURE(c.picture);
            const std::array<Read, 2> eyes = run(device, queue, copier, c);
            for (int eye = 0; eye < 2; ++eye) {
                CAPTURE(eye);
                for (const int y : {1, kSide - 2})
                    for (const int x : {1, kSide - 2}) {
                        CAPTURE(x);
                        CAPTURE(y);
                        const std::size_t at = static_cast<std::size_t>(y * kSide + x);
                        const u8* bgra = &eyes[static_cast<std::size_t>(eye)].color[at * 4];
                        const float z = eyes[static_cast<std::size_t>(eye)].depth[at];
                        const bool nothing = x >= kSide / 2;  // where the engine drew nothing
                        const bool room = c.mixed && !c.picture;
                        const bool black = room || !c.picture;
                        const std::array<u8, 4> p = pixel_of(eye, y);
                        // The picture's display values come back the same through linear light and the sRGB target.
                        CHECK(std::abs(int(bgra[2]) - (black ? 0 : int(p[0]))) <= 1);
                        CHECK(std::abs(int(bgra[1]) - (black ? 0 : int(p[1]))) <= 1);
                        CHECK(std::abs(int(bgra[0]) - (black ? 0 : int(p[2]))) <= 1);
                        CHECK(int(bgra[3]) == (room ? 0 : 255));
                        const float far = c.mixed ? 1e-5f : 0.0f;
                        const float expected = !c.picture ? 0.0f : !c.depth ? flat : nothing ? far : drawn;
                        CHECK(z == doctest::Approx(expected).epsilon(0.001));
                    }
            }
        }
    }
}

TEST_CASE("eye copy: in a mixed immersion a covered picture's alpha is what it covers of the room") {
    @autoreleasepool {
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) return;
        id<MTLCommandQueue> queue = [device newCommandQueue];
        eye_copy::Copier copier((__bridge void*)device);
        for (const bool depth : {true, false}) {
            CAPTURE(depth);
            Case c;
            c.mixed = c.covered = true;
            c.depth = depth;
            const std::array<Read, 2> eyes = run(device, queue, copier, c);
            const Read& left = eyes[0];
            const std::size_t solid = 1 * kSide + 1, half = (kSide - 2) * kSide + 1, none = 1 * kSide + kSide - 2;
            CHECK(int(left.color[solid * 4 + 3]) == 255);
            CHECK(std::abs(int(left.color[solid * 4 + 2]) - 188) <= 1);
            // Half covered: the display value under the coverage is made linear, then covered again.
            CHECK(std::abs(int(left.color[half * 4 + 3]) - 128) <= 1);
            const double under = (50.0 * 255.0 / 128.0) / 255.0;
            const double covered = std::pow((under + 0.055) / 1.055, 2.4) * 128.0 / 255.0;
            const double stored = 1.055 * std::pow(covered, 1.0 / 2.4) - 0.055;  // the sRGB target
            CHECK(std::abs(int(left.color[half * 4 + 2]) - int(std::lround(stored * 255.0))) <= 2);
            for (int i = 0; i < 4; ++i) CHECK(int(left.color[none * 4 + static_cast<std::size_t>(i)]) == 0);
            CHECK(left.depth[none] == 0.0f);
            CHECK(left.depth[solid] > 0.0f);
        }
        // A space that is not mixed has no room to show: the alpha is not read.
        Case c;
        c.covered = true;
        const std::array<Read, 2> eyes = run(device, queue, copier, c);
        CHECK(int(eyes[0].color[(kSide - 2) * kSide * 4 + 4 + 3]) == 255);
    }
}
