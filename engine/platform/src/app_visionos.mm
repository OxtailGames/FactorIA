// visionOS has no UIScreen and sokol_app does not build for it, so this file is sokol_app there: the functions of
// sokol_app.h and sokol_window.h the engine calls, over the scenes of the Swift shell (fa/platform/visionos_shell.h).
//   * A flat game has a window: an MTKView whose frames and touches run on the main thread, as on iOS.
//   * A game for the headset has an immersive space: a thread of its own runs the loop, paced by Compositor Services.
//     The frames, the device's pose and the eyes' pictures go through compositor_host_visionos.mm, behind the same
//     fa::xr::Session as every other headset; there is no window swapchain.
#import <CompositorServices/CompositorServices.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/UIKit.h>

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <string>

#include <sokol_app.h>

#include "fa/platform/visionos_shell.h"
#include "sokol_window.h"
#include "xr/compositor_host_visionos.h"
#include "xr/xr_vision.h"

// The player's (player/main.cpp): sokol_app's entry of the mobile platforms.
extern "C" sapp_desc sokol_main(int argc, char* argv[]);

namespace {

struct Shell {
    sapp_desc desc{};
    bool started = false;  // desc is filled
    bool initDone = false;
    bool immersive = false;
    int width = 1280, height = 720;  // framebuffer pixels (an immersive space has no window: the design size)
    float scale = 1.0f;
    double frameSeconds = 1.0 / 90.0;
    double lastFrame = 0.0;
    u_int64_t frameCount = 0;
    id<MTLDevice> device = nil;
    MTKView* view = nil;
    NSThread* thread = nil;
};

Shell& shell() {
    static Shell s;
    return s;
}

sapp_event make_event(sapp_event_type type) {
    Shell& s = shell();
    sapp_event e{};
    e.type = type;
    e.frame_count = s.frameCount;
    e.framebuffer_width = s.width;
    e.framebuffer_height = s.height;
    e.window_width = static_cast<int>(static_cast<float>(s.width) / s.scale);
    e.window_height = static_cast<int>(static_cast<float>(s.height) / s.scale);
    return e;
}

void send(const sapp_event& event) {
    Shell& s = shell();
    if (s.initDone && s.desc.event_cb) s.desc.event_cb(&event);
}

void run_frame() {
    Shell& s = shell();
    const double now = CACurrentMediaTime();
    if (s.lastFrame > 0.0 && now > s.lastFrame) s.frameSeconds = std::min(now - s.lastFrame, 0.25);
    s.lastFrame = now;
    if (!s.initDone) {
        s.initDone = true;
        if (s.desc.init_cb) s.desc.init_cb();
    }
    if (s.desc.frame_cb) s.desc.frame_cb();
    ++s.frameCount;
}

void immersive_loop(cp_layer_renderer_t layer) {
    Shell& s = shell();
    std::shared_ptr<fa::xr::compositor::VisionHost> host;
    @autoreleasepool {
        s.device = cp_layer_renderer_get_device(layer);
        host = fa::xr::compositor::make_vision_host(layer, fa_visionos_mixed());
        fa::xr::compositor::set_host(host);
    }
    bool suspended = false;
    for (;;) {
        @autoreleasepool {
            const cp_layer_renderer_state state = cp_layer_renderer_get_state(layer);
            if (state == cp_layer_renderer_state_invalidated) break;
            const bool paused = state == cp_layer_renderer_state_paused;
            if (paused != suspended) {
                suspended = paused;
                send(make_event(paused ? SAPP_EVENTTYPE_SUSPENDED : SAPP_EVENTTYPE_RESUMED));
                if (paused) run_frame();  // the game sees that the headset shows nothing of it
            }
            if (suspended) {
                cp_layer_renderer_wait_until_running(layer);
                s.lastFrame = 0.0;
                continue;
            }
            const auto before = host->frames_begun();
            run_frame();
            // No session asked for a frame (not started yet, stopped, or a game that is not for headsets): the
            // compositor still gets one.
            if (host->frames_begun() == before) host->idle_frame();
        }
    }
    // The player left the immersive space: the game ends as an app that is closed does.
    @autoreleasepool {
        if (!suspended) send(make_event(SAPP_EVENTTYPE_SUSPENDED));
        if (s.initDone && s.desc.cleanup_cb) s.desc.cleanup_cb();
        fa::xr::compositor::set_host(nullptr);
    }
    std::fflush(nullptr);
    std::_Exit(0);  // the main thread is in SwiftUI's loop: no static destructors under its feet
}

}  // namespace

