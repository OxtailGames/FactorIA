// Painting on the surface of a 3D model: the pure kernel, without files and without commands (docs/modeling/MODELING_EDITING.md,
// "Painting"). A PaintCanvas is prepared once for a mesh and an atlas size and can be kept between strokes: a stroke or a fill
// gives the texels of the atlas it covers and how much, and paint_apply puts that on a layer picture. Deterministic: the same
// mesh, stroke and picture give the same bytes on every platform.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"

namespace fa {

// What a stroke paints. Base and emission are colours; roughness, metal and height are grey values from 0 to 1.
enum class PaintChannel : std::uint8_t { Base, Roughness, Metal, Height, Emission };

inline constexpr std::array<PaintChannel, 5> kPaintChannels = {
    PaintChannel::Base, PaintChannel::Roughness, PaintChannel::Metal, PaintChannel::Height, PaintChannel::Emission};

const char* paint_channel_name(PaintChannel channel);  // "base", "roughness", "metal", "height", "emission"
std::optional<PaintChannel> parse_paint_channel(std::string_view name);
bool paint_channel_is_grey(PaintChannel channel);  // roughness, metal, height

inline constexpr int kPaintMaxPoints = 4096;       // points of one stroke
inline constexpr int kPaintMaxLayers = 32;         // painted layers of one texture
inline constexpr float kPaintMaxRadius = 1000.0f;  // metres
inline constexpr float kPaintMaxCoordinate = 1.0e6f;
// Texel tests (texels of a triangle times the parts of the stroke that reach it) one stroke may cost. A deterministic count: a
// stroke over it is refused, on every machine alike.
inline constexpr std::int64_t kPaintMaxWork = 2'000'000'000;
// (triangle, part of the stroke) pairs one stroke may hold at once; a stroke over it is refused too.
inline constexpr std::size_t kPaintMaxPairs = std::size_t(1) << 23;

// A picture projected on a plane, with the frame of a decal (ModelDecalSpec): `normal` is the way the surface it sits on faces,
// `size` is in metres, `rotation` in degrees around the normal, `depth` how far from the plane it reaches each way (0: the
// smaller side), and surfaces turned more than `maxAngle` degrees away from `normal` are left alone.
struct PaintStencil {
    Image image;
    Vec3 position{};
    Vec3 normal{0, 0, 1};
    Vec2 size{1, 1};
    float rotation = 0;
    float depth = 0;
    float maxAngle = 75;
};

// Where paint may land. Both empty: everywhere.
struct PaintMask {
    std::vector<std::string> parts;  // names of parts of the model
    Json faces;                      // a face selection query (model.select); null: every face
};

struct PaintStroke {
    // The polyline in the model's space (the space of its document, before a gameReady origin). One point is a dot. Empty only
    // with a stencil: the whole projection is painted.
    std::vector<Vec3> points;
    // Empty, or the surface normal at each point (from a caller that cast a ray); else the nearest surface within `radius` gives
    // it. A texel that faces more than `maxAngle` degrees away from it is left alone (the back of a thin wall).
    std::vector<Vec3> normals;
    float radius = 0.05f;   // metres
    float hardness = 0.5f;  // 0 to 1: the part of the radius that is painted in full
    float maxAngle = 100;
    bool mirrorX = false, mirrorY = false, mirrorZ = false;  // across the planes x = 0, y = 0, z = 0 of the model
    std::optional<PaintStencil> stencil;                     // the mirrored strokes reveal its mirror image
    PaintMask mask;
};

struct PaintRect {
    int x = 0, y = 0, width = 0, height = 0;
    bool empty() const { return width <= 0 || height <= 0; }
};

// The texels of a size x size atlas a stroke or a fill reaches, bleed included.
struct PaintCoverage {
    int size = 0;
    PaintRect rect;                                   // the smallest rectangle that holds every texel below
    std::vector<std::uint32_t> texels;                // ascending, y * size + x
    std::vector<float> amount;                        // one per texel, above 0 and at most 1
    std::vector<std::array<std::uint8_t, 4>> colors;  // with a stencil: its colour at each texel (alpha is in `amount`)
    std::size_t surface = 0;                          // how many of the texels lie on the surface (not bleed)
    // What a stroke cost, against kPaintMaxWork and kPaintMaxPairs (0 for a fill). Both add up over the segments of a
    // polyline, so a tool that sends it segment by segment knows when to stop taking points.
    std::int64_t work = 0;
    std::size_t pairs = 0;
};

struct PaintHit {
    Vec3 point{};
    Vec3 normal{};
    int triangle = -1;  // index of the mesh: indices[3 * triangle ...]
    std::string part;
    float distance = 0;  // along the ray
};

// Everything a stroke needs from the mesh: the surface point of every texel, the triangles in a tree. Preparing it takes much
// longer than a stroke, so a brush prepares it once per mesh and atlas size.
class PaintCanvas {
public:
    // `mesh` needs uvs in an atlas; size and bleed have the limits of model_texel_map. The mesh is copied.
    static Result<PaintCanvas> prepare(const MeshData& mesh, int size, int bleed);

    PaintCanvas(PaintCanvas&&) noexcept;
    PaintCanvas& operator=(PaintCanvas&&) noexcept;
    ~PaintCanvas();

    int size() const;
    const std::vector<std::string>& parts() const;  // the names a mask may use, sorted
    Result<PaintCoverage> stroke(const PaintStroke& stroke) const;
    Result<PaintCoverage> fill(const PaintMask& mask) const;
    // The nearest surface a ray from `origin` towards `direction` meets, in model space: where a brush touches the model.
    std::optional<PaintHit> raycast(Vec3 origin, Vec3 direction) const;

private:
    struct Data;
    explicit PaintCanvas(std::unique_ptr<Data> data);
    std::unique_ptr<Data> d_;
};

struct PaintValue {
    Vec4 color{1, 1, 1, 1};  // a grey channel: (v, v, v, 1). With a stencil it tints the stencil's colours.
    float opacity = 1;
    bool erase = false;  // takes paint away from the layer instead
    bool grey = false;   // the stencil's colours are turned to grey before the tint
};

// Puts `value` on the layer picture where `coverage` says (source over, straight alpha) and returns the rectangle of the pixels
// that changed (empty when none did). The picture must be coverage.size square.
Result<PaintRect> paint_apply(Image& layer, const PaintCoverage& coverage, const PaintValue& value);

}  // namespace fa
