// The xr.* commands (docs/XR.md): the OpenXR runtime of this machine and the headset behind it (fa::xr::probe,
// fa/platform/xr.h), the game's session and the simulated headset (xr_play.h). None takes a manifest path: that would
// let a caller load any library.
#include <cmath>
#include <utility>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/platform/xr.h"
#include "fa/render/renderer.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"
#include "xr_play.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double rounded(float value) { return std::round(static_cast<double>(value) * 1000.0) / 1000.0; }

Json info_json(const xr::Info& info) {
    Json out = Json::object(
        {{"installed", info.installed},
         {"headset", info.headset},
         {"state", std::string(xr::to_string(info.state))},
         {"tested", info.source == "browser"    ? "only with a fake browser: not yet verified on a headset"
                    : info.source == "visionos" ? "built only: never run on an Apple Vision Pro or its simulator"
                                                : "only with the simulated runtime: not yet verified on a headset"}});
    if (!info.source.empty()) out["source"] = info.source;
    if (!info.manifest.empty()) out["manifest"] = info.manifest;
    if (!info.library.empty()) out["library"] = info.library;
    if (!info.runtimeName.empty()) out["runtime"] = Json::object({{"name", info.runtimeName}});
    if (!info.runtimeVersion.empty()) {
        out["runtime"]["version"] = info.runtimeVersion;
        out["apiVersion"] = info.apiVersion;
        out["extensions"] = info.extensions;
    }
    if (info.headset)
        out["system"] = Json::object({{"name", info.system},
                                      {"vendorId", info.vendorId},
                                      {"orientationTracking", info.orientationTracking},
                                      {"positionTracking", info.positionTracking}});
    if (info.eyeCount > 0) {
        out["views"] = Json::object({{"count", info.eyeCount},
                                     {"width", info.eyeWidth},
                                     {"height", info.eyeHeight},
                                     {"maxWidth", info.maxEyeWidth},
                                     {"maxHeight", info.maxEyeHeight}});
        out["blendMode"] = info.blendMode;
        out["blendModes"] = info.blendModes;
    }
    if (info.spacesKnown) out["spaces"] = info.referenceSpaces;
    if (!info.originSpace.empty()) {
        out["originSpace"] = info.originSpace;
        out["floorOrigin"] = info.floorOrigin;
    }
    if (info.stageBounds)
        out["bounds"] =
            Json::object({{"width", rounded(info.stageBounds->width)}, {"depth", rounded(info.stageBounds->depth)}});
    if (info.problem) out["problem"] = Json::object({{"message", info.problem->message}, {"hint", info.problem->hint}});
    return out;
}

void no_arguments(const Json& a, const char* command) {
    if (a.is_object() && !a.empty())
        throw CommandError("invalid_argument",
                           std::string(command) + ": takes no arguments, got '" + a.begin().key() + "'.",
                           std::string("Call ") + command + " {}.");
}

// The scene's XROrigin and the camera that follows the head, when it has them.
void add_scene(Json& out, const World& world) {
    const Entity origin = xr_active_origin(world);
    if (origin == kNullEntity) return;
    out["origin"] = world.id_of(origin);
    if (const Entity head = xr_head_camera(world, origin); head != kNullEntity) out["camera"] = world.id_of(head);
}

// A replay, or steps run again by play.restore: the headset is the recording's, so no call opens, asks or changes one.
bool from_recording(const Engine::Impl& I) { return I.xrReplay.has_value() || I.resimulating; }

// There is a headset in what is being run again.
bool recording_has_headset(const Engine::Impl& I) {
    return I.xrReplay.value_or(false) || I.input.xr_tracking().state != xr::SessionState::Off ||
           (I.resimulating && I.xrPlay);
}

