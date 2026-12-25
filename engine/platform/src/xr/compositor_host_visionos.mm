#import <ARKit/ARKit.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>

#include <algorithm>
#include <cstring>
#include <string>

#include <sokol_gfx.h>

#include "fa/core/log.h"
#include "xr/compositor_host_visionos.h"
#include "xr/eye_copy.h"

namespace fa::xr::compositor {
namespace {

// The nearest near plane said to the compositor (its default smallest one).
constexpr float kCompositorNear = 0.1f;

Mat4 matrix(simd_float4x4 from) {
    Mat4 out;
    static_assert(sizeof(out.m) == sizeof(from));
    std::memcpy(out.m, &from, sizeof(out.m));  // both are four columns of four floats
    return out;
}

i64 nanoseconds(CFTimeInterval seconds) { return static_cast<i64>(seconds * 1e9); }
i64 nanoseconds(cp_time_t time) { return nanoseconds(cp_time_to_cf_time_interval(time)); }

class HostImpl final : public VisionHost {
public:
    HostImpl(cp_layer_renderer_t layer, bool mixed)
        : layer_(layer), device_(cp_layer_renderer_get_device(layer)), mixed_(mixed),
          copier_((__bridge void*)device_) {}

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
        session_ = ar_session_create();
        ar_session_run(session_, providers);
        anchor_ = ar_device_anchor_create();
        return {};
    }

    void stop_tracking() override {
        if (session_) ar_session_stop(session_);
        session_ = nil;
        tracking_ = nil;
        anchor_ = nil;
        anchored_ = false;
    }

    bool next_frame(Timing& timing) override {
        ++frames_;
        drawable_ = nullptr;
        frame_ = cp_layer_renderer_query_next_frame(layer_);
        if (!frame_) return false;
        const cp_frame_timing_t predicted = cp_frame_predict_timing(frame_);
        if (!predicted) return false;
        optimalInput_ = cp_frame_timing_get_optimal_input_time(predicted);
        timing.presentation = nanoseconds(cp_frame_timing_get_presentation_time(predicted));
        timing.optimalInput = nanoseconds(optimalInput_);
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
        drawable_ = cp_frame_query_drawable(frame_);
        if (!drawable_) {
            cp_frame_end_submission(frame_);
            return false;
        }
        anchored_ = false;
        const std::size_t views = std::min<std::size_t>(cp_drawable_get_view_count(drawable_), 2);
        if (views == 0) return true;
        drawable.viewCount = static_cast<u32>(views);
        for (std::size_t i = 0; i < views; ++i) {
            const cp_view_t view = cp_drawable_get_view(drawable_, i);
            drawable.views[i].deviceFromView = matrix(cp_view_get_transform(view));
            drawable.views[i].projection = matrix(
                cp_drawable_compute_projection(drawable_, cp_axis_direction_convention_right_up_back, i));
        }
        const MTLViewport first =
            cp_view_texture_map_get_viewport(cp_view_get_view_texture_map(cp_drawable_get_view(drawable_, 0)));
        drawable.width = static_cast<u32>(first.width);
        drawable.height = static_cast<u32>(first.height);
        // The device anchor is predicted for when the picture is seen (the trackable anchor time is the room's).
        drawable.presentation =
            nanoseconds(cp_frame_timing_get_presentation_time(cp_drawable_get_frame_timing(drawable_)));
        return true;
    }

    std::optional<Mat4> device_anchor(i64 time) override {
        if (!tracking_) return std::nullopt;
        const auto status = ar_world_tracking_provider_query_device_anchor_at_timestamp(
            tracking_, static_cast<double>(time) * 1e-9, anchor_);
        if (status != ar_device_anchor_query_status_success) return std::nullopt;
        anchored_ = true;  // the drawable is presented with the pose it was drawn for
        return matrix(ar_device_anchor_get_origin_from_anchor_transform(anchor_));
    }