// The window of a flat game.
@interface FAGameView : MTKView <MTKViewDelegate>
@end

@implementation FAGameView

- (void)drawInMTKView:(MTKView*)view {
    if (shell().immersive) return;  // the immersive space's own thread runs the frames
    @autoreleasepool {
        run_frame();
    }
}

- (void)mtkView:(MTKView*)view drawableSizeWillChange:(CGSize)size {
    Shell& s = shell();
    if (size.width < 1.0 || size.height < 1.0) return;
    s.scale = static_cast<float>(self.contentScaleFactor);
    s.width = static_cast<int>(size.width);
    s.height = static_cast<int>(size.height);
    send(make_event(SAPP_EVENTTYPE_RESIZED));
}

- (void)forward:(sapp_event_type)type changed:(NSSet<UITouch*>*)changed event:(UIEvent*)event {
    Shell& s = shell();
    sapp_event e = make_event(type);
    for (UITouch* touch in [event touchesForView:self]) {
        if (e.num_touches >= SAPP_MAX_TOUCHPOINTS) break;
        const CGPoint at = [touch locationInView:self];
        sapp_touchpoint& point = e.touches[e.num_touches++];
        point.identifier = reinterpret_cast<uintptr_t>((__bridge void*)touch);
        point.pos_x = static_cast<float>(at.x) * s.scale;
        point.pos_y = static_cast<float>(at.y) * s.scale;
        point.changed = [changed containsObject:touch];
    }
    send(e);
}

- (void)touchesBegan:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event {
    [self forward:SAPP_EVENTTYPE_TOUCHES_BEGAN changed:touches event:event];
}
- (void)touchesMoved:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event {
    [self forward:SAPP_EVENTTYPE_TOUCHES_MOVED changed:touches event:event];
}
- (void)touchesEnded:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event {
    [self forward:SAPP_EVENTTYPE_TOUCHES_ENDED changed:touches event:event];
}
- (void)touchesCancelled:(NSSet<UITouch*>*)touches withEvent:(UIEvent*)event {
    [self forward:SAPP_EVENTTYPE_TOUCHES_CANCELLED changed:touches event:event];
}

@end

// ---- the shell's side (fa/platform/visionos_shell.h) ----------------------------------------------------------------

