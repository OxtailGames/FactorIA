// Where the cameras of a world are and what they see: the view and projection matrices, the viewport, the visible rectangle, and
// the questions a script or the UI asks of them (camera.worldToScreen, camera.screenToWorld, camera.at, input.mouse.world, a
// world-space Interactable). The maths lives here, not in the renderer, so a run with no renderer (--no-graphics, no GPU) answers
// exactly like one that draws: the renderer (fa_render) builds its CameraInfo on CameraGeometry, and the runtime keeps a CameraSet
// of its own when there is no renderer. Parallax layers follow the same camera (update_parallax), so their offset is part of the
// simulation too, not of drawing.
#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/world.h"

namespace fa {

// What a camera is drawn into.
struct CameraTarget {
    int width = 1280,
        height = 720;  // the logical (design) size of the target in pixels: what layouts and pointers count in
    int designWidth = 1280, designHeight = 720;  // the project's design resolution
    bool expand = false;  // ScaleMode::Expand: the design height (or width) stays, the other axis grows with the aspect
    bool zeroToOne =
        false;  // the depth range of proj / viewProj / invViewProj, for DRAWING: the backend's (D3D, Metal)
};

// One camera as the renderer draws it. Entity-less when the world has no camera (the default camera, centred on the origin).
struct CameraGeometry {
    Entity entity = kNullEntity;  // the Camera entity (null for the default camera of a world without one)
    int depth = 0;                // Camera.depth
    // Camera.viewport after sanitizing: [x, y, w, h] as fractions of the target, top-left origin, +Y down. proj maps the
    // view onto THIS rectangle (its aspect is the rectangle's), so ndc -1..1 is the viewport, not the whole target.
    Rect viewport{0, 0, 1, 1};
    bool fullViewport() const {
        return viewport.x == 0.0f && viewport.y == 0.0f && viewport.w == 1.0f && viewport.h == 1.0f;
    }
    Mat4 view, proj, viewProj, invViewProj;  // for drawing: the depth range of CameraTarget::zeroToOne
    // What the GPU draws with: proj / viewProj with the sub-pixel jitter of the temporal antialiasing on top (M76, fa/scene/jitter.h).
    // Equal to proj / viewProj until apply_jitter() runs; culling, the Hi-Z pyramid, the previous-frame matrices and the motion
    // vectors keep using the unjittered proj / viewProj above.
    Mat4 drawProj, drawViewProj;
    // The inverse of drawViewProj: the clip position of a pixel of the DRAWN image back to the world. What a full-screen pass that draws
    // the sky or a panorama needs to agree with the jittered meshes; everything that asks where a pixel is in the world (the
    // reprojections of the post passes, the picking) uses the unjittered invViewProj.
    Mat4 drawInvViewProj;
    Vec2 jitterPx{0, 0};   // the jitter applied, in render pixels (x right, y down); 0 when not jittered
    Vec2 jitterNdc{0, 0};  // the same as an offset of clip x / w and y / w
    // The same matrices with the OpenGL depth range (-1..1) whatever the backend, which the queries below use: an answer does not
    // depend on the graphics API (nor on whether there is one).
    Mat4 queryViewProj, queryInvViewProj;
    Vec3 position{0, 0, 0};
    bool perspective = false;
    bool fromEntity = false;
    float fov = 60.0f;
    float halfH = 360.0f, halfW = 640.0f;  // orthographic half extents (world units)
    float pixelsPerUnit = 1.0f;            // ortho: target pixels per world unit
    Rect visible{};                        // orthographic view rectangle in world units
    Vec3 right{1, 0, 0}, up{0, 1, 0}, forward{0, 0, -1};
    // The perspective lens's near and far planes after sanitizing (what `proj` was made with); an orthographic camera's depth range
    // (-1000..1000). The vendor upscalers (M78) are told them.
    float nearPlane = 0.1f, farPlane = 1000.0f;

    // Jitters the DRAWN projection by `pixels` render pixels (x right, y down) of an image `viewWidthPx` x `viewHeightPx` pixels big:
    // drawProj and drawViewProj move, nothing else does (proj, viewProj, invViewProj and the query matrices stay as they are).
    // A call replaces the previous jitter, it does not add to it; {0, 0} gives the unjittered matrices again.
    void apply_jitter(Vec2 pixels, float viewWidthPx, float viewHeightPx);

