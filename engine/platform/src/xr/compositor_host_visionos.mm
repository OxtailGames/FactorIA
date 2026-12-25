#import <ARKit/ARKit.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>

#include <algorithm>
#include <cstring>
#include <string>
#include <utility>
#include <vector>

#include <sokol_gfx.h>

#include "fa/core/log.h"
#include "xr/compositor_host_visionos.h"
#include "xr/eye_copy.h"
#include "xr/senses_visionos.h"

namespace fa::xr::compositor {
namespace {

// The nearest near plane said to the compositor (its default smallest one).
constexpr float kCompositorNear = 0.1f;

i64 nanoseconds(CFTimeInterval seconds) { return static_cast<i64>(seconds * 1e9); }
i64 nanoseconds(cp_time_t time) { return nanoseconds(cp_time_to_cf_time_interval(time)); }

class HostImpl final : public VisionHost {
public:
    HostImpl(cp_layer_renderer_t layer, bool mixed)
        : layer_(layer), device_(cp_layer_renderer_get_device(layer)), mixed_(mixed),
          copier_((__bridge void*)device_), senses_(device_) {}

    std::string system_name() const override { return "Apple Vision Pro"; }
    std::string gpu_name() const override { return device_.name.UTF8String; }
    bool mixed() const override { return mixed_; }

    LayerState state() override {
        switch (cp_layer_renderer_get_state(layer_)) {
            case cp_layer_renderer_state_running: return LayerState::Running;
            case cp_layer_renderer_state_paused: return LayerState::Paused;
            default: return LayerState::Invalidated;
        }
    }

    i64 now() override { return nanoseconds(CACurrentMediaTime()); }

    Result<void> start_tracking() override {
        if (session_) return {};
        if (!ar_world_tracking_provider_is_supported())
            return make_error("world tracking is not available here", "run the game on an Apple Vision Pro");
        ar_world_tracking_configuration_t configuration = ar_world_tracking_configuration_create();
        tracking_ = ar_world_tracking_provider_create(configuration);
        ar_data_providers_t providers = ar_data_providers_create();
        ar_data_providers_add_data_provider(providers, tracking_);
        senses_.attach(tracking_);  // before it runs, so that no anchor's news is missed
        session_ = ar_session_create();
        ar_session_run(session_, providers);
        query_ = ar_device_anchor_create();
        if (!anchor_) anchor_ = ar_device_anchor_create();
        return {};
    }

    void stop_tracking() override {
        senses_.stop();
        if (session_) ar_session_stop(session_);
        session_ = nil;
        tracking_ = nil;
        query_ = nil;  // the last pose found stays: the idle frames are presented with it
    }

    Access access(Sense sense) override { return senses_.access(sense); }
    void start(Sense sense) override { senses_.start(sense); }
    void sample(i64 time, std::array<vision::RawHand, 2>& hands,
                std::array<vision::RawController, 2>& controllers) override {
        senses_.sample(time, hands, controllers);
    }
    std::vector<vision::PinchEvent> take_pinches() override { return vision::pinch_queue().take(); }
    real_room::RoomPtr room(Vec3 centre) override { return senses_.room(centre); }
    real_light::Estimate light() override { return senses_.light(); }
    vision::AnchorPlatform* anchor_platform() override { return tracking_ ? &senses_ : nullptr; }
    bool anchors_ready() override {
        if (!tracking_) return false;
        const ar_data_provider_state_t state = ar_data_provider_get_state(tracking_);
        return state == ar_data_provider_state_running || state == ar_data_provider_state_stopped;  // stopped: it says why
    }
    std::vector<vision::AnchorEvent> take_anchor_events() override { return senses_.take_anchor_events(); }
    void haptic(Hand hand, float amplitude, float seconds, float frequency) override {
        senses_.haptic(hand, amplitude, seconds, frequency);
    }
    void stop_haptics(Hand hand) override { senses_.stop_haptics(hand); }

