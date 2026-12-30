// The commands that look at the picture: game.screenshot (whole view, a magnified region, a filmstrip of frames),
// render.inspect (luminance profile along a line and the hard steps in it) and render.pick (what draws a pixel).
#include <cstring>
#include <optional>
#include <algorithm>
#include <cctype>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <format>

#include "engine_impl.h"
#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "fa/core/image_float.h"
#include "fa/core/image_tools.h"
#include "fa/core/profiler.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/platform/hdr_output.h"
#include "fa/render/renderer.h"
#include "fa/runtime/screenshot_sink.h"
#include "fa/scene/bounds.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/ui_rect.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// The schema of render.debug_view: the enum of `view` is the table of Renderer's debug views (debug_view_infos), so a new view is one row
// there and the schema, the argument check and its did-you-mean follow. (The prose of the description and of the details still names them: a
// test of postprocess_commands_tests.cpp fails when one is missing.)
Json debug_view_schema(const char* text) {
    Json schema = parse_schema(text);
    Json names = Json::array();
    for (const DebugViewInfo& v : debug_view_infos()) names.push_back(v.name);
    schema["properties"]["view"]["enum"] = std::move(names);
    return schema;
}

std::string abs_path(const std::string& p) {
    if (fs::is_absolute(p)) return p;
    return fs::resolve(p).generic_string();
}

constexpr int kMaxFilmstripTiles = 64;
constexpr int kMaxFilmstripFrames = 2000;
constexpr int kMaxSheetSide = 8192;
constexpr double kAutoSheetWidth = 2048;  // a filmstrip without `zoom` is drawn to be about this wide

Vec2 need_vec2(const Json& a, const char* key) {
    if (!a.contains(key))
        throw CommandError("invalid_argument", std::string("Missing '") + key + "'.",
                           std::string("Pass ") + key + " as [x, y] in design pixels (origin top-left).");
    Vec2 v;
    std::string err;
    if (!json_to(a[key], v, &err))
        throw CommandError("invalid_argument", std::string(key) + ": " + err, "Use [x, y] in design pixels.");
    return v;
}

void check_args_known(const Json& a, std::initializer_list<const char*> known, const char* command) {
    if (!a.is_object()) return;
    std::vector<std::string> names;
    for (const char* k : known) names.push_back(k);
    for (auto it = a.begin(); it != a.end(); ++it)
        if (std::find(names.begin(), names.end(), it.key()) == names.end())
            throw CommandError("invalid_argument",
                               std::string(command) + ": unknown argument '" + it.key() + "'. " +
                                   did_you_mean(it.key(), names),
                               "The arguments are: " + join(names, ", ") + ".");
}

// Whether a picture command writes OpenEXR: `format` when given, else the extension of `path`. A contradiction, or an .exr that
// no client can show and no path keeps, is an error: never 8 bits under the name of a float file, or the other way round.
bool wants_exr(const Json& a, const std::string& path, const char* command) {
    std::string format;
    if (a.contains("format") && !a["format"].is_null()) {
        format = a["format"].is_string() ? a["format"].get<std::string>() : std::string();
        if (format != "png" && format != "exr")
            throw CommandError("invalid_argument",
                               "/format: \"" + format + "\" is not a picture format. " +
                                   did_you_mean(format, std::vector<std::string>{"png", "exr"}),
                               "One of png (the picture as shown) or exr (scene-linear light).");
    }
    const std::string ext = path.empty() ? std::string() : fs::extension(path);
    if (format == "png" && ext == ".exr")
        throw CommandError("invalid_argument", "/format is png but /path ends in .exr.",
                           "Leave `format` out to write OpenEXR, or name the file .png.");
    const bool exr = format == "exr" || ext == ".exr";
    if (!exr) return false;
    if (path.empty())
        throw CommandError("invalid_argument",
                           std::string(command) + ": an .exr cannot be shown inline, so it needs a file to go to.",
                           "Add `path`, e.g. \"shots/frame.exr\".");
    if (ext != ".exr")
        throw CommandError("invalid_argument", "/format is exr but /path does not end in .exr.",
                           "Name the file .exr, e.g. \"shots/frame.exr\".");
    return true;
}

// Writes a scene-linear picture as a half-float ZIP .exr and returns what the result of a command says about it.
Json save_exr_picture(const ImageF& picture, const std::string& path, const char* command) {
    ExrWriteOptions write;
    write.comments = kExrScreenshotHolds;
    if (auto saved = save_exr(picture, path, write); !saved.ok())
        throw CommandError("unavailable", std::string(command) + ": " + saved.error().message,
                           saved.error().hint.empty() ? "Check the path is inside a writable folder."
                                                      : saved.error().hint);
    float peak = 0;
    for (float v : picture.data)
        if (v > peak && v < 1e30f) peak = v;
    Json j = Json::object();
    j["path"] = abs_path(path);
    j["format"] = "exr";
    j["holds"] = kExrScreenshotHolds;
    j["width"] = picture.width;
    j["height"] = picture.height;
    j["peak"] = std::round(double(peak) * 100.0) / 100.0;  // the brightest component: above 1 = brighter than white
    return j;
}

// The part of a scene-linear picture that game.screenshot's region asks for, at the size plan_region answered.
ImageF crop_nearest(const ImageF& full, double x0, double y0, double x1, double y1, double viewW, double viewH,
                    int width, int height) {
    ImageF out;
    out.width = width;
    out.height = height;
    out.channels = full.channels;
    out.data.resize(std::size_t(width) * std::size_t(height) * std::size_t(full.channels));
    const double sx = double(full.width) / viewW, sy = double(full.height) / viewH;
    const int cx = std::clamp(int(std::lround(x0 * sx)), 0, full.width - 1),
              cy = std::clamp(int(std::lround(y0 * sy)), 0, full.height - 1);
    const int cw = std::clamp(int(std::lround((x1 - x0) * sx)), 1, full.width - cx),
              ch = std::clamp(int(std::lround((y1 - y0) * sy)), 1, full.height - cy);
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            const std::size_t fx = std::size_t(cx) + std::size_t(std::int64_t(x) * cw / width),
                              fy = std::size_t(cy) + std::size_t(std::int64_t(y) * ch / height);
            for (int c = 0; c < full.channels; ++c)
                out.data[(std::size_t(y) * std::size_t(width) + std::size_t(x)) * std::size_t(full.channels) +
                         std::size_t(c)] =
                    full.data[(fy * std::size_t(full.width) + fx) * std::size_t(full.channels) + std::size_t(c)];
        }
    return out;
}

// Two pictures of the same height next to each other, the first on the left.
Image side_by_side(const Image& a, const Image& b) {
    Image out;
    out.width = a.width + b.width;
    out.height = std::min(a.height, b.height);
    out.rgba.resize(std::size_t(out.width) * std::size_t(out.height) * 4);
    for (int y = 0; y < out.height; ++y) {
        std::uint8_t* row = out.rgba.data() + std::size_t(y) * std::size_t(out.width) * 4;
        std::memcpy(row, a.rgba.data() + std::size_t(y) * std::size_t(a.width) * 4, std::size_t(a.width) * 4);
        std::memcpy(row + std::size_t(a.width) * 4, b.rgba.data() + std::size_t(y) * std::size_t(b.width) * 4,
                    std::size_t(b.width) * 4);
    }
    return out;
}

[[noreturn]] void bad_view(const std::string& pointer, const std::string& what) {
    throw CommandError("invalid_argument", what + " (at " + pointer + ").",
                       "3D: {\"view\":{\"from\":[4,6,8],\"to\":[0,1,0],\"fov\":60}}. 2D: "
                       "{\"view\":{\"center\":[640,360],\"height\":720}}.");
}

// A point of `view`: exactly `count` numbers, kept in double (a world far from the origin), bounded so that the camera's own
// arithmetic stays finite.
DVec3 view_point(const Json& view, const char* key, std::size_t count) {
    const std::string pointer = std::string("/view/") + key;
    const Json& v = view[key];
    const std::string shape = std::string(key) + " must be " + std::to_string(count) + " numbers";
    if (!v.is_array() || v.size() != count) bad_view(pointer, shape);
    double n[3] = {0, 0, 0};
    for (std::size_t i = 0; i < count; ++i) {
        if (!v[i].is_number()) bad_view(pointer, shape);
        n[i] = v[i].get<double>();
        if (!(std::fabs(n[i]) <= 1e9)) bad_view(pointer, std::string(key) + " must stay within 1e9");
    }
    return {n[0], n[1], n[2]};
}

// game.screenshot's `view`: a camera of its own for the picture. from/to(/fov) looks at a place in perspective, center/height
// frames a rectangle of the XY plane head on.
ViewCamera parse_view(const Json& view) {
    if (!view.is_object()) bad_view("/view", "view must be an object");
    const std::vector<std::string> known{"from", "to", "fov", "center", "height", "hud"};
    for (auto it = view.begin(); it != view.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            bad_view("/view/" + it.key(), "unknown key '" + it.key() + "' in view. " + did_you_mean(it.key(), known));
    const bool flat = view.contains("center") || view.contains("height");
    const bool deep = view.contains("from") || view.contains("to") || view.contains("fov");
    if (flat && deep) bad_view("/view", "view takes from/to/fov or center/height, not both");
    ViewCamera out;
    out.hud = false;
    if (view.contains("hud")) {
        if (!view["hud"].is_boolean()) bad_view("/view/hud", "hud must be true or false");
        out.hud = view["hud"].get<bool>();
    }
    if (flat) {
        if (!view.contains("center") || !view.contains("height")) bad_view("/view", "center and height go together");
        const DVec3 c = view_point(view, "center", 2);
        const double height = view["height"].is_number() ? view["height"].get<double>() : 0.0;
        if (!(height >= 1e-3 && height <= 1e7)) bad_view("/view/height", "height must be a number from 0.001 to 1e7");
        out.orthographic = true;
        out.position = c;
        out.halfHeight = static_cast<float>(height * 0.5);
        out.farPlane = static_cast<float>(std::max(1000.0, height * 4.0));
        return out;
    }
    if (!view.contains("from") || !view.contains("to"))
        bad_view("/view", "view needs from and to, or center and height");
    const DVec3 from = view_point(view, "from", 3), to = view_point(view, "to", 3);
    const double dx = to.x - from.x, dy = to.y - from.y, dz = to.z - from.z;
    const double distance = std::sqrt(dx * dx + dy * dy + dz * dz);
    if (!(distance >= 1e-4)) bad_view("/view/to", "to must be another point than from");
    if (view.contains("fov")) {
        const double fov = view["fov"].is_number() ? view["fov"].get<double>() : 0.0;
        if (!(fov >= 1.0 && fov <= 170.0)) bad_view("/view/fov", "fov must be a number from 1 to 170 degrees");
        out.fov = static_cast<float>(fov);
    }
    // Yaw about the world's up and then pitch, never a roll. Straight up or down the picture's top points to -Z.
    const double flatLength = std::sqrt(dx * dx + dz * dz);
    const double yaw = flatLength > distance * 1e-9 ? det::f64::atan2(-dx, -dz) : 0.0;
    const double pitch = det::f64::atan2(dy, flatLength);
    constexpr double kDegrees = 57.29577951308232;
    out.orthographic = false;
    out.position = from;
    out.rotation =
        Quat::from_euler_deg(Vec3{static_cast<float>(pitch * kDegrees), static_cast<float>(yaw * kDegrees), 0.0f});
    out.nearPlane = static_cast<float>(std::clamp(distance * 0.005, 0.01, 1.0));
    out.farPlane = static_cast<float>(std::max(1000.0, distance * 8.0));
    return out;
}

}  // namespace