// factoria.json xr.foveation and what the last picture did with it (docs/XR.md, "Foveation").
Json foveation_json(Engine::Impl& I, const XrPlay& play) {
    const std::string& setting = I.project.xr.foveation;
    const int used = I.renderer && I.renderer->stereo() ? I.renderer->stats(false).foveation : 0;
    Json out = Json::object({{"setting", setting}, {"method", used > 0 ? "shadingRate" : "none"}, {"level", used}});
    out["eyeTracked"] = used > 0 && I.project.xr.eyeGaze && play.frame().gaze.orientationValid;
    if (used > 0) return out;
    std::string why;
    if (setting == "off")
        why = "factoria.json \"xr\": {\"foveation\"} is off";
    else if (!I.renderer || !I.renderer->stereo())
        why = "no picture is drawn in two eyes";
    else if (play.takes_eye_images())
        why = "the scene is drawn at the full rate: the system's rasterization rate map is used only to copy the two "
              "eyes into its textures, which makes no shading cheaper";
    else if (const std::string block = I.renderer->foveation_block(); !block.empty())
        why = block +
              "; a runtime's foveated images (XR_FB_foveation) are not used: the eyes are drawn into the engine's own "
              "images and copied into the runtime's, so they would save nothing";
    else
        why = I.xr_foveation_level() == 0 ? "dynamic: the GPU has time to spare" : "no eye has been drawn yet";
    out["why"] = why;
    return out;
}

// XROrigin.uiLayer and where the last picture put the screen-space items for the headset (docs/XR.md, "The panel").
Json ui_layer_json(Engine::Impl& I) {
    const Entity origin = xr_active_origin(I.world);
    const XROrigin* settings = origin != kNullEntity ? std::as_const(I.world).get<XROrigin>(origin) : nullptr;
    if (!settings) return Json{};
    using Drawn = Renderer::PanelDrawn;
    const Drawn drawn = I.renderer && I.renderer->stereo() ? I.renderer->panel_drawn() : Drawn::None;
    Json out = Json::object({{"setting", settings->uiLayer == XrUiLayer::Off ? "off" : "auto"},
                             {"drawn", drawn == Drawn::Layer  ? "layer"
                                       : drawn == Drawn::Eyes ? "eyes"
                                                              : "none"}});
    if (drawn == Drawn::Layer) return out;
    std::string why;
    if (settings->uiDistance <= 0.0f)
        why = "XROrigin.uiDistance is 0: the screen-space items are not shown in the headset";
    else if (!I.renderer || !I.renderer->stereo())
        why = "no picture is drawn in two eyes";
    else if (why = I.ui_layer_block(*settings); why.empty())
        why = drawn == Drawn::Eyes ? I.renderer->panel_why() : "the last picture had no screen-space item";
    out["why"] = why;
    return out;
}

// xr.depthLayer and whether the last picture went to the runtime with its depth (docs/XR.md, "Depth").
Json depth_layer_json(Engine::Impl& I, const XrPlay& play) {
    const std::string& setting = I.project.xr.depthLayer;
    const bool compositor = play.takes_eye_images();
    const bool sent =
        compositor ? play.eye_depth_sent() : I.xrGraphics && !play.simulated() && I.xrGraphics->depth_sent();
    Json out = Json::object({{"setting", setting}, {"sent", sent}});
    if (sent) return out;
    std::string why;
    if (setting == "off")
        why = "factoria.json \"xr\": {\"depthLayer\"} is off";
    else if (play.simulated())
        why = "a simulated headset has no compositor to give a depth to";
    else if (!I.xrGraphics && !compositor)
        why = "the session takes no images from the engine (xr.info \"images\"), so no depth either";
    else if (why = compositor ? std::string() : I.xrGraphics->depth_block(); why.empty()) {
        why = I.renderer && I.renderer->stereo() ? I.renderer->depth_why() : "no picture is drawn in two eyes";
        if (why.empty()) why = "no picture with its depth has reached the headset yet";
    }
    out["why"] = why;
    return out;
}

