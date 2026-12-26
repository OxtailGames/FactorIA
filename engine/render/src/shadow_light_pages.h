// The virtual shadow maps of spot, point and area lights (docs/rendering/RENDERING_VIRTUAL_SHADOWS.md): the parts that need no
// GPU. A light has one face (a spot) or six (a point or area light, the faces of cube_face_basis). Every face is a perspective
// picture of up to kShadowFacePages x kShadowFacePages pages (4096 texels a side) with kShadowFaceMips levels, the coarsest one
// page for the whole face. The pages live in the pool of the sun's (ShadowPageKey: light = a number that stays with the light,
// face, level = the mip, x, y). A face's coordinates are (u, v) in 0..1, u to the right of the face and v up.
#pragma once

#include <array>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/math.h"
#include "shadow_pages.h"

namespace fa::render {

inline constexpr int kShadowFacePages = 32;        // pages per side of a face at mip 0
inline constexpr int kShadowFaceMips = 6;          // 32, 16, 8, 4, 2, 1 pages a side
inline constexpr int kShadowFaceEntries = 1365;    // pages of a face's whole pyramid
inline constexpr int kShadowLightMarkWords = 256;  // one bit per page of six pyramids (8190 bits)
inline constexpr int kShadowPagedLights = 256;     // lights with pages per camera, most important first
inline constexpr int kShadowLightsPerPixel = 8;    // lights of a pixel that ask for finer pages than the coarsest
// How far over a face's edge its pages reach, in uv: the guard of the coarsest level (4 texels of 128).
inline constexpr float kShadowFaceGuard = float(kShadowPageGuard) / float(kShadowPageTexels);

// One face of a light in local coordinates.
struct LightFace {
    Vec3 position{0, 0, 0};
    Vec3 right{1, 0, 0}, up{0, 1, 0}, forward{0, 0, -1};
    float tanHalf = 1.0f;  // of the face's half angle: 1 for a cube face
    float nearPlane = 0.05f, farPlane = 1.0f;
};
// spotAngle is the cone's half angle in degrees and counts only when `cube` is false.
LightFace light_face(Vec3 position, Vec3 direction, float range, float spotAngle, bool cube, int face);

// Pages per side of a face at `mip` (0..5; 0 for mip 6).
int face_pages(int mip);
// Entries before `mip` (from..6) in the pyramid that starts at mip `from` (0..5) and ends at the coarsest one.
int face_level_offset(int from, int mip);
// The mip whose texels are no larger than `footprint` metres (a pixel's width at the receiver) at `distance` metres along the
// face's axis, plus `bias` levels, in finest..5.
int light_page_mip(float footprint, float distance, float tanHalf, float bias, int finest);
// The finest mip a light with Light.shadowResolution `resolution` draws: its face is no smaller than that and less than twice it
// (0 = no limit, the face's 4096).
int finest_mip_for_resolution(int resolution);

// A part of a face, in uv; it can reach kShadowFaceGuard over the edges.
struct FaceRect {
    float u0 = 0, v0 = 0, u1 = 0, v1 = 0;
};
// Where the world box falls on the face, seen from the light (guard included). False: it is in no page of the face, or past the
// light's range. A box that reaches behind the near plane gives the whole face.
bool face_box_rect(const LightFace& face, Vec3 bmin, Vec3 bmax, FaceRect& out);
// Whether the pyramid of the face, out to the range, can be seen by a camera with this view-projection (conservative).
bool face_in_view(const LightFace& face, const Mat4& viewProj);

// The cells of a face's finest grid (32 x 32) something touches, one bit each.
struct FaceMask {
    std::array<std::uint32_t, kShadowFacePages> rows{};
    void add(const FaceRect& rect);
    void all() { rows.fill(~std::uint32_t(0)); }
    bool any() const;
    // Whether the page (mip, x, y), its guard included, has a touched cell.
    bool touches(int mip, int x, int y) const;
};
// Marks dirty the resident pages of one light (and view) that the masks of its faces touch. Returns how many turned dirty.
int dirty_light_pages(ShadowPagePool& pool, std::uint32_t light, std::uint32_t view,
                      const std::array<FaceMask, 6>& masks);

// The matrix a rectangle of a face's pages is drawn with (local position -> clip space), its guard included, with the depth of
// the atlas tiles (perspective, near..far of the face).
Mat4 light_page_matrix(const LightFace& face, const PageRect& rect, bool zeroToOne, bool isGl);
// The rectangle's part of the face, guard included: what light_page_matrix covers.
FaceRect light_rect_uv(const PageRect& rect);

// The pages a light's mark words ask for, appended to `out`: bit = face * kShadowFaceEntries + face_level_offset(0, mip) +
// y * face_pages(mip) + x.
void decode_light_marks(std::span<const std::uint32_t> words, std::uint32_t light, std::uint32_t view,
                        std::vector<ShadowPageKey>& out);

// What the picture of a light's pages depends on. The position is absolute (World::origin() + local).
struct ShadowLightShape {
    DVec3 position;
    Vec3 direction{0, 0, -1};
    float range = 1.0f;
    float spotAngle = 0.0f;
    bool cube = true;
};
enum class LightChange {
    None,    // the pages stay (colour and intensity are not part of the shape)
    Redraw,  // draw them again; the old picture is still close enough to read until then
    Jump,    // the old picture says nothing about the new place: it must not be read
};
LightChange light_change(const ShadowLightShape& drawn, const ShadowLightShape& now);

// One drawn page of a face, for its table: `value` is what the shader reads (slot + 1, the level << 14, ...).
struct FacePage {
    std::uint8_t mip = 0;
    int x = 0, y = 0;
    float value = 0;
};
// Appends the pyramid of a face that has these pages to `out`, padded to whole texels (4 floats): per level from the finest one
// with a page up to the coarsest, a grid with the drawn page of that place at that level or else at the nearest coarser one
// (0 = none). Returns the finest level, -1 (and nothing appended) without a page.
int pack_face_table(std::span<const FacePage> pages, std::vector<float>& out);

// The order pages are asked for, so that a full pool leaves out the least important: the sun's coarse levels (>= `coarsest`),
// then the coarsest page of every light's face, then the rest by rank (0 = the sun, then the lights most important first) and
// coarser first.
bool request_before(const ShadowPageKey& a, int rankA, const ShadowPageKey& b, int rankB, int coarsest);

}  // namespace fa::render
