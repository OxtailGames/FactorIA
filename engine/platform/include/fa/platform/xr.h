// fa::xr: a headset, through the OpenXR runtime installed on the machine (docs/design/XR.md). The engine finds the
// runtime itself and ships no loader. A game that never asks pays nothing: no library is opened and no memory is
// taken until Session::start or probe.
//
//     fa::xr::Session session;
//     if (auto started = session.start(); !started) log(started.error().to_string());
//     while (running) {
//         session.poll();                                  // every frame of the game, headset or not
//         if (fa::xr::Frame frame = session.begin_frame()) {  // waits for the headset's next frame
//             place_camera(frame.data().head);
//         }                                                // the frame ends here, also on an early return
//     }
//
// Threads: a Session and its frames belong to one thread, the game's. begin_frame blocks until the runtime wants the
// next frame, which is what paces a game in a headset. probe may be called from any thread.
//
// Space: metres, right handed, +Y up, -Z forward, the engine's own axes (fa/core/math.h). OpenXR uses the same ones,
// so a pose is copied, never mirrored.
#pragma once

#include <array>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/platform/anchors.h"
#include "fa/platform/real_sense.h"
#include "fa/platform/room.h"
#include "fa/platform/xr_types.h"  // SessionState, Pose, Tracking

namespace fa::xr {

// Where the origin of the tracked poses is wanted. The runtime may not have it: Info::originSpace says what it got.
enum class OriginSpace : u8 {
    Floor,  // on the floor under the player, else the middle of the room, else at the height of the head
    Stage,  // the middle of the room on its floor, else under the player, else at the height of the head
    Local,  // at the height of the head where the session started (a seated game)
};

// The angles of one eye's view from its forward axis, in radians. left and down are negative in a symmetric view.
struct Fov {
    float left = 0, right = 0, up = 0, down = 0;
};

struct Eye {
    Pose pose;
    Fov fov;
};

// A rectangle of a layer's framebuffer, in its pixels, origin bottom left (as WebGL counts).
struct LayerViewport {
    int x = 0, y = 0, width = 0, height = 0;
};

// Of a session in a browser: the framebuffer the eyes are drawn into (the XRWebGLLayer's), valid while this frame is open.
struct PageLayer {
    u32 framebuffer = 0;  // the GL name of the framebuffer; 0: none (every native session)
    int width = 0, height = 0;
    std::array<LayerViewport, 2> eyes{};  // left, right
};

struct FrameData {
    i64 displayTime = 0;    // when the frame will be seen: nanoseconds of the runtime's clock
    i64 displayPeriod = 0;  // nanoseconds between two frames of the display
    i64 posesReadTime = 0;  // when the poses below were read, on the same clock as displayTime; 0: not known
    bool shouldRender = false;
    Pose head;
    std::array<Eye, 2> eyes{};                  // left, right
    u32 eyeCount = 0;                           // 0 when the views could not be located
    std::array<HandState, kHandCount> hands{};  // left, right, at displayTime
    Pose gaze;                                  // SessionOptions::eyeGaze and a headset that has it
    PageLayer layer;                            // of a browser's session (fa/platform/webxr.h)
    real_depth::Frame depth;                    // Session::set_depth_wanted and a source that measures it
    real_light::Estimate light;                 // Session::set_light_wanted, likewise
};

// The pictures of the two eyes and their depth, for a session whose compositor takes them from the engine (visionOS's
// Compositor Services, Session::takes_eye_images): textures of the graphics layer the engine draws with (an
// id<MTLTexture> on Metal), valid until the frame is ended.
struct EyeImages {
    std::array<const void*, 2> color{};  // display values (sRGB encoded); color[0] null: there is no picture
    // R32F: window depth 0 (at nearZ) to 1 (at farZ), 1 where nothing opaque was drawn. Null: the depth was not kept.
    std::array<const void*, 2> depth{};
    float nearZ = 0, farZ = 0;  // metres
    // The colour's alpha is how much the picture covers of the room, the colour premultiplied by it (a frame that sees
    // through; the session says it, not the renderer). Otherwise the picture covers everything and its alpha is not read.
    bool covered = false;
};

// The room the player marked, centred on the stage origin, in metres.
struct StageBounds {
    float width = 0;  // along X
    float depth = 0;  // along Z
};

// What is installed and what a session found. Members past `runtimeName` are filled as far as `problem` allowed.
struct Info {
    bool installed = false;  // a runtime manifest was found
    std::string source;      // where the manifest came from: "XR_RUNTIME_JSON", "registry", "active_runtime"...
    std::string manifest;    // its path (UTF-8)
    std::string library;     // the runtime's library (UTF-8)
    std::string runtimeName;
    std::string runtimeVersion;
    std::string apiVersion;               // of the OpenXR instance: "1.0" or "1.1"
    std::vector<std::string> extensions;  // every extension the runtime offers, sorted

