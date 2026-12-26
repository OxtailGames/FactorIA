// The C side of the visionOS app's Swift shell (platforms/visionos/shell/FactoriaApp.swift), which imports this as its
// bridging header: SwiftUI owns the app and its scenes, and everything else is the engine's (app_visionos.mm). Only for
// the visionOS SDK.
// An include guard, not `#pragma once`: swiftc reads this file as the main file of the bridging header.
#ifndef FA_PLATFORM_VISIONOS_SHELL_H
#define FA_PLATFORM_VISIONOS_SHELL_H

#import <CompositorServices/CompositorServices.h>
#import <UIKit/UIKit.h>
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Asks the player for the game's description (sokol_main), once. Main thread, before any scene.
void fa_visionos_start(void);
// Info.plist FAImmersionStyle is "mixed": the real room shows where the game draws nothing.
bool fa_visionos_mixed(void);
// Info.plist FAFoveation: the compositor's layer is asked for a rasterization rate map.
bool fa_visionos_foveation(void);
// The size the game asks of its window, in points (a flat game).
int fa_visionos_window_width(void);
int fa_visionos_window_height(void);
// The view of the window of a flat game.
UIView* _Nonnull fa_visionos_make_view(void);
// SwiftUI's scene phase: 0 background, 1 inactive, 2 active.
void fa_visionos_scene_phase(int phase);
// The immersive space's layer is up: starts the game's loop on a thread of its own and returns.
void fa_visionos_render(cp_layer_renderer_t _Nonnull renderer);
// A pinch among the events of the immersive space's onSpatialEvent. `id` names it while it lasts; `phase` 0 active,
// 1 ended, 2 cancelled; `chirality` 1 left, 2 right, 0 the system does not say. `ray` is the origin and the direction
// of its selection ray (6 floats), `pose` the position and the quaternion (x y z w) of the pinching fingers (7 floats),
// each NULL when the event has none. Metres of the immersive space. Main thread.
void fa_visionos_pinch(uint64_t id, int phase, int chirality, const float* _Nullable ray, const float* _Nullable pose);

#ifdef __cplusplus
}
#endif

#endif  // FA_PLATFORM_VISIONOS_SHELL_H