extern "C" {

void fa_visionos_start(void) {
    Shell& s = shell();
    if (s.started) return;
    s.desc = sokol_main(0, nullptr);
    s.started = true;
    s.width = s.desc.width > 0 ? s.desc.width : 1280;
    s.height = s.desc.height > 0 ? s.desc.height : 720;
    s.immersive = false;
    s.device = MTLCreateSystemDefaultDevice();
}

bool fa_visionos_mixed(void) {
    id style = [NSBundle.mainBundle objectForInfoDictionaryKey:@"FAImmersionStyle"];
    return [style isKindOfClass:[NSString class]] && [(NSString*)style isEqualToString:@"mixed"];
}

bool fa_visionos_foveation(void) {
    id on = [NSBundle.mainBundle objectForInfoDictionaryKey:@"FAFoveation"];
    return [on isKindOfClass:[NSNumber class]] && [(NSNumber*)on boolValue];
}

int fa_visionos_window_width(void) { return std::clamp(shell().desc.width, 320, 2560); }
int fa_visionos_window_height(void) { return std::clamp(shell().desc.height, 240, 1600); }

UIView* fa_visionos_make_view(void) {
    Shell& s = shell();
    FAGameView* view = [[FAGameView alloc] initWithFrame:CGRectMake(0, 0, s.width, s.height) device:s.device];
    view.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
    view.depthStencilPixelFormat = MTLPixelFormatDepth32Float_Stencil8;
    view.sampleCount = static_cast<NSUInteger>(std::max(1, s.desc.sample_count));
    view.preferredFramesPerSecond = 90;
    view.multipleTouchEnabled = YES;
    view.delegate = view;
    s.view = view;
    s.scale = static_cast<float>(std::max<CGFloat>(view.contentScaleFactor, 1.0));
    s.width = static_cast<int>(view.drawableSize.width);
    s.height = static_cast<int>(view.drawableSize.height);
    return view;
}

void fa_visionos_scene_phase(int phase) {
    Shell& s = shell();
    // An immersive space is followed by its layer's state, on the loop's own thread.
    if (s.immersive || phase == 1) return;
    send(make_event(phase == 0 ? SAPP_EVENTTYPE_SUSPENDED : SAPP_EVENTTYPE_RESUMED));
}

void fa_visionos_render(cp_layer_renderer_t renderer) {
    Shell& s = shell();
    if (!s.started || s.thread) return;
    s.immersive = true;
    s.thread = [[NSThread alloc] initWithBlock:^{ immersive_loop(renderer); }];
    s.thread.name = @"fa-game";
    s.thread.stackSize = 8 * 1024 * 1024;  // the main thread's: scripts and the job system expect it
    s.thread.qualityOfService = NSQualityOfServiceUserInteractive;
    [s.thread start];
}

void fa_visionos_pinch(uint64_t id, int phase, int chirality, const float* ray, const float* pose) {
    using fa::xr::vision::PinchEvent;
    PinchEvent e;
    e.id = std::min<std::uint64_t>(id, ~std::uint64_t{1});  // all ones is the queue's own "every pinch"
    e.phase = phase == 0 ? PinchEvent::Phase::Active
                         : (phase == 1 ? PinchEvent::Phase::Ended : PinchEvent::Phase::Cancelled);
    e.chirality = chirality;
    if (ray) {
        e.hasRay = true;
        e.rayOrigin = {ray[0], ray[1], ray[2]};
        e.rayDirection = {ray[3], ray[4], ray[5]};
    }
    if (pose) {
        e.hasPose = true;
        e.position = {pose[0], pose[1], pose[2]};
        e.orientation = {pose[3], pose[4], pose[5], pose[6]};
    }
    fa::xr::vision::pinch_queue().push(e);
}

// ---- sokol_app ------------------------------------------------------------------------------------------------------

bool sapp_isvalid(void) { return shell().started; }
int sapp_width(void) { return shell().width; }
int sapp_height(void) { return shell().height; }
float sapp_dpi_scale(void) { return shell().scale; }
sapp_pixel_format sapp_color_format(void) { return SAPP_PIXELFORMAT_BGRA8; }
sapp_pixel_format sapp_depth_format(void) { return SAPP_PIXELFORMAT_DEPTH_STENCIL; }
int sapp_sample_count(void) { return std::max(1, shell().desc.sample_count); }
double sapp_frame_duration(void) { return shell().frameSeconds; }
sapp_desc sapp_query_desc(void) { return shell().desc; }

sapp_environment sapp_get_environment(void) {
    sapp_environment env{};
    env.defaults.color_format = SAPP_PIXELFORMAT_BGRA8;
    env.defaults.depth_format = SAPP_PIXELFORMAT_DEPTH_STENCIL;
    env.defaults.sample_count = sapp_sample_count();
    env.metal.device = (__bridge const void*)shell().device;
    return env;
}

sapp_swapchain sapp_acquire_swapchain(void) {
    Shell& s = shell();
    sapp_swapchain out{};
    out.width = s.width;
    out.height = s.height;
    out.sample_count = sapp_sample_count();
    out.color_format = SAPP_PIXELFORMAT_BGRA8;
    out.depth_format = SAPP_PIXELFORMAT_DEPTH_STENCIL;
    id<CAMetalDrawable> drawable = s.immersive ? nil : s.view.currentDrawable;
    if (!drawable) {
        out.invalid = true;  // an immersive space, or no drawable this frame: sokol_gfx skips the pass
        return out;
    }
    out.metal.current_drawable = (__bridge const void*)drawable;
    out.metal.depth_stencil_texture = (__bridge const void*)s.view.depthStencilTexture;
    out.metal.msaa_color_texture = (__bridge const void*)s.view.multisampleColorTexture;
    return out;
}

// As sokol_app on iOS: an app is not closed by itself, and there is no mouse, window title or on-screen keyboard of its
// own here.
void sapp_request_quit(void) {}
void sapp_cancel_quit(void) {}
void sapp_run(const sapp_desc*) {}
void sapp_lock_mouse(bool) {}
bool sapp_mouse_locked(void) { return false; }
void sapp_show_mouse(bool) {}
void sapp_set_mouse_cursor(sapp_mouse_cursor) {}
sapp_mouse_cursor sapp_bind_mouse_cursor_image(sapp_mouse_cursor cursor, const sapp_image_desc*) { return cursor; }
void sapp_set_window_title(const char*) {}
void sapp_show_keyboard(bool) {}
void sapp_toggle_fullscreen(void) {}
bool sapp_is_fullscreen(void) { return true; }

void sapp_set_clipboard_string(const char* text) {
    if (text) UIPasteboard.generalPasteboard.string = @(text);
}

const char* sapp_get_clipboard_string(void) {
    static std::string held;
    NSString* text = UIPasteboard.generalPasteboard.string;
    held = text ? text.UTF8String : "";
    return held.c_str();
}

// ---- sokol_window.h: what a window of this system has none of ------------------------------------------------------

void fa_sapp_window_size(int* w, int* h) {
    if (w) *w = static_cast<int>(static_cast<float>(shell().width) / shell().scale);
    if (h) *h = static_cast<int>(static_cast<float>(shell().height) / shell().scale);
}
bool fa_sapp_display_size(int*, int*) { return false; }
int fa_sapp_monitors(fa_sapp_monitor*, int) { return 0; }
double fa_sapp_display_refresh_hz(void) { return 90.0; }
bool fa_sapp_move_to_monitor(int) { return false; }
bool fa_sapp_set_borderless(bool) { return false; }
bool fa_sapp_is_borderless(void) { return false; }
bool fa_sapp_set_window_size(int, int) { return false; }
bool fa_sapp_safe_insets(float*, float*, float*, float*) { return false; }
bool fa_sapp_set_vsync(bool) { return false; }
void fa_sapp_set_minimised_wait(bool) {}
bool fa_sapp_set_dock_icon(const unsigned char*, int, int) { return false; }
void* fa_sapp_macos_view(void) { return nullptr; }
void* fa_sapp_ios_textfield(void) { return nullptr; }
void fa_sapp_macos_key_down(const void*, bool) {}
bool fa_sapp_set_class_name(const char*) { return false; }
bool fa_sapp_native_window(void** window, void** display) {
    if (window) *window = nullptr;
    if (display) *display = nullptr;
    return false;
}
bool fa_sapp_gl_surface_release(char* err, size_t errLen) {
    if (err && errLen) std::snprintf(err, errLen, "this platform draws with Metal");
    return false;
}
bool fa_sapp_gl_surface_restore(char* err, size_t errLen) { return fa_sapp_gl_surface_release(err, errLen); }
void fa_sapp_gl_surface_discard(void) {}
int fa_sapp_gl_surface_state(void) { return 0; }
void fa_sapp_gl_surface_set_window_listener(void (*)(void*, void*), void*) {}
void fa_sapp_window_claimed(void) {}
void fa_sapp_window_returned(void) {}
int fa_sapp_set_swapchain_kind(int, bool) { return 0; }
int fa_sapp_swapchain_kind(void) { return 0; }
bool fa_sapp_edr(fa_sapp_edr_screen*) { return false; }
// The compositor asks for every frame, so the loop never sleeps, and there is no window to follow.
bool fa_sapp_loop_can_sleep(void) { return false; }
bool fa_sapp_window_hidden(void) { return false; }
int fa_sapp_display_fd(void) { return -1; }
bool fa_sapp_input_pending(void) { return false; }
bool fa_sapp_take_expose(void) { return false; }
void fa_sapp_loop_hold_present(bool) {}
void fa_sapp_loop_pause(double) {}
void fa_sapp_loop_resume(void) {}
void fa_sapp_loop_kick(bool (*)(void)) {}
void fa_sapp_watch_appearance(void (*)(void)) {}
void fa_sapp_x11_set_dpi(float) {}

}  // extern "C"