    bool headset = false;  // the runtime sees a head mounted display
    std::string system;    // its name
    u32 vendorId = 0;
    bool orientationTracking = false;
    bool positionTracking = false;
    u32 eyeCount = 0;
    u32 eyeWidth = 0, eyeHeight = 0;  // the size the runtime recommends for each eye's image
    u32 maxEyeWidth = 0, maxEyeHeight = 0;
    std::vector<std::string> blendModes;  // "opaque", "additive", "alphaBlend"
    std::string blendMode;                // the one a session uses
    // Of a session: how the headset can show the real world, "alphaBlend", "additive" or "layer" (XR_FB_passthrough);
    // "" when it cannot.
    std::string passthrough;

    bool spacesKnown = false;                  // reference spaces can only be listed by a session
    std::vector<std::string> referenceSpaces;  // "view", "local", "localFloor", "stage"
    std::string originSpace;                   // of a session: the space poses are given in
    bool floorOrigin = false;                  // of a session: y = 0 is the floor
    std::optional<StageBounds> stageBounds;

    // Of a session: the interaction profile of each hand ("" while the runtime has none: no controller yet).
    std::array<std::string, kHandCount> profiles;
    bool handTracking = false;      // the runtime and the headset track bare hands
    bool hover = true;              // false: a bare hand points from afar only while it pinches (visionOS)
    bool environmentDepth = false;  // how far the real surroundings are can be measured (SessionOptions::depth)
    bool environmentDepthWithoutHands = false;  // ... and the player's hands can be left out of it
    bool lightEstimation = false;               // the light of the real surroundings can be estimated
    bool eyeGaze = false;                       // the eyes are followed (asked for, and granted)
    std::string eyeGazeProblem;                 // asked for and not given: why
    float refreshRate = 0.0f;                   // the display's, 0 when the runtime does not tell
    std::vector<float> refreshRates;            // the ones the display takes (empty: not told)
    std::string performanceProblem;             // a refresh rate or level asked for and not given: why
    std::string inputProblem;                   // why the session has no controllers

