// fa::xr::Session, Frame and probe over OpenXR: the life of a session as the runtime drives it (docs/design/XR.md,
// "Session states" and "Frames and threads").
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <mutex>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/xr.h"
#include "fa/platform/openxr.h"
#include "fa/platform/webxr.h"
#include "xr/xr_backend.h"
#include "xr/xr_compositor.h"
#include "fa/platform/xr_binding.h"
#include "xr/xr_discovery.h"
#include "xr/xr_input.h"
#include "xr/xr_passthrough.h"
#include "xr/xr_performance.h"
#include "xr/xr_anchors_fb.h"
#include "xr/xr_env_depth.h"
#include "xr/xr_planes.h"
#include "xr/xr_system.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

using namespace openxr;

struct PreparedRuntime {
    std::unique_ptr<Runtime> runtime;  // taken by the session that starts with it
};

namespace {

// One runtime instance per process: whoever opens one holds `opening`, and a live session is listed here for probe().
struct Registry {
    std::mutex opening;
    std::mutex mutex;  // of the members below
    const void* owner = nullptr;
    Info live;
    std::filesystem::path defaultManifest;
};

Registry& registry() {
    static Registry* r = new Registry;  // never destroyed: a session of static life may end after it
    return *r;
}

// A browser has no OpenXR runtime: the web player leaves this backend out (WebXR is webxr.cpp).
#if !defined(__EMSCRIPTEN__)
// Deterministic caps on what one call reads: far above what a runtime sends.
constexpr int kMaxEventsPerPoll = 128;
constexpr std::size_t kMaxStateChanges = 64;  // kept for a game that does not poll
constexpr std::uint32_t kMaxListed = 64;      // view configurations, views, blend modes, reference spaces

class HeadlessBinding final : public GraphicsBinding {
public:
    std::string_view extension() const override { return XR_MND_HEADLESS_EXTENSION_NAME; }
    Result<void> requirements(Runtime&, XrSystemId) override { return {}; }
    const void* session_binding() override { return nullptr; }
};

std::filesystem::path manifest_to_use(const std::filesystem::path& given) {
    if (!given.empty()) return given;
    std::lock_guard lock(registry().mutex);
    return registry().defaultManifest;
}

XrPosef identity_pose() {
    XrPosef p{};
    p.orientation.w = 1.0f;
    return p;
}

// The same axes on both sides (metres, right handed, +Y up, -Z forward): a pose is copied. What a runtime has not
// located, or numbers that are not numbers, stay at the origin and are marked invalid.
float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

const char* blend_name(XrEnvironmentBlendMode mode) {
    switch (mode) {
        case XR_ENVIRONMENT_BLEND_MODE_OPAQUE: return "opaque";
        case XR_ENVIRONMENT_BLEND_MODE_ADDITIVE: return "additive";
        case XR_ENVIRONMENT_BLEND_MODE_ALPHA_BLEND: return "alphaBlend";
        default: return "";
    }
}

const char* space_name(XrReferenceSpaceType type) {
    switch (type) {
        case XR_REFERENCE_SPACE_TYPE_VIEW: return "view";
        case XR_REFERENCE_SPACE_TYPE_LOCAL: return "local";
        case XR_REFERENCE_SPACE_TYPE_STAGE: return "stage";
        case XR_REFERENCE_SPACE_TYPE_LOCAL_FLOOR: return "localFloor";
        default: return "";
    }
}

struct System {
    XrSystemId id = XR_NULL_SYSTEM_ID;
    std::vector<XrViewConfigurationView> views;
    XrEnvironmentBlendMode blend = XR_ENVIRONMENT_BLEND_MODE_OPAQUE;
};

// The two-call idiom: how many there are, then the list, both capped.
template <class T, class Call>
XrResult list(std::vector<T>& out, const T& blank, Call&& call) {
    std::uint32_t count = 0;
    XrResult r = call(0u, &count, static_cast<T*>(nullptr));
    if (!succeeded(r)) return r;
    out.assign(std::min(count, kMaxListed), blank);
    if (out.empty()) return r;
    const auto capacity = static_cast<std::uint32_t>(out.size());
    r = call(capacity, &count, out.data());
    out.resize(succeeded(r) ? std::min(count, capacity) : 0);
    return r;
}

// The head mounted display of the runtime, filled into `info` as far as it goes.
Result<System> query_system(Runtime& rt, Info& info) {
    System system;
    XrSystemGetInfo get{};
    get.type = XR_TYPE_SYSTEM_GET_INFO;
    get.formFactor = XR_FORM_FACTOR_HEAD_MOUNTED_DISPLAY;
    XrResult r = rt.api.xrGetSystem(rt.instance, &get, &system.id);
    if (r == XR_ERROR_FORM_FACTOR_UNAVAILABLE)
        return Error{"the OpenXR runtime " + rt.name + " sees no headset",
                     "connect the headset, switch it on, put it on and try again"};
    if (r == XR_ERROR_FORM_FACTOR_UNSUPPORTED)
        return Error{"the OpenXR runtime " + rt.name + " has no head mounted display",
                     "make the runtime of your headset the active one"};
    if (!succeeded(r)) return rt.failure("xrGetSystem", r);
    info.headset = true;

    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    r = rt.api.xrGetSystemProperties(rt.instance, system.id, &properties);
    if (!succeeded(r)) return rt.failure("xrGetSystemProperties", r);
    info.system = runtime_text(properties.systemName, XR_MAX_SYSTEM_NAME_SIZE);
    info.vendorId = properties.vendorId;
    info.orientationTracking = properties.trackingProperties.orientationTracking != 0;
    info.positionTracking = properties.trackingProperties.positionTracking != 0;

    std::vector<XrViewConfigurationType> configurations;
    r = list(configurations, XR_VIEW_CONFIGURATION_TYPE_NONE,
             [&](std::uint32_t capacity, std::uint32_t* count, XrViewConfigurationType* out) {
                 return rt.api.xrEnumerateViewConfigurations(rt.instance, system.id, capacity, count, out);
             });
    if (!succeeded(r)) return rt.failure("xrEnumerateViewConfigurations", r);
    if (std::find(configurations.begin(), configurations.end(), XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO) ==
        configurations.end())
        return Error{"the headset of the OpenXR runtime " + rt.name + " has no stereo view (one image per eye)",
                     "the engine draws to head mounted displays with two eyes"};

    XrViewConfigurationView blankView{};
    blankView.type = XR_TYPE_VIEW_CONFIGURATION_VIEW;
    r = list(system.views, blankView, [&](std::uint32_t capacity, std::uint32_t* count, XrViewConfigurationView* out) {
        return rt.api.xrEnumerateViewConfigurationViews(
            rt.instance, system.id, XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO, capacity, count, out);
    });
    if (!succeeded(r)) return rt.failure("xrEnumerateViewConfigurationViews", r);
    if (system.views.size() != 2)
        return Error{"the OpenXR runtime " + rt.name + " describes " + std::to_string(system.views.size()) +
                         " views of a stereo headset instead of 2",
                     "update the headset's software"};
    info.eyeCount = 2;
    info.eyeWidth = system.views[0].recommendedImageRectWidth;
    info.eyeHeight = system.views[0].recommendedImageRectHeight;
    info.maxEyeWidth = system.views[0].maxImageRectWidth;
    info.maxEyeHeight = system.views[0].maxImageRectHeight;

    std::vector<XrEnvironmentBlendMode> modes;
    r = list(modes, XR_ENVIRONMENT_BLEND_MODE_OPAQUE,
             [&](std::uint32_t capacity, std::uint32_t* count, XrEnvironmentBlendMode* out) {
                 return rt.api.xrEnumerateEnvironmentBlendModes(
                     rt.instance, system.id, XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO, capacity, count, out);
             });
    if (!succeeded(r)) return rt.failure("xrEnumerateEnvironmentBlendModes", r);
    if (modes.empty()) return Error{"the OpenXR runtime " + rt.name + " offers no environment blend mode", ""};
    system.blend = std::find(modes.begin(), modes.end(), XR_ENVIRONMENT_BLEND_MODE_OPAQUE) != modes.end()
                       ? XR_ENVIRONMENT_BLEND_MODE_OPAQUE
                       : modes.front();
    for (XrEnvironmentBlendMode mode : modes)
        if (*blend_name(mode)) info.blendModes.emplace_back(blend_name(mode));
    info.blendMode = blend_name(system.blend);
    return system;
}

Result<std::vector<XrReferenceSpaceType>> query_spaces(Runtime& rt, XrSession session, Info& info) {
    std::vector<XrReferenceSpaceType> types;
    const XrResult r = list(types, XR_REFERENCE_SPACE_TYPE_LOCAL,
                            [&](std::uint32_t capacity, std::uint32_t* count, XrReferenceSpaceType* out) {
                                return rt.api.xrEnumerateReferenceSpaces(session, capacity, count, out);
                            });
    if (!succeeded(r)) return rt.failure("xrEnumerateReferenceSpaces", r);
    info.spacesKnown = true;
    info.referenceSpaces.clear();
    for (XrReferenceSpaceType type : types)
        if (*space_name(type)) info.referenceSpaces.emplace_back(space_name(type));
    return types;
}

bool offers(const std::vector<XrReferenceSpaceType>& types, XrReferenceSpaceType type) {
    return std::find(types.begin(), types.end(), type) != types.end();
}

void query_bounds(Runtime& rt, XrSession session, const std::vector<XrReferenceSpaceType>& types, Info& info) {
    info.stageBounds.reset();
    if (!offers(types, XR_REFERENCE_SPACE_TYPE_STAGE)) return;
    XrExtent2Df extent{};
    const XrResult r = rt.api.xrGetReferenceSpaceBoundsRect(session, XR_REFERENCE_SPACE_TYPE_STAGE, &extent);
    if (r == XR_SUCCESS && std::isfinite(extent.width) && std::isfinite(extent.height) && extent.width > 0 &&
        extent.height > 0)
        info.stageBounds = StageBounds{extent.width, extent.height};
}

void describe_discovery(const Discovery& found, Info& info) {
    info.installed = found.manifest.has_value() || found.problem.has_value();
    info.source = found.source;
    info.manifest = fs::path_to_utf8(found.file);
    if (found.manifest) {
        info.library = fs::path_to_utf8(found.manifest->library);
        info.runtimeName = found.manifest->name;
    }
}

void describe_runtime(const Runtime& rt, Info& info) {
    info.runtimeName = rt.name;
    info.runtimeVersion = rt.version;
    info.apiVersion = std::to_string(version_major(rt.apiVersion)) + "." + std::to_string(version_minor(rt.apiVersion));
    info.extensions = rt.available;
}

Error none_installed() {
    return Error{"no OpenXR runtime is installed on this machine",
                 "install the headset's software (SteamVR, the maker's own app, or Monado on Linux) and make it the "
                 "active OpenXR runtime, or set XR_RUNTIME_JSON to its manifest; no headset is made for macOS"};
}

// An instance of the runtime with what a session of `options` and `binding` needs, or why it cannot give it.
Result<std::unique_ptr<Runtime>> open_for(const Manifest& manifest, const SessionOptions& options,
                                          const GraphicsBinding& binding, Info& info) {
    const std::string graphics(binding.extension());
    const std::string fallback(binding.fallback_extension());
    RuntimeRequest request;
    request.applicationName = options.applicationName;
    request.applicationVersion = options.applicationVersion;
    request.required = options.requiredExtensions;
    request.optional = options.optionalExtensions;
    request.optional.emplace_back(XR_EXT_LOCAL_FLOOR_EXTENSION_NAME);
    request.optional.push_back(graphics);
    if (!fallback.empty()) request.optional.push_back(fallback);
    SessionInput::add_extensions(options, request.optional);
    add_performance_extensions(request.optional);
    request.optional.emplace_back(sys::clock_extension());  // to say how old the poses of a frame are when it is seen
    if (options.graphics)
        for (const char* name : options.graphics->optional_extensions()) request.optional.emplace_back(name);
    add_passthrough_extensions(request.optional);
    add_plane_extensions(request.optional);
    add_anchor_extensions(request.optional);
    if (options.depth) add_depth_extensions(request.optional);
    request.android = sys::android_host();
    Result<std::unique_ptr<Runtime>> runtime = Runtime::open(manifest, request);
    if (!runtime) return runtime.error();
    const Runtime& rt = **runtime;
    describe_runtime(rt, info);
    if (rt.has(graphics) || (!fallback.empty() && rt.has(fallback))) return runtime;
    if (!options.graphics)
        return Error{"the OpenXR runtime " + rt.name + " cannot make a session without a graphics device (" + graphics +
                         "), and nothing of this game can draw into a headset here",
                     "a headset needs the d3d11, d3d12, vulkan or opengl renderer on Windows or Linux; without one "
                     "only the runtimes with " +
                         graphics + " work"};
    return Error{"the OpenXR runtime " + rt.name + " cannot take images of this graphics API (" + graphics + ")",
                 "run the game with a renderer the runtime supports, or change the active runtime"};
}

class OpenXrBackend final : public detail::Backend {
public:
    OpenXrBackend() = default;
    ~OpenXrBackend() override { teardown(); }