    void present(const EyeImages& images) override {
        if (!frame_ || !drawable_) return;
        const bool hasRange = images.depth[0] && images.nearZ > 0.0f && images.farZ > images.nearZ;
        const float nearZ = hasRange ? std::max(images.nearZ, kCompositorNear) : kCompositorNear;
        const float farZ = hasRange ? std::max(images.farZ, nearZ + 1.0f) : 100.0f;
        cp_drawable_set_depth_range(drawable_, simd_make_float2(farZ, nearZ));  // reverse-Z: far first
        if (anchored_) cp_drawable_set_device_anchor(drawable_, anchor_);

        eye_copy::Targets targets;
        targets.nearZ = nearZ;
        targets.farZ = farZ;
        targets.mixed = mixed_;
        const std::size_t textures = std::min<std::size_t>(cp_drawable_get_texture_count(drawable_), 2);
        for (std::size_t i = 0; i < textures; ++i) {
            targets.color[i] = (__bridge void*)cp_drawable_get_color_texture(drawable_, i);
            targets.depth[i] = (__bridge void*)cp_drawable_get_depth_texture(drawable_, i);
        }
        const std::size_t maps = std::min<std::size_t>(cp_drawable_get_rasterization_rate_map_count(drawable_), 2);
        for (std::size_t i = 0; i < maps; ++i)
            targets.rateMap[i] = (__bridge void*)cp_drawable_get_rasterization_rate_map(drawable_, i);
        const std::size_t views = std::min<std::size_t>(cp_drawable_get_view_count(drawable_), 2);
        targets.viewCount = static_cast<u32>(views);
        for (std::size_t i = 0; i < views; ++i) {
            const cp_view_texture_map_t map = cp_view_get_view_texture_map(cp_drawable_get_view(drawable_, i));
            const MTLViewport viewport = cp_view_texture_map_get_viewport(map);
            eye_copy::View& out = targets.views[i];
            out.texture = static_cast<u32>(cp_view_texture_map_get_texture_index(map));
            out.slice = static_cast<u32>(cp_view_texture_map_get_slice_index(map));
            out.x = viewport.originX;
            out.y = viewport.originY;
            out.width = viewport.width;
            out.height = viewport.height;
        }

        // sokol_gfx's queue once it runs: the passes then start after the command buffer that drew the eyes.
        id<MTLCommandQueue> queue = sg_isvalid() ? (__bridge id<MTLCommandQueue>)sg_mtl_command_queue() : nil;
        if (!queue) {
            if (!ownQueue_) ownQueue_ = [device_ newCommandQueue];
            queue = ownQueue_;
        }
        id<MTLCommandBuffer> commands = [queue commandBuffer];
        commands.label = @"fa-present-eyes";
        std::string error;
        if (!copier_.encode((__bridge void*)commands, targets, images, error) && !complained_) {
            complained_ = true;
            FA_ERROR("xr", "the eyes cannot be copied into the headset's textures: {}", error);
        }
        cp_drawable_encode_present(drawable_, commands);
        [commands commit];
        cp_frame_end_submission(frame_);
        drawable_ = nullptr;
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
    cp_layer_renderer_t layer_;
    id<MTLDevice> device_;
    bool mixed_;
    eye_copy::Copier copier_;
    id<MTLCommandQueue> ownQueue_ = nil;
    ar_session_t session_ = nil;
    ar_world_tracking_provider_t tracking_ = nil;
    ar_device_anchor_t anchor_ = nil;
    bool anchored_ = false;
    bool complained_ = false;
    cp_frame_t frame_ = nullptr;
    cp_drawable_t drawable_ = nullptr;
    cp_time_t optimalInput_{};
    u64 frames_ = 0;
};

}  // namespace

std::shared_ptr<VisionHost> make_vision_host(cp_layer_renderer_t layer, bool mixed) {
    return std::make_shared<HostImpl>(layer, mixed);
}

}  // namespace fa::xr::compositor