    SessionState state = SessionState::Off;  // of the session of this process
    // Of a session whose images reach the headset (its graphics binding says them); empty otherwise.
    std::string graphicsApi;  // "d3d11", "d3d12", "vulkan", "opengl"
    std::string gpu;          // the GPU that draws them
    std::string imageFormat;  // of the swapchain images
    u32 imageWidth = 0, imageHeight = 0;
    u32 imageCount = 0;            // images of each eye's swapchain
    std::optional<Error> problem;  // why the rest is missing
};

class GraphicsBinding;  // how a session gets images from a graphics API (fa/platform/xr_binding.h)

// A runtime opened before its session exists: a graphics API asks it which GPU to make (xr::prepare).
struct PreparedRuntime;

struct SessionOptions {
    std::string applicationName = "FactorIA";  // what the runtime's menus call the game
    u32 applicationVersion = 1;
    std::filesystem::path runtimeManifest;  // empty: the machine's active runtime
    OriginSpace origin = OriginSpace::Floor;
    std::vector<std::string> requiredExtensions;  // start() fails when the runtime has not one of them
    std::vector<std::string> optionalExtensions;  // enabled when the runtime has them
    // Null: a session without images (XR_MND_headless), which only the runtimes that offer it can make.
    std::shared_ptr<GraphicsBinding> graphics;
    bool handTracking = true;  // follow bare hands where the headset can
    bool room = false;         // the game uses the player's room: a browser is asked for planes and meshes
    bool anchors = false;      // the game keeps anchors: the headset or browser is asked for them
    bool depth = false;        // real things hide virtual ones: the headset or browser is asked for their depth
    bool light = false;        // the light of the real surroundings lights the game: it is asked for likewise
    bool eyeGaze = false;      // follow the eyes: stores and Android ask the player for it, so only a game that uses it
    // What to ask of the headset once the session exists, where its runtime has the extension (docs/XR.md). 0 and ""
    // leave the runtime's choice.
    float refreshRate = 0.0f;  // display refreshes per second (XR_FB_display_refresh_rate)
    std::string cpuLevel;      // "powerSavings", "sustainedLow", "sustainedHigh" or "boost"
    std::string gpuLevel;      // (XR_EXT_performance_settings)
    // From prepare(): start() takes its runtime instead of opening another one.
    std::shared_ptr<PreparedRuntime> prepared;
    // Of a browser's headset (docs/XR.md, "On the web"); a native session reads none of it.
    struct Page {
        bool augmented = false;                      // "immersive-ar" instead of "immersive-vr"
        std::string buttonText = "Enter VR";         // of the page's button, already translated
        std::string buttonColor = "#ffffff";         // its text, a CSS colour
        std::string buttonBackground = "#000000c0";  // behind it, a CSS colour
        bool buttonCentre = false;                   // in the middle of the page instead of at the bottom
        float framebufferScale = 1.0f;               // XRWebGLLayer framebufferScaleFactor
        float foveation = -1.0f;                     // fixed foveation 0..1; negative: the browser's own
        bool buttonOnly = false;                     // wait for the button even inside a gesture of the player's
    };
    Page page;
};

// Opens the runtime `options` name, with the instance extensions of their graphics binding, and calls the binding's
// requirements(). For a graphics API whose device has to be made on the headset's GPU: it is done before the device
// exists, and the result goes into SessionOptions::prepared.
Result<std::shared_ptr<PreparedRuntime>> prepare(const SessionOptions& options);

struct PollResult {
    std::vector<SessionState> changes;  // every state passed through since the last poll, oldest first
    bool recentred = false;             // the runtime moved the origin or the room's bounds (the player recentred)
    bool closedByRuntime = false;       // the session ended because the player or the runtime closed it, not stop()
};

namespace detail {
class Backend;
}

// One frame of the headset, from xrWaitFrame and xrBeginFrame to xrEndFrame. A frame that was begun is always ended:
// by end(), by the destructor or by the session when it goes away.
class Frame {
public:
    Frame() = default;
    Frame(Frame&& other) noexcept;
    Frame& operator=(Frame&& other) noexcept;
    Frame(const Frame&) = delete;
    Frame& operator=(const Frame&) = delete;
    ~Frame();

    explicit operator bool() const { return serial_ != 0; }  // a frame was begun and is not ended yet
    const FrameData& data() const { return data_; }
    Result<void> end();  // hands the frame to the runtime; nothing for an empty frame

private:
    friend class Session;
    std::weak_ptr<detail::Backend> backend_;
    u64 serial_ = 0;
    FrameData data_{};
};

class Session {
public:
    Session() = default;
    ~Session();
    Session(Session&&) noexcept = default;
    Session& operator=(Session&& other) noexcept;
    Session(const Session&) = delete;
    Session& operator=(const Session&) = delete;

