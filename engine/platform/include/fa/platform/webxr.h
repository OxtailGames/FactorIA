// The headset of a web page (WebXR), behind the same fa::xr::Session as a native runtime (docs/design/XR.md, "In the
// browser"). A game never sees this file: the provider is chosen inside Session.
//
// The provider is split in two so that all of it but the JavaScript is tried on a desktop: the page (web::Page) asks the
// browser and writes what it reports, as one JSON status and, in each frame of the headset, a flat array of numbers;
// everything that reads them is portable C++. In the web player the page is platforms/web/webxr.js; a test installs its
// own with set_page.
#pragma once

#include <cstddef>
#include <memory>
#include <string>

#include "fa/core/json.h"
#include "fa/platform/xr.h"

// The web player with headsets in it (not the playable profile, whose mask has no Feature::XR, bit 17).
#if defined(__EMSCRIPTEN__) && (!defined(FA_FEATURES_FIXED) || ((FA_FEATURES_FIXED >> 17) & 1))
#define FA_WEB_XR 1
#endif

namespace fa::xr::web {

// ---- the numbers of one frame (platforms/web/webxr.js writes them in this order) ----------------------------------------
inline constexpr double kFrameVersion = 1;
inline constexpr std::size_t kMaxSources = 4;  // two hands and the pointers of a gaze-and-pinch system
inline constexpr std::size_t kMaxButtons = 8;  // of a source's gamepad
inline constexpr std::size_t kWebJoints = 25;  // the joints of a WebXR hand: ours without the palm
inline constexpr std::size_t kPoseSize = 8;  // flags (1: there is one, 2: its position is emulated), x y z, qx qy qz qw
inline constexpr std::size_t kViewSize =
    kPoseSize + 16 + 4;  // pose, projection matrix (column major), viewport x y w h
// handedness (0 none, 1 left, 2 right), target ray mode (RayMode), has a hand, button count, per button {value,
// 1 pressed | 2 touched}, axis count, 4 axes, grip pose, target ray pose, per joint {pose, radius}
inline constexpr std::size_t kSourceSize = 4 + 2 * kMaxButtons + 1 + 4 + 2 * kPoseSize + kWebJoints * (kPoseSize + 1);
// version, time (ms), frame rate, framebuffer name, width, height, view count, source count and three unused numbers; then
// the head's pose, two views and kMaxSources sources.
inline constexpr std::size_t kHeadAt = 11;
inline constexpr std::size_t kViewsAt = kHeadAt + kPoseSize;
inline constexpr std::size_t kSourcesAt = kViewsAt + 2 * kViewSize;
inline constexpr std::size_t kFrameSize = kSourcesAt + kMaxSources * kSourceSize;

// The largest side of the depth picture the page samples for a view.
inline constexpr int kDepthSide = 160;
// Page::depth: width and height, then each view's width * height distances.
inline constexpr std::size_t kDepthSize = 2 + 2 * static_cast<std::size_t>(kDepthSide) * kDepthSide;
// Page::light: the first spherical harmonic (rgb), the direction towards the main light (xyz), its intensity (rgb) and
// the orientation of the space those two are in (qx qy qz qw).
inline constexpr std::size_t kLightSize = 13;

enum class RayMode : u8 { Gaze, TrackedPointer, Screen, TransientPointer };

class Page {
public:
    virtual ~Page() = default;
    // Asks for a session: {"id": n, "mode": "immersive-vr" | "immersive-ar", "required": [features], "optional":
    // [features], "scale": n, "foveation": n, "button": {"text", "color", "background", "centre"}}. Without a gesture of
    // the player the page shows its button and asks when it is clicked.
    virtual void request(const std::string& json) = 0;
    virtual void end() = 0;  // ends the session, or stops waiting for the click
    // What the page knows, as JSON (the members webxr.js documents). "" before it looked.
    virtual std::string status() = 0;
    // Writes the numbers of the frame the browser is giving now; 0 outside one (or when `capacity` is too small).
    virtual std::size_t frame(double* out, std::size_t capacity) = 0;
    // The room of the frame being given, as JSON ({"pieces": [...]}, fa/platform/room.h), when it changed since the
    // last call; "" otherwise, and where the browser finds no planes or meshes.
    virtual std::string room() { return ""; }
    // Anchors (fa/platform/anchors.h), inside a frame: `asks` is "" or what the game asked since the last call, [{"do":
    // "create"|"load"|"save"|"remove", "name", "position", "rotation", "id"}] ("id": what the browser called a saved
    // one). Returns {"anchors": [...]} as anchors::to_json writes it when that changed since the last call, else "".
    virtual std::string anchors(const std::string& asks) {
        (void)asks;
        return "";
    }
    // The depth of the real world in the frame being given: width and height, then for each of the two views width *
    // height distances in metres along the view's forward axis (0: not measured), rows from the top. Returns the numbers
    // written; 0 where the browser gives the CPU none.
    virtual std::size_t depth(float* out, std::size_t capacity) {
        (void)out;
        (void)capacity;
        return 0;
    }
    // The browser's estimate of the light in the frame being given (kLightSize numbers); 0 where it has none.
    virtual std::size_t light(double* out, std::size_t capacity) {
        (void)out;
        (void)capacity;
        return 0;
    }
    virtual void haptic(int hand, double amplitude, double milliseconds) = 0;  // amplitude 0: stops
    virtual void relabel(const std::string& buttonText) = 0;
};

// The page of this process: in the web player the browser's (null when the build has no headsets); elsewhere what a test
// installed with set_page, else null. Safe from any thread.
#if defined(__EMSCRIPTEN__) && !defined(FA_WEB_XR)
inline std::shared_ptr<Page> page() { return nullptr; }  // the playable: all that asks for a page is left out
#else
std::shared_ptr<Page> page();
#endif
void set_page(std::shared_ptr<Page> page);  // null: back to none

// What xr.info says of a page: the browser's support and, while it has a session, what the session found.
Info probe(Page& page);

// One frame of the browser as a FrameData; false when `numbers` is no frame. Every value is checked: a page says what it
// likes. `handTracking` is set when a source has joints.
bool decode_frame(const double* numbers, std::size_t count, FrameData& out, bool& handTracking);

#if defined(__EMSCRIPTEN__)
// Before the window's graphics context is made (player/main.cpp): the browser is asked what it supports, and with
// `xrContext` the context is created on the headset's GPU (xrCompatible).
void prepare_browser(bool xrContext);
#endif

}  // namespace fa::xr::web