    Result<void> open(const SessionOptions& options) override {
        std::lock_guard opening(registry().opening);
        if (another_is_live())  // fail() takes the registry's lock itself
            return fail(Error{"a headset session is already running in this program",
                              "stop it before you start another one: a runtime takes one at a time"});
        Result<void> opened = create(options);
        if (!opened) return fail(opened.error());
        set_state(SessionState::Waiting);
        {
            std::lock_guard lock(registry().mutex);
            registry().owner = this;
            registry().live = info_;
        }
        return {};
    }

    PollResult poll() override {
        for (int n = 0; rt_ && n < kMaxEventsPerPoll; ++n) {
            XrEventDataBuffer buffer{};
            buffer.type = XR_TYPE_EVENT_DATA_BUFFER;
            const XrResult r = rt_->api.xrPollEvent(rt_->instance, &buffer);
            if (r == XR_EVENT_UNAVAILABLE) break;
            if (!succeeded(r)) {
                on_failure("xrPollEvent", r);
                break;
            }
            handle(buffer);
        }
        PollResult result;
        result.changes = std::move(changes_);
        changes_.clear();
        result.recentred = std::exchange(recentred_, false);
        result.closedByRuntime = std::exchange(closedByRuntime_, false);
        return result;
    }

    void stop() override {
        if (!rt_) {
            error_ = {};
            set_state(SessionState::Off);
            return;
        }
        if (stopRequested_) return;
        stopRequested_ = true;
        if (running_) {
            const XrResult r = rt_->api.xrRequestExitSession(session_);
            if (succeeded(r)) {
                set_state(SessionState::Stopping);
                return;
            }
            FA_WARN("xr", "{}", rt_->failure("xrRequestExitSession", r).message);
        }
        close();
    }