// What xr.info and the commands that change the session answer.
Json session_json(Engine::Impl& I) {
    if (from_recording(I)) {
        const bool any = recording_has_headset(I);
        const xr::SessionState state = I.input.xr_tracking().state;
        Json out = Json::object({{"headset", any}, {"replay", true}});
        out["state"] =
            std::string(xr::to_string(any && state == xr::SessionState::Off ? xr::SessionState::Waiting : state));
        add_scene(out, I.world);
        return out;
    }
    XrPlay* play = I.xrPlay.get();
    Json out = play && play->simulated() ? Json::object({{"headset", true}}) : info_json(xr::probe());
    if (play) {
        const Json described = play->describe();
        for (auto it = described.begin(); it != described.end(); ++it) out[it.key()] = it.value();
    }
    add_scene(out, I.world);
    if (play) out["stereo"] = I.renderer && I.renderer->stereo();
    if (play) out["foveation"] = foveation_json(I, *play);
    if (play) {
        if (const Json layer = ui_layer_json(I); layer.is_object()) out["uiLayer"] = layer;
        out["depthLayer"] = depth_layer_json(I, *play);
    }
    if (play && I.renderer && I.renderer->stereo()) {
        const RenderStats st = I.renderer->stats(false);
        if (!st.stereoPasses.empty()) {  // "onePass" or "twoPass", and why: the last picture's (docs/design/XR.md)
            out["stereoPasses"] = st.stereoPasses;
            out["stereoWhy"] = st.stereoWhy;
        }
    }
    return out;
}

}  // namespace