    // `target` is the size of the target in pixels (CameraTarget::width/height).
    Vec2 world_to_screen(Vec3 p, Vec2 target) const;
    // False for a point of a perspective camera that is not in front of it (at or behind the near plane): world_to_screen of such a
    // point is mirrored, not a place on the screen. An orthographic camera has no behind: true.
    bool in_front(Vec3 p) const;
    void screen_ray(Vec2 screen, Vec2 target, Vec3& origin, Vec3& dir) const;
    Vec3 screen_to_world(Vec2 screen, Vec2 target, float planeDepth) const;
};

// The viewport a camera is drawn with: a valid Camera.viewport as it is, an invalid one (a script can set any value live; the scene
// loader refuses it in a file) clamped into the screen, or the whole screen when it has no size. Logs the problem once (`warned`
// remembers the last one).
Rect sanitize_camera_viewport(const Rect& viewport, std::string& warned);

// The lens to build the geometry with instead of the Camera component's (the editor's own view, fa/render/view_camera.h). With
// one the camera fills the whole target whatever the component says, and `camera` may be null.
struct CameraLens {
    bool orthographic = true;
    float fov = 60.0f;          // perspective: vertical degrees
    float halfHeight = 360.0f;  // orthographic: half of the visible height in world units (> 0)
    float nearPlane = 0.1f;     // perspective
    float farPlane = 1000.0f;   // perspective: the far plane; orthographic: drawn from -farPlane to +farPlane
};

// The geometry of `camera` (a Camera entity; null = the default camera), seen into `target`. `viewSize` (pixels): the camera fills an
// image of that size whatever its viewport says (a CameraView / render target); `renderTarget` then also skips the Expand growth.
// `blended`: the view is built from the render-interpolated pose of the camera (what is DRAWN); false = the real pose, which
// scripts, picking and UI hit tests use (fa/scene/interpolation.h).
// `warnedViewport` is the caller's "bad viewport already logged" memory. `place`: the camera's world matrix to use
// instead of the entity's (a headset's head, whose pose is taken per frame and never written to the World). `lens`: see
// CameraLens.
CameraGeometry camera_geometry(World& world, Entity camera, const CameraTarget& target, std::string& warnedViewport,
                               const Vec2* viewSize = nullptr, bool renderTarget = false, bool blended = true,
                               const Mat4* place = nullptr, const CameraLens* lens = nullptr);

// Picks, for a query, among `cameras` (the ones a frame draws, in draw order): `camera` when it is one of them; else (a
// `screenPoint` given, in target pixels) the topmost whose viewport contains the point; else the first. Null when `cameras` is empty.
template <class C>
const C* pick_camera(const std::vector<C>& cameras, Entity camera, const Vec2* screenPoint, Vec2 target) {
    if (cameras.empty()) return nullptr;
    if (camera)
        for (const C& c : cameras)
            if (c.entity == camera) return &c;
    if (screenPoint && cameras.size() > 1 && target.x > 0 && target.y > 0) {
        const float nx = screenPoint->x / target.x, ny = screenPoint->y / target.y;
        for (std::size_t i = cameras.size(); i-- > 0;) {
            const Rect& v = cameras[i].viewport;
            if (nx >= v.x && nx < v.x + v.w && ny >= v.y && ny < v.y + v.h) return &cameras[i];
        }
    }
    return &cameras.front();
}

// The cameras of a run with no renderer, answering like Renderer's (world_to_screen, screen_to_world, screen_ray, camera_at,
// cameras). Like the renderer's it is a snapshot: refresh() once per frame, at the end of the frame (Engine::render), so a script
// reading input.mouse.world during a frame sees the cameras as that frame began, with or without a renderer. Empty until the
// first refresh (the queries then use the default camera's identity matrices, as the renderer's do).
class CameraSet {
public:
    void refresh(World& world, const CameraTarget& size);
    const std::vector<CameraGeometry>& all() const { return cameras_; }
    Vec2 target() const { return {float(target_.width), float(target_.height)}; }

    Vec2 world_to_screen(Vec3 p, Entity camera = kNullEntity) const;
    void screen_ray(Vec2 s, Vec3& origin, Vec3& dir, Entity camera = kNullEntity) const;
    Vec3 screen_to_world(Vec2 s, float depth, Entity camera = kNullEntity) const;
    std::vector<Entity> cameras() const;  // the Camera entities, in draw order
    Entity
    camera_at(Vec2 screen) const;  // the topmost camera drawing at the point, else the first (null without cameras)

private:
    std::vector<CameraGeometry> cameras_;
    CameraTarget target_;
    std::string warnedViewport_;
    bool warnedCameras_ = false;
};

// Parallax layers follow the camera: Parallax.offset = camPos * (1 - factor). The offset a world keeps is the one for the FIRST
// camera, set once a frame with or without a renderer (entity.bounds() of a layer and the hash of the world read it). A renderer
// that draws several cameras (or a render target) calls it with each camera it draws so each shows the layers shifted for itself,
// and puts the first camera's offset back when the frame is gathered.
void update_parallax(World& world, Vec2 camPos);

}  // namespace fa