    void close() override {
        teardown();
        error_ = {};
        set_state(SessionState::Off);
    }

    bool begin_frame(FrameData& data, u64& serial) override {
        if (!rt_ || !running_) return false;
        if (frameOpen_) {
            FA_WARN("xr", "begin_frame: the previous frame has not ended");
            return false;
        }
        XrFrameWaitInfo wait{};
        wait.type = XR_TYPE_FRAME_WAIT_INFO;
        frame_ = XrFrameState{};
        frame_.type = XR_TYPE_FRAME_STATE;
        XrResult r = rt_->api.xrWaitFrame(session_, &wait, &frame_);
        if (!succeeded(r)) {
            on_failure("xrWaitFrame", r);
            return false;
        }
        XrFrameBeginInfo begin{};
        begin.type = XR_TYPE_FRAME_BEGIN_INFO;
        {
            const std::unique_lock<std::mutex> queue = binding_->queue_lock();
            r = rt_->api.xrBeginFrame(session_, &begin);
        }
        if (!succeeded(r)) {
            on_failure("xrBeginFrame", r);
            return false;
        }
        frameOpen_ = true;
        ++serial_;
        data = FrameData{};
        data.displayTime = frame_.predictedDisplayTime;
        data.displayPeriod = frame_.predictedDisplayPeriod;
        data.shouldRender = frame_.shouldRender != 0;
        if (!locate(data)) return false;  // the session went away
        data.posesReadTime = sys::runtime_now(clock_, rt_->instance).value_or(0);
        // The detector is made only once the player allows it, and asked for only once the game wants the room.
        planes_.want(roomWanted_ && access(Need::Room) == Access::Granted);
        planes_.update(*rt_, session_, origin_, frame_.predictedDisplayTime);
        anchors_.update(*rt_, session_, origin_, frame_.predictedDisplayTime);
        update_depth(data);
        serial = serial_;
        return true;
    }