    bool next_frame(Timing& timing) override {
        ++frames_;
        drawables_.clear();
        frame_ = cp_layer_renderer_query_next_frame(layer_);
        if (!frame_) return false;
        const cp_frame_timing_t predicted = cp_frame_predict_timing(frame_);
        if (!predicted) return false;
        optimalInput_ = cp_frame_timing_get_optimal_input_time(predicted);
        timing.presentation = nanoseconds(cp_frame_timing_get_presentation_time(predicted));
        timing.optimalInput = nanoseconds(optimalInput_);
        timing.trackable = nanoseconds(cp_frame_timing_get_trackable_anchor_time(predicted));
        return true;
    }

    void start_update() override {
        if (frame_) cp_frame_start_update(frame_);
    }
    void end_update() override {
        if (frame_) cp_frame_end_update(frame_);
    }
    // The only time asked for is the frame's optimal input time, kept in the system's own unit.
    void wait_until(i64 /*time*/) override { cp_time_wait_until(optimalInput_); }

    bool start_submission(Drawable& drawable) override {
        if (!frame_) return false;
        cp_frame_start_submission(frame_);
        query_drawables();
        if (drawables_.empty()) {
            frame_ = nullptr;  // the system cancelled the frame: nothing of it may be used any more, its end included
            return false;
        }
        const cp_drawable_t primary = drawables_.front();  // the eyes are drawn for the display's views
        const std::size_t views = std::min<std::size_t>(cp_drawable_get_view_count(primary), 2);
        if (views == 0) return true;
        drawable.viewCount = static_cast<u32>(views);
        for (std::size_t i = 0; i < views; ++i) {
            const cp_view_t view = cp_drawable_get_view(primary, i);
            drawable.views[i].deviceFromView = matrix(cp_view_get_transform(view));
            drawable.views[i].projection = matrix(
                cp_drawable_compute_projection(primary, cp_axis_direction_convention_right_up_back, i));
        }
        const MTLViewport first =
            cp_view_texture_map_get_viewport(cp_view_get_view_texture_map(cp_drawable_get_view(primary, 0)));
        drawable.width = static_cast<u32>(first.width);
        drawable.height = static_cast<u32>(first.height);
        // The device anchor is predicted for when the picture is seen (the trackable anchor time is the room's).
        drawable.presentation =
            nanoseconds(cp_frame_timing_get_presentation_time(cp_drawable_get_frame_timing(primary)));
        return true;
    }

    std::optional<Mat4> device_anchor(i64 time) override {
        if (!tracking_) return std::nullopt;
        const auto status = ar_world_tracking_provider_query_device_anchor_at_timestamp(
            tracking_, static_cast<double>(time) * 1e-9, query_);
        if (status != ar_device_anchor_query_status_success) return std::nullopt;
        std::swap(query_, anchor_);  // the drawables are presented with the last pose found, the one drawn for
        anchored_ = true;
        return matrix(ar_device_anchor_get_origin_from_anchor_transform(anchor_));
    }

    void present(const EyeImages& images) override {
        if (!frame_ || drawables_.empty()) return;
        // sokol_gfx's queue once it runs: the passes then start after the command buffer that drew the eyes.
        id<MTLCommandQueue> queue = sg_isvalid() ? (__bridge id<MTLCommandQueue>)sg_mtl_command_queue() : nil;
        if (!queue) {
            if (!ownQueue_) ownQueue_ = [device_ newCommandQueue];
            queue = ownQueue_;
        }
        for (const cp_drawable_t drawable : drawables_) present_drawable(drawable, queue, images);
        cp_frame_end_submission(frame_);
        drawables_.clear();
        frame_ = nullptr;
    }

    u64 frames_begun() const override { return frames_; }

    void idle_frame() override {
        Timing timing;
        if (!next_frame(timing)) return;
        start_update();
        end_update();
        wait_until(timing.optimalInput);
        Drawable drawable;
        if (!start_submission(drawable)) return;
        // Tracking runs only for a session; without one the frame has no pose of its own.
        if (tracking_) (void)device_anchor(drawable.presentation);
        present(EyeImages{});
    }

private:
    // The drawables of the frame: from visionOS 26 there is a second one while the picture is recorded or mirrored.
    void query_drawables() {
        drawables_.clear();
        if (@available(visionOS 26.0, *)) {
            const cp_drawable_array_t all = cp_frame_query_drawables(frame_);
            const std::size_t count = cp_drawable_array_get_count(all);
            for (std::size_t i = 0; i < count; ++i) {
                const cp_drawable_t one = cp_drawable_array_get_drawable(all, i);
                const bool shown = cp_drawable_get_target(one) == cp_drawable_target_built_in;
                drawables_.insert(shown ? drawables_.begin() : drawables_.end(), one);
            }
        } else if (const cp_drawable_t one = cp_frame_query_drawable(frame_)) {
            drawables_.push_back(one);
        }
    }

