// JavaScript gameplay scripting (QuickJS-ng, ES2023 modules).
//
// A behaviour is an ES module in the project whose default export extends
// Behaviour (provided by the built-in "factoria" module):
//
//   import { Behaviour, input, vec2 } from "factoria";
//   export default class Player extends Behaviour {
//     speed = 300;                         // overridable from Script.props in the scene
//     onStart() { this.body = this.entity.get("RigidBody2D"); }
//     onUpdate(dt) {
//       const dir = input.axis("move_left", "move_right");
//       this.body.velocity = vec2(dir * this.speed, this.body.velocity.y);
//       if (input.pressed("jump") && this.entity.isGrounded()) this.body.velocity.y = 600;
//     }
//     onCollisionEnter(other, info) { if (other.hasTag("coin")) other.destroy(); }
//   }
//
// The full API is described by api_manifest(); `factoria api --dts` writes the
// TypeScript declarations that projects keep in types/factoria.d.ts so AIs (and
// editors) can type-check scripts with `tsc --noEmit`.
//
// Tests: tests/*.test.js use the built-in "factoria:test" module
// (test/expect/game.step/game.input...) and run headless via run_tests().
#pragma once

#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/date.h"
#include "fa/core/guarded_clock.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/log.h"
#include "fa/platform/speech.h"
#include "fa/render/dynamic_resolution.h"
#include "fa/render/lowres.h"
#include "fa/render/screen.h"
#include "fa/render/upscaler.h"
#include "fa/scene/captions.h"
#include "fa/scene/rich_text.h"
#include "fa/scene/world.h"

