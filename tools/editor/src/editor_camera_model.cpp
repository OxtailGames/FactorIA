#include "editor_camera_model.h"

#include <algorithm>
#include <cmath>

#include "sidecar_name.h"

namespace fa::editor {
namespace {

constexpr float kLookDegreesPerPixel = 0.25f;
constexpr float kNotchStep = 1.15f;  // one wheel notch brings the picture this much closer
constexpr double kFrameMargin = 1.25;

double radians(double degrees) { return degrees * 3.14159265358979323846 / 180.0; }
double tan_half(float fov) { return std::tan(radians(double(fov)) * 0.5); }
bool finite3(const DVec3& v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }
DVec3 plus(const DVec3& at, Vec3 dir, double by) {
    return {at.x + double(dir.x) * by, at.y + double(dir.y) * by, at.z + double(dir.z) * by};
}
double along(const DVec3& v, Vec3 dir) { return v.x * double(dir.x) + v.y * double(dir.y) + v.z * double(dir.z); }
float wrap_degrees(float a) {
    const float w = std::fmod(a, 360.0f);
    return w > 180.0f ? w - 360.0f : w < -180.0f ? w + 360.0f : w;
}
// The angles of a direction: yaw 0 / pitch 0 is -Z. A straight up or down direction keeps yaw 0.
void angles_of(Vec3 dir, float& yawOut, float& pitchOut) {
    const float len = length(dir);
    const Vec3 d = len > 1e-6f && std::isfinite(len) ? dir / len : Vec3{0, 0, -1};
    pitchOut = float(std::asin(std::clamp(double(d.y), -1.0, 1.0)) * 180.0 / 3.14159265358979323846);
    const bool vertical = std::fabs(d.x) < 1e-4f && std::fabs(d.z) < 1e-4f;
    yawOut = vertical ? 0.0f : float(std::atan2(double(-d.x), double(-d.z)) * 180.0 / 3.14159265358979323846);
}
// A turned view is a perspective one that shows what the orthographic one showed at the pivot.
void to_perspective(EditorCamera& c) {
    if (!c.orthographic) return;
    c.distance = std::clamp(c.halfHeight / tan_half(c.fov), EditorCamera::kMinDistance, EditorCamera::kMaxDistance);
    c.orthographic = false;
}

}  // namespace

Vec3 EditorCamera::forward() const {
    const double y = radians(yaw), p = radians(pitch);
    return {float(-std::sin(y) * std::cos(p)), float(std::sin(p)), float(-std::cos(y) * std::cos(p))};
}

Vec3 EditorCamera::right() const {
    const double y = radians(yaw);
    return {float(std::cos(y)), 0.0f, float(-std::sin(y))};
}

Vec3 EditorCamera::up() const { return normalize(cross(right(), forward())); }

DVec3 EditorCamera::eye() const { return orthographic ? pivot : plus(pivot, forward(), -distance); }

Quat EditorCamera::rotation() const { return Quat::from_euler_deg({pitch, yaw, 0.0f}); }

ViewCamera EditorCamera::view() const {
    ViewCamera v;
    v.position = eye();
    v.rotation = rotation();
    v.orthographic = orthographic;
    v.fov = fov;
    v.halfHeight = float(halfHeight);
    v.nearPlane = float(std::clamp(distance * 0.005, 0.01, 1.0));
    v.farPlane = float(orthographic ? std::max({1000.0, halfHeight * 8.0, distance * 4.0})
                                    : std::max(1000.0, distance * 8.0));
    return v;
}

EditorCamera EditorCamera::from_perspective(const DVec3& from, Vec3 forwardDir, float fovDeg, double range) {
    EditorCamera c;
    c.orthographic = false;
    c.fov = std::isfinite(fovDeg) ? std::clamp(fovDeg, 1.0f, 170.0f) : 60.0f;
    angles_of(forwardDir, c.yaw, c.pitch);
    c.distance = std::isfinite(range) ? std::clamp(range, kMinDistance, kMaxDistance) : 10.0;
    c.pivot = plus(finite3(from) ? from : DVec3{}, c.forward(), c.distance);
    c.halfHeight = std::clamp(c.distance * tan_half(c.fov), kMinHalfHeight, kMaxHalfHeight);
    return c;
}

EditorCamera EditorCamera::from_orthographic(const DVec3& from, Vec3 forwardDir, double half) {
    EditorCamera c;
    c.orthographic = true;
    angles_of(forwardDir, c.yaw, c.pitch);
    c.halfHeight = std::isfinite(half) ? std::clamp(half, kMinHalfHeight, kMaxHalfHeight) : 360.0;
    c.pivot = finite3(from) ? from : DVec3{};
    c.distance = std::clamp(c.halfHeight / tan_half(c.fov), kMinDistance, kMaxDistance);
    return c;
}

void EditorCamera::pan(float dx, float dy, float viewHeightPx) {
    if (!(viewHeightPx >= 1.0f) || !std::isfinite(dx) || !std::isfinite(dy)) return;
    const double half = orthographic ? halfHeight : distance * tan_half(fov);
    const double perPixel = 2.0 * half / double(viewHeightPx);
    pivot = plus(plus(pivot, right(), -double(dx) * perPixel), up(), double(dy) * perPixel);
}

void EditorCamera::orbit(float dx, float dy, const DVec3& center) {
    if (!std::isfinite(dx) || !std::isfinite(dy) || !finite3(center)) return;
    to_perspective(*this);
    // Where the eye is as seen from `center`, in the camera's own axes: the same after the turn, so the center stays put.
    const DVec3 from = eye() - center;
    const double side = along(from, right()), rise = along(from, up()), ahead = along(from, forward());
    yaw = wrap_degrees(yaw - dx * kLookDegreesPerPixel);
    pitch = std::clamp(pitch - dy * kLookDegreesPerPixel, -90.0f, 90.0f);
    const DVec3 at = plus(plus(plus(center, right(), side), up(), rise), forward(), ahead);
    pivot = plus(at, forward(), distance);
}

void EditorCamera::look(float dx, float dy) {
    if (!std::isfinite(dx) || !std::isfinite(dy)) return;
    to_perspective(*this);
    const DVec3 at = eye();
    yaw = wrap_degrees(yaw - dx * kLookDegreesPerPixel);
    pitch = std::clamp(pitch - dy * kLookDegreesPerPixel, -90.0f, 90.0f);
    pivot = plus(at, forward(), distance);
}

void EditorCamera::zoom_at(float notches, float nx, float ny, float aspect) {
    if (!std::isfinite(notches) || !std::isfinite(nx) || !std::isfinite(ny) || !std::isfinite(aspect)) return;
    const double factor = std::pow(double(kNotchStep), -double(std::clamp(notches, -20.0f, 20.0f)));
    double& size = orthographic ? halfHeight : distance;
    const double before = size;
    const double after = orthographic ? std::clamp(before * factor, kMinHalfHeight, kMaxHalfHeight)
                                      : std::clamp(before * factor, kMinDistance, kMaxDistance);
    const double half = orthographic ? before : before * tan_half(fov);
    const DVec3 under =
        plus(plus(pivot, right(), double(nx) * half * double(std::max(aspect, 0.0f))), up(), double(ny) * half);
    const double k = after / before;
    pivot = {under.x + (pivot.x - under.x) * k, under.y + (pivot.y - under.y) * k,
             under.z + (pivot.z - under.z) * k};
    size = after;
}

void EditorCamera::fly(float ahead, float side, float rise, float seconds, bool fast) {
    if (!(seconds > 0.0f) || !std::isfinite(ahead) || !std::isfinite(side) || !std::isfinite(rise)) return;
    if (ahead == 0.0f && side == 0.0f && rise == 0.0f) return;
    to_perspective(*this);
    const double step = double(speed) * (fast ? 4.0 : 1.0) * double(std::min(seconds, 0.25f));
    pivot = plus(plus(pivot, forward(), double(ahead) * step), right(), double(side) * step);
    pivot.y += double(rise) * step;
}

void EditorCamera::change_speed(float notches) {
    if (!std::isfinite(notches)) return;
    speed = std::clamp(speed * std::pow(1.25f, std::clamp(notches, -20.0f, 20.0f)), kMinSpeed, kMaxSpeed);
}

void EditorCamera::frame(const DVec3& lo, const DVec3& hi, float aspect, double minHalf) {
    if (!finite3(lo) || !finite3(hi) || !std::isfinite(aspect) || !std::isfinite(minHalf)) return;
    const float wide = std::max(aspect, 0.05f);
    const double least = std::max(minHalf, kMinHalfHeight);
    const DVec3 half{std::fabs(hi.x - lo.x) * 0.5, std::fabs(hi.y - lo.y) * 0.5, std::fabs(hi.z - lo.z) * 0.5};
    pivot = {(lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, (lo.z + hi.z) * 0.5};
    if (orthographic) {
        // What the box covers along the picture's own two axes.
        const Vec3 r = right(), u = up();
        const double w = half.x * std::fabs(r.x) + half.y * std::fabs(r.y) + half.z * std::fabs(r.z);
        const double h = half.x * std::fabs(u.x) + half.y * std::fabs(u.y) + half.z * std::fabs(u.z);
        halfHeight = std::clamp(std::max({h, w / double(wide), least}) * kFrameMargin, kMinHalfHeight, kMaxHalfHeight);
        distance = std::clamp(halfHeight / tan_half(fov), kMinDistance, kMaxDistance);
    } else {
        const double radius = std::max(std::sqrt(half.x * half.x + half.y * half.y + half.z * half.z), least);
        const double tight = std::atan(tan_half(fov) * std::min(1.0, double(wide)));  // the narrower half angle
        distance = std::clamp(radius / std::sin(tight) * 1.05, kMinDistance, kMaxDistance);
        halfHeight = std::clamp(distance * tan_half(fov), kMinHalfHeight, kMaxHalfHeight);
        speed = std::clamp(float(radius * 2.0), kMinSpeed, kMaxSpeed);
    }
}

void EditorCamera::set_preset(CameraPreset which) {
    if (which == CameraPreset::Perspective) {
        to_perspective(*this);
        return;
    }
    if (!orthographic)
        halfHeight = std::clamp(distance * tan_half(fov), kMinHalfHeight, kMaxHalfHeight);
    orthographic = true;
    yaw = which == CameraPreset::Side ? 90.0f : 0.0f;
    pitch = which == CameraPreset::Top ? -90.0f : 0.0f;
}

CameraPreset EditorCamera::preset() const {
    if (!orthographic) return CameraPreset::Perspective;
    if (std::fabs(pitch + 90.0f) < 0.01f && std::fabs(yaw) < 0.01f) return CameraPreset::Top;
    if (std::fabs(pitch) < 0.01f && std::fabs(yaw - 90.0f) < 0.01f) return CameraPreset::Side;
    if (std::fabs(pitch) < 0.01f && std::fabs(yaw) < 0.01f) return CameraPreset::Front;
    return CameraPreset::Perspective;
}

Json EditorCamera::to_json() const {
    // Three decimals: enough for a place to look from, and a file that does not change in its last digits.
    auto round3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
    return Json::object({{"format", "factoria.editor-view/1"},
                         {"orthographic", orthographic},
                         {"pivot", Json::array({round3(pivot.x), round3(pivot.y), round3(pivot.z)})},
                         {"yaw", round3(yaw)},
                         {"pitch", round3(pitch)},
                         {"distance", round3(distance)},
                         {"halfHeight", round3(halfHeight)},
                         {"fov", round3(fov)},
                         {"speed", round3(speed)}});
}

bool EditorCamera::from_json(const Json& j, EditorCamera& out, std::string* error) {
    auto fail = [&](const std::string& what) {
        if (error) *error = what;
        return false;
    };
    if (!j.is_object()) return fail("the file is not a JSON object");
    if (!j.contains("format") || j["format"] != "factoria.editor-view/1")
        return fail("/format: must be \"factoria.editor-view/1\"");
    EditorCamera c;
    auto number = [&](const char* key, double lo, double hi, double& into) {
        if (!j.contains(key) || !j[key].is_number()) return false;
        const double v = j[key].get<double>();
        if (!std::isfinite(v)) return false;
        into = std::clamp(v, lo, hi);
        return true;
    };
    if (!j.contains("orthographic") || !j["orthographic"].is_boolean()) return fail("/orthographic: must be a boolean");
    c.orthographic = j["orthographic"].get<bool>();
    if (!j.contains("pivot") || !j["pivot"].is_array() || j["pivot"].size() != 3)
        return fail("/pivot: must be [x, y, z]");
    double p[3];
    for (std::size_t i = 0; i < 3; ++i) {
        const Json& v = j["pivot"][i];
        if (!v.is_number() || !std::isfinite(v.get<double>()))
            return fail("/pivot/" + std::to_string(i) + ": must be a number");
        p[i] = std::clamp(v.get<double>(), -1e12, 1e12);
    }
    c.pivot = {p[0], p[1], p[2]};
    double yawIn = 0, pitchIn = 0, distanceIn = 0, halfIn = 0, fovIn = 0, speedIn = 0;
    if (!number("yaw", -360.0, 360.0, yawIn)) return fail("/yaw: must be a number of degrees");
    if (!number("pitch", -90.0, 90.0, pitchIn)) return fail("/pitch: must be a number of degrees");
    if (!number("distance", kMinDistance, kMaxDistance, distanceIn)) return fail("/distance: must be a number");
    if (!number("halfHeight", kMinHalfHeight, kMaxHalfHeight, halfIn)) return fail("/halfHeight: must be a number");
    if (!number("fov", 1.0, 170.0, fovIn)) return fail("/fov: must be a number of degrees");
    if (!number("speed", double(kMinSpeed), double(kMaxSpeed), speedIn)) return fail("/speed: must be a number");
    c.yaw = wrap_degrees(float(yawIn));
    c.pitch = float(pitchIn);
    c.distance = distanceIn;
    c.halfHeight = halfIn;
    c.fov = float(fovIn);
    c.speed = float(speedIn);
    out = c;
    return true;
}

std::string camera_file_name(const std::string& sceneRelPath) {
    if (sceneRelPath.empty()) return {};
    return ".factoria/editor-view/" + sidecar_name(sceneRelPath) + ".json";
}

const char* preset_name(CameraPreset preset) {
    switch (preset) {
        case CameraPreset::Front: return "Front";
        case CameraPreset::Side: return "Side";
        case CameraPreset::Top: return "Top";
        case CameraPreset::Perspective: break;
    }
    return "Perspective";
}

}  // namespace fa::editor