    Result<void> end_frame(u64 serial) override {
        if (!frameOpen_ || serial != serial_) return {};  // the session ended it already
        layers_.clear();
        const bool show = frame_.shouldRender != 0 && viewsValid_;
        if (const XrCompositionLayerBaseHeader* real = passthrough_.layer(*rt_, session_, seeThrough_ && show, info_))
            layers_.push_back(real);  // under the game's
        const bool alpha = seeThrough_ && !info_.passthrough.empty();
        if (show) binding_->layers(FrameLayers{origin_, views_, frame_.predictedDisplayTime, alpha}, layers_);
        const XrResult r = submit(layers_);
        if (succeeded(r)) return {};
        Error why = rt_->failure("xrEndFrame", r);
        on_failure("xrEndFrame", r);
        return why;
    }

    void haptic(Hand hand, float amplitude, float seconds, float frequency) override {
        if (rt_ && state_ == SessionState::Focused) input_.haptic(*rt_, hand, amplitude, seconds, frequency);
    }

    void stop_haptics(Hand hand) override {
        if (rt_ && running_) input_.stop_haptics(*rt_, hand);
    }

    void set_passthrough(bool on) override { seeThrough_ = on; }
    void set_room_wanted(bool on) override { roomWanted_ = on; }
    void set_depth_wanted(bool on, bool hands) override {
        depthWanted_ = on;
        depthHands_ = hands;
    }
    // The depth of the surroundings needs what the room needs: the player's permission.
    void update_depth(FrameData& data) {
        if (!depth_.supported()) return;
        bool allowed = depthWanted_;
#if defined(__ANDROID__)
        allowed = allowed && headset_access(Need::Room) == Access::Granted;
#endif
        depth_.update(*rt_, session_, origin_, frame_.predictedDisplayTime, allowed, depthHands_, *binding_, data);
    }
    Access access(Need need) override {
        if (need == Need::Room ? !planes_.supported() : !anchors_.supported()) return Access::Unavailable;
        if (need == Need::Room && planes_.refused()) return Access::Refused;
#if defined(__ANDROID__)
        return headset_access(need);
#else
        return Access::Granted;  // a desktop runtime asks the player itself, and refuses the calls if they say no
#endif
    }
    real_room::RoomPtr room() const override { return planes_.room(); }
    bool anchor_request(const anchors::Request& request) override { return anchors_.request(request); }
    anchors::SetPtr anchors() const override { return anchors_.set(); }

    SessionState state() const override { return state_; }
    bool running() const override { return running_; }
    Error error() const override { return error_; }
    Info info() const override {
        Info out = info_;
        if (binding_) binding_->describe(out);
        // A runtime that refused since the start offers none.
        out.environmentDepth = info_.environmentDepth && depth_.supported();
        out.environmentDepthWithoutHands = info_.environmentDepthWithoutHands && depth_.supported();
        return out;
    }

private:
    static bool another_is_live() {
        std::lock_guard lock(registry().mutex);
        return registry().owner != nullptr;
    }

    Result<void> create(const SessionOptions& options) {
        const Discovery found = discover(Environment::system(), manifest_to_use(options.runtimeManifest));
        describe_discovery(found, info_);
        if (found.problem) return *found.problem;
        if (!found.manifest) return none_installed();

        binding_ = options.graphics ? options.graphics : headless_binding();
        if (options.prepared && options.prepared->runtime) {
            rt_ = std::move(options.prepared->runtime);
            describe_runtime(*rt_, info_);
        } else {
            Result<std::unique_ptr<Runtime>> runtime = open_for(*found.manifest, options, *binding_, info_);
            if (!runtime) return runtime.error();
            rt_ = std::move(runtime).value();
        }
        Result<System> system = query_system(*rt_, info_);
        if (!system) return system.error();
        blend_ = system->blend;
        if (Result<void> r = binding_->requirements(*rt_, system->id); !r) return r.error();

        XrSessionCreateInfo sessionInfo{};
        sessionInfo.type = XR_TYPE_SESSION_CREATE_INFO;
        sessionInfo.next = binding_->session_binding();
        sessionInfo.systemId = system->id;
        XrResult r = rt_->api.xrCreateSession(rt_->instance, &sessionInfo, &session_);
        if (!succeeded(r)) {
            session_ = XrSession{};
            return rt_->failure("xrCreateSession", r);
        }
        bound_ = true;  // session_ending is called also when what follows fails half way
        rt_->name_render_thread(session_);
        clock_ = rt_->has(sys::clock_extension()) ? rt_->lookup(sys::clock_function()) : nullptr;
        if (Result<void> s = create_spaces(options.origin); !s) return s;
        input_.create(*rt_, session_, system->id, options, info_);
        apply_performance(*rt_, session_, options, info_);
        passthrough_.create(*rt_, system->id, info_);
        planes_.create(*rt_, system->id);
        anchors_.create(*rt_, system->id, options.anchors);
        depth_.create(*rt_, system->id, *binding_, info_);
        return binding_->session_created(*rt_, session_, system->views);
    }

