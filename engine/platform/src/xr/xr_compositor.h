// A headset whose operating system composites the game's pictures itself (visionOS's Compositor Services): the session
// behind fa::xr::Session is made of the frame calls of a Host, which the app shell registers before the engine starts.
// compositor_host_visionos.mm is the real one; the tests have a fake.
#pragma once

#include <array>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/platform/xr.h"
#include "xr/xr_vision.h"

namespace fa::xr::detail {
class Backend;
}

namespace fa::xr::compositor {

// One frame's times, in nanoseconds of the host's clock (Host::now).
struct Timing {
    i64 presentation = 0;  // when the frame will be seen: the time the device's pose is predicted for
    i64 optimalInput = 0;  // when the newest input is wanted: latch() waits until then
    i64 trackable = 0;     // the time hands and controllers are predicted for; 0: `presentation`
};

struct View {
    Mat4 deviceFromView = Mat4::identity();  // the eye in the device (right, up, back)
    Mat4 projection = Mat4::identity();      // the compositor's: its x and y say the field of view
};

// The pictures the compositor wants for one frame.
struct Drawable {
    u32 viewCount = 0;  // 1 (a simulator: the engine's second eye is the first) or 2
    std::array<View, 2> views{};
    u32 width = 0, height = 0;  // of one view's texture, in pixels
    i64 presentation = 0;       // the drawable's own; 0: Timing::presentation
};

enum class LayerState : u8 {
    Paused,      // nothing is shown: no frame is wanted (the headset is off, the app is in the background)
    Running,     // frames are wanted
    Invalidated  // the layer is gone for good: the session ends
};

// What ARKit measures beyond the device's pose. Each has a provider of its own, run from the first time the game uses
// it, once the player has said yes where visionOS asks.
enum class Sense : u8 { Hands, Room, Anchors, Light, Controllers };

class Host {
public:
    virtual ~Host() = default;
    virtual std::string system_name() const = 0;  // "Apple Vision Pro", "the visionOS simulator"
    virtual std::string gpu_name() const = 0;
    virtual bool mixed() const = 0;  // the real world shows where the game draws nothing
    virtual LayerState state() = 0;
    virtual i64 now() = 0;
    virtual Result<void> start_tracking() = 0;  // the device's pose in the world
    virtual void stop_tracking() = 0;
    virtual bool next_frame(Timing& timing) = 0;  // the frame to draw next; false: none now
    virtual void start_update() = 0;
    virtual void end_update() = 0;
    virtual void wait_until(i64 time) = 0;
    // Begins the submission of the frame and takes its drawable. False: the compositor gave none, and the submission
    // is already ended.
    virtual bool start_submission(Drawable& drawable) = 0;
    // The device in the world (originFromDevice) at `time`; nothing while it is not tracked. The host keeps what it
    // answered for present().
    virtual std::optional<Mat4> device_anchor(i64 time) = 0;
    // Shows `images` (color[0] null: black, or the room in a mixed space) in the drawable of the last start_submission
    // and ends the submission.
    virtual void present(const EyeImages& images) = 0;

    // The rest has a default of "not there". Unavailable: the device has no such provider, or the app's Info.plist has
    // no usage text for it (visionOS would end an app that asked without one). NotAsked: start() would ask.
    virtual Access access(Sense) { return Access::Unavailable; }
    virtual void start(Sense) {}  // asks the player once, then runs the provider; nothing when it already does
    // The hands and the spatial controllers as they will be at `time`, in ARKit's origin space.
    virtual void sample(i64 /*time*/, std::array<vision::RawHand, 2>&, std::array<vision::RawController, 2>&) {}
    virtual std::vector<vision::PinchEvent> take_pinches() { return {}; }
    virtual real_room::RoomPtr room(Vec3 /*centre*/) { return nullptr; }
    virtual real_light::Estimate light() { return {}; }
    virtual vision::AnchorPlatform* anchor_platform() { return nullptr; }
    // False while the device's world tracking has not begun: a request made now would be refused, so it waits.
    virtual bool anchors_ready() { return true; }
    virtual std::vector<vision::AnchorEvent> take_anchor_events() { return {}; }
    virtual void haptic(Hand, float /*amplitude*/, float /*seconds*/, float /*frequency*/) {}
    virtual void stop_haptics(Hand) {}
};

// The host of this process; null (the default) where no compositor takes the game's pictures.
void set_host(std::shared_ptr<Host> host);
std::shared_ptr<Host> host();

std::shared_ptr<detail::Backend> make_backend(std::shared_ptr<Host> host);  // the Backend of Session::start
// What xr::probe() answers with a host: the live session's info while there is one.
Info probe(Host& host);

}  // namespace fa::xr::compositor