void register_xr_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"xr.info",
         "Whether a headset runtime (OpenXR) is installed, what it and the headset offer, and the game's session.",
         "Returns {installed, headset, state, tested, source, manifest, library, runtime: {name, version}, "
         "apiVersion, extensions, system: {name, vendorId, orientationTracking, positionTracking}, views: {count, "
         "width, height, maxWidth, maxHeight}, blendMode, blendModes, spaces, originSpace, floorOrigin, bounds: "
         "{width, depth}, images: {api, gpu, format, width, height, count}, problem: {message, hint}, origin, "
         "camera}; a member is absent when it is not known. "
         "`installed` false: no runtime. `origin` and `camera` are the scene's XROrigin and the entity that follows "
         "the head. With a session or xr.simulate on it also has {simulated, recentred, head: {position, rotation, "
         "tracked}, hands: {left, right: {source: \"none\"|\"controller\"|\"hand\", profile, position, tracked}}, "
         "eyeGaze (the eyes are followed: factoria.json asks and the headset, or the simulated one, grants it)}, and a "
         "real session {handTracking, hover (only when false: a bare hand has a far ray only while it pinches, as on "
         "visionOS, so nothing is hovered before a press), eyeGazeProblem, inputProblem, refreshRate and refreshRates (Hz, when the "
         "runtime tells them), performanceProblem (what of factoria.json's refreshRate, cpuLevel and gpuLevel the "
         "headset did not take)}, and permissions {room, anchors} once the game uses them. Example: xr.info "
         "{}" FA_COMMAND_DETAILS
         "Without a session it opens the runtime, asks and closes it again (some runtimes start their own software "
         "when opened). `spaces` and `bounds` (the play area, metres) need a session. Discovery reads "
         "XR_RUNTIME_JSON, else the Windows registry, the Linux XDG folders or Android's system folders; macOS has "
         "none. With the simulated headset the runtime is not opened and it answers {headset: true, simulated: true, "
         "state, views, refreshRate, eyeDistance, ...}. In a replay (and while play.restore runs steps again) it "
         "answers {headset, replay: true, state} of the recording and asks no runtime; xr.start then succeeds only if "
         "the recording has a headset, and xr.stop, xr.recenter and xr.simulate change nothing. "
         "`stereo` (with a headset on): the last picture was drawn in two eyes; game.screenshot {\"eye\"} shows them. "
         "`stereoPasses` then says whether both were drawn in one pass (\"onePass\") or one after the other "
         "(\"twoPass\") and `stereoWhy` why (factoria.json \"xr\": {\"stereo\"}). "
         "`foveation`: {setting, method: \"shadingRate\" or \"none\", level 0-3, eyeTracked, why}. `uiLayer` (a scene "
         "with a XROrigin): {setting, drawn: \"layer\", \"eyes\" or \"none\", why}. `depthLayer`: {setting, "
         "sent (the last picture reached the headset with its depth), why}. `timing` (a real "
         "session): {frames, missedFrames, periodMs, budgetMs, waitMs, cpuMs, gpuMs, latencyMs: from the poses read to "
         "the "
         "frame seen, or \"unknown\"}. "
         "`images` (a real session that draws into the headset): the graphics API, the GPU, the format and size of "
         "each eye's images and how many there are; absent in the editor, in a run with no window, on Metal, the "
         "web and OpenGL ES outside Android. A real session has been tried only with the simulated runtime of its "
         "tests: not yet verified on a headset (`factoria feedback` sends what you see on one). "
         "`passthrough` (with a headset on): {available (it can show the real world), on (the eyes' pictures are "
         "see-through now), method: \"alphaBlend\"|\"additive\"|\"layer\"|\"simulated\", realWorld (the "
         "simulated one)}. `environmentDepth` {available (it measures the surroundings), on (real things hide virtual "
         "ones now), handsCanBeLeftOut (XROrigin.realOcclusionHands: false can be followed), size [width, height] of "
         "what it measures}. `lightEstimation` {available, on; while on: weight "
         "(0 to 1, how much of the estimate is shown), ambient [r, g, b], direction (to the main light), color}. "
         "See docs/XR.md and docs/XR_MIXED_REALITY.md.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "xr"},
        [&I](const Json& a) {
            no_arguments(a, "xr.info");
            return session_json(I);
        });

    I.commands.add(
        {"xr.start", "Start a session with the machine's headset.",
         "Returns what xr.info returns. The game's frames then follow the headset's, its pose reaches the XROrigin's "
         "camera every step and game.on(\"xrState\") hears the state. Fails, and changes nothing, when there is no "
         "runtime, no headset or the runtime cannot make the session. With xr.simulate on it succeeds and keeps the "
         "simulated headset, so a game's own start button can be tried without one. A game may also start at launch: "
         "factoria.json \"xr\": {\"start\": \"auto\"}. A game window that draws with Direct3D 11, Direct3D 12, "
         "Vulkan or desktop OpenGL gives the session its pictures (xr.info `images`); it fails when the headset is on "
         "another GPU than the game draws with, which \"start\": \"auto\" avoids by asking before the graphics "
         "device is made. Any other session (the editor's, a run with no window) draws nothing into the headset and "
         "needs a runtime with headless sessions (XR_MND_headless). In a web export the browser enters only from a "
         "click: unless the call comes from one, the page shows its \"Enter VR\" button and the state stays \"off\" "
         "until it is pressed. Example: xr.start {}",
         parse_schema(R"({"type":"object","properties":{}})"), false, "xr"},
        [&I](const Json& a) {
            no_arguments(a, "xr.start");
            if (from_recording(I)) {
                if (!recording_has_headset(I))
                    throw CommandError("unavailable", "xr.start: this replay was recorded without a headset.",
                                       "Record it again with a headset or with xr.simulate on.");
                return session_json(I);
            }
            if (Result<void> started = I.xr_start(); !started)
                throw CommandError("unavailable", "xr.start: " + started.error().message, started.error().hint);
            return session_json(I);
        });

    I.commands.add(
        {"xr.stop", "End the headset session (real or simulated).",
         "Returns {stopping}: false when there was none. The next frames take the game back to the screen; the head "
         "camera stays at its last pose. Example: xr.stop {}",
         parse_schema(R"({"type":"object","properties":{}})"), false, "xr"},
        [&I](const Json& a) {
            no_arguments(a, "xr.stop");
            if (from_recording(I)) return Json::object({{"stopping", recording_has_headset(I)}});
            const bool any = I.xrPlay != nullptr;
            if (any) I.xrPlay->stop();
            return Json::object({{"stopping", any}});
        });

    I.commands.add(
        {"xr.recenter", "Make where the player stands and looks the centre.",
         "Returns {recentred}: false without a session. At the next frame the head's place on the floor becomes the "
         "XROrigin's and the way it looks its forward; height and tilt stay as they are. game.on(\"xrRecentred\") "
         "hears it. Example: xr.recenter {}",
         parse_schema(R"({"type":"object","properties":{}})"), false, "xr"},
        [&I](const Json& a) {
            no_arguments(a, "xr.recenter");
            if (from_recording(I)) return Json::object({{"recentred", recording_has_headset(I)}});
            const bool any = I.xrPlay != nullptr;
            if (any) I.xrPlay->recenter();
            return Json::object({{"recentred", any}});
        });

    I.commands.add(
        {"xr.simulate", "A headset without a headset: put its head somewhere, walk it, change its state.",
         "Starts the simulated headset, or changes what the call names of it; the game then runs as with a real one "
         "(XROrigin, poses in replays, xrState). {position: [x, y, z] metres from the origin (start: 0, 1.7, 0), "
         "rotation: [pitch, yaw, roll] degrees or lookAt: [x, y, z], state: \"focused\"|\"visible\"|\"asleep\"|"
         "\"lost\"|\"quit\", path: [{step, position?, rotation?}]}. A path moves the head over fixed steps counted "
         "from the call, and is read once per frame (at its last step): in a window the pose each step gets depends "
         "on the frame rate, headless and in tests every step is a frame. Examples: xr.simulate {\"lookAt\": [0, 1, "
         "-2]}; xr.simulate {\"path\": [{\"step\": 60, "
         "\"position\": [1, 1.7, 0], \"rotation\": [0, 90, 0]}]}; xr.simulate {\"hands\": {\"right\": "
         "{\"position\": [0.2, 1.3, -0.4], \"trigger\": 1}, \"left\": {\"gesture\": \"pinch\"}}}" FA_COMMAND_DETAILS
         "Also: room {width, depth} metres of the marked play area (0: none), floor (false: a runtime with no floor), "
         "eyeDistance (0.063 m), fov {left, right, up, down} degrees (45), size [width, height] of one eye's image "
         "(1024), refreshRate (90), controls (default true: in Play the right mouse button looks, W A S D walk inside "
         "the room and Q E crouch and rise; holding Z (left hand) or C (right) the mouse moves that hand, the wheel "
         "takes it further or nearer and the left and right buttons are its trigger and grip; only while no path runs "
         "and the state is focused). hands {left, right: {source: \"controller\" (default)|\"hand\"|\"none\", "
         "position and rotation of the grip, aim: {position, rotation} (default: the grip's), trigger, grip (0 to 1), "
         "stick and pad [x, y], buttons [\"primary\", \"secondary\", \"menu\", \"stickClick\", "
         "\"triggerTouch\"...], gesture \"open\"|\"pinch\"|\"fist\"|\"point\" and amount (0 to 1) of a bare "
         "hand, tracked}; false takes a hand away. A path key may have `hands` too: places and amounts move between "
         "keys, buttons and gestures change at them. gaze {rotation} or {lookAt}, false: none (factoria.json \"xr\": "
         "{\"eyeGaze\": true}). realWorld: what the simulated headset has behind the scene in the window "
         "(XROrigin.background \"passthrough\" and RealSurface; game.screenshot {\"eye\"} keeps the alpha): "
         "\"pattern\" (default), a colour (\"#406080\"), the project path of a picture, or \"none\": a headset "
         "that cannot show the real world. room: what the headset knows of the real room (docs/XR_MIXED_REALITY.md, "
         "\"The room\"): a preset, a .json file of the project with {pieces}, {pieces: [{id, label, position, "
         "rotation, "
         "size, polygon, mesh}]}, {set: [pieces], remove: [ids]} to change it, or \"none\". anchors: the headset "
         "corrects the game's anchors: {move: {name: {position, rotation}}, lose: [names], find: [names], "
         "missing: [names it cannot load]} (game.xr.anchors). depth: how far the real things are, for "
         "XROrigin.realOcclusion: {meters (all of the picture, 0: not measured), boxes: [{at: [left, top, right, "
         "bottom] in 0..1 of the picture, meters}], size [width, height] (128), offset [x, y, z] of its cameras from "
         "the eyes}; false: none. light: what the room is lit with, for XROrigin.lightEstimation: {ambient [r, g, b] "
         "(linear, 0.2), direction [x, y, z] to the main light (none without it), color [r, g, b], intensity}; false: "
         "none. permissions {room, anchors}: what the player "
         "answers: granted (the start), refused, asking or unavailable. The pose takes effect "
         "at the next frame. A scene whose XROrigin.space is \"local\" starts at 0, 0, 0 with no floor. It "
         "answers what xr.info answers. Stop it with xr.stop. Refused while a real session runs.",
         parse_schema(R"({"type":"object","properties":{
            "position":{"type":"array","items":{"type":"number"},"description":"[x, y, z] metres from the origin."},
            "rotation":{"type":"array","items":{"type":"number"},"description":"[pitch, yaw, roll] degrees."},
            "lookAt":{"type":"array","items":{"type":"number"},"description":"A point to look at, from the origin."},
            "room":{"description":"The real room: \"livingRoom\", \"office\", \"hall\", a .json file, \"none\", {pieces}, {set, remove}; {width, depth} is the play area."},
            "anchors":{"type":"object","description":"{move: {name: {position, rotation}}, lose, find, missing: [names]}."},
            "permissions":{"type":"object","description":"{room, anchors}: granted (the start), refused, asking or unavailable."},
            "floor":{"type":"boolean","description":"false: the runtime has no floor."},
            "eyeDistance":{"type":"number","description":"Metres between the eyes."},
            "realWorld":{"type":"string","description":"pattern, a colour, the path of a picture or none."},
            "fov":{"type":"object","description":"{left, right, up, down} degrees of each eye."},
            "size":{"type":"array","items":{"type":"number"},"description":"[width, height] of one eye's image."},
            "refreshRate":{"type":"number","description":"Frames per second of the display."},
            "state":{"type":"string","description":"focused, visible, asleep, lost or quit."},
            "path":{"type":"array","items":{"type":"object"},"description":"[{step, position?, rotation?, hands?}]"},
            "hands":{"type":"object","description":"{left, right} controllers or bare hands."},
            "gaze":{"description":"{rotation} or {lookAt} of the eyes; false: none."},
            "depth":{"description":"{meters, boxes: [{at, meters}], size, offset} of the measured surroundings; false: none."},
            "light":{"description":"{ambient, direction, color, intensity} of the room's light; false: none."},
            "controls":{"type":"boolean","description":"The keyboard and mouse move the head."}}})"),
         false, "xr"},
        [&I](const Json& a) {
            if (from_recording(I)) {
                XrPlay scratch;  // the same arguments are refused as in the run that was recorded
                scratch.set_eye_gaze(I.project.xr.eyeGaze);
                scratch.simulate(a.is_object() ? a : Json::object(), I.fixedStep, false);
                return session_json(I);
            }
            if (I.netSession && I.netSession->in_match())
                throw CommandError("invalid_state", "xr.simulate: a rollback or lockstep match has no headset",
                                   "Call net.leave first, or play with mode \"replicate\".");
            if (I.xrPlay && !I.xrPlay->simulated())
                throw CommandError("invalid_state", "xr.simulate: a session with a real headset is running",
                                   "Call xr.stop {} first.");
            bool localSpace = false;
            if (const Entity origin = xr_active_origin(I.world); origin != kNullEntity)
                localSpace = std::as_const(I.world).get<XROrigin>(origin)->space == XrSpace::Local;
            auto play = I.xrPlay ? std::move(I.xrPlay) : std::make_unique<XrPlay>();
            play->set_hands_as_controllers(I.project.xr.handsAsControllers);
            play->set_eye_gaze(I.project.xr.eyeGaze);
            const bool started = !play->simulated();
            try {
                play->simulate(a.is_object() ? a : Json::object(), I.fixedStep, localSpace);
            } catch (...) {
                if (!started) I.xrPlay = std::move(play);  // nothing changed
                throw;
            }
            I.xrPlay = std::move(play);
            return session_json(I);
        });

    I.commands.add(
        {"xr.anchor", "The game's anchors: list them, or create, save, load and remove one.",
         "The same as game.xr.anchors in a script (docs/XR_MIXED_REALITY.md, \"Anchors\"): an anchor is a place of the "
         "real room the headset keeps track of, under a name of the game's. `do`: \"list\" (default), \"create\" "
         "(name, position, rotation), \"save\" (name), \"load\" (name), \"remove\" (name). A request takes effect "
         "with the next frames: list again to see it. It needs a session (xr.simulate {} in a test). Answers "
         "{anchors: [{name, state, position, rotation, saved, error, entity}], saved: [names in the save data]}. "
         "Example: xr.anchor {\"do\": \"create\", \"name\": \"poster\", \"position\": [0, 1.5, -2]}",
         parse_schema(R"({"type":"object","properties":{
            "do":{"type":"string","description":"list, create, save, load or remove."},
            "name":{"type":"string","description":"The anchor's name, 1 to 64 bytes."},
            "position":{"type":"array","items":{"type":"number"},"description":"create: [x, y, z] in the world."},
            "rotation":{"type":"array","items":{"type":"number"},"description":"create: [pitch, yaw, roll] degrees."}}})"),
         false, "xr"},
        [&I](const Json& a) {
            const std::vector<std::string> verbs = {"list", "create", "save", "load", "remove"};
            const std::string verb = a.value("do", std::string("list"));
            if (std::find(verbs.begin(), verbs.end(), verb) == verbs.end())
                throw CommandError("invalid_args", "xr.anchor: there is no do '" + verb.substr(0, 40) + "'",
                                   did_you_mean(verb, verbs));
            const std::string name = a.value("name", std::string());
            if (verb != "list" && name.empty())
                throw CommandError("invalid_args", "xr.anchor: /name is needed to " + verb,
                                   R"(xr.anchor {"do": ")" + verb + R"(", "name": "poster"})");
            std::string call;
            if (verb == "create") {
                Json pose = Json::object();
                for (const char* key : {"position", "rotation"})
                    if (a.contains(key)) pose[key] = a[key];
                call = "game.xr.anchors.create(" + Json(name).dump() + ", " + pose.dump() + "); ";
            } else if (verb != "list") {
                call = "game.xr.anchors." + verb + "(" + Json(name).dump() + "); ";
            }
            const auto r = I.scripts.eval(
                call + "({anchors: game.xr.anchors.list().map((a) => Object.assign({}, a, {entity: a.entity && "
                       "a.entity.id})), saved: game.xr.anchors.saved()})");
            if (!r.ok()) throw CommandError("script_error", r.error().message, r.error().hint);
            return r.value();
        });

    declare_command_capabilities(I.commands, {{"xr.info", capability_sets::reads()},
                                              {"xr.start", capability_sets::changes_state()},
                                              {"xr.stop", capability_sets::changes_state()},
                                              {"xr.recenter", capability_sets::changes_state()},
                                              {"xr.simulate", capability_sets::changes_state()},
                                              {"xr.anchor", capability_sets::changes_state()}});
}

}  // namespace fa
