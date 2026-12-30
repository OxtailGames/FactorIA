// The editor's own camera: where the Viewport looks from while the scene is being edited. Plain numbers and moves (pan, zoom at
// the pointer, orbit, look, fly, frame a box, the preset views) with no window and no Editor, so tests call it directly. It is
// never a component: the renderer is given view() (fa/render/view_camera.h).
//
// The camera looks at `pivot` from `distance` away (perspective) or shows `halfHeight` world units above and below it
// (orthographic). yaw 0 / pitch 0 looks down -Z; pitch stays within -90..90, so the picture never turns upside down. Positions are
// scene coordinates (World::to_absolute), so a floating-origin rebase does not move it.
#pragma once

#include <string>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/render/view_camera.h"

namespace fa::editor {

enum class CameraPreset { Perspective, Front, Side, Top };

struct EditorCamera {
    static constexpr double kMinDistance = 0.05, kMaxDistance = 1e7;
    static constexpr double kMinHalfHeight = 0.01, kMaxHalfHeight = 1e7;
    static constexpr float kMinSpeed = 0.05f, kMaxSpeed = 5000.0f;

    DVec3 pivot{};
    float yaw = 0.0f, pitch = 0.0f;  // degrees
    double distance = 10.0;          // perspective
    double halfHeight = 360.0;       // orthographic
    bool orthographic = true;
    float fov = 60.0f;   // vertical degrees
    float speed = 5.0f;  // flying, world units per second

    // The basis of the picture.
    Vec3 forward() const;
    Vec3 right() const;
    Vec3 up() const;
    DVec3
    eye() const;  // perspective: distance behind the pivot; orthographic: the pivot (the depth range is around it)
    Quat rotation() const;
    ViewCamera view() const;

    // From where a camera stands: `eye` looking along `forwardDir`. Perspective: the pivot is `range` ahead. Orthographic: the
    // pivot is where the camera stands, `half` units above and below it in view. Roll is dropped.
    static EditorCamera from_perspective(const DVec3& eye, Vec3 forwardDir, float fovDeg, double range);
    static EditorCamera from_orthographic(const DVec3& eye, Vec3 forwardDir, double half);

    // Drags, in pixels of a picture `viewHeightPx` high (+y down). The picture follows the pointer.
    void pan(float dx, float dy, float viewHeightPx);
    // Turns around `center` (the selection, or the pivot), which keeps its place in the picture. An orthographic view becomes
    // a perspective one that shows the same size.
    void orbit(float dx, float dy, const DVec3& center);
    void look(float dx, float dy);  // turns the head: the eye stays (orthographic becomes perspective)
    // Wheel notches (+ closer) with the pointer at (nx, ny) of the picture (-1..1, +y up) of width / height `aspect`: what is
    // under the pointer at the pivot's depth stays under it, and the eye never goes through the pivot.
    void zoom_at(float notches, float nx, float ny, float aspect);
    // Keys held for `seconds`: +ahead, +side (right), +rise (world up), each -1..1. An orthographic view becomes perspective.
    void fly(float ahead, float side, float rise, float seconds, bool fast);
    void change_speed(float notches);
    // The box fills the picture (with a margin); `minHalf` is the smallest half size shown, so a point or a flat box is not
    // looked at from inside. A box with a number that is not finite changes nothing.
    void frame(const DVec3& lo, const DVec3& hi, float aspect, double minHalf);
    // Front, side and top are orthographic; perspective keeps what is in the middle at the same size.
    void set_preset(CameraPreset preset);
    CameraPreset preset() const;  // which of the four this looks like (Perspective for any other turned view)

    Json to_json() const;
    // False (and *error, "/pitch: ...") when `j` is not a camera; `out` is then untouched.
    static bool from_json(const Json& j, EditorCamera& out, std::string* error);
};

// The file under the project's .factoria/ that keeps the camera of one scene (`sceneRelPath`: project-relative, UTF-8). Two
// scenes of the same file name in different folders get different files; "" for no scene.
std::string camera_file_name(const std::string& sceneRelPath);

const char* preset_name(CameraPreset preset);  // "Perspective", "Front", "Side", "Top"

}  // namespace fa::editor