    // Finds the runtime, opens it and creates a session. The state is then Waiting; frames are wanted once poll() has
    // seen the runtime get ready. An error leaves the state Error and nothing open. One session per process.
    Result<void> start(const SessionOptions& options = {});
    // In a browser a session needs a gesture of the player: true while start() waits for it (the state stays Off and the
    // page shows its button). stop() ends the wait.
    bool pending() const;
    // Of pending(): the click came and the browser is asking the player. Another start() now would lose the session the
    // player is about to allow.
    bool asking() const;
    // The text of the page's button while it waits (the game's language may change meanwhile).
    void relabel(const std::string& buttonText);
    // Reads the runtime's events and begins and ends the session when it says so. Cheap; call it every game frame.
    PollResult poll();
    // Asks the runtime to end the session: the state goes through Stopping to Off over the next polls. A session that
    // is not running is closed at once.
    void stop();
    void close();  // ends everything now, without waiting for the runtime
    // Waits for the runtime's next frame and begins it. Empty when the session is not running or a frame is open.
    Frame begin_frame();
    // A session over an operating system's compositor reads the newest poses just before the picture is drawn: waits
    // until the system wants them and reads them again into `frame.data()`. True when it changed (once per frame);
    // nothing happens elsewhere, where begin_frame() already gave the poses to draw with.
    bool latch(Frame& frame);
    // True when the session shows the eyes' pictures the engine hands it (submit) instead of swapchains or a window.
    bool takes_eye_images() const;
    // True when what the player sees of the pictures handed over is said by their depth: where EyeImages::depth has 1
    // (nothing drawn) the room shows. Without a depth the pictures cover the whole view.
    bool blends_by_depth() const;
    // The pictures of the open frame's eyes, before it is ended.
    void submit(Frame& frame, const EyeImages& images);

    // Whether the frame being drawn shows the real world behind its images (Info::passthrough says how the headset
    // can): their alpha, premultiplied, then says where. Read when the frame ends.
    void set_passthrough(bool on);

    // Whether the game wants the player's room (fa/platform/room.h). A headset that can tell it is asked from then on,
    // which is when a system asks the player for the permission; room() is null until it answers, and where it cannot.
    void set_room_wanted(bool on);
    // Whether the frames to come want the depth of the real surroundings (FrameData::depth, where SessionOptions::depth
    // was set and Info::environmentDepth says it can be had; `hands` false asks for it with the player's hands left out)
    // and the estimate of their light (FrameData::light, Info::lightEstimation).
    void set_depth_wanted(bool on, bool hands);
    void set_light_wanted(bool on);
    real_room::RoomPtr room() const;
    // Where the player's permission stands for the room or the anchors. Where the headset asks while the app runs
    // (Android), the first call asks them. Unavailable: this headset or browser does not have it.
    Access access(Need need);
    // Asks the headset for an anchor (fa/platform/anchors.h), in the tracking origin's space. False when this headset
    // or browser keeps none (or SessionOptions::anchors is off); anchors() then stays null.
    bool anchor_request(const anchors::Request& request);
    anchors::SetPtr anchors() const;

    // Vibrates the controller of one hand: amplitude 0..1, `seconds` (0: the shortest pulse it has), `frequency` in
    // hertz (0: the controller's own). Nothing without a controller, or while the game is not focused.
    void haptic(Hand hand, float amplitude, float seconds, float frequency = 0.0f);
    void stop_haptics();  // both hands
    void stop_haptics(Hand hand);

    SessionState state() const;
    bool running() const;  // the runtime wants frames
    Error error() const;   // why the state is Error or Lost; empty otherwise
    Info info() const;     // empty before start()

private:
    std::shared_ptr<detail::Backend> backend_;  // null until start()
};

// The manifest used wherever none is given, for tools and tests (empty again: the machine's active runtime).
void set_default_runtime_manifest(const std::filesystem::path& manifest);

// Looks at what is installed and closes everything it opened before it returns. While a session of this process is
// live, answers what that session found (a runtime allows one instance). `runtimeManifest` empty: the active runtime.
Info probe(const std::filesystem::path& runtimeManifest = {});

}  // namespace fa::xr