void register_shot_commands(Engine& engine, Engine::Impl& I) {
    if (feature_on(player_features(), Feature::DevCommands)) {  // game.screenshot, render.inspect, render.pick
        I.commands.add(
            {"game.screenshot",
             "Capture the game view as a PNG and show it: whole, a magnified region, or a filmstrip of frames.",
             "Draws the game view as it is now (design resolution) and returns it; clients display the image. "
             "Scripts only run when frames are stepped: step the game first so the picture shows what you "
             "expect.\n"
             "WITHOUT `path` the picture is temporary: the result is {width, height, frame, temporary: true, "
             "$image: {path, mimeType, temporary: true}}, the MCP server and the AI assistant attach the image "
             "to the message and then DELETE the file, so do not keep or read that path later. (`factoria "
             "call` only prints the result and leaves the file; the engine removes engine-named files "
             "`.factoria/screenshots/frame_<n>*.png` older than 3 days or beyond the newest 200 when a project "
             "opens.) WITH `path` the file is written there and kept, and the result has `path`. Use `path` "
             "when your client cannot show images (then open the file yourself) or when you want to compare "
             "pictures later.\n"
             "\n"
             "Examples: game.screenshot {\"path\":\"shots/start.png\",\"scale\":1.5}; game.screenshot "
             "{\"region\":[600,0,80,720],\"zoom\":8}; game.screenshot "
             "{\"frames\":48,\"everyFrames\":4,\"region\":[400,200,480,300]}. `view` looks from another place without "
             "touching the game's camera." FA_COMMAND_DETAILS
             "`view` draws this picture (or every tile of the filmstrip) from a camera of its own: {from: [x,y,z], to: "
             "[x,y,z], fov?} looks from `from` at `to` in perspective (fov: vertical degrees, default 60), {center: "
             "[x,y], "
             "height} frames that rectangle of the XY plane head on (2D). The points are scene coordinates: a root "
             "entity's Transform position (with a floating origin, the absolute position). The scene, the game's "
             "Camera, "
             "what scripts see and the state hash stay as they are; clear colour, post processing, studio and "
             "showTags/hideTags are the game camera's. The HUD and the touch controls are left out unless `hud` is "
             "true. "
             "Not with `eye`.\n"
             "`keep` (1 to 32 characters of a-z 0-9 _ -) keeps the picture as `.factoria/screenshots/keep_<name>.png` "
             "(the result has `path` and `kept`): nobody deletes it after showing it and it needs no writeProject, so "
             "a "
             "read-only role can take a before and an after and pass them to game.screenshot_diff (as "
             "\"keep:<name>\"); "
             "the newest 16 kept pictures stay, older ones are removed, and the same name replaces its file. Not with "
             "`path`.\n"
             "`scale` (0.25 to 4, default 1) draws the same frame into an image scale times larger, sharp and "
             "not upscaled, for store screenshots: HUD, camera and visible area stay the same, so a 1280x720 "
             "game at scale 1.5 gives a 1920x1080 PNG.\n"
             "A PNG holds 8 bits, at most paper white. In a window on an HDR display the frame is drawn with "
             "the HDR tonemap and what it puts above white is clipped, so the brightest areas look flatter "
             "than on the screen; a run without a window draws in the standard range, the SDR look (see "
             "docs/RENDERING.md, \"HDR output\").\n"
             "`region` [x, y, width, height] (design pixels, origin top-left) with `zoom` (0.25 to 32) shows "
             "only that part magnified: use it to look at a seam, a join, a gradient end or a one-pixel gap "
             "that is invisible in the whole view. Up to zoom 4 the frame is drawn again at that render scale "
             "and cropped (lines, text and shapes are sharp, the HUD is included); above 4 the 4x picture is "
             "enlarged with nearest-neighbour sampling (hard pixel blocks, nothing blurred). The result is "
             "round(width * zoom) x round(height * zoom), at most 8192 px a side; the region is clamped to the "
             "view. `zoom` without `region` magnifies the whole view the same way.\n"
             "`frames` makes a FILMSTRIP: one PNG with a grid of pictures, each labelled with its frame number "
             "(\"f130 +4\" = game frame 130, 4 frames after the start). The first picture is the game now, "
             "then the game is STEPPED `everyFrames` frames (default 1) and captured again until `frames` "
             "frames have passed, so frames 48 and everyFrames 4 give 13 tiles and leave the game 48 frames "
             "further. At most 64 tiles. `region` and `zoom` apply to every tile (the same region each time); "
             "without `zoom` the tiles are sized so the sheet is about 2048 px wide (never enlarged). "
             "`columns` sets the grid width (default: nearly square). Use it to see a whole transition or "
             "animation at once. A tween or script keeps running while it steps: it shows what the game does, "
             "it does not freeze anything. The result adds `tiles` [{frame, offset}], `columns`, `rows`, "
             "`tileWidth`, `tileHeight` and `zoom`.\n"
             "`simulate` (greyscale, protanopia, deuteranopia, tritanopia) converts the picture to what a "
             "colour-blind viewer sees (Machado 2009 matrices, severity 1.0, applied to the sRGB pixels in "
             "linear light; greyscale = Rec. 709 luminance) without changing what the player sees: use it to "
             "check that hazards, pickups and buttons read without their colour. Needs graphics.\n"
             "`forceTouch` true shows the touch interface first (the touch-only TouchStick and TouchButton, which a "
             "desktop hides): "
             "it is set just before the picture and put back afterwards (ui.force_touch {\"enabled\":true} keeps it "
             "on).\n"
             "`eye` (\"left\", \"right\" or \"both\", side by side) captures what a headset's eye sees instead of the "
             "window: it needs a headset on (xr.start or xr.simulate), an XROrigin over a perspective camera and a "
             "frame stepped since. The picture has the eye's own size (times `scale`); not with `region`, `zoom`, "
             "`frames` or .exr. See docs/XR.md.",
             parse_schema(R"({"type":"object","properties":{
               "eye":{"type":"string","enum":["left","right","both"],"description":"Capture an eye of the headset (simulated or real) instead of the window: left, right, or both side by side. Needs a stereo frame: xr.simulate, step, then this."},
               "view":{"type":"object","description":"Look from another place without touching the game's camera: {from:[x,y,z], to:[x,y,z], fov?} (perspective) or {center:[x,y], height} (2D, head on), plus hud (boolean, default false: draw the HUD flat over it). Scene coordinates."},
               "path":{"type":"string","x-fa-path":"write","description":"Output PNG (or .exr, see format), inside the project (needs the writeProject capability; absolute paths need writeAnywhere, and the managed folders are refused). Given: the file is kept. Omitted: a temporary PNG that the client deletes after reading it."},
               "format":{"type":"string","enum":["png","exr"],"description":"png = the picture as shown, 8 bits. exr = OpenEXR half floats of the scene's linear light before exposure, tone mapping, colour grading and the interface, so bright areas stay above 1; needs `path` ending in .exr, a linear colour space and float render targets, and returns no image to look at. Default: what the extension of `path` says, else png."},
               "keep":{"type":"string","pattern":"^[a-z0-9_-]{1,32}$","description":"Keep the picture as .factoria/screenshots/keep_<name>.png: not deleted after it is shown, needs no writeProject, the newest 16 stay. Pass the path it returns (or \"keep:<name>\") to game.screenshot_diff. Not together with path."},
               "scale":{"type":"number","minimum":0.25,"maximum":4,"description":"Render scale of the whole view (default 1): image size = design size * scale, drawn natively (sharp), same HUD and visible area. 1.5 on 1280x720 = 1920x1080. Not together with zoom."},
               "region":{"type":"array","items":{"type":"number"},"minItems":4,"maxItems":4,"description":"[x, y, width, height] in design pixels (origin top-left): only this part of the view is captured, magnified by zoom."},
               "zoom":{"type":"number","minimum":0.25,"maximum":32,"description":"Magnification of the region (or of the whole view): up to 4 a native sharp re-render, above 4 nearest-neighbour enlargement of the 4x picture. Default 1 (a filmstrip without zoom: sized to a sheet about 2048 px wide)."},
               "frames":{"type":"integer","minimum":1,"maximum":2000,"description":"Filmstrip: the game advances this many frames in total, captured every everyFrames, into one labelled grid PNG."},
               "everyFrames":{"type":"integer","minimum":1,"description":"Filmstrip: frames between two pictures (default 1). frames / everyFrames + 1 pictures, at most 64."},
               "columns":{"type":"integer","minimum":1,"maximum":64,"description":"Filmstrip: tiles per row (default: the grid closest to square)."},
               "simulate":{"type":"string","enum":["none","greyscale","protanopia","deuteranopia","tritanopia"],"default":"none","description":"Convert the picture to what a colour-blind viewer sees (Machado 2009, severity 1.0, linear light) to check that things read without colour. The player's view is unchanged."},
               "forceTouch":{"type":"boolean","description":"true: show the touch interface (the touch-only TouchStick and TouchButton) before the picture; false: the real last input. Only for this call: the previous setting is restored afterwards (ui.force_touch keeps it)."}}})"),
             false, "game"},
            [&engine, &I](const Json& a) {
                check_args_known(a,
                                 {"path", "format", "keep", "scale", "region", "zoom", "frames", "everyFrames",
                                  "columns", "simulate", "forceTouch", "eye", "view"},
                                 "game.screenshot");
                std::optional<bool> forceTouch;
                if (a.contains("forceTouch")) {
                    if (!a["forceTouch"].is_boolean())
                        throw CommandError("invalid_argument", "forceTouch must be true or false.",
                                           "Example: game.screenshot {\"forceTouch\":true}");
                    forceTouch = a["forceTouch"].get<bool>();
                }
                std::string given =
                    a.contains("path") && a["path"].is_string() ? a["path"].get<std::string>() : std::string();
                std::string keep;
                if (a.contains("keep")) {
                    if (!a["keep"].is_string() || !is_valid_keep_name(a["keep"].get<std::string>()))
                        throw CommandError("invalid_argument",
                                           "keep must be 1 to 32 characters of a-z, 0-9, _ and - (at /keep).",
                                           "Example: game.screenshot {\"keep\":\"before\"}");
                    if (!given.empty())
                        throw CommandError(
                            "invalid_argument", "path and keep were both given.",
                            "Use `path` to write a file of your own, or `keep` for a named picture under "
                            ".factoria/screenshots/ (no writeProject needed).");
                    keep = a["keep"].get<std::string>();
                }
                const bool temporary = given.empty() && keep.empty();
                if (!keep.empty() && a.contains("format") && a["format"] == "exr")
                    throw CommandError("invalid_argument", "keep holds PNG pictures (game.screenshot_diff reads them).",
                                       "Use `path` with a name ending in .exr.");
                const bool exr = keep.empty() && wants_exr(a, given, "game.screenshot");
                if (exr && (a.contains("frames") || a.contains("forceTouch") ||
                            (a.contains("simulate") && a["simulate"] != "none")))
                    throw CommandError(
                        "invalid_argument",
                        "An .exr holds the scene's light of one frame: no filmstrip, interface or colour simulation.",
                        "Leave out `frames`, `forceTouch` and `simulate`, or save a .png.");
                // A `path` is a file the caller names: it needs writeProject and stays inside the project. Without it the picture
                // goes under .factoria/screenshots/ (the engine's own records), which needs no more than {read, state}.
                if (!given.empty()) given = resolve_caller_write_path(given, "game.screenshot");
                if (a.contains("scale") && a.contains("zoom"))
                    throw CommandError("invalid_argument", "scale and zoom were both given.",
                                       "Use `scale` for a whole-view render scale (store screenshots) or `zoom` (with "
                                       "`region`) to magnify; zoom without a region magnifies the whole view.");
                const double scale = a.value("scale", 1.0);
                if (!(scale >= 0.25 && scale <= 4.0))
                    throw CommandError(
                        "invalid_argument", "scale " + std::to_string(scale) + " is out of range.",
                        "scale must be between 0.25 and 4: the image is design size * scale. Example: 1.5 "
                        "on a 1280x720 game gives 1920x1080.");
                const std::string simulate = a.value("simulate", std::string("none"));
                auto sim = parse_color_simulation(simulate);
                if (!sim.ok()) throw CommandError("invalid_argument", sim.error().message, sim.error().hint);

                Rect region{};  // w = 0: the whole view
                if (a.contains("region")) {
                    std::string err;
                    if (!json_to(a["region"], region, &err))
                        throw CommandError("invalid_argument", "region: " + err,
                                           "Use [x, y, width, height] in design pixels, e.g. [600, 0, 80, 720].");
                    if (!(region.w > 0 && region.h > 0))
                        throw CommandError("invalid_argument", "region has no area (width and height must be above 0).",
                                           "Use [x, y, width, height] in design pixels, e.g. [600, 0, 80, 720].");
                }
                const bool filmstrip = a.contains("frames");
                std::string eye;
                if (a.contains("eye")) {
                    if (!a["eye"].is_string() || (a["eye"] != "left" && a["eye"] != "right" && a["eye"] != "both"))
                        throw CommandError("invalid_argument", "eye must be \"left\", \"right\" or \"both\" (at /eye).",
                                           "Example: game.screenshot {\"eye\":\"both\"}");
                    eye = a["eye"].get<std::string>();
                    for (const char* other : {"region", "zoom", "frames"})
                        if (a.contains(other))
                            throw CommandError("invalid_argument",
                                               std::string("eye and ") + other + " were both given (at /" + other +
                                                   ").",
                                               "An eye picture is whole: leave one of the two out.");
                    if (exr)
                        throw CommandError("invalid_argument", "An eye picture is a .png (at /eye).",
                                           "Leave out `format` and end `path` with .png.");
                }
                if (!filmstrip && (a.contains("everyFrames") || a.contains("columns")))
                    throw CommandError(
                        "invalid_argument", "everyFrames and columns belong to a filmstrip.",
                        "Add `frames` (the number of frames to cover), e.g. {\"frames\":48,\"everyFrames\":4}.");
                std::optional<ViewCamera> from;
                if (a.contains("view")) {
                    if (!eye.empty())
                        throw CommandError("invalid_argument", "eye and view were both given (at /view).",
                                           "An eye picture is what the headset sees: leave one of the two out.");
                    from = parse_view(a["view"]);
                    if (forceTouch.value_or(false) && !from->hud)
                        throw CommandError("invalid_argument",
                                           "forceTouch shows touch controls, which a view leaves out (at /forceTouch).",
                                           "Add \"hud\":true inside view, or leave out forceTouch.");
                }
                if (!I.renderer)  // the same message as before: no renderer, no picture
                    throw CommandError("unavailable", "No renderer: the engine runs with graphics=false.",
                                       "Screenshots need graphics (headless needs Mesa/EGL).");
                // Set around each capture only: a filmstrip steps the game between its tiles, and a script that asks for a
                // picture in that step gets one.
                struct CaptureViewScope {
                    Engine& engine;
                    bool set;
                    CaptureViewScope(Engine& e, const std::optional<ViewCamera>& view)
                        : engine(e), set(view.has_value()) {
                        if (set) engine.set_capture_view(view);
                    }
                    ~CaptureViewScope() {
                        if (set) engine.set_capture_view(std::nullopt);
                    }
                    CaptureViewScope(const CaptureViewScope&) = delete;
                    CaptureViewScope& operator=(const CaptureViewScope&) = delete;
                };
                // Applied only now that every argument is valid, and put back when the call ends (this command is read-only).
                struct ForceTouchScope {
                    Engine& engine;
                    bool previous;
                    bool changed;
                    ~ForceTouchScope() {
                        if (changed) engine.set_force_touch(previous);
                    }
                } touchScope{engine, engine.input().force_touch(), forceTouch.has_value()};
                if (forceTouch) engine.set_force_touch(*forceTouch);
                const Vec2 view{float(I.renderer->target_width()), float(I.renderer->target_height())};
                std::string err;
                Image img;
                Json tiles = Json::array();
                Json extra = Json::object();
                std::string kind;
                if (exr) {
                    const double zoom = a.contains("zoom") ? a.value("zoom", 1.0) : scale;
                    const auto plan = Engine::plan_region(view, region, zoom);
                    if (!plan.error.empty())
                        throw CommandError("invalid_argument", plan.error,
                                           "See the `region` and `zoom` arguments of game.screenshot.");
                    // As capture_region: drawn natively up to 4x, nearest-neighbour above.
                    const double native =
                        std::clamp(std::min(zoom, 8192.0 / std::max(view.x, view.y)), double(Renderer::kMinRenderScale),
                                   double(Renderer::kMaxRenderScale));
                    ImageF linear;
                    const CaptureViewScope viewScope(engine, from);
                    if (!engine.capture_linear(linear, native, &err))
                        throw CommandError("unavailable", err, "A .png screenshot needs neither.");
                    if (region.w > 0 || a.contains("zoom"))
                        linear = crop_nearest(linear, plan.x0, plan.y0, plan.x1, plan.y1, view.x, view.y, plan.width,
                                              plan.height);
                    Json j = save_exr_picture(linear, given, "game.screenshot");
                    j["frame"] = I.frame;
                    return j;
                }
                if (!filmstrip) {
                    const CaptureViewScope viewScope(engine, from);
                    const double zoom = a.contains("zoom") ? a.value("zoom", 1.0) : scale;
                    const auto plan = Engine::plan_region(view, region, zoom);
                    if (!plan.error.empty())
                        throw CommandError("invalid_argument", plan.error,
                                           "See the `region` and `zoom` arguments of game.screenshot.");
                    if (!eye.empty()) {
                        Image left, right;
                        const bool wantLeft = eye != "right", wantRight = eye != "left";
                        if (!engine.capture_eyes(wantLeft ? &left : nullptr, wantRight ? &right : nullptr, scale, &err))
                            throw CommandError("unavailable", err,
                                               "Start a headset (xr.start or xr.simulate), put an XROrigin over a "
                                               "perspective camera and step a frame first (xr.info says what is "
                                               "there).");
                        img = !wantRight ? std::move(left) : !wantLeft ? std::move(right) : side_by_side(left, right);
                        kind = "_" + eye;
                    } else if (region.w <= 0 && !a.contains("zoom")) {
                        // The whole view at a render scale: the old path (kept for its limits and messages).
                        if (!engine.capture_scaled(img, scale, &err))
                            throw CommandError("unavailable", err,
                                               "Screenshots need graphics (headless needs Mesa/EGL).");
                    } else {
                        if (!engine.capture_region(img, region, zoom, &err))
                            throw CommandError("unavailable", err,
                                               "Screenshots need graphics (headless needs Mesa/EGL).");
                    }
                    if (region.w > 0 || a.contains("zoom")) kind = "_region";
                } else {
                    kind = "_sheet";
                    const int frames = a.value("frames", 1);
                    const int every = a.value("everyFrames", 1);
                    if (frames < 1 || frames > kMaxFilmstripFrames)
                        throw CommandError(
                            "invalid_argument",
                            "frames " + std::to_string(frames) + " is out of range (1 to " +
                                std::to_string(kMaxFilmstripFrames) + ").",
                            "A filmstrip covers a transition: ask for the frames it takes, e.g. frames 48 every 4.");
                    if (every < 1)
                        throw CommandError("invalid_argument", "everyFrames must be at least 1.",
                                           "everyFrames is the number of game frames between two pictures.");
                    const int count = frames / every + 1;
                    if (count > kMaxFilmstripTiles)
                        throw CommandError("invalid_argument",
                                           std::to_string(count) + " pictures (frames " + std::to_string(frames) +
                                               " / everyFrames " + std::to_string(every) +
                                               " + 1) is more than the 64 a sheet can hold.",
                                           "Raise everyFrames or lower frames: e.g. frames " + std::to_string(frames) +
                                               " with everyFrames " + std::to_string((frames + 62) / 63) + ".");
                    const int wanted = a.value("columns", 0);
                    // Tile size in design pixels (the clamped region) and the zoom.
                    const auto at1 = Engine::plan_region(view, region, 1.0);
                    if (!at1.error.empty())
                        throw CommandError("invalid_argument", at1.error,
                                           "See the `region` argument of game.screenshot.");
                    double zoom = 1.0;
                    if (a.contains("zoom")) {
                        zoom = a.value("zoom", 1.0);
                    } else if (a.contains("scale")) {
                        zoom = scale;
                    } else {
                        const SheetLayout l1 = sheet_layout(count, wanted, at1.width, at1.height);
                        zoom = std::clamp(kAutoSheetWidth / std::max(1, l1.width), 0.25, 1.0);
                    }
                    const auto plan = Engine::plan_region(view, region, zoom);
                    if (!plan.error.empty())
                        throw CommandError("invalid_argument", plan.error,
                                           "See the `region` and `zoom` arguments of game.screenshot.");
                    const SheetLayout predicted = sheet_layout(count, wanted, plan.width, plan.height);
                    if (predicted.width > kMaxSheetSide || predicted.height > kMaxSheetSide)
                        throw CommandError(
                            "invalid_argument",
                            "The sheet would be " + std::to_string(predicted.width) + "x" +
                                std::to_string(predicted.height) + " px (" + std::to_string(count) + " tiles of " +
                                std::to_string(plan.width) + "x" + std::to_string(plan.height) +
                                "), over the 8192 px limit per side.",
                            "Use a smaller zoom or region, more columns, or fewer pictures (a larger everyFrames).");
                    std::vector<Image> shots;
                    std::vector<std::string> labels;
                    const std::uint64_t startFrame = I.frame;
                    for (int i = 0; i < count; ++i) {
                        if (i > 0) engine.step(every);
                        Image tile;
                        const CaptureViewScope viewScope(engine, from);
                        if (!engine.capture_region(tile, region, zoom, &err))
                            throw CommandError("unavailable", err,
                                               "Screenshots need graphics (headless needs Mesa/EGL).");
                        simulate_color_vision(tile, *sim);
                        const int offset = static_cast<int>(std::min<std::uint64_t>(I.frame - startFrame, 1000000));
                        labels.push_back("f" + std::to_string(I.frame) +
                                         (offset > 0 ? " +" + std::to_string(offset) : ""));
                        tiles.push_back(Json::object({{"frame", I.frame}, {"offset", offset}}));
                        shots.push_back(std::move(tile));
                    }
                    SheetLayout l;
                    img = contact_sheet(shots, labels, wanted, -1, &l);
                    extra["tiles"] = tiles;
                    extra["columns"] = l.columns;
                    extra["rows"] = l.rows;
                    extra["tileWidth"] = l.tileWidth;
                    extra["tileHeight"] = l.tileHeight;
                    extra["zoom"] = zoom;
                }
                if (!filmstrip) simulate_color_vision(img, *sim);
                const std::string path = !keep.empty() ? kept_screenshot_path(keep)
                                         : temporary
                                             ? ".factoria/screenshots/frame_" + std::to_string(I.frame) + kind + ".png"
                                             : given;
                if (std::vector<std::uint8_t>* sink = screenshot_sink()) {
                    *sink = encode_png(img);  // the caller takes the bytes: nothing is written
                } else if (auto saved = save_png(img, path); !saved.ok()) {
                    throw CommandError("unavailable", saved.error().message,
                                       !saved.error().hint.empty() ? saved.error().hint
                                       : !keep.empty() ? "Close the program that has '" + path +
                                                             "' open (a picture viewer holds it on Windows), or "
                                                             "keep the picture under another `keep` name."
                                                       : "Check the path is inside a writable folder.");
                }
                const std::string abs = abs_path(path);
                if (!keep.empty()) prune_kept_screenshots(fs::project_root(), "keep_" + keep + ".png");
                Json j = Json::object();
                if (!temporary) j["path"] = abs;
                if (!keep.empty()) j["kept"] = keep;
                j["width"] = img.width;
                j["height"] = img.height;
                j["frame"] = I.frame;
                for (auto it = extra.begin(); it != extra.end(); ++it) j[it.key()] = *it;
                Json image = Json::object({{"path", abs}, {"mimeType", "image/png"}});
                if (temporary) {
                    j["temporary"] = true;
                    j["note"] =
                        "Temporary picture: whoever shows it deletes the file. Pass `path` to keep a screenshot.";
                    image["temporary"] = true;
                }
                j["$image"] = image;
                return j;
            });

        I.commands.add(
            {"render.inspect",
             "Luminance profile of the current picture along a line, with the hard steps (seams, bands) in it.",
             "Draws the picture as it is now and reads the pixels along the segment `from` -> `to` (design pixels, "
             "origin "
             "top-left): "
             "one sample per pixel along the longer axis, as a value 0..255 of the sRGB bytes (`channel`: luminance "
             "with "
             "Rec. 709 "
             "weights, or red, green, blue). It lists every STEP: a change of at least `threshold` (default 8 levels) "
             "within "
             "`window` samples (default 2), which is how a bright seam, a gap between two sprites or the edge of a "
             "gradient band "
             "shows in the numbers while the eye misses it. A smooth ramp has no steps; a staircase (Mach bands: two "
             "overlapping "
             "gradients) has one per riser. The edge of a sprite or a shape is a step too: find what draws it with "
             "render.pick at "
             "the step's `at`. Result: {from, to, channel, scale, count, samples: [values], min, max, steps: [{index, "
             "at: "
             "[x, y] "
             "(design pixels, the middle of the jump), width, from, to, delta}], stepCount, frame}; at most 200 steps "
             "and "
             "4096 "
             "samples. `scale` (0.25 to 4, default 1) samples a render at that scale, so at 4 there are four samples "
             "per "
             "design "
             "pixel and a sub-pixel gap shows. Look at the area with game.screenshot {region, zoom} first, then "
             "measure "
             "it. Needs "
             "graphics. Example: render.inspect {\"from\":[600,360],\"to\":[680,360],\"threshold\":6}",
             parse_schema(R"({"type":"object","properties":{
               "from":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2,"description":"Start of the line, [x, y] in design pixels (origin top-left)."},
               "to":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2,"description":"End of the line, [x, y] in design pixels."},
               "threshold":{"type":"number","default":8,"exclusiveMinimum":0,"maximum":255,"description":"Smallest change (0..255) that counts as a step."},
               "window":{"type":"integer","default":2,"minimum":1,"maximum":32,"description":"A step is a change of at least threshold within this many samples."},
               "channel":{"type":"string","enum":["luminance","red","green","blue"],"default":"luminance","description":"What to measure: Rec. 709 luminance or one colour channel of the sRGB bytes."},
               "scale":{"type":"number","default":1,"minimum":0.25,"maximum":4,"description":"Render scale to sample at; higher finds finer gaps."}},
               "required":["from","to"]})"),
             true, "game"},
            [&engine, &I](const Json& a) {
                check_args_known(a, {"from", "to", "threshold", "window", "channel", "scale"}, "render.inspect");
                if (!I.renderer)
                    throw CommandError("unavailable", "No renderer: the engine runs with graphics=false.",
                                       "Screenshots need graphics (headless needs Mesa/EGL).");
                const Vec2 from = need_vec2(a, "from"), to = need_vec2(a, "to");
                const double threshold = a.value("threshold", 8.0);
                if (!(threshold > 0 && threshold <= 255))
                    throw CommandError("invalid_argument",
                                       "threshold " + std::to_string(threshold) + " is out of range.",
                                       "threshold is a change in levels, above 0 and at most 255. Try 6 to 12.");
                const int window = a.value("window", 2);
                if (window < 1 || window > 32)
                    throw CommandError("invalid_argument", "window must be between 1 and 32 samples.",
                                       "The default 2 finds jumps within two pixels.");
                const double scale = a.value("scale", 1.0);
                if (!(scale >= 0.25 && scale <= 4.0))
                    throw CommandError("invalid_argument", "scale " + std::to_string(scale) + " is out of range.",
                                       "scale must be between 0.25 and 4.");
                auto channel = parse_profile_channel(a.value("channel", std::string("luminance")));
                if (!channel.ok())
                    throw CommandError("invalid_argument", channel.error().message, channel.error().hint);
                const Vec2 view{float(I.renderer->target_width()), float(I.renderer->target_height())};
                for (const Vec2& p : {from, to})
                    if (!(p.x >= 0 && p.y >= 0 && p.x <= view.x && p.y <= view.y))
                        throw CommandError("invalid_argument",
                                           std::format("point [{}, {}] is outside the game view ({}x{} design pixels).",
                                                       p.x, p.y, int(view.x), int(view.y)),
                                           "Both ends must be inside the view, origin top-left.");
                const Vec2 a2{from.x * float(scale), from.y * float(scale)},
                    b2{to.x * float(scale), to.y * float(scale)};
                if (std::max(std::fabs(b2.x - a2.x), std::fabs(b2.y - a2.y)) + 1 > 4096)
                    throw CommandError("invalid_argument", "The line would have more than 4096 samples.",
                                       "Shorten the line or lower `scale`; inspect a stretch at a time.");
                Image img;
                std::string err;
                if (!engine.capture_scaled(img, scale, &err))
                    throw CommandError("unavailable", err, "Screenshots need graphics (headless needs Mesa/EGL).");
                std::vector<Vec2> points;
                const std::vector<float> values = profile_line(img, a2, b2, *channel, &points);
                const std::vector<ProfileStep> steps = find_steps(values, float(threshold), window);
                Json samples = Json::array();
                float lo = 255, hi = 0;
                for (float v : values) {
                    samples.push_back(int(std::lround(v)));
                    lo = std::min(lo, v);
                    hi = std::max(hi, v);
                }
                auto design = [&](Vec2 p) {
                    return Json::array(
                        {std::round(p.x / float(scale) * 100) / 100, std::round(p.y / float(scale) * 100) / 100});
                };
                Json stepList = Json::array();
                for (const ProfileStep& s : steps) {
                    // Samples read the pixel under their point, so the change starts with the sample after `index`: the middle of the
                    // points from there to the end of the jump is where the edge lies (an edge between pixels 109 and 110 is at 110).
                    const Vec2 mid = (points[std::size_t(s.index + 1)] + points[std::size_t(s.index + s.width)]) * 0.5f;
                    stepList.push_back(Json::object({{"index", s.index},
                                                     {"at", design(mid)},
                                                     {"width", s.width},
                                                     {"from", std::round(s.from * 10) / 10},
                                                     {"to", std::round(s.to * 10) / 10},
                                                     {"delta", std::round(s.delta * 10) / 10}}));
                }
                Json j = Json::object();
                j["from"] = Json::array({from.x, from.y});
                j["to"] = Json::array({to.x, to.y});
                j["channel"] = a.value("channel", std::string("luminance"));
                j["scale"] = scale;
                j["count"] = values.size();
                j["samples"] = samples;
                j["min"] = values.empty() ? 0.0 : std::round(lo * 10) / 10;
                j["max"] = values.empty() ? 0.0 : std::round(hi * 10) / 10;
                j["steps"] = stepList;
                j["stepCount"] = steps.size();
                j["frame"] = I.frame;
                return j;
            });

        I.commands.add(
            {"render.pick", "Which entities draw a design-space pixel of the picture, topmost first.",
             "Lists the 2D visuals (Sprite, Shape2D, Text, Tilemap, UI widgets) whose drawn box covers "
             "`position` (design pixels, origin top-left), topmost first: screen-space UI above the world, "
             "then the higher `layer`, then (world Sprites) the lower world y, then the one drawn later "
             "(component order Tilemap, Sprite, Shape2D, Text; then creation order). Each hit is {entity, "
             "name, component, layer, space: \"world\"|\"screen\"}. Use it to find which shape or sprite "
             "causes a visible artefact (a seam, a dark band) after game.screenshot {region, zoom} or "
             "render.inspect located it. The test is the oriented BOX of the visual (the same footprint as "
             "entity.bounds() and the editor's picking): a transparent corner of a sprite, the corners outside "
             "a circle and the parts of a gradient that fade out still count; an alpha-0 colour is skipped; "
             "inactive entities are skipped, and so are world visuals the camera at that pixel does not draw "
             "(Camera.showTags / hideTags). The world point is found through the primary camera; `world` in "
             "the result is that point. Example: render.pick {\"position\":[640,360]}" FA_COMMAND_DETAILS
             "`widget` is the widget a click there would reach, through the same path the mouse takes: a "
             "screen widget, else a world-space Interactable, and over a mesh that shows a render target "
             "(Camera.renderTarget) the Interactable of that page under the point, or null. `via` ({mesh, "
             "target}: the MeshRenderer entity and the target camera's) is present when the point is over such "
             "a mesh (`hits` still lists what the main camera draws there: the mesh, not the page behind it). "
             "Needs graphics (the camera is the renderer's).",
             parse_schema(R"({"type":"object","properties":{
               "position":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2,"description":"[x, y] in design pixels (origin top-left)."},
               "max":{"type":"integer","default":20,"minimum":1,"maximum":200,"description":"At most this many hits."}},
               "required":["position"]})"),
             true, "game"},
            [&engine, &I](const Json& a) {
                check_args_known(a, {"position", "max"}, "render.pick");
                (void)engine;
                if (!I.renderer || !I.renderer->initialized())
                    throw CommandError("unavailable",
                                       "render.pick needs the renderer's camera to turn the pixel into a world point.",
                                       "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
                const Vec2 p = need_vec2(a, "position");
                const int maxHits = std::clamp(a.value("max", 20), 1, 200);
                const Vec2 design{float(I.renderer->target_width()), float(I.renderer->target_height())};
                const Vec3 w3 = I.renderer->screen_to_world(p);
                const Vec2 world{w3.x, w3.y};
                const VisualMeasure measure = I.measure();
                struct Hit {
                    Entity e;
                    std::string component;
                    int layer;
                    bool screen;
                    float secondary;
                    int seq;
                };
                std::vector<Hit> hits;
                const CameraMask mask = CameraMask::of(
                    I.world, I.renderer->camera_at(p));  // world visuals this camera does not draw cannot be hit
                // Over a bar of the low-resolution picture (hud "native") the world is not there: only screen-space visuals can be hit.
                const bool overBar = !I.renderer->design_to_view(p).has_value();
                int entityIndex = 0;
                for (Entity e : I.world.entities()) {
                    ++entityIndex;
                    if (!I.world.active_in_hierarchy(e)) continue;
                    for (const VisualFootprint& part : visual_footprints(I.world, e, measure, true)) {
                        const bool screen = part.space == RenderSpace::Screen;
                        if (!screen && (overBar || !mask.draws(I.world, e))) continue;
                        if (!footprint_hit(I.world, e, part, design, screen ? p : world)) continue;
                        const std::string kind = part.component;
                        // A colour with no alpha draws nothing.
                        float alpha = 1;
                        if (kind == "Sprite") {
                            if (const Sprite* s = I.world.get<Sprite>(e)) alpha = s->color.a;
                        } else if (kind == "Shape2D") {
                            if (const Shape2D* s = I.world.get<Shape2D>(e))
                                alpha =
                                    s->gradient != ShapeGradient::None ? std::max(s->color.a, s->color2.a) : s->color.a;
                        } else if (kind == "Text") {
                            if (const Text* t = I.world.get<Text>(e)) alpha = t->color.a;
                        }
                        if (alpha <= 0) continue;
                        static const char* const kOrder[] = {"Tilemap", "Sprite", "Shape2D", "Text"};
                        int rank = 4;
                        for (int i = 0; i < 4; ++i)
                            if (kind == kOrder[i]) rank = i;
                        // The renderer sorts world Sprites by their world y (lower y on top); other visuals have no secondary key.
                        const float secondary =
                            !screen && kind == "Sprite" ? I.world.world_matrix(e).translation().y : 0.0f;
                        hits.push_back({e, kind, int(part.layer), screen, secondary, entityIndex * 8 + rank});
                    }
                }
                // Draw order ascending = bottom to top; the answer is topmost first.
                std::stable_sort(hits.begin(), hits.end(), [](const Hit& x, const Hit& y) {
                    if (x.screen != y.screen) return x.screen;
                    if (x.layer != y.layer) return x.layer > y.layer;
                    if (x.secondary != y.secondary) return x.secondary < y.secondary;
                    return x.seq > y.seq;
                });
                Json list = Json::array();
                for (const Hit& h : hits) {
                    if (int(list.size()) >= maxHits) break;
                    list.push_back(Json::object({{"entity", I.world.id_of(h.e)},
                                                 {"name", I.world.info(h.e).name},
                                                 {"component", h.component},
                                                 {"layer", h.layer},
                                                 {"space", h.screen ? "screen" : "world"}}));
                }
                Json j = Json::object();
                j["position"] = Json::array({p.x, p.y});
                j["world"] = Json::array({w3.x, w3.y});
                j["hits"] = list;
                j["hitCount"] = hits.size();
                if (hits.size() > list.size()) j["truncated"] = true;
                const Entity under = I.ui.widget_at(I.world, design, p, measure);
                j["widget"] = under != kNullEntity && I.world.alive(under) ? Json(I.world.id_of(under)) : Json();
                if (const std::optional<UiSurface> page = I.ui.page_at(p);
                    page && page->pin.mesh && I.world.alive(page->pin.mesh) &&
                    !(under != kNullEntity && ui_kind(I.world, under) != UiKind::None))
                    j["via"] = Json::object(
                        {{"mesh", I.world.id_of(page->pin.mesh)},
                         {"target",
                          page->camera && I.world.alive(page->camera) ? Json(I.world.id_of(page->camera)) : Json()}});
                j["frame"] = I.frame;
                return j;
            });
    }

    I.commands.add(
        {"render.frame_graph",
         "Where the last frame's time went, pass by pass: the frame graph with the CPU and GPU time of every pass.",
         "Returns the frame graph of the last frame the renderer drew and what each of its passes cost, so you can see "
         "which job and which pass makes a frame slow. Result: {source, backend, frame, profileFrames, graph, "
         "passTimes, jobTimes, gpu, postProcess}. "
         "`passTimes` has one {name, job, cpuMs, gpuMs} per pass that ran, in order (cpuMs: time to record the pass on "
         "the CPU; gpuMs: GPU time, or -1 when not measured: D3D11 and desktop OpenGL only, while the profiler is "
         "on); `jobTimes` adds them per job; `gpu` says whether GPU times exist and why not. Compare passes with "
         "each other, not the decimals. Draws a frame first when none is current. The GPU times need the profiler: "
         "with `profileFrames` (default 8, 0 to 60) this command switches it on for the call when it is off and the "
         "backend can time the GPU, draws the current state up to that many times until the GPU times arrive, and "
         "puts the profiler back; `profileFrames: 0` is the call that only reads: it neither switches the profiler "
         "on nor draws a frame again (gpuMs is then -1 unless a profile or the editor's Performance panel already "
         "runs). "
         "Example: render.frame_graph {\"profileFrames\":8}" FA_COMMAND_DETAILS
         "`frame` is the engine's frame counter (the same number as game.state's `frame`) when the graph was read: "
         "the graph itself is the one of the last frame drawn. `profileFrames` is how many frames this call drew "
         "with the profiler switched on to get the GPU times (0 when it did not need to: the profiler was already "
         "on, or profileFrames was 0, or the backend has no GPU timer; `gpu.reason` says which). "
         "`source` is \"frame\" (a normal frame) or \"capture\" (the last graph was the picture of one entity's "
         "subtree, "
         "not a frame of the game: the next frame shows the game's own). `backend` is the graphics backend (metal, "
         "d3d11, "
         "glcore, gles3, dummy). READ `graph` like this: a JOB is one picture the frame draws: `camera:<i>` (a camera "
         "of the "
         "frame, in depth order), `screen` (the screen-space items of a split frame), `view:<n>` (a CameraView's "
         "image), "
         "`target:<name>` (a Camera.renderTarget texture) or `capture`; a PASS is named `<job>/<pass>` (`game` draws "
         "the world, "
         "`light-buffer` the 2D lights, `shadow` the shadow map, `bloom-*` the glow, `hud-over-bloom`, `color-filter`, "
         "`flip`). "
         "graph.resources are the images the passes read and write: `imported` ones are owned by the renderer and "
         "persist "
         "(the game image, a view's image, the light buffer, the shadow map); `transient` ones exist only inside the "
         "frame "
         "(the bloom levels) and share a physical target when their lifetimes do not overlap (`aliasSlot`, listed in "
         "graph.aliasSlots; `firstUse` and `lastUse` are positions in `order`). graph.passes lists every declared pass "
         "with "
         "what it reads and writes; a pass is `culled` when nothing reads what it writes and it has no side effect, so "
         "it did "
         "not run (graph.culled names them) and it has no time. graph.order is the order the live passes ran. "
         "graph.cycleBreaks lists passes that ran before a pass they waited for because two render targets show each "
         "other: "
         "the one that went first shows the other's picture of the PREVIOUS frame (empty is normal). "
         "`passTimes` has one entry per pass that ran, in `order`: {name, job, cpuMs, gpuMs}. cpuMs is the wall-clock "
         "time the "
         "pass took to record its GPU commands on the CPU (a pass that is cheap here can still be slow on the GPU). "
         "gpuMs is "
         "the GPU time of that pass in a recent frame (timer queries are read a few frames late and never waited for), "
         "or "
         "-1 when it was not measured; the numbers jitter from frame to frame, so compare passes against each other "
         "rather "
         "than reading the decimals. `jobTimes` adds the passes of each job: {job, passes, cpuMs, gpuMs} (gpuMs is -1 "
         "when no "
         "pass of the job has one). `gpu` says whether GPU times exist: {supported, measuring, reason, "
         "maxTimedPasses}: "
         "they exist on Direct3D 11 (Windows) and desktop OpenGL (Linux), only while the profiler is on (this "
         "command's profileFrames, perf.profile, play.report's profile, the editor's Performance panel), and at most "
         "maxTimedPasses passes per frame are timed; "
         "`reason` "
         "says why there are none (Metal, GLES3 and WebGL2 have no timer queries here). `postProcess` is the "
         "post-processing alone: {passes: [{name, job, cpuMs, gpuMs}], cpuMs, gpuMs, gpuStatus, gpuReason, "
         "gpuPassesTimed, gpuPartial, note}, the "
         "passes named bloom-*, exposure-*, post and the other effect passes (prepass and sprite-coverage are not in "
         "it), with their summed times. `gpuMs` is null, `gpuStatus` \"unavailable\" and `gpuReason` the reason "
         "(the `gpu.reason` text, which says when the profiler is off, or that the frame has no post pass) when no GPU "
         "time exists, never 0. "
         "When only some passes came back with a time, `gpuMs` is their sum, `gpuPassesTimed` counts them and "
         "`gpuPartial` is true: "
         "a lower bound, not the whole cost. The effects "
         "folded into the single `post` pass (vignette, grain, grading, sharpen, outline...) are not timed one by "
         "one: `post` is their total, and no per-effect estimate is made. The same pass times are in "
         "the profiler's `zones`. Like game.render_stats it draws a frame first when none was drawn since the last "
         "change (a headless run draws on demand). Errors: `unavailable` without graphics, or when no frame could be "
         "drawn, and `invalid_argument` for a profileFrames that is not an integer from 0 to 60. Example: "
         "render.frame_graph {\"profileFrames\":8}",
         parse_schema(R"({"type":"object","properties":{
               "profileFrames":{"type":"integer","default":8,"minimum":0,"maximum":60,"description":"GPU times need the profiler: when it is off and the backend can time the GPU, switch it on for this call and draw the current state up to this many times, stopping as soon as GPU times arrive; then put it back. 0 = read what is there (gpuMs -1 unless the profiler is already on)."}}})"),
         true, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"profileFrames"}, "render.frame_graph");
            constexpr long long kMaxProfileFrames = 60;
            long long profileFrames = 8;
            if (a.is_object() && a.contains("profileFrames")) {
                const Json& v = a["profileFrames"];
                if (!v.is_number_integer() || v.get<long long>() < 0 || v.get<long long>() > kMaxProfileFrames)
                    throw CommandError("invalid_argument",
                                       "profileFrames: " + describe_json_value(v) + " is not an integer from 0 to 60.",
                                       "Use 0 to read what is there, or 8 (the default) to 60 frames to wait for the "
                                       "GPU times; the answers of the timer queries come a few frames late.");
                profileFrames = v.get<long long>();
            }
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no frame graph exists.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            engine.render_now();  // an on-demand run may not have drawn the current state yet
            // The GPU timers only run while the profiler is on and answer a few frames late: switch it on for this call
            // (an already running profiler is left alone and not fed extra frames) and put it back when the call ends.
            struct ProfilerRestore {
                bool on = false;
                ~ProfilerRestore() {
                    if (on) Profiler::get().set_enabled(false);
                }
            } restore;
            int drawn = 0;
            if (profileFrames > 0 && !Profiler::on() && I.renderer->gpu_timing_supported()) {
                Profiler::get().set_enabled(true);
                restore.on = true;
                auto has_gpu = [&] {
                    for (const RenderStats::PassTime& p : I.renderer->stats().passes)
                        if (p.gpuMs >= 0.0) return true;
                    return false;
                };
                while (drawn < profileFrames) {
                    engine.redraw(1);
                    ++drawn;
                    if (has_gpu()) break;
                }
            }
            Json j = I.renderer->frame_graph_report();  // before the profiler goes back: it says "measuring" while on
            if (j.is_null())
                throw CommandError("unavailable", "No frame has been drawn yet, so there is no frame graph to show.",
                                   "Load a scene and step at least one frame (game.step), or take a game.screenshot, "
                                   "then call render.frame_graph again.");
            j["frame"] = I.frame;
            j["profileFrames"] = drawn;
            return j;
        });

    I.commands.add(
        {"render.probes",
         "The reflection probes the renderer keeps: the atlas, each probe's tile, state and last capture.",
         "Reads the state of the reflection probes (ReflectionProbe components, "
         "docs/design/ARCHITECTURE_PROBES.md) after drawing a frame "
         "when none is current. Result: {atlas: {size, format (\"RGBA16F\" or \"RGBA8\"), tiles, "
         "usedTexels, reservedTexels, "
         "capacityTexels, created}, sky: {state, tile, writtenFrame}, faceBudget, frame, passes, overLimit, "
         "probes: [{entity, mode, "
         "update, state, message?, resolution, importance, tile: {x, y, resolution} or null, captures, "
         "lastFrame, facesDone | bakedMap, "
         "hash?}]}. `state` is \"ready\", \"pending\", \"capturing\", \"noRoom\", \"noBake\" or \"failed\". "
         "The lit meshes sample the atlas (the sky is its entry 0, `sky`). The result is "
         "{probes: [], atlas: null} while no ReflectionProbe has been drawn. With `entity` (a mesh), the result also "
         "has `mesh: {probes: [{entity, share}], sky}`: which probes that mesh reflected in the last frame and "
         "how much of its reflection each holds (0..1, steps of 1/32; the probes and the sky add up to 1). "
         "Errors: `unavailable` without graphics; `invalid_argument` for an `entity` that is not a string or has no "
         "MeshRenderer. "
         "Example: render.probes {} or render.probes {\"entity\": \"sphere\"}. What each state means: "
         "docs/rendering/RENDERING_PROBES.md, the render.probes item." FA_COMMAND_DETAILS
         "The first ask for a mesh draws one more frame (the renderer keeps the picks of that one mesh only): the "
         "debug-draw lines queued since the last draw are consumed and a time-sliced capture moves on by a frame. "
         "An ask without `entity` ends that watch.\n\n"
         "`state`: \"ready\"; \"pending\" (waiting for its first capture); \"capturing\" (facesDone of 6 faces drawn); "
         "\"noRoom\" (the atlas has no tile for it: `message` says why); \"noBake\" (a baked probe with no readable "
         "bakedMap: run probe.bake); \"failed\" (retried after 30 frames). `overLimit` counts the active probes beyond "
         "the 256 the renderer keeps (those with the smallest importance): they have no entry in `probes`. A capture "
         "is "
         "asked again with render.probe_refresh. `lastFrame` counts the frames that had probes. A mesh no probe "
         "reaches "
         "reflects the sky. "
         "The atlas of the realtime and baked probes is one image 1024 texels wide (1024 x 1024, 8 MB as RGBA16F, "
         "unless "
         "a RealtimeGI makes it taller); "
         "`usedTexels` is what the tiles cover and "
         "`reservedTexels` what their shelves hold, so a large gap means fragmentation by resolution.",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"A mesh entity (id or name): the result also says which probes it reflects."}}})"),
         true, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"entity"}, "render.probes");
            const bool one = a.is_object() && a.contains("entity") && !a["entity"].is_null();
            if (one && !a["entity"].is_string())
                throw CommandError(
                    "invalid_argument",
                    std::string("render.probes: `entity` is a string (the mesh's id or name), got ") +
                        a["entity"].type_name() + ".",
                    "Pass \"entity\": \"sphere\", or leave `entity` out. scene.list_entities shows the ids.");
            const Entity named = one ? need_entity(I.world, a, "entity") : kNullEntity;
            if (one && !I.world.get<MeshRenderer>(named))
                throw CommandError("invalid_argument",
                                   "/entity: '" + I.world.id_of(named) + "' has no MeshRenderer component.",
                                   "Name the entity that draws the mesh whose reflections you want to see.");
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no probes are captured.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            // The renderer keeps the picks of one mesh only (the one asked about); the first ask for a mesh draws a frame that keeps them.
            if (!I.renderer->probe_watch_mesh(named) && one)  // no `entity`: the watch of an earlier ask ends
                engine.redraw(1);
            else
                engine.render_now();
            Json j = I.renderer->probe_report();
            if (j.empty()) j = Json::object({{"probes", Json::array()}, {"atlas", Json()}});
            if (one) j["mesh"] = I.renderer->probe_mesh_report(named);
            return j;
        });

    I.commands.add(
        {"render.gi_grid",
         "The realtime GI's probe grids: probe count, update progress, memory and the probes that are inside geometry.",
         "Reads the state of the RealtimeGI grids after drawing a frame when none is current. Result: {frame, "
         "captures, capturesPerFrame (last 64 frames), probeLimit, atlas: {width, height, format, bytes, "
         "blocksUsed}, grids: [{entity, state, message?, probes, dimensions, spacing, origin, resolution, "
         "probesPerFrame, captured, progress (0..1), cycles, framesPerCycle, bytes, notCaptured, invalidProbes, "
         "invalid: [{index, position}] (up to 64)}]}. `state` is \"updating\" (probes not captured yet), \"ready\", "
         "\"invalid\" (`message` names the field and the fix), \"noRoom\" (more than `probeLimit` probes), "
         "\"failed\" (a capture could not be made: it is retried after 30 frames, and `state` and `message` stay "
         "until the next capture succeeds) or \"unsupported\" (no RGBA16F blending). `invalidProbes` counts "
         "the probes inside a mesh (back faces hit beyond `backfaceTolerance`), found by one atlas readback: call "
         "this to look, not every frame. `meshesRead` is true when the lit meshes read the grid (it is ready and the "
         "renderer supports it). {grids: [], atlas: null} "
         "while no RealtimeGI was drawn. Errors: `unavailable` without graphics. Example: render.gi_grid {} "
         "See docs/rendering/RENDERING_LIGHT_PROBES.md, \"Realtime global illumination\"." FA_COMMAND_DETAILS
         "Other result fields: passes, probesPerFrameLimit, capturesLastFrame, firstBlock, rtUpdates, "
         "rtProbesPerFrameLimit; per grid updatedBy, raysPerProbe, rtProbesPerFrame, rtUpdatesLastFrame. "
         "`updatedBy` is \"rays\" when the frame traced rays for the grid (render.rayTracing.gi \"probes\" on a "
         "device that traces), else \"captures\" (`framesPerCycle` follows it). A grid costs `probes` x "
         "10 x 11 texels x 8 bytes of the probe atlas (1760 bytes for two probes) and `probesPerFrame` x 6 faces "
         "of `resolution` x `resolution` texels a frame; the atlas grows by 132 rows (about 1 MB) while any "
         "RealtimeGI exists. `ready` means every probe was captured once; the others are refreshed in turn, "
         "`framesPerCycle` frames for all.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {}, "render.gi_grid");
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no GI probes are captured.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            engine.render_now();
            Json j = I.renderer->gi_report();
            if (j.empty()) return Json::object({{"grids", Json::array()}, {"atlas", Json()}});
            return j;
        });

    I.commands.add(
        {"render.gi2d_field",
         "The 2D global illumination field of the last frame: its size, texel size and world rectangle, what fills "
         "it and its cascades; optionally the images as PNGs.",
         "Draws a frame when none is current and reports the field that a GlobalIllumination2D makes for each 2D "
         "camera job "
         "(docs/design/ARCHITECTURE_RENDERING_GI2D.md, \"2D GI field: what P3b reads\"): an emission image, an "
         "occluder/albedo "
         "image (alpha = occupancy) and a jump-flooding distance field, RGBA16F, covering the view plus `range` on "
         "every "
         "side at `resolutionScale`, and the radiance cascades that turn it into the irradiance the lit 2D visuals "
         "receive (docs/rendering/RENDERING_2D_GI.md). With `save` it also writes the images as PNGs. Errors: "
         "`unavailable` "
         "without graphics. Example: render.gi2d_field {\"save\": \".factoria/tmp/gi\"}. See "
         "docs/design/ARCHITECTURE_RENDERING_GI2D.md, \"2D GI field: what P3b reads\"." FA_COMMAND_DETAILS
         "Result: {enabled, supported, message? (why not supported: the backend and "
         "render.supports \"2dGlobalIllumination\"), fieldLimit, maxSize, format, settings: {quality, intensity, "
         "bounce, range, "
         "resolutionScale}, bytes, fields: [{slot, job, ready, width, height, texelSize, worldRect: {x, y, width, "
         "height}, capped, "
         "bytes, passes, cascades: {cascades, probeSpacing, raysPerProbe, steps, reachTexels, irradianceWidth, "
         "irradianceHeight, primed}, emitters: {sprites, tiles, lights}, occluders: {solidTiles, boxes, polygons, "
         "spriteAlpha, "
         "skipped}, "
         "dropped}]}. `fields` is empty without an enabled GlobalIllumination2D, on a 3D camera, or where the GPU has "
         "no "
         "RGBA16F render targets (then `supported` is false and `message` says what to do). With `save` (a path "
         "without "
         "extension) the images of the field of `job` (default: the first) are written as <save>-emission.png, "
         "<save>-occluders.png and <save>-distance.png and, once a frame of cascades has run, <save>-irradiance.png "
         "(one pixel a probe of cascade 0, rgb the light that reaches the probe, alpha 1 where the probe is free and 0 "
         "inside an occluder or an emitter); row 0 of a file is the largest world y; they are listed in `files`; "
         "a "
         "failure is in `error`. `cascades.primed` is true when the last frame had no history of the bounce and ran "
         "the priming chain (the first frame, a new size, a camera that moved by more than the field). Errors: "
         "`unavailable` without graphics; `invalid_argument` for a `save` or `job` that "
         "is "
         "not a string, and for a `save` that ends in .png or in a folder separator (it is a prefix: the command adds "
         "the names).\n"
         "The distance image holds the nearest occluder texel's coordinates in r and g (exact), the distance to it in "
         "field texels in b (a half float: about 3 significant digits) and 1 in a where an occluder exists (b is 65504 "
         "and "
         "a is 0 for a field without occluders; a texel with a = 0 holds -1 in r and g). The `save` PNG of the "
         "distance is grey: black at an occluder, white "
         "at "
         "the farthest distance of the field (white everywhere without occluders). `save` reads the GPU back: look, do "
         "not "
         "call it every frame. `save` needs the writeProject capability.",
         parse_schema(R"({"type":"object","properties":{
               "save":{"type":"string","x-fa-path":"write","description":"Path prefix without extension (inside the project; absolute paths need writeAnywhere): the images are written as <save>-emission.png, <save>-occluders.png, <save>-distance.png and <save>-irradiance.png (never end it in .png or in a folder separator). Omitted: nothing is written."},
               "job":{"type":"string","description":"The camera job whose field `save` writes (the \"job\" of fields[], e.g. \"camera:0\"). Default: the first field that is ready."}}})"),
         false, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"save", "job"}, "render.gi2d_field");
            for (const char* key : {"save", "job"})
                if (a.is_object() && a.contains(key) && !a[key].is_null() && !a[key].is_string())
                    throw CommandError("invalid_argument",
                                       std::string("render.gi2d_field: `") + key + "` is a string, got " +
                                           a[key].type_name() + ".",
                                       std::string("Pass \"") + key + "\": \"...\" or leave it out.");
            // The path is judged first: a bad one is refused whether or not there is a renderer.
            std::string save = a.is_object() && a.contains("save") && a["save"].is_string()
                                   ? a["save"].get<std::string>()
                                   : std::string();
            if (!save.empty()) {
                // `save` is a prefix: the command adds "-emission.png" and the rest. A file name or a folder would give "x.png-emission.png"
                // or "dir/-emission.png", which is never what the caller meant.
                std::string lower = save;
                std::transform(lower.begin(), lower.end(), lower.begin(),
                               [](unsigned char c) { return char(std::tolower(c)); });
                const bool png = lower.size() >= 4 && lower.compare(lower.size() - 4, 4, ".png") == 0;
                const bool folder = save.back() == '/' || save.back() == '\\';
                if (png || folder)
                    throw CommandError(
                        "invalid_argument",
                        std::string("render.gi2d_field: `save` is a path PREFIX without extension, but it is \"") +
                            save + (png ? "\" (a .png file name)." : "\" (it ends in a folder separator)."),
                        std::string(
                            "The command writes <save>-emission.png, <save>-occluders.png, <save>-distance.png and "
                            "<save>-irradiance.png: pass \"") +
                            (png ? save.substr(0, save.size() - 4) : save + "gi") + "\".");
                save = resolve_caller_write_path(save, "render.gi2d_field");
            }
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no 2D GI field is drawn.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            const std::string job = a.is_object() && a.contains("job") && a["job"].is_string()
                                        ? a["job"].get<std::string>()
                                        : std::string();
            engine.render_now();
            return I.renderer->gi2d_field(save, job);
        });

    I.commands.add(
        {"render.occlusion",
         "The occlusion culling of the last frame (CPU Occluders and the GPU depth pyramid): Occluders rasterised, "
         "meshes "
         "tested and hidden; optionally the depth picture as a PNG.",
         "Draws a frame when none is current and reports what the CPU occlusion culling did for the last camera that "
         "had "
         "an enabled Occluder (docs/BIG_WORLDS_LOD.md, \"Occlusion\"), and in `gpu` what the depth pyramid did "
         "(SceneSettings.occlusionMode \"gpu\" or \"auto\" on a backend with compute shaders): the size of its depth "
         "buffer, the Occluders and "
         "triangles rasterised, the meshes tested against it and the ones it proved hidden (they are in "
         "renderStats.meshesOccluded too). With `save` it also writes the depth buffer as a grey PNG (black = no "
         "occluder, the nearer an occluder the brighter) so you can see what hides what; render.debug_view "
         "{\"view\":\"occlusion\"} draws the boxes over the game picture. Errors: `unavailable` without graphics; "
         "`invalid_argument` for a `save` that is not a string or does not end in .png. Example: render.occlusion "
         "{\"save\": \".factoria/tmp/occlusion.png\"}" FA_COMMAND_DETAILS
         "Result: {supported, debugView, active, limits: {width, trianglesPerOccluder, trianglesPerCamera}, camera, "
         "width, "
         "height, occluders, triangles, coveredCells, tests, hidden, file?, error?, gpu: {mode, supported, why?, "
         "active, "
         "limits, camera?, cameras?, usableCameras?, width?, height?, levels?, coveredCells?, ageFrames?, tests?, "
         "hidden?, "
         "testResults?: {hidden, visible, noPyramid, cut, behindNear, outsideView, tooMuchMotion, noOccluder}, "
         "drewEverythingBecause?, reducePasses?, level?, file?, error?, message?}}. `active` is false when no camera "
         "of the last frame had an enabled Occluder (then only `message`, `limits` and `gpu` follow). In `gpu`, "
         "`ageFrames` is how old the depth picture was (1 is the frame before) and `testResults` counts the meshes "
         "tested by "
         "why they were or were not culled. With `save` and no Occluder buffer, the file is the pyramid's `level` "
         "(0 = 256 cells across). `width` x `height` "
         "is the buffer without its one-cell guard ring (256 across; 256 / aspect down). `save` needs the writeProject "
         "capability.",
         parse_schema(R"({"type":"object","properties":{
               "save":{"type":"string","x-fa-path":"write","description":"A .png path (inside the project; absolute paths need writeAnywhere) for the depth buffer as a grey picture. Omitted: nothing is written."},
               "level":{"type":"integer","minimum":0,"maximum":16,"description":"Which mip of the GPU depth pyramid `save` writes when no Occluder buffer exists (0 = the finest, 256 cells across; each level halves it). Default 0."}}})"),
         false, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"save", "level"}, "render.occlusion");
            int level = 0;
            if (a.is_object() && a.contains("level") && !a["level"].is_null()) {
                if (!a["level"].is_number_integer() || a["level"].get<long long>() < 0 ||
                    a["level"].get<long long>() > 16)
                    throw CommandError(
                        "invalid_argument", "render.occlusion: `level` is a whole number from 0 to 16.",
                        "Pass \"level\": 0 for the finest level of the depth pyramid, 2 for 64 cells across.");
                level = int(a["level"].get<long long>());
            }
            std::string save;
            if (a.is_object() && a.contains("save") && !a["save"].is_null()) {
                if (!a["save"].is_string())
                    throw CommandError("invalid_argument",
                                       std::string("render.occlusion: `save` is a path, got ") + a["save"].type_name() +
                                           ".",
                                       "Pass \"save\": \".factoria/tmp/occlusion.png\" or leave it out.");
                save = a["save"].get<std::string>();
                std::string lower = save;
                std::transform(lower.begin(), lower.end(), lower.begin(),
                               [](unsigned char c) { return char(std::tolower(c)); });
                if (lower.size() < 4 || lower.compare(lower.size() - 4, 4, ".png") != 0)
                    throw CommandError("invalid_argument",
                                       "render.occlusion: `save` is \"" + save + "\", which is not a .png file name.",
                                       "Pass a path that ends in .png, e.g. \".factoria/tmp/occlusion.png\".");
                save = resolve_caller_write_path(save, "render.occlusion");
            }
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no occlusion culling is done.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            engine.render_now();
            return I.renderer->occlusion_report(save, level);
        });

    I.commands.add(
        {"render.probe_refresh",
         "Capture a realtime reflection probe again (or every realtime probe) as soon as the frame budget allows.",
         "Queues one more capture of the ReflectionProbe `entity` (or of every realtime probe when `entity` is left "
         "out): "
         "the one that an `onDemand` probe waits for, and a way to refresh a `timeSliced` or `everyFrame` probe after "
         "the "
         "scene around it changed. The capture is made in the next frames, a few cube faces each "
         "(render.probes shows `facesDone` and `captures`; the faces per frame are the renderer's budget, 2 by "
         "default), "
         "so draw a few frames before reading it. Result: {refreshed: [entity ids], skipped: [{entity, reason}]}. "
         "Without `entity`, a probe that has no tile yet is listed in `skipped` with the reason; with `entity` it is "
         "an "
         "error. Example: render.probe_refresh {\"entity\": \"lobby\"}" FA_COMMAND_DETAILS
         "Errors: `invalid_arguments` for an `entity` that is not a string; `not_found` for an `entity` that does not "
         "exist; `invalid_argument` when the named entity has no ReflectionProbe or is a baked one; "
         "`unavailable` without graphics (graphics=false) or when the named probe has no tile in the atlas. The same "
         "is "
         "Renderer::probe_refresh in C++.",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"The probe's entity (id or name). Default: every realtime probe."}}})"),
         false, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"entity"}, "render.probe_refresh");
            const bool one = a.is_object() && a.contains("entity") && !a["entity"].is_null();
            if (one && !a["entity"].is_string())
                throw CommandError(
                    "invalid_arguments",
                    std::string("render.probe_refresh: `entity` is a string (the probe's id or name), got ") +
                        a["entity"].type_name() + ".",
                    "Pass the probe as \"entity\": \"lobby\", or leave `entity` out to refresh every "
                    "realtime probe. scene.list_entities shows the ids.");
            const Entity named = one ? need_entity(I.world, a, "entity") : kNullEntity;
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no probes are captured.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            std::vector<Entity> targets;
            if (one) {
                const std::string name = I.world.id_of(named);
                const ReflectionProbe* rp = I.world.get<ReflectionProbe>(named);
                if (!rp)
                    throw CommandError("invalid_argument", "/entity: '" + name + "' has no ReflectionProbe component.",
                                       "Add one first: scene.set_component {\"id\":\"" + name +
                                           "\",\"component\":\"ReflectionProbe\"}.");
                if (rp->mode != ProbeMode::Realtime)
                    throw CommandError("invalid_argument",
                                       "/entity: '" + name + "' is a baked probe: nothing is captured at run time.",
                                       "Bake it again with probe.bake, or set ReflectionProbe.mode to realtime.");
                targets.push_back(named);
            } else {
                I.world.each<ReflectionProbe>([&](Entity e, ReflectionProbe& rp) {
                    if (rp.mode == ProbeMode::Realtime) targets.push_back(e);
                });
            }
            engine.render_now();  // a probe added since the last frame is known to the renderer now
            Json refreshed = Json::array(), skipped = Json::array();
            for (Entity e : targets) {
                const std::string name = I.world.id_of(e);
                if (I.renderer->probe_refresh(e)) {
                    refreshed.push_back(name);
                } else if (one) {
                    throw CommandError(
                        "unavailable",
                        "The probe '" + name + "' has no tile in the atlas, so there is nothing to refresh.",
                        "render.probes says why (noRoom: the atlas is full of probes that matter more; failed: "
                        "see its message). An inactive entity is not captured.");
                } else {
                    skipped.push_back(Json::object(
                        {{"entity", name},
                         {"reason", "no tile in the atlas (inactive, noRoom or failed: render.probes says which)"}}));
                }
            }
            return Json::object({{"refreshed", refreshed}, {"skipped", skipped}});
        });

    I.commands.add(
        {"render.supports",
         "What this renderer can do on this graphics backend and GPU: float targets, linear colour, HDR output, post "
         "effects.",
         "Answers from the renderer's table per backend (GL, GLES3, WebGL2, D3D11, Metal, headless) and from what the "
         "GPU reports, so a game or a tool can ask before it relies on a feature. Without `feature`: {backend, "
         "backendLabel, features: [{name, kind, supported, status, doc, backends}]}; with `feature`: {feature, "
         "backend, "
         "supported, status}. A feature the renderer does not draw is false with the status \"planned (<milestone>)\" "
         "(the lighting of M73 is, until each part lands): this command never claims what is not drawn. Example: "
         "render.supports "
         "{\"feature\":\"floatTargets\"}" FA_COMMAND_DETAILS
         "`kind` is capability (a fact of the GPU: floatTargets, r11g11b10, sampledDepth, computeShaders, "
         "float32Targets, singlePassStereo), engine "
         "(linearColor, hdrOutput, and the lighting rows of M73: clusteredLights, areaLights, lightCookies, "
         "lightFunctions, iesProfiles, "
         "cascadedShadows, pointShadows, spotShadows, contactShadows, environmentMap, reflectionProbes, physicalSky, "
         "lightmaps, lightProbes, volumetricFog, decals, subsurface, realtimeGI, clearCoat, sheen, anisotropy, "
         "transmission, and the 2D rows of M74: 2dSoftShadows, 2dShadowCasters, 2dEmission, 2dLightLayers, "
         "2dLightCookies, 2dRimLight, 2dGeneratedNormals, 2dGlobalIllumination, 2dWater, spriteSceneColor, and the "
         "big-world rows of M75: lodCrossFade, hlod, "
         "impostors, occlusionCpu, occlusionPortals, occlusionGpu, terrain, foliage, the retro 3D row of M80 "
         "(retro3d), and the upscaling rows of M76, "
         "drawn: motionVectors, spatialUpscaler, lowRes, temporalUpscaler, dynamicResolution, metalfx (Metal only: the "
         "reason "
         "says when this OS or GPU lacks it), and the vendor upscalers of M78: dlss, xess, fsr (the reason says what "
         "is missing: the GPU, the backend, or the SDK to install with `factoria setup`), and the display screens of "
         "M80.3: screen.crt, screen.lcd, screen.composite, screen.vhs, screen.text (render.screen); "
         "temporalAA is the effect row of the same name, and xr, the headsets of xr.info, planned until the engine "
         "draws "
         "into one) or effect "
         "(one per PostProcess effect: ssao, ssgi, ssr, fog, sunShafts, underwater, exposure, "
         "depthOfField, motionBlur, radialBlur, lensDistortion, chromaticAberration, bloom, tonemap, colorGrading, "
         "vignette, sharpen, outline, pixelate, posterize, filmGrain, palette, colorFilter, temporalAA); "
         "`backends` says on which backends "
         "the feature can ever run. `status` is \"supported\", \"planned (<milestone>)\" for an engine feature or "
         "effect the "
         "renderer does not draw (the M73 lighting rows until their step lands; clusteredLights, areaLights, "
         "lightCookies, lightFunctions, iesProfiles, lightmaps, lightProbes, reflectionProbes, volumetricFog, "
         "subsurface and "
         "transmission are drawn), or one "
         "sentence that names the backend or the missing "
         "GPU capability. "
         "hdrOutput "
         "is true when the display the window showed its last frame on can show HDR in an encoding the renderer writes "
         "(EDR on Metal, scRGB or HDR10 on D3D11), whatever the scene asks; its status otherwise says why (the "
         "display or the OS setting); render.output says what the window shows. The headless dummy backend (no "
         "GPU) answers false to everything; a headless run with Mesa/EGL is a GL or GLES3 "
         "backend like any other. Errors: `invalid_argument` for a `feature` that is not in the list (with a "
         "did-you-mean); `unavailable` without graphics (graphics=false). The same answer is Renderer::supports(name) "
         "in C++. The whole list also has `limits` {maxTextureSize, maxArrayLayers, maxArrayTextureSize}: the sizes "
         "this "
         "GPU reports (the Terrain's heightmap, layers, splat maps and holes must fit them).",
         parse_schema(R"({"type":"object","properties":{
               "feature":{"type":"string","description":"One feature name (floatTargets, r11g11b10, sampledDepth, computeShaders, float32Targets, singlePassStereo, linearColor, hdrOutput, a lighting feature of M73 such as cascadedShadows, or a post effect such as bloom or ssao). Omitted: every feature."}}})"),
         true, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"feature"}, "render.supports");
            std::string feature;
            const bool one = a.is_object() && a.contains("feature");
            if (one) {
                if (!a["feature"].is_string())
                    throw CommandError(
                        "invalid_argument", "feature: " + describe_json_value(a["feature"]) + " is not a string.",
                        "Pass one feature name, e.g. \"floatTargets\" or \"bloom\"; leave it out for the whole list.");
                feature = a["feature"].get<std::string>();
                const std::vector<std::string> names = Renderer::feature_names();
                if (std::find(names.begin(), names.end(), feature) == names.end())
                    throw CommandError("invalid_argument",
                                       "feature: unknown feature '" + feature + "'. " + did_you_mean(feature, names),
                                       "Leave `feature` out to list every name with its status.");
            }
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so there is no GPU to ask.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            Json report = I.renderer->supports_report();
            if (!one) return report;
            for (const Json& f : report["features"])
                if (f["name"] == feature)
                    return Json::object({{"feature", feature},
                                         {"backend", report["backend"]},
                                         {"supported", f["supported"]},
                                         {"status", f["status"]}});
            throw CommandError("unavailable", "The renderer reported no feature '" + feature + "'.");
        });

    I.commands.add(
        {"render.material_cost",
         "What the material of a mesh entity costs the renderer: its extra passes, its phase and the features that "
         "only add "
         "shader work.",
         "The one list the Inspector's cost view shows: for the MeshRenderer of entity `id` it says which features are "
         "on and "
         "what each adds to the frame. Returns {id, extraPasses, phase, summary, features: [{name, field, active, "
         "cost, "
         "extraPasses, note}]}. `phase` is \"opaque\" or \"blended\" (blended meshes are drawn after the opaque ones, "
         "far to "
         "near, without writing depth; a transmissive mesh is one of them). `cost` of a feature is \"extraPass\" "
         "(transmission copies the opaque picture once per camera that sees such a mesh: a pass for each reduced half, "
         "one "
         "that writes the atlas and the second half of the main pass; a full-shader material draws the mesh once per "
         "pass), "
         "\"phase\" (blended: no pass, a different place in the frame) or \"shader\" (clear coat, sheen, anisotropy: "
         "more work "
         "per pixel, no pass). `extraPasses` counts the passes of an active feature (0 when it is off), and the "
         "top-level "
         "one adds them up; the pass count of transmission follows the size of the picture (a small one has fewer "
         "halves). "
         "The decision is the renderer's own (a MeshRenderer field replaces the model's, a full-shader material gets "
         "no "
         "layers and no transmission). Example: render.material_cost {\"id\":\"window\"}" FA_COMMAND_DETAILS
         "Errors: `not_found` for an `id` that is not in the scene, `invalid_argument` when the entity has no "
         "MeshRenderer, "
         "`unavailable` without graphics (graphics=false). It loads the entity's mesh and material when they are not "
         "loaded "
         "yet. The same answer is Renderer::material_cost in C++.",
         parse_schema(R"({"type":"object","properties":{
               "id":{"type":"string","description":"The id of an entity with a MeshRenderer."}},"required":["id"]})"),
         true, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"id"}, "render.material_cost");
            if (!a.is_object() || !a.contains("id") || !a["id"].is_string())
                throw CommandError(
                    "invalid_argument",
                    "id: " +
                        (a.is_object() && a.contains("id") ? describe_json_value(a["id"]) : std::string("missing")) +
                        " is not an entity id string.",
                    "Pass the id of an entity with a MeshRenderer, e.g. {\"id\":\"window\"}.");
            const std::string id = a["id"].get<std::string>();
            const Entity e = I.world.find_by_id(id);
            if (e == kNullEntity)
                throw CommandError(
                    "not_found", "id: no entity '" + id + "' in the scene.",
                    "List the entities with scene.list_entities, or pass the id of the entity you mean.");
            const MeshRenderer* mr = I.world.get<MeshRenderer>(e);
            if (!mr)
                throw CommandError("invalid_argument", "id: entity '" + id + "' has no MeshRenderer.",
                                   "Add one with scene.add_component, or pass the id of a mesh entity.");
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no frame is drawn to cost.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            Json report = I.renderer->material_cost(*mr);
            report["id"] = id;
            return report;
        });

    I.commands.add(
        {"render.light_probes", "The baked light probes of the scene and the light a MeshRenderer receives from them.",
         "Light probes (M73.4d) are the LightProbeGroup components baked by lightmap.bake into the .probes file of the "
         "scene's lightmap manifest "
         "(SceneSettings.lightmaps): a mesh without a lightmap (a moving object, lightmapScale 0, a skinned mesh) "
         "receives their spherical "
         "harmonics in place of the sky's ambient, interpolated at the centre of its bounds (or at "
         "MeshRenderer.probeAnchor). Without `entity`: "
         "{lightmaps, baked, probes, invalid, groups: [{id, kind: \"grid\" | \"points\", count, invalid, stale}], "
         "unbaked: [ids]}; `invalid` "
         "probes sit inside geometry and are "
         "skipped. ProbeVolume components add `volumes` and `unbakedVolumes`. With "
         "`entity` (a MeshRenderer): also {entity: {id, name, source: \"probes\" | \"lightmap\" | "
         "\"sky\" | \"none\", position, "
         "coverage (0..1: how much of the light comes from the probes, the rest from the sky), probesUsed, sh (nine "
         "[r, g, b] coefficients), "
         "ambient: {up, down, east, west, north, south} (the diffuse light a surface facing that way gets), note}}; "
         "`sky` means no probe reaches "
         "it. Floats are rounded to 3 digits. Needs graphics. Example: render.light_probes "
         "{\"entity\":\"Player\"}" FA_COMMAND_DETAILS
         "`volumes` is [{id, bricks, probes, invalid, moved, levels: [{spacing, bricks}], hours, bytes (in the "
         ".probes file), enabled (its component is there and on), stale}] and `unbakedVolumes` lists ids; `baked` is "
         "true for volumes too, and `probes` counts those of the groups only. "
         "A group is `stale` when its LightProbeGroup was edited (moved, resized, other spacing or points) since the "
         "bake; `unbaked` lists the scene's groups the baked file does not hold (added or edited since): bake again "
         "for both. Both are left out when the scene has no baked probes. A volume is `stale` when its fields or the "
         "static geometry of the scene changed since the bake (lights and sky are not compared). "
         "`realtimeVolumes` lists the volumes captured while the game runs, `pool` ({blocks, used, wanted, bytes}) "
         "is what the volumes hold on the GPU, and `advice` ([{entity, message, hint}]) says what the lights, volumes "
         "and RealtimeGI of the scene are set up to do and cannot (project.validate warns the same). With a "
         "ProbeVolume it draws a frame first when none is current, and `captures` ({settled, blocks, waiting, "
         "unsettled, done}) says how far the realtime ones are: a test steps and reads it until `settled` before "
         "it compares a picture. "
         "Errors: `invalid_argument` for an `entity` that is not a string; `not_found` for an entity that does not "
         "exist; `unavailable` "
         "without graphics (graphics=false). The same is Renderer::light_probes_report in C++.",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"The MeshRenderer entity (id or name) whose received light to report. Default: only the scene's probes."}}})"),
         true, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"entity"}, "render.light_probes");
            const bool one = a.is_object() && a.contains("entity") && !a["entity"].is_null();
            if (one && !a["entity"].is_string())
                throw CommandError(
                    "invalid_argument",
                    std::string("render.light_probes: `entity` is a string (the entity's id or name), got ") +
                        a["entity"].type_name() + ".",
                    "Pass \"entity\": \"Player\", or leave `entity` out. scene.list_entities shows the ids.");
            const Entity e = one ? need_entity(I.world, a, "entity") : kNullEntity;
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no probe is read.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            if (I.world.count<ProbeVolumeComponent>() > 0) engine.render_now();
            return I.renderer->light_probes_report(I.world, e);
        });

    I.commands.add(
        {"render.upscaler",
         "Reads or changes the upscaler setting: how a picture drawn at a lower resolution reaches the screen.",
         "The engine-wide upscaler of M76 (docs/UPSCALING.md): `mode` (stretch, spatial, temporal, metalfx, dlss, "
         "xess, fsr, auto), "
         "`quality` (native, quality, balanced, performance, ultraPerformance), `sharpness` (0 to 1) and "
         "`rayReconstruction` (true draws mode \"dlss\" with DLSS Ray Reconstruction where this machine can, an opt-in "
         "preview: render.supports \"dlssRayReconstruction\" says why not and the frame draws with Super Resolution "
         "then; the plugin loads when the game starts, so a project turns it on in factoria.json and restarts). With "
         "no "
         "argument it returns the setting; with any of the four it changes those and keeps the rest. Returns "
         "{mode, quality, sharpness, rayReconstruction, effectiveMode, scale, changed}: effectiveMode is the mode the "
         "renderer really "
         "draws with and scale the share of the output's width and height the quality draws. Example: render.upscaler "
         "{\"mode\":\"auto\",\"quality\":\"balanced\"}" FA_COMMAND_DETAILS
         "The renderer draws \"stretch\", \"spatial\" (an edge-adaptive upscale and a contrast-adaptive sharpen), "
         "\"temporal\" (the camera is jittered and the frames accumulate in an output-size history) and \"metalfx\" "
         "(Apple's MetalFX on the Metal backend, its temporal scaler on a jittered frame of one camera, its spatial "
         "scaler where the GPU has only that one) and, from M78, \"dlss\" (NVIDIA DLSS through Streamline, an RTX "
         "GPU), "
         "\"xess\" (Intel XeSS) and \"fsr\" (AMD FSR 3.1): Windows only (D3D12, Vulkan; D3D11 too for XeSS, not for "
         "DLSS), "
         "each needs its SDK installed (`factoria setup streamline`, `xess`, `fidelityfx`; `render.supports` with "
         "the mode's name says what is missing, and the log says it once). \"auto\" picks the SDK of the GPU's maker "
         "(NVIDIA dlss, Intel xess, AMD fsr) when it is installed and usable, else the best of the others. "
         "temporal draws as spatial on a frame of several cameras and where its history cannot be made, metalfx "
         "draws as temporal (then spatial) where this OS or GPU has no MetalFX or it failed (one warning in the log), "
         "as do dlss, xess and fsr where their SDK is missing, the GPU or backend does not suit it or a frame failed, "
         "and a pixel-perfect "
         "display (display.scaleMode) always draws stretch, so effectiveMode says what is on the screen. The game is "
         "drawn at window.renderScale times `scale` (never below 0.25) and brought up to the window's size, the HUD "
         "at that size; at native quality the spatial mode is the sharpen alone (none at sharpness 0) and temporal "
         "draws nothing extra. The start "
         "value is factoria.json "
         "\"render\": {\"upscaler\": {...}}; window.upscaler in scripts is the same setting. A wrong name or number "
         "fails with `invalid_argument`, the valid values and a \"did you mean\", and changes nothing. Works with "
         "graphics=false too (the value is only remembered).",
         parse_schema(R"({"type":"object","properties":{
               "mode":{"type":"string","enum":["stretch","spatial","temporal","metalfx","dlss","xess","fsr","auto"],"description":"stretch (the plain blit), spatial (edge-adaptive upscale + sharpen), temporal (jittered frames accumulated), metalfx (Apple, Metal only), dlss (NVIDIA DLSS, an RTX GPU, Windows, `factoria setup streamline`), xess (Intel XeSS, Windows, `factoria setup xess`), fsr (AMD FSR 3.1, Windows, `factoria setup fidelityfx`), auto (the GPU maker's own SDK when installed, else the best this GPU can draw)."},
               "quality":{"type":"string","enum":["native","quality","balanced","performance","ultraPerformance"],"description":"How much smaller than the output the frame is drawn: 1, 1/1.5, 1/1.7, 1/2, 1/3 of its width and height."},
               "sharpness":{"type":"number","minimum":0,"maximum":1,"description":"Contrast-adaptive sharpen strength of the spatial and temporal modes, 0..1."},
               "rayReconstruction":{"type":"boolean","description":"With mode dlss, or auto where it picks DLSS: draw with NVIDIA DLSS Ray Reconstruction instead of Super Resolution where this machine can (render.supports dlssRayReconstruction says why not; the frame then draws with Super Resolution). An opt-in preview. Default false."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"mode", "quality", "sharpness", "rayReconstruction"}, "render.upscaler");
            const render::UpscalerSettings before = I.self->upscaler();
            bool changed = false;
            if (a.is_object() && !a.empty()) {
                const std::string err = I.self->set_upscaler(a, "render.upscaler");
                if (!err.empty())
                    throw CommandError("invalid_argument", err,
                                       "Call render.upscaler with no argument to read the setting.");
                changed = I.self->upscaler() != before;
            }
            const render::UpscalerSettings now = I.self->upscaler();
            Json out = render::upscaler_to_json(now);
            out["effectiveMode"] = std::string(render::upscaler_mode_name(I.self->effective_upscaler_mode()));
            out["scale"] = std::round(double(render::upscaler_quality_scale(now.quality)) * 1000.0) / 1000.0;
            out["changed"] = changed;
            return out;
        });

    I.commands.add(
        {"render.latency",
         "Reads or changes the low-latency setting: how the game shortens the time from an input to the frame it "
         "shows.",
         "The low-latency seam of M78 (docs/LATENCY.md): `mode` (off, auto, reflex, antilag2, xell) and `boost` (true "
         "keeps the GPU clocks high, where the SDK has such a mode). With no argument it returns the setting; with any "
         "key it changes those and keeps the rest. Returns {mode, boost, driver, reason, modes, changed, report}: "
         "`driver` is what runs (none, pacing, reflex, antilag2, xell), `reason` says why it is not the one the mode "
         "names, `modes` says per vendor SDK whether it is usable here and why not, `report` the measured "
         "input-to-present time of the last frames. Example: render.latency {\"mode\":\"auto\"}" FA_COMMAND_DETAILS
         "`auto` picks the SDK of the GPU's maker (AMD Anti-Lag 2, Intel XeLL, NVIDIA Reflex) and the engine's own "
         "pacing where there is none. The vendor SDKs are Windows only and need their "
         "files (`factoria setup xess` for XeLL, `factoria setup streamline` for Reflex); a mode that cannot run falls "
         "back to the engine's own pacing and "
         "`reason` says why. The engine's own pacing sleeps before the input is read so the frame is presented just "
         "before the display's next refresh: it needs vsync on, no window.frameCap and a game window (not the editor, "
         "not a headless run). Off does nothing: no call, no sleep. A wrong name fails with `invalid_argument` and a "
         "\"did you mean\" and changes nothing. The start value is factoria.json \"render\": {\"latency\": {...}}. "
         "Works with graphics=false too (the value is only remembered).",
         parse_schema(R"({"type":"object","properties":{
               "mode":{"type":"string","enum":["off","auto","reflex","antilag2","xell"],"description":"off (nothing runs), auto (the GPU maker's SDK, else the engine's own pacing), reflex (NVIDIA Reflex, Windows, D3D12 and Vulkan on an NVIDIA GPU, `factoria setup streamline`), antilag2 (AMD Anti-Lag 2, Windows, D3D12 and Vulkan), xell (Intel XeLL, Windows, D3D12, `factoria setup xess`)."},
               "boost":{"type":"boolean","description":"Keep the GPU clocks high while the game is waiting on it, where the SDK has a boost mode (XeLL and Reflex; Anti-Lag 2 has none)."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"mode", "boost"}, "render.latency");
            const render::LatencySettings before = I.self->latency();
            bool changed = false;
            if (a.is_object() && !a.empty()) {
                const std::string err = I.self->set_latency(a, "render.latency");
                if (!err.empty())
                    throw CommandError("invalid_argument", err,
                                       "Call render.latency with no argument to read the setting.");
                changed = I.self->latency() != before;
            }
            Json out = I.self->latency_status();
            out["changed"] = changed;
            out["report"] = I.self->latency_report();
            return out;
        });

    I.commands.add(
        {"render.frame_generation",
         "Reads or changes the frame generation setting: a vendor SDK puts a generated frame between two rendered "
         "ones.",
         "The frame generation seam of M78 (docs/FRAME_GENERATION.md): `mode` (off, auto, dlss, fsr, xess) and "
         "`minBaseFps` (a whole number of 0 to 1000: below this rendered frame rate generation switches off, and it "
         "switches on again at 10% above it; 0 never switches off). With no argument it returns the setting; with any "
         "key it changes those and keeps the rest. Returns {mode, minBaseFps, provider, state, reason, modes, changed, "
         "report}: `provider` is what runs (none, dlss, fsr, xess), `state` is off, refused, measuring, paused or "
         "active, `reason` says why it is not the one the mode names, `modes` says per provider whether it is usable "
         "here and why not, `report` the base and presented frame rates and the generated frames of the last frames. "
         "Example: render.frame_generation {\"mode\":\"auto\"}" FA_COMMAND_DETAILS
         "`auto` picks the SDK of the GPU's maker (NVIDIA dlss, AMD fsr, Intel xess). A provider needs a game window "
         "on D3D12 or Vulkan (not the editor, not a headless run), the temporal upscaler (render.upscaler with a "
         "render "
         "scale below 1) and its SDK files (`factoria setup`); a provider owns the swapchain, so a game that starts "
         "with mode off must be restarted to turn one on (`reason` says so), while a run that started with a provider "
         "can switch it off and on. This build has the seam and no vendor provider yet: `modes` names the package "
         "that adds each. A wrong name fails with `invalid_argument` and a \"did you mean\" and changes nothing. The "
         "start value is factoria.json \"render\": {\"frameGeneration\": {...}}. Works with graphics=false too (the "
         "value is only remembered).",
         parse_schema(R"({"type":"object","properties":{
               "mode":{"type":"string","enum":["off","auto","dlss","fsr","xess"],"description":"off (nothing runs), auto (the GPU maker's SDK), dlss (NVIDIA DLSS frame generation, Windows, D3D12 or Vulkan, RTX), fsr (AMD FSR 3 frame generation, Windows, D3D12 or Vulkan), xess (Intel XeSS frame generation, Windows, D3D12, Arc)."},
               "minBaseFps":{"type":"integer","minimum":0,"maximum":1000,"description":"The rendered frame rate below which generation switches off (it resumes at 10% above). 0 never switches off. Default 60."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"mode", "minBaseFps"}, "render.frame_generation");
            const render::FrameGenSettings before = I.self->frame_generation();
            bool changed = false;
            if (a.is_object() && !a.empty()) {
                const std::string err = I.self->set_frame_generation(a, "render.frame_generation");
                if (!err.empty())
                    throw CommandError("invalid_argument", err,
                                       "Call render.frame_generation with no argument to read the setting.");
                changed = I.self->frame_generation() != before;
            }
            Json out = I.self->frame_generation_status();
            out["changed"] = changed;
            out["report"] = I.self->frame_generation_report();
            return out;
        });

    I.commands.add(
        {"render.ray_tracing", "Reads or changes the ray tracing setting: which effects the renderer traces with rays.",
         "The ray tracing seam of M79 (docs/RAY_TRACING.md): `enabled` (the master switch, default false), `shadows` "
         "(off, hard, soft), `ao`, `reflections`, `translucency` (booleans), `gi` (off, probes, perPixel), "
         "`surfaces` (flat, full: what a ray sees where it hits; default full), "
         "`raysPerPixel` "
         "(a whole number of 1 to 16, clamped), `maxInstances` (1 to 1048576, clamped), `lightRays` (1 to 4, "
         "clamped: shadow rays a hit casts towards the lights, surfaces full) and `maxCustomMaterials` (0 to 32, "
         "clamped: custom materials whose surface() runs where reflection and GI rays hit), `glassLayers` (1 to 16, "
         "clamped: the panes and glass volumes a refracted ray goes into) and `localShadows` (traced, many: "
         "who makes the shadows of point, spot and area lights while shadows are on). With no argument it "
         "returns "
         "the setting; with any key it changes those and keeps the rest. Returns the setting plus {supported, active, "
         "reason, localShadows, giProbes, giPixel, denoiser, presetCap, changed}: `supported` is "
         "renderer.supports(\"raytracing\") of this device, `active` whether any effect is traced and `reason` says "
         "why not. Example: render.ray_tracing {\"enabled\":true,\"shadows\":\"soft\"}" FA_COMMAND_DETAILS
         "`localShadows` {mode, cap, candidates, traced, active, reason, lights, emitters, raysPerPixel, denoiser} "
         "tells how the point, spot and area lights get their shadows: in mode \"traced\" the cap per camera, the "
         "lights that asked in the last frame and how many of them were traced; in mode \"many\" (cap, candidates "
         "and traced are 0) whether the last frame's surfaces were lit from the reservoirs (`active`, else `reason`), "
         "how many lights and emissive meshes they choose among, the shadow rays per pixel and who denoised. "
         "`giProbes` "
         "{active, wanted, reason, grids, probesPerFrame, budget} says whether the realtime GI probes (gi "
         "\"probes\") were updated by rays in the last frame, why not, the grids and probes updated and the budget "
         "per frame. `giPixel` {active, wanted, reason} says the "
         "same for the per-pixel bounce (gi \"perPixel\"): whether the last frame's meshes read it, and why not. "
         "`denoiser` {reflections, gi, reason} says who denoises the traced reflections and the per-pixel bounce in "
         "the last frame: \"rayReconstruction\" (DLSS Ray Reconstruction does, the picture holds their noisy images), "
         "\"engine\" or \"off\" (the effect is not drawn); the ambient occlusion and the shadows always keep the "
         "engine's; `reason` says why Ray Reconstruction was asked for (render.upscaler) and does not take them. "
         "`presetCap` {preset, capped, effective} says what the graphics preset (graphics.preset: low and medium "
         "trace nothing, high hard shadows and ambient occlusion, ultra and custom no limit) allows: it caps the "
         "setting and never turns an effect on, `effective` is the setting after "
         "the caps "
         "and `active`, `reason`, `giProbes` and `giPixel` follow it. "
         "Ray tracing is off by default and free when off. This version has the shared interface (acceleration "
         "structures, ray queries in compute shaders, the supports rows) and, on Direct3D 12, Vulkan and Metal, a "
         "device that builds and traces "
         "them; so far `shadows` (the sun's shadow), `ao` (ambient occlusion), `reflections` (sharp mirror "
         "reflections), `translucency` (refraction through glass) and `gi` (\"probes\": the RealtimeGI grids updated "
         "with rays; \"perPixel\": a bounce per pixel) draw with rays, so `active` is true "
         "when one is on and the device traces, and `reason` says what is traced or why nothing is. A wrong name or "
         "type fails with "
         "`invalid_argument`, a JSON pointer and a \"did you mean\", and changes nothing. The start value is "
         "factoria.json \"render\": {\"rayTracing\": {...}}. Works with graphics=false too (the value is only "
         "remembered).",
         parse_schema(R"({"type":"object","properties":{
               "enabled":{"type":"boolean","description":"The master switch. Default false."},
               "shadows":{"type":"string","enum":["off","hard","soft"],"description":"off (shadow maps), hard (one ray per light), soft (rays across the light's disc). Default off."},
               "ao":{"type":"boolean","description":"Ambient occlusion with rays. Default false."},
               "reflections":{"type":"boolean","description":"Reflections with rays. Default false."},
               "translucency":{"type":"boolean","description":"Refraction through glass and liquids traced with rays (a ray bent at every interface, tinted by the volume), instead of the screen-space refraction. Default false."},
               "gi":{"type":"string","enum":["off","probes","perPixel"],"description":"Global illumination: off, probes (the RealtimeGI grids updated with rays instead of raster captures), or perPixel (one denoised bounce traced for every pixel of the main camera, in place of the probes' and the ambient light of the lit meshes; raysPerPixel rays per pixel). Default off."},
               "surfaces":{"type":"string","enum":["flat","full"],"description":"What a ray sees where it hits: full (smooth and mapped normals, textures, factors and alpha test holes) or flat (one colour and the face's normal per part, cheaper). Default full."},
               "raysPerPixel":{"type":"integer","description":"Rays of each effect per pixel and frame, clamped to 1..16. Default 1."},
               "maxInstances":{"type":"integer","description":"The most instances the top-level structure holds, clamped to 1..1048576. Default 65536."},
               "lightRays":{"type":"integer","description":"Shadow rays each hit casts towards the point, spot, area and extra directional lights (the sun has its own), clamped to 1..4; surfaces full only. Default 1."},
               "maxCustomMaterials":{"type":"integer","description":"The most custom materials whose surface() reflections and per-pixel GI run where their rays hit (a compute pass each per frame, one per material and set of textures, nearest first), clamped to 0..32; the rest show their constants. Surfaces full only. Default 8."},
               "glassLayers":{"type":"integer","description":"How many panes and glass volumes a refracted ray goes into (translucency); past them glass is passed straight and untinted. A value outside 1 to 16 is clamped. Default 4."},
               "localShadows":{"type":"string","enum":["traced","many"],"description":"Shadows of point, spot and area lights while shadows are on: traced (rays for the 3 most important lights of a camera, shadow maps for the rest) or many (one or two rays per pixel for every light of the scene). Default traced."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a,
                             {"enabled", "shadows", "ao", "reflections", "translucency", "gi", "surfaces",
                              "raysPerPixel", "maxInstances", "lightRays", "maxCustomMaterials", "glassLayers",
                              "localShadows"},
                             "render.ray_tracing");
            const render::RayTracingSettings before = I.self->ray_tracing();
            bool changed = false;
            if (a.is_object() && !a.empty()) {
                const std::string err = I.self->set_ray_tracing(a, "render.ray_tracing");
                if (!err.empty())
                    throw CommandError("invalid_argument", err,
                                       "Call render.ray_tracing with no argument to read the setting.");
                changed = I.self->ray_tracing() != before;
            }
            Json out = I.self->ray_tracing_status();
            out["changed"] = changed;
            return out;
        });

    I.commands.add({"render.path_tracer",
                    "Reads or changes the path tracer: a path-traced reference picture that replaces the lit colour of "
                    "the main camera.",
                    "The path tracer of M79 (docs/design/ARCHITECTURE_RT_PATHTRACER.md, docs/RAY_TRACING.md): "
                    "`enabled` (default false), "
                    "`maxBounces` (1 = direct light only, 1 to 32, default 4), `samplesPerFrame` (paths per pixel each "
                    "frame adds, 1 to 64, "
                    "default 1), `maxSamples` (the accumulation stops after this many samples per pixel; 0 = never), "
                    "`fireflyClamp` (0 = off), "
                    "`lights` (direct light from the lights and emissive surfaces around each point, default true) and "
                    "`seed` (changes the "
                    "noise pattern). With no "
                    "argument it returns the setting; with any key it changes those and keeps the rest. Returns the "
                    "setting plus {supported, "
                    "active, samples, width, height, resets, lastReset, reason, changed}: `samples` is the samples per "
                    "pixel accumulated so far "
                    "and `lastReset` why the accumulation restarted last (\"start\", \"image\" when the window was "
                    "resized, \"camera\" "
                    "when it moved, \"scene\" or \"settings\" when they changed; `resets` counts the restarts after "
                    "the first). Example: render.path_tracer {\"enabled\":true,\"maxBounces\":6}" FA_COMMAND_DETAILS
                    "The picture needs a GPU that traces rays (D3D12, Vulkan or Metal: choose it with "
                    "graphics.backend; renderer.supports "
                    "(\"raytracing\") says whether this one can). On any other device `active` is false, `reason` says "
                    "so and the raster picture "
                    "stays. Off it costs nothing. The post stack and the tonemap apply to the path-traced picture as "
                    "to the raster one. To write a "
                    "converged image use render.pathtrace. The start value is factoria.json \"render\": "
                    "{\"pathTracer\": {...}}. A wrong name or "
                    "type fails with `invalid_argument` and a JSON pointer and changes nothing. Works with "
                    "graphics=false too (the value is only "
                    "remembered).",
                    parse_schema(R"({"type":"object","properties":{
               "enabled":{"type":"boolean","description":"Draw the main camera's lit colour with the path tracer. Default false."},
               "maxBounces":{"type":"integer","description":"Path length: 1 = direct light only, up to 32 (clamped). Russian roulette ends a dark path sooner. Default 4."},
               "samplesPerFrame":{"type":"integer","description":"Paths per pixel each frame adds to the accumulation, clamped to 1..64. Default 1."},
               "maxSamples":{"type":"integer","description":"The accumulation stops (the picture is kept) after this many samples per pixel; 0 = never. Default 0."},
               "fireflyClamp":{"type":"number","description":"Clamps the radiance of one path to this value (0 = off): fewer white dots for a little lost energy. Default 0."},
               "lights":{"type":"boolean","description":"Sample the scene's lights and emissive surfaces from each point (with rayTracing.surfaces \"flat\": up to 8 point and spot lights). Off, a bounce still finds an emissive surface; the sun is always sampled. Default true."},
               "seed":{"type":"integer","description":"Changes the noise pattern; the same seed gives the same picture on a device. Default 0."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       check_args_known(
                           a,
                           {"enabled", "maxBounces", "samplesPerFrame", "maxSamples", "fireflyClamp", "lights", "seed"},
                           "render.path_tracer");
                       const render::PathTracerSettings before = I.self->path_tracer();
                       bool changed = false;
                       if (a.is_object() && !a.empty()) {
                           const std::string err = I.self->set_path_tracer(a, "render.path_tracer");
                           if (!err.empty())
                               throw CommandError("invalid_argument", err,
                                                  "Call render.path_tracer with no argument to read the setting.");
                           changed = I.self->path_tracer() != before;
                       }
                       Json out = I.self->path_tracer_status();
                       out["changed"] = changed;
                       return out;
                   });

    I.commands.add(
        {"render.pathtrace",
         "Renders the scene from the main camera with the path tracer until it converges and writes the image (PNG or "
         "EXR).",
         "Accumulates `samples` paths per pixel (default 64) from the current camera at `scale` times the design size, "
         "then writes the "
         "picture as the engine shows it (the post stack and the tonemap apply, 8-bit PNG), or, with `format` \"exr\" "
         "or a `path` ending in .exr, the accumulated scene-linear light before exposure, tone mapping, grading and "
         "the interface as OpenEXR half floats (needs a linear colour space). `maxBounces` (default: the "
         "render.path_tracer setting) is the path length. `timeBudgetMs` (default 0 = "
         "none) stops "
         "early and returns `converged` false with the samples reached. The path tracer setting and the render scale "
         "are put back "
         "afterwards. Returns {path, samples, converged, timeMs, device, width, height, maxBounces} (an .exr also says "
         "`format`, "
         "`holds` and `peak`). Example: "
         "render.pathtrace "
         "{\"samples\":256,\"path\":\"shots/ref.png\"}" FA_COMMAND_DETAILS
         "Needs a GPU that traces rays: on any other device the command fails with `unavailable` and says to choose "
         "D3D12, Vulkan or "
         "Metal with graphics.backend (renderer.supports(\"raytracing\") says whether this device can). The same "
         "camera, scene, `seed` "
         "and samples give the same picture on a device. The path tracer runs no custom material and its sun shadow is "
         "hard; with rayTracing.surfaces `flat` it also has no textures and treats area lights as points "
         "(docs/design/ARCHITECTURE_RT_PATHTRACER.md, \"Limits\"). `timeMs` is the wall time of the render and is not "
         "part of the picture.",
         parse_schema(R"({"type":"object","properties":{
               "path":{"type":"string","x-fa-path":"write","description":"Output PNG (or .exr, see format), inside the project (needs the writeProject capability; absolute paths need writeAnywhere). Omitted: a temporary PNG under .factoria/screenshots/."},
               "format":{"type":"string","enum":["png","exr"],"description":"png = the picture as shown, 8 bits. exr = OpenEXR half floats of the path-traced light before exposure, tone mapping, grading and the interface; needs `path` ending in .exr and a linear colour space. Default: what the extension of `path` says, else png."},
               "samples":{"type":"integer","minimum":1,"maximum":16384,"default":64,"description":"Samples per pixel to accumulate."},
               "scale":{"type":"number","minimum":0.25,"maximum":4,"default":1,"description":"Image size = design size * scale, drawn natively."},
               "maxBounces":{"type":"integer","minimum":1,"maximum":32,"description":"Path length: 1 = direct light only. Default: the render.path_tracer setting."},
               "timeBudgetMs":{"type":"integer","minimum":0,"maximum":3600000,"default":0,"description":"Stop after this many milliseconds even if the samples are not reached (0 = no limit). A safety net: the result then has converged false."}}})"),
         false, "game"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"path", "format", "samples", "scale", "maxBounces", "timeBudgetMs"},
                             "render.pathtrace");
            const auto int_arg = [&a](const char* key, long long def, long long lo, long long hi) -> long long {
                if (!a.contains(key)) return def;
                const Json& v = a[key];
                if (!v.is_number())
                    throw CommandError("invalid_argument", std::string("/") + key + " must be a number.",
                                       std::string("Example: render.pathtrace {\"") + key +
                                           "\":" + std::to_string(def) + "}");
                const double d = v.get<double>();
                if (!(d >= double(lo) && d <= double(hi)))
                    throw CommandError("invalid_argument",
                                       std::string("/") + key + " " + std::to_string(d) + " is out of range (" +
                                           std::to_string(lo) + " to " + std::to_string(hi) + ").",
                                       std::string("Use a whole number from ") + std::to_string(lo) + " to " +
                                           std::to_string(hi) + ".");
                return (long long)std::llround(d);
            };
            const int samples = int(int_arg("samples", 64, 1, 16384));
            if (a.contains("scale") && !a["scale"].is_number())
                throw CommandError("invalid_argument", "/scale must be a number.",
                                   "scale is the image size over the design size: 1.5 on 1280x720 gives 1920x1080.");
            const double scale = a.contains("scale") ? a["scale"].get<double>() : 1.0;
            if (a.contains("scale") && !(scale >= 0.25 && scale <= 4.0))
                throw CommandError("invalid_argument",
                                   "/scale " + std::to_string(scale) + " is out of range (0.25 to 4).",
                                   "scale is the image size over the design size: 1.5 on 1280x720 gives 1920x1080.");
            const render::PathTracerSettings previous = I.self->path_tracer();
            const int bounces =
                int(int_arg("maxBounces", previous.maxBounces, render::kPtMinMaxBounces, render::kPtMaxMaxBounces));
            const long long budgetMs = int_arg("timeBudgetMs", 0, 0, 3600000);
            std::string given =
                a.contains("path") && a["path"].is_string() ? a["path"].get<std::string>() : std::string();
            const bool temporary = given.empty();
            const bool exr = wants_exr(a, given, "render.pathtrace");
            if (!temporary) given = resolve_caller_write_path(given, "render.pathtrace");
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError(
                    "unavailable", "No renderer: the engine runs with graphics=false.",
                    "The path tracer needs a GPU that traces rays (graphics.backend: d3d12, vulkan or metal).");
            const Json status = I.self->ray_tracing_status();
            if (!status.value("supported", false))
                throw CommandError("unavailable",
                                   "This device cannot trace rays, so there is no path-traced picture: " +
                                       status.value("reason", std::string()),
                                   "Choose a backend that traces with graphics.backend (d3d12, vulkan or metal; "
                                   "renderer.supports(\"raytracing\") "
                                   "says whether the device can), then call render.pathtrace again.");
            if (I.inFrame)
                throw CommandError("unavailable", "render.pathtrace cannot draw from inside a frame.",
                                   "Call it from a tool or the command line, not from a script callback.");
            // A linear picture that cannot be saved is refused before the samples are spent.
            if (std::string why; exr && !I.renderer->can_capture_linear(I.world, &why))
                throw CommandError("unavailable", "Capture failed: " + why, "A .png needs neither.");
            // Everything the command changes is put back when it ends, also when it fails.
            const double previousScale = I.heldScale;
            const bool previousPlayer = I.playerScale;
            struct Restore {
                Engine& engine;
                Engine::Impl& I;
                render::PathTracerSettings settings;
                double scale;
                bool player;
                ~Restore() {
                    I.flatPicture = false;
                    if (I.renderer) I.renderer->set_screen_items(true);
                    engine.set_path_tracer(render::path_tracer_to_json(settings), "render.pathtrace");
                    if (I.heldScale != scale || I.playerScale != player) {
                        I.heldScale = scale;
                        I.playerScale = player;
                        I.apply_render_scale();
                    }
                    I.renderStale = true;
                }
            } restore{engine, I, previous, previousScale, previousPlayer};
            // The game's camera, never the view the editor's viewport has (Renderer::set_view), which comes back after.
            struct GameViewScope {
                Renderer* r;
                ~GameViewScope() {
                    if (r) r->end_capture_view();
                }
            } gameView{I.renderer->has_view() ? I.renderer.get() : nullptr};
            if (gameView.r) gameView.r->begin_capture_view(std::nullopt);
            std::string err;
            if (!engine.hold_render_scale(scale, &err))
                throw CommandError("invalid_argument", err, "Use a smaller scale.");
            render::PathTracerSettings run = previous;
            run.enabled = true;
            run.maxBounces = bounces;
            run.samplesPerFrame = std::min(samples, 4);
            run.maxSamples = samples;
            if (const std::string e = engine.set_path_tracer(render::path_tracer_to_json(run), "render.pathtrace");
                !e.empty())
                throw CommandError("invalid_argument", e, "See render.path_tracer.");
            const auto t0 = std::chrono::steady_clock::now();
            const auto elapsed_ms = [&t0] {
                return double(
                           std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - t0)
                               .count()) /
                       1000.0;
            };
            I.flatPicture = true;  // with a headset on too: the path tracer draws the head camera's own view
            if (exr) I.renderer->set_screen_items(false);  // put back by Restore
            I.renderStale = true;
            render::PathTracerStatus st;
            // Each frame adds samplesPerFrame samples; the cap holds the accumulation at `samples`. The number of frames is bounded by
            // the samples asked for (not by the time), plus a few frames for the first resize and the scene's own loading.
            const int maxFrames = samples + 64;
            bool done = false;
            for (int frame = 0; frame < maxFrames && !done; ++frame) {
                I.draw(0.0);
                st = I.renderer->path_tracer_status();
                if (!st.failure.empty())
                    throw CommandError(
                        "unavailable", "The path tracer could not run: " + st.failure,
                        "render.path_tracer's `reason` repeats it; the raster picture is what a screenshot shows.");
                done = st.active && st.samples >= std::uint32_t(samples);
                if (!done && budgetMs > 0 && elapsed_ms() >= double(budgetMs)) break;
            }
            if (!st.active)
                throw CommandError(
                    "unavailable",
                    "The path tracer did not draw: the main camera needs a scene with meshes, and the frame must "
                    "draw the lit colour (no prepass means no rays).",
                    "Load a scene with a camera and meshes, then call render.pathtrace again.");
            // The picture: what the last frame drew (no further frame, so no further sample).
            std::string cerr;
            if (exr) {
                ImageF linear;
                if (!I.renderer->capture_linear(linear, &cerr))
                    throw CommandError("unavailable", "Capture failed: " + cerr, "A .png needs neither.");
                const double ms = elapsed_ms();
                Json j = save_exr_picture(linear, given, "render.pathtrace");
                j["samples"] = st.samples;
                j["converged"] = st.samples >= std::uint32_t(samples);
                j["timeMs"] = std::round(ms);
                j["device"] = std::string(gpu_backend_name(I.renderer->device_backend()));
                j["maxBounces"] = bounces;
                return j;
            }
            Image img;
            if (!I.renderer->capture(img, &cerr))
                throw CommandError("unavailable", "Capture failed: " + cerr,
                                   "Check the device is running (render.supports).");
            const double timeMs = elapsed_ms();
            const std::string path =
                temporary ? ".factoria/screenshots/pathtrace_" + std::to_string(I.frame) + ".png" : given;
            auto saved = save_png(img, path);
            if (!saved.ok())
                throw CommandError("unavailable", saved.error().message,
                                   saved.error().hint.empty() ? "Check the path is inside a writable folder."
                                                              : saved.error().hint);
            const std::string abs = abs_path(path);
            Json j = Json::object();
            if (!temporary) j["path"] = abs;
            j["samples"] = st.samples;
            j["converged"] = st.samples >= std::uint32_t(samples);
            j["timeMs"] = std::round(timeMs);
            j["device"] = std::string(gpu_backend_name(I.renderer->device_backend()));
            j["width"] = img.width;
            j["height"] = img.height;
            j["maxBounces"] = bounces;
            Json image = Json::object({{"path", abs}, {"mimeType", "image/png"}});
            if (temporary) {
                j["temporary"] = true;
                j["note"] = "Temporary picture: whoever shows it deletes the file. Pass `path` to keep it.";
                image["temporary"] = true;
            }
            j["$image"] = image;
            return j;
        });

    I.commands.add(
        {"render.dynamic_resolution",
         "Reads or changes the dynamic resolution: the render scale follows the frame time so the game holds a target.",
         "While `enabled`, the engine measures the frame (the GPU's time on Direct3D 11 and OpenGL, the time between "
         "frames elsewhere) and "
         "moves a factor between `minScale` and `maxScale` so the frame time stays at `targetMs` (0 or null: one "
         "refresh of the display: the rate the OS reports for the monitor the window is on, else one estimated from "
         "the time between presented frames, else 60 Hz; see refreshHz). The factor multiplies window.renderScale and "
         "the upscaler's quality scale "
         "(never below 0.25), on a "
         "grid of 32 steps, at most twice a second. Off (the default) draws at the fixed render scale, exactly as "
         "before. With no argument it "
         "returns the setting; with any key it changes those and keeps the rest. Example: render.dynamic_resolution "
         "{\"enabled\":true,\"targetMs\":16.7,\"minScale\":0.6} The reasoning and the limits: docs/UPSCALING.md, "
         "\"Dynamic resolution\"." FA_COMMAND_DETAILS
         "Returns {enabled, targetMs, minScale, maxScale, effectiveTargetMs, scale, frameMs, source, refreshHz, "
         "refreshSource, changed}: scale is the factor in force "
         "(1 while off), frameMs the smoothed measured frame time (0 until measured), source what is measured "
         "(\"gpu\", \"interval\", "
         "\"injected\", \"none\"). refreshHz is the display refresh rate a targetMs of 0 follows (rounded to 0.1 Hz, "
         "reported while off too) and refreshSource where it comes from: \"platform\" (the OS: macOS and iOS "
         "maximumFramesPerSecond, the Windows display mode, the Linux XRandR mode, Android Display.getRefreshRate), "
         "\"estimated\" (the median time between presented frames, where the OS does not say: the web, a Windows "
         "driver that answers the hardware's default, Linux without libXrandr), \"default\" "
         "(60: no window, as with graphics=false, vsync off, window.frameCap set, or the estimate still measuring). "
         "The renderer makes its images again only when the factor steps. The start value is "
         "factoria.json "
         "\"render\": {\"dynamicResolution\": {...}}; window.dynamicResolution in scripts is the same setting. A wrong "
         "key or number fails "
         "with `invalid_argument`, the JSON pointer and the valid range, and changes nothing. Works with "
         "graphics=false too (the value is "
         "only remembered; a headless run measures no frame time). The factor is a measurement of this machine: it is "
         "never part of the "
         "simulation, a replay or a screenshot test's state.",
         parse_schema(R"({"type":"object","properties":{
               "enabled":{"type":"boolean","description":"true turns the controller on; false (default) draws at the fixed render scale."},
               "targetMs":{"type":["number","null"],"minimum":0,"maximum":100,"description":"The frame time to hold in ms (33.3 = 30 fps, 16.7 = 60 fps), 4..100; 0 or null follows the display's refresh rate."},
               "minScale":{"type":"number","minimum":0.25,"maximum":1,"description":"The smallest share of the render size's width and height, 0.25..1 (default 0.5)."},
               "maxScale":{"type":"number","minimum":0.25,"maximum":1,"description":"The largest share and where it starts, minScale..1 (default 1)."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"enabled", "targetMs", "minScale", "maxScale"}, "render.dynamic_resolution");
            const render::DynamicResolutionSettings before = I.self->dynamic_resolution();
            bool changed = false;
            if (a.is_object() && !a.empty()) {
                const std::string err = I.self->set_dynamic_resolution(a, "render.dynamic_resolution");
                if (!err.empty())
                    throw CommandError("invalid_argument", err,
                                       "Call render.dynamic_resolution with no argument to read the setting.");
                changed = I.self->dynamic_resolution() != before;
            }
            Json out = render::dynamic_resolution_to_json(I.self->dynamic_resolution());
            const render::DynamicResolutionState st = I.self->dynamic_resolution_state();
            out["effectiveTargetMs"] = std::round(st.targetMs * 10.0) / 10.0;
            out["scale"] = std::round(double(st.scale) * 1000.0) / 1000.0;
            out["frameMs"] = std::round(st.frameMs * 10.0) / 10.0;
            out["source"] = std::string(st.source);
            out["refreshHz"] = std::round(st.refreshHz * 10.0) / 10.0;
            out["refreshSource"] = std::string(st.refreshSource);
            out["changed"] = changed;
            return out;
        });

    // graphics.preset and graphics.detect (M76, engine_graphics.cpp): the names, arguments and docs were fixed by P0.
    I.commands.add(
        {"graphics.preset",
         "Reads or applies a graphics preset (low, medium, high, ultra, custom): a quality layer over the render "
         "settings of the game.",
         "A preset is a set of limits on what the scene, its cameras' PostProcess and its lights ask for (shadows, "
         "ambient "
         "occlusion, reflections, depth of field, motion blur, fog, level of detail, foliage, terrain, 2D lighting, "
         "global illumination) plus the upscaler. A limit only lowers; nothing is written into the scene or "
         "factoria.json. `custom` is no layer: the game looks as its author made it. With `name` it applies that "
         "preset; "
         "with no argument it reads the current one. Returns {preset, previous, changed, changes: [{knob, from, to}], "
         "limits, capped: [{knob, wanted, effective, reason}], upscaler, headless}. Example: graphics.preset "
         "{\"name\":\"high\"} With no argument it only reads and changes nothing (the command is not marked read-only "
         "because it also writes). The table of each preset: docs/UPSCALING_PRESETS.md, \"Graphics "
         "presets\"." FA_COMMAND_DETAILS "A limit only lowers: a scene that asks "
         "for 2 cascades under a limit of 4 still draws 2, and the simulation never reads a preset. The presets also "
         "write the upscaler (mode auto, a quality; ultra none); `custom` puts back the one the game had before the "
         "first preset, "
         "and a render.upscaler or window.upscaler change while a preset is on applies at once and becomes what "
         "`custom` brings back (its keys over the setting from before the preset). Knobs the "
         "GPU cannot draw are capped (render.supports says which) and `capped` names each with the reason; `limits` is "
         "the layer in force after the caps (a limit at its largest value means no limit), `changes` the limits and "
         "the "
         "upscaler that differ from before. `headless` is true when the engine runs without graphics: the preset is "
         "remembered, nothing is drawn and no GPU cap was looked at. The default preset of a game is factoria.json "
         "\"render\": {\"graphicsPreset\": \"high\"}; the engine does not remember the player's choice (keep it with "
         "storage.set(); graphics.detect suggests one for a first run). Errors: `invalid_argument` for an unknown name "
         "(with a \"did you mean\") or argument; nothing changes. The same is game.graphics.preset() in scripts.",
         parse_schema(R"({"type":"object","properties":{
               "name":{"type":"string","enum":["low","medium","high","ultra","custom"],"description":"The preset to apply. Leave it out to read the current preset."}}})"),
         false, "game"},
        [&I](const Json& a) {
            std::string err;
            Json out = I.self->graphics_preset(a, &err);
            if (!err.empty())
                throw CommandError("invalid_argument", err,
                                   "The presets are low, medium, high, ultra and custom. Call graphics.preset with no "
                                   "argument to read the current one. Nothing was changed.");
            return out;
        });

    I.commands.add(
        {"graphics.detect",
         "Measures this GPU with a short benchmark and suggests the graphics preset that suits it. Changes nothing.",
         "Reads the GPU (backend, adapter name, vendor, video memory where the graphics API says it, software renderer "
         "or not) and the "
         "device (game.device: tier, form factor, handheld), draws a fixed scene about 150 meshes with shadows at "
         "960x540 off-screen a few "
         "times, and answers the preset that machine can hold. The scene is drawn with the engine's own world, never "
         "the game's: the "
         "simulation, its clock and its random numbers are not touched, and the graphics preset in force is lifted "
         "while it runs so every "
         "GPU is measured on the same work. One warm-up picture (pipelines are made then, not timed) and 5 timed ones; "
         "the median is the "
         "score; a safety net stops the timed ones after 4 seconds in total. Returns {preset, reason, gpu: {backend, "
         "name, vendor, "
         "driver, memoryMB, unifiedMemory, software}, benchmarkMs, benchmark: {ran, why, samples, frameMs, totalMs, "
         "width, height}, "
         "device: {tier, formFactor, handheld}}. Example: graphics.detect {}" FA_COMMAND_DETAILS
         "The rule: a median of 4 ms or less is ultra, up to 8 ms high, up to 16 ms medium, slower low; a software "
         "renderer (llvmpipe, "
         "SwiftShader, WARP) is low and is not benchmarked; a phone or tablet is capped at medium, a handheld (Steam "
         "Deck) at high, "
         "a low device tier or under 2 GB of video memory at medium. Without graphics (graphics=false) or on the dummy "
         "backend nothing "
         "is drawn (`benchmark.ran` is false and says why) and the device tier decides. `benchmarkMs` is the whole "
         "benchmark, warm-up "
         "included (about the time the player waits); on a slow GPU or a cold shader cache it takes seconds, and the "
         "call blocks the frame it is made in, whether from a command or from a script's update: call it behind a "
         "loading "
         "screen or the first-run options page, never during play. On the web it is not run (the page would freeze "
         "while the pipelines are made) and the device tier decides. The benchmark draws in the colour space the "
         "game's targets are in, so the game's targets are not made again. Times are rounded to 0.1 ms and differ run "
         "to run: a game uses "
         "`preset`, not the number, and `reason` never holds a time. The same is game.graphics.detect() in scripts, "
         "which leaves out `benchmarkMs`, `benchmark.frameMs` and `benchmark.totalMs` (machine-dependent numbers a "
         "script could branch on): only tools and MCP read them.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "game"},
        [&I](const Json& a) {
            check_args_known(a, {}, "graphics.detect");
            std::string err;
            Json out = I.self->graphics_detect(&err);
            if (!err.empty()) throw CommandError("unavailable", err, "Run with graphics, not graphics=false.");
            return out;
        });

    I.commands.add(
        {"render.output",
         "What the game window shows: the standard range or HDR, in which encoding, and what the display can do.",
         "The window's swapchain switches to HDR when SceneSettings.hdrOutput is \"auto\", the display the window is "
         "on "
         "can show HDR and the renderer writes that encoding (docs/RENDERING.md, \"HDR output\"); this command says "
         "what "
         "happened and why. Returns {hdrActive, encoding, swapchainFormat, requested, paperWhiteNits, maxNits, "
         "headroom, "
         "status, display}. Example: render.output {}" FA_COMMAND_DETAILS
         "`encoding` is \"sdr\" (8-bit sRGB), \"edr\" (macOS and iOS: 16-bit float in extended linear sRGB, 1.0 = "
         "the display's white), \"scRGB\" (Windows: 16-bit float, linear, 1.0 = 80 nits) or \"hdr10\" (Windows: "
         "10-bit ST 2084 PQ in Rec.2020). Only the tonemap of a PostProcess goes above paper white; while the picture "
         "stays within it (no exposure or tonemap, a colour filter, an 8-bit GPU) `status` says so. `swapchainFormat` "
         "is "
         "\"BGRA8\", \"RGBA16F\" or \"RGB10A2\" (\"\" without a window or before the first frame). `requested`: the "
         "current scene's hdrOutput is auto. `headroom`: how many times brighter than paper white the output can go "
         "now (the screen's current EDR "
         "headroom; maxNits / paperWhiteNits in scRGB and HDR10; 1 in sdr), rounded to 2 decimals. `status`: one "
         "sentence, what is shown or why the window stays in the standard range (hdrOutput off, Windows' HDR switch "
         "off, a screen without EDR, the editor, a platform without HDR output). `display`: {known, hdr, name, offers: "
         "[encodings], maxNits, minNits, maxFullFrameNits, maxHeadroom, headroom, why}; nits are 0 where the platform "
         "does not report them (macOS, iOS), headrooms are 1 outside Apple. The answer is the one of the last frame "
         "the "
         "window presented (the display is asked once per frame: moving the window to another monitor or switching HDR "
         "in the OS settings shows on the next one). Headless runs, graphics=false, Linux, Android and the web answer "
         "sdr with display.known false or the platform's reason. The same answer is Renderer::output_info() in C++.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "game"},
        [&I](const Json& a) {
            check_args_known(a, {}, "render.output");
            const HdrOutputInfo info = I.renderer ? I.renderer->output_info() : app_hdr_output();
            const SceneSettings& settings = I.world.settings();
            const float paperWhite =
                std::isfinite(settings.paperWhiteNits)
                    ? std::round(std::clamp(settings.paperWhiteNits, 80.0f, 1000.0f) * 100.0f) / 100.0f
                    : 200.0f;
            auto offers = [](unsigned bits) {
                Json list = Json::array();
                for (int i = 0; i < kHdrEncodingCount; ++i)
                    if (bits & hdr_encoding_bit(HdrEncoding(i))) list.push_back(hdr_encoding_name(HdrEncoding(i)));
                return list;
            };
            const HdrDisplay& d = info.display;
            Json display = Json::object({{"known", d.known},
                                         {"hdr", d.hdr},
                                         {"name", d.name},
                                         {"offers", offers(d.offers)},
                                         {"maxNits", d.maxNits},
                                         {"minNits", d.minNits},
                                         {"maxFullFrameNits", d.maxFullFrameNits},
                                         {"maxHeadroom", d.maxHeadroom},
                                         {"headroom", d.headroom},
                                         {"why", d.why}});
            return Json::object({{"hdrActive", info.active},
                                 {"encoding", hdr_encoding_name(info.encoding)},
                                 {"swapchainFormat", info.swapchainFormat},
                                 {"requested", settings.hdrOutput == HdrOutput::Auto},
                                 {"paperWhiteNits", paperWhite},
                                 {"maxNits", info.maxNits},
                                 {"headroom", info.headroom},
                                 {"status", info.status},
                                 {"display", std::move(display)}});
        });

    I.commands.add(
        {"render.debug_view",
         "Show the depth or the normals of the depth and normal prepass, the ambient occlusion, the cascades of the "
         "sun's shadow, the pages of the virtual shadow maps, the occlusion culling, the overdraw, the shading cost, "
         "the texel density or the pages of virtual textures, instead of the "
         "game "
         "picture, or report which view is on.",
         "A way to look at the data the depth-based post effects (ssao, depth of field, fog...) read: `depth` paints "
         "the "
         "prepass depth as a grey (10 / (10 + distance), white next to the camera), `normals` the view-space normal as "
         "colours (a surface that faces the camera is blue), black where no opaque mesh was drawn; `ao` paints the "
         "ambient occlusion alone as a grey (white = open or no mesh, dark = occluded) over the camera's rectangle, "
         "with the camera's own "
         "PostProcess ssao settings or, when it has none, the defaults; "
         "`none` shows the "
         "game "
         "again. It is a look at the data for a person or an AI checking a scene, not an effect: it is not saved and a "
         "game does not set it. Without `view` it only reports the current one. Result: {view, previous}, plus "
         "`counts` "
         "while overdraw, cost or uvDensity is on. The view "
         "shows from the next frame (game.step, then game.screenshot). Example: render.debug_view "
         "{\"view\":\"depth\"}" FA_COMMAND_DETAILS
         "`cascades` tints every mesh by the cascade of the directional light's shadow it falls in (red, green, blue, "
         "yellow for the first to the fourth, grey past the last or with no shadow); `shadowPages` "
         "(SceneSettings.shadowMethod \"virtual\") tints every mesh by the level of the page its shadow is read "
         "from (the sun's or a lamp's), brighter where this picture drew the page. "
         "`virtualPages` colours the base colour of every mesh that reads a virtual texture by the mip level it reads, "
         "with black lines between pages (docs/assets/ASSETS_VIRTUAL_TEXTURES.md); a page still coarse shows the "
         "colour "
         "of its coarser level. It does the same for the pages of a ground texture (Terrain.groundTexture, "
         "docs/rendering/RENDERING_GROUND.md). "
         "`softwareFields`, `softwareClipmap` and `softwareCache` (docs/SOFTWARE_RAYS.md) replace the opaque picture "
         "with what a ray from the camera finds in the world of the software rays: the normal where it hits, the "
         "clipmap level it hits, or the lit point there (magenta: none); choosing one builds that world even with "
         "SceneSettings.softwareRays off. "
         "`motionVectors` paints the per-pixel motion image the prepass "
         "writes for temporal antialiasing (the direction "
         "of the motion as a hue, its length as the brightness, black = still, grey = no object wrote a vector: the "
         "sky, blended or additive particles and sprites, a skinned mesh of more than 512 joints); it turns that image "
         "on while it is shown. "
         "`albedo` and `material` paint the thin G-buffer (M79) the renderer draws only when something asks for it: "
         "`albedo` the "
         "albedo of what the camera sees (linear colour), `material` the roughness as red and the metalness as green; "
         "black where no opaque "
         "mesh was drawn (a mesh with a custom or layered material shows its mesh renderer's own colour, roughness "
         "and metallic); they turn the images on while they are shown. "
         "`probeVolumes` (M126.2b; docs/rendering/RENDERING_PROBE_VOLUMES.md) paints the meshes by the ProbeVolume "
         "brick each pixel reads: its level as green, yellow, orange or red (finest first), the probe cells as a "
         "checker, toward magenta where probes are not in use, dark where no volume answers. "
         "`clusters` and `clusterLevels` (M129.3a; docs/assets/ASSETS_MESH_CLUSTERS.md) keep the game picture and "
         "paint "
         "every mesh drawn as clusters (render.meshClusters) flat, each cluster or each level of detail in a colour of "
         "its own; a mesh drawn whole looks as always. `clusterTiles` paints what the visibility buffer resolved "
         "(render.clusterVisibility) a colour per material, with the edges of its 8 x 8 tiles; anything else looks as "
         "always. `clusterStreaming` paints the meshes drawn as clusters red where the view would draw finer "
         "clusters than the pages on the GPU hold (render.meshClusterBudget) and green elsewhere. "
         "`occlusion` keeps the game picture and draws the Occluder boxes green and "
         "the boxes of the meshes the occlusion culling left out red, with a line of counts (docs/BIG_WORLDS_LOD.md, "
         "\"Occlusion\"; render.occlusion saves its depth buffer). "
         "`overdraw`, `cost` and `uvDensity` (M88; docs/rendering/RENDERING_PASSES.md, \"Overdraw, cost and texel "
         "density\") draw "
         "every camera's meshes again into an image of their own, with a legend in the top left corner, and need "
         "no prepass: `overdraw` counts the fragments of every pixel (opaque and blended meshes, skinned and "
         "instanced ones, the world's sprites, tiles, text and CPU particles; no depth test, so hidden layers "
         "count) on a heat map, dark blue 1, green 2, yellow 4, red 8 and more; `cost` weighs each fragment by "
         "its shading work, in units of one fragment shaded once with no light: 1 + the lights of its cluster "
         "(directional ones included; unlit meshes have none) + its material's extra passes "
         "(render.material_cost's extraPasses), dark blue 1, green 4, yellow 16, red 64 and more (a quad counts "
         "1); `uvDensity` paints the base colour texture's texels per screen pixel of the nearest surface "
         "against a target of 1: blue 1/4 and less (blurry), green 1, red 4 and more (shimmering, wasted "
         "memory), a magenta checker where the mesh has no texture coordinates, grey where it has no texture. "
         "Not counted: terrain, impostor cards, meshes placed from GPU buffers, GPU particles, built-in 2D "
         "effects, clipped quads and quads drawn from instance buffers; a custom material's vertex() is not run. "
         "`counts` says how the image holds them: "
         "{format: \"rgba16f\" | \"rgba8\", floatCounts, cap, note}; a GPU that cannot blend half floats "
         "uses RGBA8, where a pixel's count stops at `cap` (31: the overdraw scale is whole, cost shows 31 and "
         "more in the colour of 31, between yellow and red) and the density at 8 "
         "texels per pixel, and `note` says so. "
         "The environment variable FA_RENDER_DEBUG_VIEW sets the first view "
         "at start. `depth`, `normals` and `ao` change the picture only on a frame "
         "that draws the prepass (a post effect that reads the depth is on, see docs/RENDERING.md, \"Depth and "
         "normals\"; `cascades` needs only a directional light with castShadows). Errors: `invalid_arguments` for a "
         "`view` that is not none, depth, normals, ao, cascades, shadowPages, occlusion, motionVectors, albedo, "
         "material, "
         "overdraw, cost, uvDensity, probeVolumes, virtualPages, softwareFields, softwareClipmap, softwareCache, "
         "clusters, clusterLevels, clusterTiles or clusterStreaming "
         "(with a "
         "did-you-mean); "
         "`unavailable` without graphics (graphics=false). The same is Renderer::set_debug_view in C++.",
         debug_view_schema(R"({"type":"object","properties":{
               "view":{"type":"string","description":"none (the game picture), depth, normals, ao (the ambient occlusion), cascades (the meshes tinted by the cascade of the sun's shadow they fall in), shadowPages (tinted by the level of the virtual shadow maps' page they read, bright where just drawn), occlusion (wire boxes: Occluders green, meshes the occlusion culling hid red), motionVectors (the per-pixel motion of the opaque meshes: the direction as a hue, the length as brightness, grey where no mesh wrote a vector), albedo (the thin G-buffer's albedo), material (its roughness as red and metalness as green), overdraw (fragments per pixel as a heat map), cost (shading work per pixel: 1 + lights + the material's extra passes per fragment), uvDensity (texels per pixel: blue too few, green 1, red too many), probeVolumes (the ProbeVolume brick each pixel reads: green, yellow, orange, red by level, magenta where probes are not in use, dark where none), virtualPages (virtual and ground textures coloured by the level they read, lines between pages), softwareFields, softwareClipmap or softwareCache (the software rays' world), clusters or clusterLevels (the meshes drawn as clusters, a colour per cluster or per level of detail), clusterTiles (the materials the visibility buffer resolved and their 8 x 8 tiles), clusterStreaming (red where finer cluster pages are wanted than the GPU holds, green elsewhere). Omitted: report the current view."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"view"}, "render.debug_view");
            auto name_of = [](DebugView v) { return debug_view_name(v); };
            // The schema (enum) already turned a value that is not a string, or not one of the three, into an
            // invalid_arguments error with a did-you-mean hint before this runs.
            const bool set = a.is_object() && a.contains("view");
            const std::string wanted = set ? a["view"].get<std::string>() : std::string();
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so there is nothing to show.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            const DebugView previous = I.renderer->debug_view();
            if (set) I.renderer->set_debug_view(debug_view_from_name(wanted).value_or(DebugView::None));
            const DebugView now = I.renderer->debug_view();
            Json out = Json::object({{"view", name_of(now)}, {"previous", name_of(previous)}});
            if (now == DebugView::Overdraw || now == DebugView::Cost || now == DebugView::UvDensity) {
                const DebugViewPrecision p = I.renderer->debug_view_precision();
                out["counts"] = Json::object(
                    {{"format", p.format},
                     {"floatCounts", p.floatCounts},
                     {"cap", p.countCap},
                     {"note",
                      p.floatCounts
                          ? std::string("Half-float image: exact counts.")
                          : "This GPU cannot blend half-float images, so the counts are kept in an RGBA8 "
                            "image: they stop at " +
                                std::to_string(p.countCap) +
                                " (a pixel of more reads as that many) and the texel density at 8 per pixel."}});
            }
            return out;
        });

    I.commands.add(
        {"render.reset_post_history",
         "Start again the history of the custom post passes that read their own output of the frame before "
         "(fa_history).",
         "A custom post material whose snippet calls fa_history(uv) (trails, feedback, accumulation; "
         "docs/shaders/SHADERS_POST.md, \"History\") keeps its output of the frame before. This forgets it for one "
         "camera "
         "(`entity`) or every camera: from the next frame fa_history_valid is false and fa_history(uv) gives the "
         "picture, so the "
         "effect starts clean. The renderer already does it by itself in the first frame, after a resize or a change "
         "of render "
         "scale, when a camera was not drawn in the frame before, and when the scene or the world's clock jumps; call "
         "it at a cut "
         "the renderer cannot see (a camera switch inside one scene). Nothing is freed: the images stay for the next "
         "frame. "
         "Result: {reset: \"all\" or the camera}. Example: render.reset_post_history {}" FA_COMMAND_DETAILS
         "A camera without such passes is accepted and nothing changes. Errors: `invalid_arguments` for an `entity` "
         "that is not a string; `not_found` for an `entity` that does not "
         "exist; `unavailable` without graphics (graphics=false). The same is Renderer::reset_post_history in C++.",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"The camera (id or name). Default: every camera."}}})"),
         false, "game"},
        [&I](const Json& a) {
            check_args_known(a, {"entity"}, "render.reset_post_history");
            const bool one = a.is_object() && a.contains("entity") && !a["entity"].is_null();
            if (one &&
                !a["entity"].is_string())  // never a get<string> on another type: it would throw out of the handler
                throw CommandError("invalid_arguments",
                                   std::string("render.reset_post_history: `entity` is a string (the camera's id or "
                                               "name), got ") +
                                       a["entity"].type_name() + ".",
                                   "Pass the camera as \"entity\": \"Main Camera\", or leave `entity` out to reset "
                                   "every camera. scene.list_entities shows the ids.");
            const Entity camera = one ? need_entity(I.world, a, "entity") : kNullEntity;
            const std::string cameraName = one ? a["entity"].get<std::string>() : std::string("all");
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError("unavailable",
                                   "No renderer: the engine runs with graphics=false, so no pass keeps a history.",
                                   "Run with graphics (headless needs Mesa/EGL on Linux), not graphics=false.");
            I.renderer->reset_post_history(one ? camera.bits() : 0);
            return Json::object({{"reset", cameraName}});
        });

    register_gpu_backend_commands(engine, I);  // graphics.backend (P9e2)

    // Capabilities (capability.h): what each command does outside the engine's memory.
    declare_command_capabilities(I.commands, {
                                                 {"render.output", capability_sets::reads()},
                                                 {"render.reset_post_history", capability_sets::changes_state()},
                                                 {"render.supports", capability_sets::reads()},
                                                 {"render.upscaler", capability_sets::changes_state()},
                                                 {"render.latency", capability_sets::changes_state()},
                                                 {"render.frame_generation", capability_sets::changes_state()},
                                                 {"render.ray_tracing", capability_sets::changes_state()},
                                                 {"render.path_tracer", capability_sets::changes_state()},
                                                 {"render.pathtrace", capability_sets::changes_state()},
                                                 {"render.dynamic_resolution", capability_sets::changes_state()},
                                                 {"graphics.preset", capability_sets::changes_state()},
                                                 {"graphics.detect", capability_sets::reads()},
                                                 {"render.material_cost", capability_sets::reads()},
                                                 {"render.probes", capability_sets::reads()},
                                                 {"render.gi_grid", capability_sets::reads()},
                                                 {"render.gi2d_field", capability_sets::changes_state()},
                                                 {"render.occlusion", capability_sets::changes_state()},
                                                 {"render.probe_refresh", capability_sets::changes_state()},
                                                 {"render.light_probes", capability_sets::reads()},
                                                 {"render.debug_view", capability_sets::changes_state()},
                                                 {"game.screenshot", capability_sets::changes_state()},
                                                 {"render.inspect", capability_sets::reads()},
                                                 {"render.pick", capability_sets::reads()},
                                                 {"render.frame_graph", capability_sets::reads()},
                                             });
}

}  // namespace fa