namespace fa {

class Input;
class Audio;
class Physics;
class Renderer;
class TextMeasurer;
class CameraSet;
class UiSystem;
class Clipboard;
class WebSocketClient;
class PlatformServices;
class I18n;

// The game's own window, as `window.*` in scripts reaches it. Only a game that owns a real window has one (factoria run,
// an exported game, a phone or tablet player); headless runs, tests, the MCP server and the editor's game view have none,
// and ScriptHost::window() is nullptr there. Sizes are logical pixels (see fa/platform/app.h).
struct WindowMonitor {
    std::string name;
    int width = 0, height = 0;  // logical pixels
    bool primary = false;
    bool current = false;    // the window is on it
    double refreshHz = 0.0;  // its refresh rate in Hz (the top of a variable one); 0 = the OS does not say
};

class WindowControl {
public:
    virtual ~WindowControl() = default;
    virtual std::string mode() const = 0;        // "windowed", "borderless" or "fullscreen"
    virtual bool supports_modes() const = 0;     // a desktop window: windowed / borderless / fullscreen can be chosen
    virtual bool supports_monitors() const = 0;  // the monitors can be listed and one chosen
    virtual std::vector<WindowMonitor>
    monitors() const = 0;  // primary first; one entry when the platform cannot list them
    virtual void size(int& width, int& height) const = 0;  // client size now
    virtual void display_size(int& width,
                              int& height) const = 0;  // the monitor the window is on (the window size if unknown)
    virtual bool vsync() const = 0;
    virtual int frame_cap() const = 0;  // frames per second, 0 = unlimited
    // The setters return "" when done, else a sentence that says why not and what to do instead (the script layer puts
    // `window.<function>: ` in front and throws it).
    virtual std::string set_mode(const std::string& mode) = 0;  // "windowed" | "borderless" | "fullscreen"
    virtual std::string set_monitor(int index) = 0;             // an index of monitors()
    virtual std::string set_size(int width, int height) = 0;
    virtual std::string set_vsync(bool on) = 0;
    virtual std::string set_frame_cap(int fps) = 0;  // 0 or 15..1000, already checked by the script layer
};

// Implemented by fa_runtime's Engine. Everything scripts can reach.
// The multiplayer role a script sees (`net.role`; docs/MULTIPLAYER.md).
enum class ScriptNetRole : std::uint8_t { Off, Server, Client };

class ScriptHost {
public:
    virtual ~ScriptHost() = default;
    virtual World& world() = 0;
    virtual Input& input() = 0;
    virtual Audio& audio() = 0;
    virtual Physics& physics() = 0;
    virtual Renderer* renderer() = 0;  // nullptr when running without graphics
    // Measures text on the CPU with the renderer's fonts and shaping (fa/render/text_measure.h) for a run without graphics. nullptr: the
    // host cannot (a test host), and measuring falls back to approx_text_size.
    virtual const TextMeasurer* text_measurer() const { return nullptr; }
    // The cameras of a run without graphics (fa/scene/camera_geometry.h), which answer camera.worldToScreen, screenToWorld, screenRay
    // and at exactly like the renderer's. nullptr: the host has none (a test host), and the natives use the live orthographic maths.
    virtual const CameraSet* camera_set() const { return nullptr; }
    virtual UiSystem* ui() { return nullptr; }  // the game UI (ui.focus, ui.focused, ui.hovered); nullptr without one
    virtual CommandRegistry& commands() = 0;
    virtual Json project_settings() const = 0;
    // What storage.set(..., {encrypt: true}) derives its keys from: the project's secret (factoria.json "storage"
    // ."encryptionSecret"; "" when it has none) and its game id ("id", the salt). An engine's project_settings() leaves the
    // secret out (a script reading `game.project`, or a tool printing the settings, never sees it) and overrides this; the
    // default reads both from project_settings() for hosts that do not hide it (test hosts).
    virtual void storage_key_material(std::string& secret, std::string& gameId) const {
        const Json p = project_settings();
        if (!p.is_object()) return;
        gameId = p.value("id", std::string());
        if (auto st = p.find("storage"); st != p.end() && st->is_object())
            if (auto sec = st->find("encryptionSecret"); sec != st->end() && sec->is_string())
                secret = sec->get<std::string>();
    }
    // The id the protected secret store (fa/platform/secret_store.h) keeps this game's save key and rollback counters under, so a
    // sealed save (storage.set(.., {encrypt: true})) is also sealed with a key the save folder does not hold. "" (the default: a
    // test host, a tool) means this host has no store: saves are sealed with the project's secret alone and a save that needs the
    // store cannot be opened. An engine's host returns the project's id.
    virtual std::string storage_secret_store_app() const { return {}; }
    virtual double fixed_dt() const = 0;
    // The renderer's target size in pixels (what `game.screenSize` reads on every call: cheap, no settings copy); without a
    // renderer, the project's display size. Hosts that keep that size at hand override it.
    virtual Vec2 design_size() const {
        Json p = project_settings();
        Vec2 s{1280.0f, 720.0f};
        if (p.is_object() && p.contains("display") && p["display"].is_object()) {
            s.x = p["display"].value("width", 1280.0f);
            s.y = p["display"].value("height", 720.0f);
        }
        return s;
    }
    // The game window, or nullptr when this run has none (the default): `window.available` in scripts.
    virtual WindowControl* window() { return nullptr; }
    // The clipboard `clipboard.*` reads and writes (the system's in a game window, an in-memory one in headless runs and tests).
    // nullptr: none, and clipboard.supports is false.
    virtual Clipboard* clipboard() { return nullptr; }
    // The WebSocket client behind `websocket.connect` in scripts (the system's in a game window, a memory one in headless runs
    // and tests: fa/platform/websocket.h). nullptr: none, and websocket.supported is false.
    virtual WebSocketClient* websocket_client() { return nullptr; }
    // The store services behind `platform.*` in scripts (fa/services/platform.h); nullptr when the host has none, and
    // `platform` then reports the "none" backend.
    virtual PlatformServices* platform_services() { return nullptr; }
    // The string tables and the current language behind `i18n.*` in scripts (fa/core/i18n.h); nullptr when the host has none.
    virtual const I18n* i18n() { return nullptr; }
    // The project's "text" section (markup colours, icons, bold faces): ui.markupProblems checks tags against it. May be null.
    virtual const RichTextStyle* rich_text_style() { return nullptr; }
    // Switches the language of the game now: every Text and widget with a `key` is rewritten at once and an "i18n.change" game
    // event is sent. Returns "" when done (also when it already was that language), else a sentence saying why not.
    virtual std::string set_language(std::string_view language) {
        (void)language;
        return "this host has no localization (set_language is not implemented)";
    }
    // How many milliseconds a frame may spend on all running tilemap.generate jobs together (shared equally). 0 (the default:
    // tests, headless runs, replays) means a FIXED amount, 500000 units of generator work (shared equally by the running jobs),
    // so a run does not depend on how fast the machine is; a game with a window returns a few milliseconds. (Background
    // loading has its own budget: background_load_start.)
    virtual double preload_time_budget_ms() const { return 0.0; }
    // Background loading (scene.preload, assets.preload, scene.load(path, props, {async: true}); docs/PERFORMANCE.md,
    // "Background loading"). `kind`: 0 a scene and what it uses, 1 the listed files, 2 an async scene load (the host
    // switches to the scene once its files are ready, with `props` when it is not null). Answers the job id, or the error
    // (a missing file, with "did you mean") for the script layer to throw. The host hands the jobs' progress to
    // ScriptSystem::deliver_background_loads every frame. Hosts without background loading keep the defaults.
    virtual Result<int> background_load_start(int kind, const std::vector<std::string>& paths, const Json* props) {
        (void)kind;
        (void)paths;
        (void)props;
        return make_error("this host does not load in the background", "Load the scene or the files directly.");
    }
    // Stops a job (its handle hears `cancelled` next frame) or gives a finished one's files back; an async scene load whose
    // files were ready this frame does not switch at its end. False: unknown id.
    virtual bool background_load_cancel(int id) {
        (void)id;
        return false;
    }
    // The multiplayer session (`net` in scripts). A host without networking (a test host) is off: every entity is this
    // machine's own and a request is refused.
    virtual ScriptNetRole net_role() const { return ScriptNetRole::Off; }
    // Whether this machine is the one `e` belongs to: always without a session or without a Networked component.
    // A script of this machine writes `component`.`field` of `e` (field "" = the component): true when the server's
    // value will replace it, a client writing a replicated field.
    virtual bool net_replaces(Entity, std::string_view /*component*/, std::string_view /*field*/) const {
        return false;
    }
    virtual bool net_owns(Entity e) const {
        (void)e;
        return true;
    }
    // Network play: the devices a behaviour of `e` reads are those of the player that owns it, on the server and on
    // that player's machine. routes_input() false (the default): every behaviour reads input().
    virtual bool routes_input() const { return false; }
    virtual Input& input_for(Entity e) {
        (void)e;
        return input();
    }
    // For input read after an `await`, where nothing says whose code runs: another device to read, or null when this
    // machine's are right (docs/MULTIPLAYER.md, "Your own character without delay").
    virtual Input* input_after_await() { return nullptr; }
    // Whether `e` is simulated here ahead of the server (Networked.predict), so its behaviours may spawn.
    virtual bool net_predicts(Entity) const { return false; }
    // A behaviour of `by` made `e`.
    virtual void script_spawned(Entity, Entity /*by*/) {}
    // Around a physics query a behaviour of `by` makes: a server judges it where `by`'s player saw the others
    // (docs/MULTIPLAYER.md, "Who judges a hit"). Only called while routes_input().
    virtual void query_begin(Entity /*by*/) {}
    virtual void query_end() {}
    // {localPeer, peers, joined, dedicated}
    virtual Json net_status() const {
        return Json::object({{"localPeer", 0}, {"peers", Json::array()}, {"joined", false}, {"dedicated", false}});
    }
    // "host", "join", "leave", "info", "set_owner", "set_team", "set_view" or "call", with its arguments; `e` is the
    // entity it is about, or none. Answers the result, or the error for the script layer to throw.
    virtual Result<Json> net_request(std::string_view op, const Json& args, Entity e) {
        (void)op;
        (void)args;
        (void)e;
        return make_error("this host has no networking", "Run the game with the engine's runtime.");
    }
    // A test file starts: every background job stops and every file read ahead is dropped.
    virtual void background_loads_reset() {}
    // Between two tests: the simulated headset (xr.simulate) is taken off, so no test starts with the last one's.
    virtual void reset_simulated_headset() {}
    // Forgets the tilemap.generate jobs the script side started (`jobs`: the numbers tilemap.generate_start answered to its calls;
    // frees their solver memory). The script system calls it when its JavaScript context is created or closed: the handles that
    // would cancel those jobs die with the context, and nothing else would ever step them. A job started by the console, the MCP
    // server or the editor is not in the list and is left alone.
    virtual void drop_script_jobs(const std::vector<int>& jobs) { (void)jobs; }
    // The same for the level.assemble jobs (`jobs`: the numbers level.assemble_start answered to the script's calls; another id
    // space than the tilemap.generate jobs), called together with drop_script_jobs. Nothing is created by a job that is dropped.
    virtual void drop_script_assemble_jobs(const std::vector<int>& jobs) { (void)jobs; }
    // Stops the background loads the script side started (background_load_start), an async scene load's pending switch
    // included, and drops their updates not delivered yet: the handles that would hear them die with the JavaScript context.
    // Called with drop_script_jobs, when the context is created or closed. Loads started by a command are left alone.
    virtual void drop_script_background_loads() {}
    // Deferred to the end of the current frame.
    virtual void request_scene_change(std::string_view scenePath) = 0;
    // Scene props (scene.load(path, { props }), game.sceneProps()): plain JSON the new scene's scripts read from their first
    // start(). `props` becomes the props of the loaded scene; scene_props() answers the current scene's (an empty object when
    // it has none). request_scene_reload restarts the current scene KEEPING its props. Hosts without props keep the
    // defaults: the props are dropped and scene_props() is empty.
    virtual void request_scene_change_with_props(std::string_view scenePath, const Json& props) {
        (void)props;
        request_scene_change(scenePath);
    }
    virtual void request_scene_reload(std::string_view scenePath) { request_scene_change(scenePath); }
    virtual const Json& scene_props() const {
        static const Json none = Json::object();
        return none;
    }
    virtual std::string load_scene_now_with_props(std::string_view scenePath, const Json& props) {
        (void)props;
        return load_scene_now(scenePath);
    }
    virtual void request_quit() = 0;
    // Test runner only: synchronously simulate n frames (input -> fixed -> update -> render).
    virtual void step_frames(int n) = 0;
    // Load a scene immediately (test runner only), returns error text or "".
    virtual std::string load_scene_now(std::string_view scenePath) = 0;
    // Load a scene given as JSON (test runner: game.loadJson). Returns error text or "". Hosts that cannot do it keep
    // the default, which returns an explanatory error.
    virtual std::string load_scene_json_now(const Json& scene, std::string_view sourceName) {
        (void)scene;
        (void)sourceName;
        return "not supported by this host (load_scene_json_now is not implemented)";
    }
    // The props of game.loadJson(scene, props); hosts without props ignore them.
    virtual std::string load_scene_json_now_with_props(const Json& scene, std::string_view sourceName,
                                                       const Json& props) {
        (void)props;
        return load_scene_json_now(scene, sourceName);
    }
    virtual bool screenshot(std::string_view path, std::string* error) = 0;
    // Same at `scale` times the design size (render scale: the same frame drawn sharper, 1.5 on 1280x720 = 1920x1080 PNG).
    // Hosts without a renderer keep the default, which only accepts scale 1.
    virtual bool screenshot_scaled(std::string_view path, double scale, std::string* error) {
        if (scale == 1.0) return screenshot(path, error);
        if (error) *error = "this host cannot render at a scale other than 1";
        return false;
    }
    // Same, then converts the saved picture to what a colour-blind viewer sees (`simulate`: greyscale, protanopia,
    // deuteranopia, tritanopia; "" or "none" = unchanged; see simulate_color_vision in fa/core/image.h). The player's
    // view is not changed, only the file. Hosts without a renderer keep the default, which refuses a simulation.
    virtual bool screenshot_simulated(std::string_view path, double scale, std::string_view simulate,
                                      std::string* error) {
        if (!simulate.empty() && simulate != "none") {
            if (error) *error = "this host cannot simulate colour vision (no renderer)";
            return false;
        }
        return screenshot_scaled(path, scale, error);
    }
    // The picture the player sees now as pixels (row 0 = top), at the size the game target has (design size * render scale):
    // what render.captureTexture shows. Draws the frame first when none has been drawn since the last change, like a
    // screenshot. Hosts without a renderer keep the default, which fails with a sentence saying so.
    virtual bool capture_frame(Image& out, std::string* error) {
        (void)out;
        if (error) *error = "this host has no renderer";
        return false;
    }
    // The player's render scale option (`window.renderScale`, 0.33 .. 1): the game target is drawn at design size * scale and brought back to the design size.
    // set_render_scale returns "" when done, else a sentence saying why not. The default only remembers the value, for
    // hosts without a renderer; Engine hands it to the renderer too.
    virtual double render_scale() const { return renderScale_; }
    virtual std::string set_render_scale(double scale) {
        renderScale_ = scale;
        return {};
    }
    // The upscaler setting (`window.upscaler`, M76, docs/UPSCALING.md): how the picture drawn at a lower resolution reaches the screen.
    // set_upscaler takes a partial object ({"mode", "quality", "sharpness", "rayReconstruction"}: the keys present change, the rest stays) and returns ""
    // when done, else the error sentence (what is wrong, the valid names, a "did you mean"); nothing changes on an error. Engine
    // also hands the value to the renderer, which draws it (stretch, spatial and temporal today), and works out the render scale it implies; the
    // default only keeps it, for hosts without a renderer.
    virtual render::UpscalerSettings upscaler() const { return upscaler_; }
    // The mode that really draws (what `window.upscaler.effectiveMode` and render.upscaler report): the setting's mode where this backend
    // can draw it, stretch for pixel art. The default, for hosts without a renderer, is what a GPU would draw for the setting: the same
    // render::effective_upscaler_mode with upscaler_caps() (pixel art asks for stretch; the default caps say a GPU can draw spatial).
    virtual render::UpscalerMode effective_upscaler_mode() const {
        return render::effective_upscaler_mode(upscaler(), upscaler_caps());
    }
    // What the display asks for when no renderer decides: pixelArt is true for a pixel-perfect scale mode. Engine overrides it.
    virtual render::UpscalerCaps upscaler_caps() const { return {}; }
    // `where` names the caller in the error ("window.upscaler" for a script, "render.upscaler" for the command).
    virtual std::string set_upscaler(const Json& value, const std::string& where = "window.upscaler") {
        auto r = render::parse_upscaler_settings(value, where, upscaler_);
        if (!r.ok()) return r.error().message + " Hint: " + r.error().hint;
        upscaler_ = r.value();
        return {};
    }
    // The low-resolution setting (`window.lowRes`, M80.1, docs/UPSCALING.md "Low-resolution rendering"): the game drawn at a fixed console-like size.
    // set_low_res takes a partial object ({"enabled", "width", "height", "scaling", "filter", "pixelAspect", "hud"}: the keys present change, the
    // rest stays) and returns "" when done, else the error sentence (what is wrong, the valid values, a "did you mean"); nothing changes on an
    // error. While enabled, the render scale and the upscalers are ignored. Engine also hands it to the renderer; the default only keeps it.
    virtual render::LowResSettings low_res() const { return lowRes_; }
    virtual std::string set_low_res(const Json& value, const std::string& where = "window.lowRes") {
        auto r = render::parse_low_res_settings(value, where, lowRes_);
        if (!r.ok()) return r.error().message + " Hint: " + r.error().hint;
        lowRes_ = r.value();
        return {};
    }
    // The display screen (`window.screen`, M80.3, docs/rendering/RENDERING_SCREENS.md): the picture shown the way a CRT, an LCD, a composite signal or
    // a VHS tape shows it. set_screen takes a partial object ({"mode", "crt": {...}, "lcd": {...}, "composite": {...}, "vhs": {...}, "text": {...}}: the keys present
    // change, the rest stays) and returns "" when done, else the error sentence; nothing changes on an error. Engine also hands it to the renderer;
    // the default only keeps it.
    virtual render::ScreenSettings screen() const { return screen_; }
    virtual std::string set_screen(const Json& value, const std::string& where = "window.screen") {
        auto r = render::parse_screen_settings(value, where, screen_);
        if (!r.ok()) return r.error().message + " Hint: " + r.error().hint;
        screen_ = r.value();
        return {};
    }
    // The dynamic resolution setting (`window.dynamicResolution`, M76, docs/UPSCALING.md "Dynamic resolution"): the render scale follows the
    // frame time. set_dynamic_resolution takes a partial object ({"enabled", "targetMs", "minScale", "maxScale"}) and returns "" when done, else
    // the error sentence; nothing changes on an error. dynamic_resolution_state() is what the controller does now (read-only: the factor in
    // force, the smoothed frame time, the target in ms and what is measured). Engine runs the controller; the defaults keep the setting and
    // report the largest scale, for hosts without an engine.
    virtual render::DynamicResolutionSettings dynamic_resolution() const { return dynamicResolution_; }
    virtual std::string set_dynamic_resolution(const Json& value,
                                               const std::string& where = "window.dynamicResolution") {
        auto r = render::parse_dynamic_resolution_settings(value, where, dynamicResolution_);
        if (!r.ok()) return r.error().message + " Hint: " + r.error().hint;
        dynamicResolution_ = r.value();
        return {};
    }
    virtual render::DynamicResolutionState dynamic_resolution_state() const {
        render::DynamicResolutionState st;
        st.scale = dynamicResolution_.enabled ? dynamicResolution_.maxScale : 1.0f;
        // A host without an engine knows no display: st.refreshHz is the default rate (kDynamicDefaultRefreshHz),
        // source "default".
        st.targetMs = dynamicResolution_.enabled ? render::dynamic_target_ms(dynamicResolution_, st.refreshHz) : 0.0;
        return st;
    }
    // The graphics presets (`game.graphics`, M76, docs/UPSCALING_PRESETS.md "Graphics presets"). graphics_preset({}) answers
    // the current preset; graphics_preset({"name": "high"}) applies it and answers what changed ({preset, previous,
    // changed, changes, limits, capped, upscaler}). graphics_detect() measures the GPU (a short off-screen benchmark)
    // and answers {preset, reason, gpu, benchmarkMs, ...} without changing anything (game.graphics.detect() leaves
    // the times out: factoria.js). An error is a sentence (what is wrong, the valid names, a "did you mean") put in
    // *error, and nothing changes.
    // The defaults are for hosts without an engine (tests of the script module): no preset can be applied.
    virtual Json graphics_preset(const Json& args, std::string* error) {
        if (args.is_object() && args.contains("name")) {
            if (error) *error = "no renderer in this host: a graphics preset cannot be applied.";
            return Json();
        }
        return Json::object({{"preset", "custom"}});
    }
    virtual Json graphics_detect(std::string* error) {
        if (error) *error = "no renderer in this host: the GPU cannot be measured.";
        return Json();
    }
    // The device the game runs on (`game.device`): {formFactor: "desktop"|"phone"|"tablet", gpuBackend, memoryGB, tier:
    // "low"|"medium"|"high", steamDeck, handheld}. The default is what headless runs and tests report (fixed, so output never
    // depends on the machine): desktop, "headless", 8 GB, "high", not a Steam Deck, not handheld. steamDeck: the game runs on a
    // Steam Deck; handheld: a Steam Deck, a phone or a tablet.
    virtual Json device_info() const {
        return Json::object({{"formFactor", "desktop"},
                             {"gpuBackend", "headless"},
                             {"memoryGB", 8},
                             {"tier", "high"},
                             {"steamDeck", false},
                             {"handheld", false}});
    }
    // `game.setDevice` changed the device a test pretends to run on: `device` is device_info() with the overrides on top
    // (and device_info() alone after `game.setDevice()` without an argument). Engine gives it to the audio, so a MusicPlayer
    // in mode "auto" picks live or stems for the pretended device.
    virtual void device_overridden(const Json& device) { (void)device; }
    // The renderer's stats of the picture now (RenderStats::to_json plus the target size), drawing a frame first when none
    // has been drawn since the last change (`game.renderStats()` in tests, the `game.render_stats` command). Null without
    // a renderer.
    virtual Json render_stats_now() { return Json(); }
    // The player's "text size" option (`ui.textScale`, the `ui.set_text_scale` command): screen-space Text and UI labels
    // are drawn and measured at their font size times this (Renderer::set_text_scale, 0.5 .. 3, 1 = normal). The default
    // implementation only remembers it, for hosts without a renderer; Engine hands it to the renderer too. It is not saved:
    // the game stores its options.
    // A change sends the game event `ui.textScale` {value, previous} (scripts: `ui.on("textScale", ...)`), like i18n.change; setting
    // the same value again sends nothing.
    float text_scale() const { return textScale_; }
    virtual void set_text_scale(float scale) {
        const float previous = textScale_;
        textScale_ = scale;
        if (scale != previous) push_scale_event("ui.textScale", scale, previous);
    }
    // The interface scale (`ui.scale`, the `ui.set_scale` command, ui_rect.h): the size, offset, padding, spacing, margins and
    // font size of every screen-space widget are multiplied by it (0.5 .. 3, 1 = as authored). The game's default is the
    // `ui.scale` of factoria.json (default_ui_scale()); a script or the Options menu changes it. The default implementation only
    // remembers it (and tells the world, whose layout and drawing read it); Engine hands it to the renderer too. A change sends
    // the game event `ui.scale` {value, previous}. It is not saved: the game stores its options.
    float ui_scale() const { return uiScale_; }
    // Both at once for a moment that every machine of a match must see the same: no event, nothing handed to a renderer.
    void put_scales(float text, float ui) {
        textScale_ = text;
        uiScale_ = ui;
        world().set_ui_scale(ui);
    }
    virtual void set_ui_scale(float scale) {
        const float previous = uiScale_;
        uiScale_ = scale;
        world().set_ui_scale(scale);
        if (scale != previous) push_scale_event("ui.scale", scale, previous);
    }
    // The `ui.scale` of the project's factoria.json (1 when it has none): what a test starts from.
    virtual float default_ui_scale() const { return 1.0f; }
    // The `ui.mirrorRtl` of factoria.json (true when it has none): what a test starts from. The option itself lives in the World
    // (World::ui_mirror_rtl): a script or a command sets it there.
    virtual bool default_ui_mirror_rtl() const { return true; }

