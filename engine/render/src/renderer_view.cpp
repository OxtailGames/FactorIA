// Another point of view than the game's (fa/render/view_camera.h): the camera built for it, the questions the editor asks of the
// picture it drew, and the restart of the frame-to-frame histories when the point of view changes. The logic side is not here:
// while a view is drawn, logicCams holds the game's cameras (refresh_logic_cameras) and every query of the game answers from them.
#include <algorithm>
#include <cmath>

#include "fa/scene/camera_query.h"
#include "renderer_impl.h"

namespace fa {

namespace {

// A number the view math can use: `value` clamped, `fallback` when it is not finite.
float finite_or(float value, float lo, float hi, float fallback) {
    return std::isfinite(value) ? std::clamp(value, lo, hi) : fallback;
}

}  // namespace

const ViewCamera* Renderer::Impl::drawn_view() const {
    if (stereoView) return nullptr;  // the headset is the point of view
    const std::optional<ViewCamera>& v = viewCapturing ? shotView : heldView;
    return v ? &*v : nullptr;
}

CameraInfo Renderer::Impl::build_view_camera(World& world, const ViewCamera& view) {
    // It stands in for the game's first camera: clear colour, post stack, studio lighting, showTags / hideTags are that camera's.
    const std::vector<Entity> found = rendering_cameras(world);
    const Entity game = found.empty() ? kNullEntity : found.front();
    CameraLens lens;
    lens.orthographic = view.orthographic;
    lens.fov = finite_or(view.fov, 1.0f, 170.0f, 60.0f);
    lens.halfHeight = finite_or(view.halfHeight, 1e-4f, 1e7f, 360.0f);
    lens.nearPlane = finite_or(view.nearPlane, 1e-3f, 1e6f, 0.1f);
    lens.farPlane = finite_or(view.farPlane, lens.nearPlane * 2.0f, 1e8f, 1000.0f);
    Vec3 at = world.to_local(view.position);
    if (!std::isfinite(at.x) || !std::isfinite(at.y) || !std::isfinite(at.z)) at = {};
    const Quat q = view.rotation;
    const bool turned = std::isfinite(q.x) && std::isfinite(q.y) && std::isfinite(q.z) && std::isfinite(q.w);
    const Mat4 place = Mat4::translate(at) * Mat4::from_quat(turned ? normalize(q) : Quat{});
    CameraInfo ci = build_camera(world, game, nullptr, false, false, &place, &lens);
    ci.screenFx.clear();  // a flash or a fade is what the game's camera shows
    ci.parallaxFrom = game ? world.drawn_matrix(game, false).translation().xy() : Vec2{0, 0};
    if (!viewCapturing) viewShown = ci;
    return ci;
}

std::uint64_t Renderer::Impl::cut_view_histories(const World& world) {
    // Which point of view this frame has: the game's (0), the editor's (by ViewCamera::cut) or a capture's, new every time.
    const ViewCamera* v = drawn_view();
    const std::uint64_t key = !v ? 0 : viewCapturing ? (shotSerial << 33) | 1u : (std::uint64_t(v->cut) << 1) + 2;
    if (key != viewCutDrawn) {
        viewCutDrawn = key;
        ++viewCuts;
        postSerial += 2;  // a gap: no history (motion vectors, temporal passes) takes the frame before as its previous one
        autoExposures.clear();
        hizCams.clear();
    }
    return world.scene_generation() + (viewCuts << 40);
}

void Renderer::set_view(const std::optional<ViewCamera>& view) {
    if (!impl_) return;
    impl_->heldView = view;
    if (!view) impl_->viewShown.reset();
}

bool Renderer::has_view() const { return impl_ && impl_->heldView.has_value(); }

void Renderer::begin_capture_view(const std::optional<ViewCamera>& view) {
    if (!impl_) return;
    impl_->viewCapturing = true;
    impl_->shotView = view;
    ++impl_->shotSerial;
}

void Renderer::end_capture_view() {
    if (!impl_) return;
    impl_->viewCapturing = false;
    impl_->shotView.reset();
}

bool Renderer::capturing_view() const { return impl_ && impl_->viewCapturing && impl_->shotView.has_value(); }

CameraGeometry Renderer::view_geometry(const Vec2* screenPoint, Entity camera) const {
    if (!impl_) return {};
    if (impl_->heldView && impl_->viewShown && !impl_->stereoView) return *impl_->viewShown;
    if (!screenPoint) return impl_->camera_for(camera, nullptr);
    const Vec2 p = impl_->pointer_to_view(*screenPoint);
    return impl_->camera_for(camera, &p);
}

Vec2 Renderer::view_world_to_screen(Vec3 p, Entity camera) const {
    if (!impl_) return {};
    return impl_->view_to_pointer(
        view_geometry(nullptr, camera).world_to_screen(p, Vec2{float(impl_->targetW), float(impl_->targetH)}));
}

bool Renderer::view_in_front(Vec3 p, Entity camera) const {
    return impl_ && view_geometry(nullptr, camera).in_front(p);
}

void Renderer::view_screen_ray(Vec2 s, Vec3& origin, Vec3& dir, Entity camera) const {
    origin = {};
    dir = kForward;
    if (!impl_) return;
    view_geometry(&s, camera).screen_ray(impl_->pointer_to_view(s), Vec2{float(impl_->targetW), float(impl_->targetH)}, origin,
                                 dir);
}

Vec3 Renderer::view_screen_to_world(Vec2 s, float depth, Entity camera) const {
    if (!impl_) return {};
    return view_geometry(&s, camera).screen_to_world(impl_->pointer_to_view(s),
                                             Vec2{float(impl_->targetW), float(impl_->targetH)}, depth);
}

Entity Renderer::view_camera_at(Vec2 s) const {
    if (!impl_ || !impl_->over_low_picture(s)) return kNullEntity;
    return view_geometry(&s).entity;
}

}  // namespace fa