    Result<void> create_spaces(OriginSpace wanted) {
        Result<std::vector<XrReferenceSpaceType>> types = query_spaces(*rt_, session_, info_);
        if (!types) return types.error();
        spaceTypes_ = *types;
        constexpr XrReferenceSpaceType onFloor = XR_REFERENCE_SPACE_TYPE_LOCAL_FLOOR,
                                       onStage = XR_REFERENCE_SPACE_TYPE_STAGE, seated = XR_REFERENCE_SPACE_TYPE_LOCAL;
        std::array<XrReferenceSpaceType, 3> order{onFloor, onStage, seated};
        if (wanted == OriginSpace::Stage) order = {onStage, onFloor, seated};
        if (wanted == OriginSpace::Local) order = {seated, seated, seated};
        XrReferenceSpaceType chosen = seated;  // every runtime has it
        for (XrReferenceSpaceType type : order)
            if (offers(spaceTypes_, type)) {
                chosen = type;
                break;
            }
        XrReferenceSpaceCreateInfo spaceInfo{};
        spaceInfo.type = XR_TYPE_REFERENCE_SPACE_CREATE_INFO;
        spaceInfo.referenceSpaceType = chosen;
        spaceInfo.poseInReferenceSpace = identity_pose();
        XrResult r = rt_->api.xrCreateReferenceSpace(session_, &spaceInfo, &origin_);
        if (!succeeded(r)) return rt_->failure("xrCreateReferenceSpace", r);
        spaceInfo.referenceSpaceType = XR_REFERENCE_SPACE_TYPE_VIEW;
        r = rt_->api.xrCreateReferenceSpace(session_, &spaceInfo, &head_);
        if (!succeeded(r)) return rt_->failure("xrCreateReferenceSpace", r);
        info_.originSpace = space_name(chosen);
        info_.floorOrigin = chosen != seated;
        query_bounds(*rt_, session_, spaceTypes_, info_);
        return {};
    }

    void handle(const XrEventDataBuffer& buffer) {
        // memcpy: the buffer holds another structure's bytes.
        if (buffer.type == XR_TYPE_EVENT_DATA_SESSION_STATE_CHANGED) {
            XrEventDataSessionStateChanged event{};
            std::memcpy(&event, &buffer, sizeof(event));
            if (event.session == session_) on_session_state(event.state);
        } else if (buffer.type == XR_TYPE_EVENT_DATA_DISPLAY_REFRESH_RATE_CHANGED_FB) {
            XrEventDataDisplayRefreshRateChangedFB event{};
            std::memcpy(&event, &buffer, sizeof(event));
            if (std::isfinite(event.toDisplayRefreshRate) && event.toDisplayRefreshRate > 0.0f) {
                info_.refreshRate = event.toDisplayRefreshRate;
                publish();
            }
        } else if (buffer.type == XR_TYPE_EVENT_DATA_INSTANCE_LOSS_PENDING) {
            lose(Error{"the OpenXR runtime " + rt_->name + " is shutting down or updating", ""});
        } else if (buffer.type == XR_TYPE_EVENT_DATA_INTERACTION_PROFILE_CHANGED) {
            XrEventDataInteractionProfileChanged event{};
            std::memcpy(&event, &buffer, sizeof(event));
            if (event.session == session_) {
                input_.read_profiles(*rt_, info_);
                publish();
            }
        } else if (buffer.type == XR_TYPE_EVENT_DATA_REFERENCE_SPACE_CHANGE_PENDING) {
            XrEventDataReferenceSpaceChangePending event{};
            std::memcpy(&event, &buffer, sizeof(event));
            if (event.session == session_) {
                recentred_ = true;
                query_bounds(*rt_, session_, spaceTypes_, info_);
                publish();
            }
        } else if (session_ != XrSession{}) {
            anchors_.handle(*rt_, session_, buffer);
        }
    }