    // Text to speech (`ui.speak`, the `ui.speak` command). Records every line; a game with its own window also gets the
    // system's speech (set_backend_factory), headless runs and tests only record (`game.spoken()`).
    Speech& speech() { return speech_; }

    // The subtitles on screen (`audio.play(path, { caption })`, `ui.caption`, game.captions()). The engine updates it every
    // frame (CaptionList::update) and the Captions components draw it.
    CaptionList& captions() { return captions_; }

private:
    void push_scale_event(const char* name, float value, float previous) {
        world().events().game.push_back(
            GameEvent{name, Json::object({{"value", value}, {"previous", previous}}), kNullEntity});
    }
    float textScale_ = 1.0f;
    float uiScale_ = 1.0f;
    double renderScale_ = 1.0;
    render::UpscalerSettings upscaler_;
    render::LowResSettings lowRes_;
    render::ScreenSettings screen_;
    render::DynamicResolutionSettings dynamicResolution_;
    Speech speech_;
    CaptionList captions_;
};

// Where `storage.*` keeps its data. Persistent: <user dir>/storage.json (default). Memory: never touches disk
// (headless runs, tests). Test runs always use a fresh in-memory storage per test file, whatever the mode.
// Where game.today() takes the date from (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "The date"): the device's clock as it is, the
// device's clock checked against its monotonic clock (fa/core/guarded_clock.h), or the time the project's validator signed.
enum class ClockSource { Device, Guarded, Validator };
// A date and how far to trust it: "unchecked" (the device source), "ok", "unknown", "wentBack", "jumped" (the guarded source's
// verdicts), "pending" and "unavailable" (the validator has not answered yet, or cannot be reached: the date is then the guarded one).
struct TodayReading {
    CalendarDate date;
    std::string status;
};
// What the validator's time source knows now (fa/runtime/validator_clock.h makes it). Ok: utcMs is the signed time advanced to now.
struct ValidatorTimeReading {
    enum class State { Pending, Ok, Unavailable };
    State state = State::Pending;
    std::int64_t utcMs = 0;
    std::string message;  // Unavailable: what is wrong and how to fix it
};

enum class StorageMode { Persistent, Memory };

struct ScriptError {
    std::string file;  // project-relative module path
    int line = 0;
    int column = 0;
    std::string message;
    std::string stack;
    std::string entityId;      // behaviour's entity, if any
    std::uint64_t serial = 0;  // 1, 2, 3... in the order errors() took them in; never reused
    std::string to_string() const;
};

// A console.log/warn/error line (category "script", info and above) produced while a test ran.
struct TestLogLine {
    LogLevel level = LogLevel::Info;
    std::string message;
};

struct TestCaseResult {
    std::string file;
    std::string name;
    bool passed = false;
    std::string message;  // failure message with expected/actual
    bool loggedError =
        false;  // failed (also) because the game logged an error while the test ran (script error or engine ERROR)
    // The test did not run: it asks for capabilities beyond {read, state} and the project is not trusted
    // (ScriptSystem::set_project_trusted). Not a failure (`passed` is false, `ok()` and the exit code ignore it); `message`
    // says which capabilities it asked for and how to trust the project.
    bool skipped = false;
    // What a test that ran was granted beyond {read, state} (what its `capabilities` option asked for, in the order written);
    // empty for a test that stayed within {read, state}. Only a trusted project gets any.
    std::vector<std::string> grantedCapabilities;
    double milliseconds = 0.0;
    std::vector<TestLogLine> logs;  // script output produced while this test ran (also by behaviours)
};

// A callback, test, eval or module load the script watchdog stopped (docs/design/ARCHITECTURE.md, "The watchdog"). A cut changes what the
// simulation did (the rest of that callback never ran), and it depends on how fast the machine is: a run with a cut is
// INVALID (a replay hash from it means nothing), so it is reported apart from the ordinary script errors, which a quiet call
// or a repeated message can hide.
struct ScriptWatchdogCut {
    std::string script;    // project-relative file of the behaviour or test file; empty when the label has none (eval)
    std::string callback;  // the method ("update"), "test 'name'", "eval", "loading <file>", "promise job"...
    std::string limit;     // "> 2 s of CPU time" or "> 16 s on the clock"
    std::string to_string() const;
};

struct TestReport {
    std::vector<TestCaseResult> cases;
    int passed = 0;
    int failed = 0;
    int skipped = 0;  // tests that did not run because the project is not trusted (TestCaseResult::skipped)
    std::vector<ScriptError> loadErrors;  // files that failed to load/compile
    std::vector<TestLogLine> otherLogs;   // script output outside any test (file top level, load)
    bool ok() const { return failed == 0 && loadErrors.empty(); }
    // Non-empty when no test ran at all because every one was skipped (passed == 0 and skipped > 0): a green run that checked
    // nothing. The exit code stays 0 (a skipped test is not a failure); the CLI prints it and `warning` is in the JSON.
    std::string warning() const;
    Json to_json() const;
    std::string summary() const;
};

// A namespace of native functions that scripts call as plugins.<name>.<function>(...args): the functions of one native
// plugin (fa_runtime loads them: fa/runtime/plugins.h).
struct ScriptPlugin {
    struct Function {
        std::string name;
        std::string doc;
        // The JS arguments as a JSON array -> the result. Failures throw CommandError (message + hint); scripts get them
        // as exceptions.
        std::function<Json(const Json& args)> call;
    };
    std::string name;
    std::string error;  // why the plugin is not loaded ("" = loaded): every use of plugins.<name> throws it
    std::vector<Function> functions;
};

// One tool of the project as it is loaded now (ScriptSystem::loaded_tools).
struct LoadedTool {
    std::string command;  // project.<name>
    std::string file;     // tools/x.js
    std::string hash;     // SHA-256 of the file's text that runs, first 16 hex digits
};

// A project tool (tools/*.js) that is not registered because it asks for more than {read, state} and the project is not
// trusted. Two cases: the static scan of its text saw it ask for more, and the file was never evaluated (`evaluated` false: no
// top-level code ran); or the scan was fooled, the file was evaluated with {read, state} at most (its top level could not use more)
// and its registered declaration turned out wider, so it was unregistered (`evaluated` true). Either way a stub command
// `project.<name>` only says why, so the tool lists of the CLI, the MCP server and the AI show it as skipped.
struct SkippedTool {
    std::string file;     // project-relative path
    std::string command;  // "project.<name>" ("" when the name could not be read or is taken)
    std::vector<std::string>
        capabilities;    // what its declaration asks for ("unknown" when it cannot be read statically)
    std::string reason;  // the teaching sentence the stub and the skipped list give
    bool evaluated =
        false;  // the file was evaluated (with {read, state} at most) before its declaration was found wider
};

class ScriptDebugger;

struct ScriptSnapshotAccess;

class ScriptSystem {
public:
    ScriptSystem();
    ~ScriptSystem();