    void present_drawable(cp_drawable_t drawable, id<MTLCommandQueue> queue, const EyeImages& images) {
        const bool hasRange = images.depth[0] && images.nearZ > 0.0f && images.farZ > images.nearZ;
        const float nearZ = hasRange ? std::max(images.nearZ, kCompositorNear) : kCompositorNear;
        const float farZ = hasRange ? std::max(images.farZ, nearZ + 1.0f) : 100.0f;
        cp_drawable_set_depth_range(drawable, simd_make_float2(farZ, nearZ));  // reverse-Z: far first
        if (anchored_) cp_drawable_set_device_anchor(drawable, anchor_);

        eye_copy::Targets targets;
        targets.nearZ = nearZ;
        targets.farZ = farZ;
        targets.mixed = mixed_;
        const std::size_t textures = std::min<std::size_t>(cp_drawable_get_texture_count(drawable), 2);
        for (std::size_t i = 0; i < textures; ++i) {
            targets.color[i] = (__bridge void*)cp_drawable_get_color_texture(drawable, i);
            targets.depth[i] = (__bridge void*)cp_drawable_get_depth_texture(drawable, i);
        }
        const std::size_t maps = std::min<std::size_t>(cp_drawable_get_rasterization_rate_map_count(drawable), 2);
        for (std::size_t i = 0; i < maps; ++i)
            targets.rateMap[i] = (__bridge void*)cp_drawable_get_rasterization_rate_map(drawable, i);
        const std::size_t views = std::min<std::size_t>(cp_drawable_get_view_count(drawable), 2);
        targets.viewCount = static_cast<u32>(views);
        for (std::size_t i = 0; i < views; ++i) {
            const cp_view_texture_map_t map = cp_view_get_view_texture_map(cp_drawable_get_view(drawable, i));
            const MTLViewport viewport = cp_view_texture_map_get_viewport(map);
            eye_copy::View& out = targets.views[i];
            out.texture = static_cast<u32>(cp_view_texture_map_get_texture_index(map));
            out.slice = static_cast<u32>(cp_view_texture_map_get_slice_index(map));
            out.x = viewport.originX;
            out.y = viewport.originY;
            out.width = viewport.width;
            out.height = viewport.height;
        }

        id<MTLCommandBuffer> commands = [queue commandBuffer];
        commands.label = @"fa-present-eyes";
        std::string error;
        if (!copier_.encode((__bridge void*)commands, targets, images, error) && !complained_) {
            complained_ = true;
            FA_ERROR("xr", "the eyes cannot be copied into the headset's textures: {}", error);
        }
        cp_drawable_encode_present(drawable, commands);
        [commands commit];
    }

    cp_layer_renderer_t layer_;
    id<MTLDevice> device_;
    bool mixed_;
    eye_copy::Copier copier_;
    Senses senses_;
    id<MTLCommandQueue> ownQueue_ = nil;
    ar_session_t session_ = nil;
    ar_world_tracking_provider_t tracking_ = nil;
    ar_device_anchor_t anchor_ = nil;  // the last pose found, if anchored_
    ar_device_anchor_t query_ = nil;   // what the next query writes into
    bool anchored_ = false;
    bool complained_ = false;
    cp_frame_t frame_ = nullptr;
    std::vector<cp_drawable_t> drawables_;  // of the frame in submission, the display's first
    cp_time_t optimalInput_{};
    u64 frames_ = 0;
};

}  // namespace

std::shared_ptr<VisionHost> make_vision_host(cp_layer_renderer_t layer, bool mixed) {
    return std::make_shared<HostImpl>(layer, mixed);
}

}  // namespace fa::xr::compositor