    void on_session_state(XrSessionState now) {
        switch (now) {
            case XR_SESSION_STATE_IDLE:
                if (!stopRequested_) set_state(SessionState::Waiting);  // the headset sleeps, or was just created
                break;
            case XR_SESSION_STATE_READY: {
                if (stopRequested_) {
                    close();
                    break;
                }
                XrSessionBeginInfo begin{};
                begin.type = XR_TYPE_SESSION_BEGIN_INFO;
                begin.primaryViewConfigurationType = XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO;
                const XrResult r = rt_->api.xrBeginSession(session_, &begin);
                if (!succeeded(r)) {
                    on_failure("xrBeginSession", r);
                    break;
                }
                running_ = true;
                set_state(SessionState::Waiting);
                break;
            }
            case XR_SESSION_STATE_SYNCHRONIZED:
                if (!stopRequested_) set_state(SessionState::Waiting);
                break;
            case XR_SESSION_STATE_VISIBLE:
                if (!stopRequested_) set_state(SessionState::Visible);
                break;
            case XR_SESSION_STATE_FOCUSED:
                if (!stopRequested_) set_state(SessionState::Focused);
                break;
            case XR_SESSION_STATE_STOPPING: {
                set_state(SessionState::Stopping);
                finish_frame();
                if (!running_) break;
                running_ = false;
                const XrResult r = rt_->api.xrEndSession(session_);
                if (!succeeded(r)) on_failure("xrEndSession", r);
                break;
            }
            case XR_SESSION_STATE_LOSS_PENDING:
                lose(Error{"the OpenXR runtime " + rt_->name + " lost the session (the headset was taken away)", ""});
                break;
            case XR_SESSION_STATE_EXITING:
                if (!stopRequested_) closedByRuntime_ = true;
                close();
                break;
            default: break;
        }
    }

    // The views of both eyes and the head, at the time the frame will be seen. False when that ended the session.
    bool locate(FrameData& data) {
        viewsValid_ = false;
        XrView blank{};
        blank.type = XR_TYPE_VIEW;
        views_.fill(blank);
        XrViewLocateInfo locateInfo{};
        locateInfo.type = XR_TYPE_VIEW_LOCATE_INFO;
        locateInfo.viewConfigurationType = XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO;
        locateInfo.displayTime = frame_.predictedDisplayTime;
        locateInfo.space = origin_;
        XrViewState viewState{};
        viewState.type = XR_TYPE_VIEW_STATE;
        std::uint32_t count = 0;
        XrResult r = rt_->api.xrLocateViews(session_, &locateInfo, &viewState, 2, &count, views_.data());
        if (is_loss(r)) {
            on_failure("xrLocateViews", r);
            return false;
        }
        if (succeeded(r) && count == 2) {
            data.eyeCount = 2;
            for (std::size_t i = 0; i < 2; ++i) {
                data.eyes[i].pose = pose_from(views_[i].pose, viewState.viewStateFlags);
                const XrFovf& f = views_[i].fov;
                data.eyes[i].fov = {finite(f.angleLeft), finite(f.angleRight), finite(f.angleUp), finite(f.angleDown)};
            }
            viewsValid_ = data.eyes[0].pose.positionValid && data.eyes[0].pose.orientationValid;
        }
        XrSpaceLocation location{};
        location.type = XR_TYPE_SPACE_LOCATION;
        r = rt_->api.xrLocateSpace(head_, origin_, frame_.predictedDisplayTime, &location);
        if (is_loss(r)) {
            on_failure("xrLocateSpace", r);
            return false;
        }
        if (succeeded(r)) data.head = pose_from(location.pose, location.locationFlags);
        XrResult lost = XR_SUCCESS;
        if (!input_.sample(*rt_, origin_, frame_.predictedDisplayTime, data, lost)) {
            on_failure("reading the controllers", lost);
            return false;
        }
        return true;
    }

    XrResult submit(const std::vector<const XrCompositionLayerBaseHeader*>& layers) {
        XrFrameEndInfo end{};
        end.type = XR_TYPE_FRAME_END_INFO;
        end.displayTime = frame_.predictedDisplayTime;
        end.environmentBlendMode = passthrough_.blend(blend_, seeThrough_ && !layers.empty());
        end.layerCount = static_cast<std::uint32_t>(layers.size());
        end.layers = layers.empty() ? nullptr : layers.data();
        frameOpen_ = false;
        const std::unique_lock<std::mutex> queue = binding_->queue_lock();
        return rt_->api.xrEndFrame(session_, &end);
    }

    // Ends a frame the game still holds, without layers.
    void finish_frame() {
        if (!frameOpen_) return;
        if (lost_) {
            frameOpen_ = false;
            return;
        }
        layers_.clear();
        const XrResult r = submit(layers_);
        if (!succeeded(r)) FA_WARN("xr", "{}", rt_->failure("xrEndFrame", r).message);
    }

    // Destroys everything in the reverse order of its creation; the last Runtime call unloads the library.
    void teardown() {
        if (rt_) {
            finish_frame();
            if (session_ != XrSession{}) {
                input_.destroy(*rt_);
                passthrough_.destroy(*rt_);
                planes_.destroy(*rt_);
                anchors_.destroy(*rt_);
                depth_.destroy(*rt_, *binding_);
                if (bound_) binding_->session_ending(*rt_);
                if (head_ != XrSpace{}) rt_->api.xrDestroySpace(head_);
                if (origin_ != XrSpace{}) rt_->api.xrDestroySpace(origin_);
                rt_->api.xrDestroySession(session_);
            }
            rt_.reset();
        }
        binding_.reset();
        session_ = XrSession{};
        head_ = origin_ = XrSpace{};
        bound_ = running_ = frameOpen_ = stopRequested_ = lost_ = viewsValid_ = seeThrough_ = false;
        std::lock_guard lock(registry().mutex);
        if (registry().owner == this) {
            registry().owner = nullptr;
            registry().live = Info{};
        }
    }