    // Debug mode (fa/script/debugger.h): call before init(). Every project .js module is then run through the debugger's
    // instrumenter, `globalThis.__fa_dbg` is installed and the debugger can stop the game. Without it nothing changes.
    void set_debugger(std::shared_ptr<ScriptDebugger> debugger);
    // The longest a callback (onUpdate, an event handler, ...) may run before it is stopped as an endless loop: 2 seconds
    // by default, tests make it small. Time spent paused in the debugger does not count.
    void set_callback_limit(double seconds);
    // The hard cap on the clock for a callback blocked for good is this many times the limit (8 by default; never below 1).
    // The CPU limit is what stops a busy loop; a test of it makes the cap huge so that a machine too loaded to give the
    // script its CPU time (a CI VM) still gets the CPU message, not the clock one.
    // Work the engine does for the script (the frame of a capture) moves that cap too, by `maxEngineSeconds` at most in one
    // callback, so a script that captures for ever is still stopped.
    void set_wall_cap_factor(double factor, double maxEngineSeconds = 60.0);
    // The scripts run in an exported player (`factoria_player`, the mobile and web players): call before init(). Development
    // runs (`factoria test` / `run` / `mcp`, the editor) are the default. The difference: a development run gives `Entity`,
    // the namespaces of "factoria" (`input`, `world`, ...) and the `expect` matchers a read check (reading a member they do
    // not have throws with a "did you mean" and the member list); a player has none, so it costs nothing there. And only a
    // player can be older than the engine the game was made with, so only its errors say so.
    void set_exported_player(bool exported);
    // Asks, before init, for scripts that can be captured and restored (fa/script/snapshot.h). Desktop builds can without
    // asking; the web and phones copy their heap only when this was set.
    void set_snapshots(bool wanted);
    // factoria.json runtime.scriptClock "fixed": timers, tweens and wait() advance in the fixed step (the same whatever the
    // frame rate) instead of once per frame, the default.
    void set_clock_fixed(bool fixed);
    // Who the game's scripts are, for the commands they call (`fa.call` and the library helpers built on it; capability.h):
    // Player (the default: `factoria run`, an exported player, headless runs, `factoria call`) gives them
    // capability_sets::game_player(), EditorPlay (the editor's Play) capability_sets::editor_play(). Every command a behaviour,
    // a timer or an event handler calls runs inside a CommandCapabilityScope with that set, so a game script cannot write a file,
    // use the network or start a program; the refusal's hint says so. A test file's code gets test_script() plus what the test asks
    // for (`test(name, fn, { capabilities })`), a project tool (tools/*.js) the set of whoever called it. The set belongs to this
    // ScriptSystem, so two engines in one process do not share it.
    enum class GameRole { Player, EditorPlay };
    void set_game_role(GameRole role);
    CapabilitySet game_capabilities() const;  // what a behaviour's fa.call may do

    // Whether the project's own code may run beyond {read, state} (EngineConfig::projectTrusted; call before init). Empty =
    // not trusted. Asked when it is needed (a tool or a test that asks for more), at most once per reload_tools and per
    // run_tests. Not trusted: a test gets {read, state} only and one that asks for more is skipped (TestCaseResult::skipped),
    // and a tool that asks for more is not evaluated (skipped_tools()). Trusted: tests get what they ask for and the report
    // lists it (TestCaseResult::grantedCapabilities). What "asks for more" means is fa/core/js_capability_scan.h's rule.
    void set_project_trusted(std::function<bool()> trusted);
    // The tools the last reload_tools left out because the project is not trusted (empty when it is).
    const std::vector<SkippedTool>& skipped_tools() const;
    // The tools that are loaded now (the commands project.<name> their files registered), by name.
    std::vector<LoadedTool> loaded_tools() const;
    // Another number each time the tools are loaded again.
    std::uint64_t tools_revision() const;
    // The trust record changed while this process runs (the editor's "Trust this version" / "Stop trusting", a grant in this
    // process): asks the host again and loads the tools again, so skipped tools become tools and tools become stubs at once.
    void project_trust_changed();

    // The `plugins` object of scripts (call before init; the typings and api_manifest list them too).
    void set_plugins(std::vector<ScriptPlugin> plugins);
    bool init(ScriptHost& host, std::string* error);
    void shutdown();