    void set_state(SessionState next) {
        if (next == state_) return;
        state_ = next;
        info_.state = next;
        if (changes_.size() < kMaxStateChanges) changes_.push_back(next);
        publish();
    }

    void publish() {
        std::lock_guard lock(registry().mutex);
        if (registry().owner == this) registry().live = info_;
    }

    Error fail(Error why) {
        teardown();
        error_ = std::move(why);
        info_.problem = error_;
        set_state(SessionState::Error);
        return error_;
    }

    void lose(Error why) {
        lost_ = true;
        teardown();
        error_ = std::move(why);
        error_.hint = "start another session (Session::start) when the headset and its software are back";
        info_.problem = error_;
        set_state(SessionState::Lost);
    }

    void on_failure(std::string_view call, XrResult result) {
        Error why = rt_->failure(call, result);
        if (is_loss(result))
            lose(std::move(why));
        else
            fail(std::move(why));
    }

    std::unique_ptr<Runtime> rt_;
    std::shared_ptr<GraphicsBinding> binding_;
    XrSession session_{};
    XrSpace origin_{}, head_{};
    std::vector<XrReferenceSpaceType> spaceTypes_;
    XrEnvironmentBlendMode blend_ = XR_ENVIRONMENT_BLEND_MODE_OPAQUE;
    Info info_;
    SessionState state_ = SessionState::Off;
    Error error_;
    std::vector<SessionState> changes_;
    bool recentred_ = false, closedByRuntime_ = false;
    bool running_ = false, stopRequested_ = false, lost_ = false, bound_ = false;

    u64 serial_ = 0;
    bool frameOpen_ = false, viewsValid_ = false;
    XrFrameState frame_{};
    PFN_xrVoidFunction clock_ = nullptr;  // sys::clock_function(); null: the runtime cannot convert this clock
    std::array<XrView, 2> views_{};
    std::vector<const XrCompositionLayerBaseHeader*> layers_;
    SessionInput input_;
    SessionPassthrough passthrough_;
    SessionPlanes planes_;
    SessionAnchors anchors_;
    SessionDepth depth_;
    bool roomWanted_ = false;
    bool depthWanted_ = false;
    bool depthHands_ = true;
    bool seeThrough_ = false;  // of the frame being drawn
};
#endif  // !__EMSCRIPTEN__

}  // namespace

#if defined(__EMSCRIPTEN__)
std::shared_ptr<GraphicsBinding> headless_binding() { return nullptr; }

Result<std::shared_ptr<PreparedRuntime>> prepare(const SessionOptions&) {
    return Error{"a browser has no headset runtime to prepare", "start a session: it asks the page's WebXR"};
}
#else
std::shared_ptr<GraphicsBinding> headless_binding() { return std::make_shared<HeadlessBinding>(); }

Result<std::shared_ptr<PreparedRuntime>> prepare(const SessionOptions& options) {
    if (!options.graphics)
        return Error{"there is no graphics binding to prepare a runtime for", "set SessionOptions::graphics"};
    const Discovery found = discover(Environment::system(), manifest_to_use(options.runtimeManifest));
    Info info;
    describe_discovery(found, info);
    if (found.problem) return *found.problem;
    if (!found.manifest) return none_installed();
    Result<std::unique_ptr<Runtime>> runtime = open_for(*found.manifest, options, *options.graphics, info);
    if (!runtime) return runtime.error();
    auto prepared = std::make_shared<PreparedRuntime>();
    prepared->runtime = std::move(runtime).value();
    Result<System> system = query_system(*prepared->runtime, info);
    if (!system) return system.error();
    if (Result<void> r = options.graphics->requirements(*prepared->runtime, system->id); !r) return r.error();
    return prepared;
}
#endif

// ---------------------------------------------------------------------------
// Frame and Session
// ---------------------------------------------------------------------------
Frame::Frame(Frame&& other) noexcept
    : backend_(std::move(other.backend_)), serial_(std::exchange(other.serial_, 0)), data_(other.data_) {}

Frame& Frame::operator=(Frame&& other) noexcept {
    if (this != &other) {
        (void)end();
        backend_ = std::move(other.backend_);
        serial_ = std::exchange(other.serial_, 0);
        data_ = other.data_;
    }
    return *this;
}

Frame::~Frame() { (void)end(); }

Result<void> Frame::end() {
    const u64 serial = std::exchange(serial_, 0);
    if (serial == 0) return {};
    const std::shared_ptr<detail::Backend> backend = backend_.lock();
    if (!backend) return {};  // the session is gone, and it ended the frame
    return backend->end_frame(serial);
}

Session::~Session() = default;
Session& Session::operator=(Session&& other) noexcept = default;

Result<void> Session::start(const SessionOptions& options) {
    if (backend_) {
        const SessionState current = backend_->state();
        if (current != SessionState::Off && current != SessionState::Lost && current != SessionState::Error)
            return Error{"this headset session is already " + std::string(to_string(current)),
                         "stop() it and poll until it is off before you start it again"};
    }
    if (std::shared_ptr<web::Page> page = web::page()) {
        backend_ = detail::make_web_backend(std::move(page));
    } else if (std::shared_ptr<compositor::Host> host = compositor::host()) {
        backend_ = compositor::make_backend(std::move(host));
    } else {
#if defined(__EMSCRIPTEN__)
        return Error{"this web player has no headset support", "export with the full web player (platform web)"};
#else
        backend_ = std::make_shared<OpenXrBackend>();
#endif
    }
    return backend_->open(options);
}