    // Lifecycle (driven by the engine).
    void on_scene_loaded();       // drop old behaviours; new ones are created lazily
    void update(float dt);        // create behaviours for new Script components (onStart), then onUpdate
    void fixed_update(float dt);  // onFixedUpdate
    void late_update(float dt);   // onLateUpdate
    void settle_activation();     // onStart/onEnable/onDisable for entities (de)activated this frame, before drawing
    void dispatch_events();       // world.events() -> onCollision*/onTrigger*/world.on(...) handlers, then clear
    // Start of an engine frame (once per outermost frame, with end_frame): lets on_scene_loaded know a load happens inside a
    // frame, so the frame that carries its onStart calls is the next one (the frames of a load are left out of the budget).
    void begin_frame();
    // End of an engine frame (the host calls it once per frame, after everything that runs scripts, with the frame's index and
    // its dt): checks the script time the frame's update, fixed steps, events and platform answers added up against
    // runtime.scriptFrameBudgetMs (fa/script/script_budget.h). Over it, the profiler marks the frame (Profiler::add_over_budget)
    // and a `warn` is logged in category `script.budget` naming the slowest callbacks, the first time and then at most once every
    // 5 seconds of the game clock (the sum of the dt it gets). Measures and logs only: nothing the game computes changes.
    void end_frame(std::uint64_t frame, double dt);
    // What init() resolved for this platform from runtime.scriptMemoryMB (the heap cap) and runtime.scriptFrameBudgetMs (0 = off).
    double memory_limit_mb() const;
    double frame_budget_ms() const;
    // Start of every engine frame, before the fixed steps: settles the promises of platform requests that were answered
    // since the last frame, then calls the platform.on listeners for the events that came in, then runs pending jobs.
    void dispatch_platform();
    // The progress of this frame's background loads the scripts started (ScriptHost::background_load_start), a list of
    // {id, done, total, bytes, uploadedBytes, finished, cancelled, error, hint}: their handles update, their promises
    // settle, then pending jobs run. The host calls it once per frame, before dispatch_platform(). Nothing before init.
    void deliver_background_loads(const Json& updates);
    // The system Back button (Android; Input::on_back): when it arrived since the last frame, calls the input.onBack handlers
    // and, when none consumes it (or there are none), asks the host to quit, which is what Back did before the event
    // existed. Once per frame, with dispatch_platform().
    void dispatch_back();
    // The pads that were plugged in or out since the last frame (Input::take_gamepad_events): the game events
    // "app.gamepadConnected" / "app.gamepadDisconnected" with {slot, id, name, type}, which game.on() listens to. Once per
    // frame, with dispatch_platform(). Events that arrive before the scripts are initialised are dropped (a script reads the pads
    // already there with input.gamepad(i).connected).
    void dispatch_gamepads();
    // The headset changed state or was recentred since the last frame (Input::take_xr_events): the game events
    // "app.xrState" {state, previous, closed} and "app.xrRecentred", which game.on() listens to. Once per frame.
    void dispatch_xr();
    // Pieces of the player's room that came, changed or went (Input::take_room_events): the game events
    // "app.roomAdded" / "app.roomChanged" / "app.roomRemoved" {id, label, entity}. Once per fixed step, after the room's
    // entities were made.
    void dispatch_room();
    // What happened to the game's anchors (Input::take_anchor_events): the game events "app.anchorFound" ...
    // "app.anchorRemoved" {name, entity, error}, and what the headset keeps is written to the save data. Once per
    // fixed step, with dispatch_room.
    void dispatch_anchors();
    // The engine holds the game while a headset is not focused (factoria.json "xr": {"pauseUnfocused"}): the game
    // clock stops like a pause, and the game's own time.scale is not touched.
    void set_xr_hold(bool held);

    // An instance field of the behaviour on `e`, as JSON (what replication reads and writes, fa/runtime/replication.h).
    // False without a behaviour, or when the field is undefined or a function.
    bool instance_field(Entity e, std::string_view name, Json& out);
    bool set_instance_field(Entity e, std::string_view name, const Json& value);
    // For a behaviour of `e` whose onStart has not run: `fields` ({name: value}) are assigned again right after it, so
    // that what it sets does not wipe them (a server that took over starts behaviours on a world that already has
    // values), and onReplicated gets the names of those it had changed. Nothing for a behaviour that has started.
    void restore_after_start(Entity e, Json fields);

    // Multiplayer (fa/runtime/replication.h). What the session has for the scripts, in the order it happened:
    // {k: "call", name, args, from, entity}, {k: "event", type, peer, entity, text} and {k: "replicated", entity, fields},
    // entities as their bits (0: none). Behaviours new to the world are constructed and started first.
    void deliver_net(Json list);
    // While a client plays steps again to apply a correction, the session delivers what arrived in them itself: what
    // the record of a snapshot holds of the network is dropped, and what is delivered goes straight to the scripts.
    void set_net_live(bool on);
    // Every script module starts again from its first version, as a machine that has just started would have it.
    void reset_modules();
    // While on, the game runs a step every machine of a match runs: reading the real clock throws, and the camera
    // conversions answer from the cameras as they were before the step, at the design size.
    void set_in_match_step(bool on);
    // While on, the game is one that is only watched (a spectator, a replay, net.sync_test): what it asks the platform
    // (achievements, scores, purchases, ads, HTTP) is not sent and its promise stays pending.
    void set_outside_muted(bool on);
    // How a script declared the call `name` about `e` (or about no entity): {from, perSecond, maxBytes}; null: nobody did.
    Json net_call_spec(std::string_view name, Entity e);
    // The net.call command: what `net.call` does in a script, with {name, args, to, entity, reliable}.
    Result<void> net_command_call(const Json& args);
    // The behaviours with `static runsOn` narrowed: [{script, runsOn, entities}], by script path.
    Json net_narrowed() const;

    // Developer tools.
    Result<Json> eval(std::string_view code);  // REPL in the game context; returns the value as JSON
    // Compiles a module and resolves its imports, without running it. When the failure is an imported data file
    // (`import levels from "./levels.json"`) that is not valid JSON, the error is THAT file's ("file:line:column: invalid
    // JSON: ...") and *brokenImport (if given) gets its project-relative path; otherwise *brokenImport is left empty.
    Result<void> check_syntax(std::string_view modulePath, std::string* brokenImport = nullptr);
    // Loads a module the way the game does (imports resolved, top level run, in this script context) and reports why it
    // fails: a top level that throws, an import that does not exist. The error message starts with "file:line:column:".
    // A module that loaded is cached, so a second call (or check_props / check_hooks) does not run it again. Used by
    // `factoria validate` for modules that passed check_syntax.
    Result<void> check_load(std::string_view modulePath);
    TestReport run_tests(const std::vector<std::string>& files, std::string_view nameFilter = {});
    const std::vector<ScriptError>& errors() const;
    // An error is logged and listed once: after this, one that was already reported counts as new again (net.sync_test,
    // which must see what its own run throws).
    void forget_logged_errors();
    // Text put before each script error in the log (not in errors()): whose it is, when several engines share the log.
    void set_error_label(std::string label);
    void clear_errors();
    // Scene-load refresh: marks every loaded module whose file changed on disk (all of them with `force`), and the modules
    // importing them, for re-import on next use; reloads tools if affected; clears script errors. Behaviours are NOT
    // touched (the caller recreates them, e.g. on_scene_loaded). Returns the stale files.
    std::vector<std::string> refresh_modules(bool force = false);
    // Hot reload of every loaded module whose file changed on disk since it was imported (by modification time), as
    // reload_module does for each: the modules that import it are re-imported, behaviours recreated, tools registered
    // again. Returns the changed files. script.eval {module} calls it so an edited module never runs with its old code.
    std::vector<std::string> reload_changed_modules();
    void reload_module(std::string_view modulePath);  // hot reload: re-import + recreate affected behaviours
    // (Re)loads every tools/*.js of the project and registers them as "project.<name>" commands (also done by init()).
    void reload_tools();
    // Called after the set of JS tools changed (so MCP can send tools/list_changed).
    void set_tools_changed_callback(std::function<void()> cb);
    // Switches `storage.*` between the real save file and a throwaway in-memory object (switching clears what
    // was loaded in memory; Memory never writes to disk).
    void set_storage_mode(StorageMode mode);
    StorageMode storage_mode() const;
    // Makes the secret store ready for the saves (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"). The web needs it:
    // its store answers later, so the game's save key (and the counters of the saves that carry one) are prepared here, at
    // the start, and the values the first load could not open for that reason are opened when the answer arrives. Everywhere
    // else the store answers at once and this does nothing. Call it after init and before the game reads its saves.
    void prepare_secret_store();
    // storage.list: {mode, dir, keys: [{key, inMemory, onDisk, compressed, bytes?}], damaged: [{file, problem}]}. The keys the
    // running game holds plus the key files in the save folder (what the editor or a play run left), whatever the mode.
    // A test run only sees its own in-memory storage.
    Json storage_list();
    // storage.clear: removes one key (`key`) or every key (`all`) from memory and from the save folder. Returns {removed: [keys]}.
    Json storage_clear(const std::string& key, bool all);
    // Validates Script.props against a behaviour module WITHOUT side effects on the scene: constructs a throw-away
    // instance and returns one message per prop that is not an own field of it (with "did you mean"). Returns an
    // error entry too when the module cannot be loaded. Empty = all good. Used by `factoria validate`.
    std::vector<std::string> check_props(std::string_view modulePath, const Json& props);
    // Methods of a behaviour module's class that look like misspelled lifecycle hooks (`update()`, `onupdate()`,
    // `onStrat()`), which the engine never calls: one message per method with "did you mean"; plus one per instance field
    // that shadows a Behaviour method or getter (`on`, `after`, `every`, `world`; found on a throw-away instance). Empty when all is fine,
    // or when the module is not a behaviour or does not load (check_syntax reports that). Used by `factoria validate`;
    // a running game logs the same warning once per class when the first behaviour of it is created.
    std::vector<std::string> check_hooks(std::string_view modulePath);

    Json api_manifest() const;  // machine-readable API (modules, classes, functions, docs)
    // Contents of types/factoria.d.ts. `since` (optional) maps (section, key) to the version that added the thing:
    // section "components" with "Component" or "Component.field", section "script" with a key of script_api_keys()
    // ("0.1.3", "unreleased", or "" for nothing to say); non-empty answers become a JSDoc @since tag.
    // Section "deprecated" with the key "script:<key>" or "components:<key>" gives the text of a JSDoc @deprecated tag ("" when the
    // thing is not deprecated).
    using SinceFn = std::function<std::string(const std::string& section, const std::string& key)>;
    std::string typescript_declarations(const SinceFn& since = {}) const;
    // Every key the "script" section of tools/common/api_since.json needs, sorted: the name of each export of the
    // "factoria" module (functions, consts, classes, interfaces, aliases), "Type.member" for each member and static
    // of a class or interface, and the same with a "test:" prefix for the "factoria:test" module.
    std::vector<std::string> script_api_keys() const;
    Json stats() const;  // behaviours alive, modules loaded, memory
    // The scale of the game clock: `time.scale` as scripts set it (game.paused sets 0) times the running hit-stop (feel.h; 1
    // when none). The engine scales physics steps, particles and sprite animators by it, so 0 freezes gameplay while the UI,
    // the audio and runWhilePaused behaviours keep running.
    double time_scale() const;
    // `time.scale` alone, what scripts set and read (a hit-stop does not change it).
    double user_time_scale() const;
    // A match starts at time.scale 1 on every machine and gives the game's back when it ends. take: the value to give
    // back (the one from before a suspension that paused the game).
    double take_time_scale();
    void set_user_time_scale(double scale);
    // The operating system's "reduce motion" (a window: the system value; headless and tests: what game.setAccessibility set).
    bool system_reduce_motion() const;