bool Session::pending() const { return backend_ && backend_->pending(); }
bool Session::asking() const { return backend_ && backend_->asking(); }

void Session::set_passthrough(bool on) {
    if (backend_) backend_->set_passthrough(on);
}

Access Session::access(Need need) { return backend_ ? backend_->access(need) : Access::Unavailable; }

void Session::set_depth_wanted(bool on, bool hands) {
    if (backend_) backend_->set_depth_wanted(on, hands);
}

void Session::set_light_wanted(bool on) {
    if (backend_) backend_->set_light_wanted(on);
}

void Session::set_room_wanted(bool on) {
    if (backend_) backend_->set_room_wanted(on);
}

real_room::RoomPtr Session::room() const { return backend_ ? backend_->room() : nullptr; }

bool Session::anchor_request(const anchors::Request& request) { return backend_ && backend_->anchor_request(request); }

anchors::SetPtr Session::anchors() const { return backend_ ? backend_->anchors() : nullptr; }

void Session::relabel(const std::string& buttonText) {
    if (backend_) backend_->relabel(buttonText);
}

PollResult Session::poll() { return backend_ ? backend_->poll() : PollResult{}; }

void Session::stop() {
    if (backend_) backend_->stop();
}

void Session::close() {
    if (backend_) backend_->close();
}

void Session::haptic(Hand hand, float amplitude, float seconds, float frequency) {
    if (backend_) backend_->haptic(hand, amplitude, seconds, frequency);
}

void Session::stop_haptics() {
    stop_haptics(Hand::Left);
    stop_haptics(Hand::Right);
}

void Session::stop_haptics(Hand hand) {
    if (backend_) backend_->stop_haptics(hand);
}

Frame Session::begin_frame() {
    Frame frame;
    if (backend_ && backend_->begin_frame(frame.data_, frame.serial_)) frame.backend_ = backend_;
    return frame;
}

bool Session::latch(Frame& frame) {
    if (!backend_ || frame.serial_ == 0 || frame.backend_.lock() != backend_) return false;
    return backend_->latch(frame.serial_, frame.data_);
}

bool Session::takes_eye_images() const { return backend_ && backend_->takes_eye_images(); }
bool Session::blends_by_depth() const { return backend_ && backend_->blends_by_depth(); }

void Session::submit(Frame& frame, const EyeImages& images) {
    if (backend_ && frame.serial_ != 0 && frame.backend_.lock() == backend_)
        backend_->submit_eyes(frame.serial_, images);
}

SessionState Session::state() const { return backend_ ? backend_->state() : SessionState::Off; }
bool Session::running() const { return backend_ && backend_->running(); }
Error Session::error() const { return backend_ ? backend_->error() : Error{}; }
Info Session::info() const { return backend_ ? backend_->info() : Info{}; }

// ---------------------------------------------------------------------------
// probe
// ---------------------------------------------------------------------------
void set_default_runtime_manifest(const std::filesystem::path& manifest) {
    std::lock_guard lock(registry().mutex);
    registry().defaultManifest = manifest;
}

Info probe(const std::filesystem::path& runtimeManifest) {
    if (std::shared_ptr<web::Page> page = web::page()) return web::probe(*page);
    if (std::shared_ptr<compositor::Host> host = compositor::host()) return compositor::probe(*host);
#if defined(__EMSCRIPTEN__)
    (void)runtimeManifest;
    return {};
#else
    std::lock_guard opening(registry().opening);
    {
        std::lock_guard lock(registry().mutex);
        if (registry().owner) return registry().live;
    }
    Info info;
    const Discovery found = discover(Environment::system(), manifest_to_use(runtimeManifest));
    describe_discovery(found, info);
    if (found.problem) info.problem = found.problem;
    if (!found.manifest) return info;

    RuntimeRequest request;
    request.optional = {XR_EXT_LOCAL_FLOOR_EXTENSION_NAME, XR_MND_HEADLESS_EXTENSION_NAME};
    request.android = sys::android_host();
    Result<std::unique_ptr<Runtime>> runtime = Runtime::open(*found.manifest, request);
    if (!runtime) {
        info.problem = runtime.error();
        return info;
    }
    Runtime& rt = **runtime;
    describe_runtime(rt, info);
    Result<System> system = query_system(rt, info);
    if (!system) {
        info.problem = system.error();
        return info;
    }
    // Only a session lists reference spaces, and only a headless one can be made without the game's graphics device.
    if (!rt.has(XR_MND_HEADLESS_EXTENSION_NAME)) return info;
    XrSessionCreateInfo create{};
    create.type = XR_TYPE_SESSION_CREATE_INFO;
    create.systemId = system->id;
    XrSession session{};
    const XrResult r = rt.api.xrCreateSession(rt.instance, &create, &session);
    if (!succeeded(r)) {
        info.problem = rt.failure("xrCreateSession", r);
        return info;
    }
    if (Result<std::vector<XrReferenceSpaceType>> types = query_spaces(rt, session, info))
        query_bounds(rt, session, *types, info);
    else
        info.problem = types.error();
    rt.api.xrDestroySession(session);
    return info;
#endif
}

}  // namespace fa::xr