    // ---- The calendar date (`game.today()`, docs/SCRIPTING.md "The date") and the app's life (`game.on("suspend")`).
    // The date is an input of the run: the host sets it once with set_start_date (EngineConfig::date), a test changes it with
    // set_date (game.setDate) and every test starts from the start date again. Nothing here reads the clock.
    CalendarDate today() const;
    // game.today({ source }): "device" is today() (status "unchecked"); "guarded" and "validator" answer as described in script_clock.h.
    // Without a live clock (tests, headless runs, replays) every source answers the run's date with status "ok".
    TodayReading today(ClockSource source);
    // The host has a window with the player's real clock (EngineConfig::liveClock): `reader` gives the device's wall and boot clocks
    // (fa_platform's device_clock_reading) and the guarded clock keeps its anchor in the save folder (clock.json).
    void set_live_clock(std::function<ClockReading()> reader);
    // The time source of the "validator" clock source; without one that source says "unavailable" (and why) in a live run.
    void set_validator_time(std::function<ValidatorTimeReading()> reader);
    // game.advanceClock / game.rebootClock in tests: real time passes on an invented device (the wall clock and the monotonic clock
    // together), or it restarts (new boot, monotonic clock from 0). "" when done, else the teaching error. A test starts without one.
    std::string advance_clock(double seconds);
    void reboot_clock();
    void set_start_date(const CalendarDate& date);
    // game.setDate: "" when done, else the teaching error of parse_calendar_date. `iso` may carry a time ("2026-03-14T23:59:30");
    // utcOffsetMinutes keeps the current offset unless one is given. Moving to another local day sends "app.dayChanged".
    std::string set_date(std::string_view iso, std::optional<int> utcOffsetMinutes = std::nullopt);
    // The host read the clock again (the windowed runner, about once a minute and on focus or resume): game.today() follows it and,
    // when the local calendar day is not the one it was, the game event "app.dayChanged" goes to the scripts at once.
    void set_clock_date(const CalendarDate& now);

    // ---- Tampering (`game.secure`, the speed-up check, `game.integrity().tamper`, `game.on("tampered")`). A host-side report
    // that never takes part in the simulation: nothing here reads a clock.
    // A secure value failed its check (kind "secure", detail = its name), or the speed check came to a verdict (kind "speed"):
    // counts it and sends the game event "app.tampered" {kind, detail}; the scripts hear it when the events are dispatched.
    void report_tamper(std::string_view kind, std::string_view detail);
    // The speed check (fa/core/speed_watch.h) changed its verdict: game.integrity().tamper.speed follows it and a
    // verdict of "suspected" raises "tampered" {kind: "speed"} at once (the event is dispatched before this returns),
    // unlike a secure value's, which waits for the next dispatch. `voter` is the clock the wall clock sided with in
    // that window ("steady", "platform" or "none"/empty); a clock it sided with goes into the event's detail. Only
    // the windowed player calls it.
    void set_speed_verdict(bool suspected, double ratio, std::string_view voter = {});

    // What happened to the app: the window gained or lost focus, or the app went to the background (mobile) or came back.
    // Sends the game event "app.<name>" to the scripts at once. Suspend, then, when factoria.json "pauseOnSuspend" is not false
    // (default true) and the game is not paused already, freezes the game (time.scale 0, game.paused) and silences the audio;
    // Resume undoes exactly that (a game the script paused itself, a pause menu, stays paused). Hosts call it from the app's
    // events; tests through game.suspend() / resume() / blur() / focus().
    enum class AppLifecycle { Suspend, Resume, Focus, Blur };
    void app_event(AppLifecycle event);
    // The player asked to close the window (the close button, Cmd+Q, Alt+F4): sends the game event "app.quit" to the scripts at
    // once. A handler may call event.cancel(). Returns false when one did (the window stays open), true when the window
    // may close. A quit the game asked for itself (game.quit()) must not come here: hosts check AppEvent::fromApp.
    bool close_requested();
    // The app is ending and cannot be kept (Android: the system destroyed the activity; the process ends right after). Sends
    // "app.quit" to the scripts unless the game asked for the quit itself with game.quit(); event.cancel() changes nothing
    // here. Then starts the analytics request for the events that wait (without waiting for it) and waits for the storage.setAsync
    // writes, so they are on disk. Runs once; later calls do nothing.
    void app_ending();
    bool app_focused() const;
    bool app_suspended() const;
    // A new test: focus, no suspend (the audio and time.scale are put back by the test reset), the date back to the start date.
    void reset_app_state();

    // ---- The bot hook (`game.autoplay(fn)` and `game.phase(name)`, docs/SCRIPTING.md "The bot"). Only the play.auto driver
    // (fa/runtime/play_auto.h) calls these; a shipped game never does, so a hook stays a stored function nobody calls.
    // The marks `game.phase(name, {ends})` made since the last call, oldest first, once autoplay_begin switched them on.
    struct AutoplayPhase {
        std::string name;
        std::string ends;  // "", "won" or "lost": the game says the run is over
    };
    // What the hook answered for one step.
    struct AutoplayAnswer {
        bool called = false;  // the hook ran (false: there is none)
        bool failed = false;  // it threw, or returned something that is not an action list (the error is in errors())
        std::vector<std::string> actions;  // the actions to hold during this step
        std::string end;                   // "", "won" or "lost"
        bool hasScore = false;
        double score = 0;
        std::string note;  // a line for the session's notes (the first one only)
    };
    // Starts a bot run: `game.phase` marks are recorded from now on. With `useHook` and a file scripts/autoplay.js the file is
    // imported (it calls game.autoplay(fn)); *hookFound tells whether a hook is registered. Returns the problem of an import
    // that failed ("" = fine). autoplay_end() switches the marks off again.
    std::string autoplay_begin(bool useHook, bool* hookFound);
    void autoplay_end();
    // Calls the hook with `state` ({time, step, scene, phase, actions, held, seed, dt}); the hook also gets `rng` and a frozen copy.
    AutoplayAnswer autoplay_step(const Json& state);
    std::vector<AutoplayPhase> autoplay_take_phases();
    // How many script exceptions were raised since init, counting the repeats of one error that the log shows once
    // (errors() and the log list each distinct error one time). A bot reads it to tell an exception loop from one slip.
    std::uint64_t error_events() const;
    // Every cut of the script watchdog since init (a debugger terminate is not one): how many (`watchdog_cut_count`) and the
    // latest 100 (`watchdog_cuts`, oldest first: when there are more, the front is the oldest one KEPT, not the first of
    // the run; a run with more cuts is invalid anyway). Each cut also logs an error naming the script and the callback, even
    // when the same error was logged before. A run with a count above 0 is invalid: `factoria run --headless` exits 1 and
    // reports "watchdogCuts" and "replayValid": false, `factoria test` fails the test during which it happened.
    std::uint64_t watchdog_cut_count() const;
    const std::vector<ScriptWatchdogCut>& watchdog_cuts() const;

    struct Impl;

private:
    friend struct ScriptSnapshotAccess;  // fa/script/snapshot.h
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa
