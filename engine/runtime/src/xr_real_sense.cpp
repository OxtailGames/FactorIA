// The real world's depth and light (xr_real_sense.h).
#include "xr_real_sense.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr int kSimulatedSide = 128, kMostSimulatedSide = 512;
constexpr std::size_t kMostBoxes = 256;
constexpr const char* kDepthExample =
    "Example: {\"depth\": {\"meters\": 3, \"boxes\": [{\"at\": [0.25, 0.25, 0.75, 0.75], \"meters\": 0.8}]}}; false "
    "takes it away.";
constexpr const char* kLightExample =
    "Example: {\"light\": {\"ambient\": [0.2, 0.2, 0.25], \"direction\": [0.3, 1, 0.2], \"color\": [1, 0.9, 0.8], "
    "\"intensity\": 1.5}}; false takes it away.";

[[noreturn]] void refuse(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", "xr.simulate: " + message, hint);
}

void known(const Json& object, const std::vector<std::string>& keys, const std::string& where,
           const std::string& example) {
    if (!object.is_object()) refuse("'" + where + "' must be an object", example);
    for (auto it = object.begin(); it != object.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            refuse("there is no '" + it.key() + "' in '" + where + "'", did_you_mean(it.key(), keys));
}

float number(const Json& value, const std::string& where, double low, double high, const std::string& example) {
    const double v = value.is_number() ? value.get<double>() : 0.0;
    if (!value.is_number() || !(v >= low && v <= high))
        refuse("'" + where + "' must be a number from " + Json(low).dump() + " to " + Json(high).dump() + ", got " +
                   value.dump().substr(0, 40),
               example);
    return static_cast<float>(v);
}

Vec3 vector(const Json& value, const std::string& where, double low, double high, const std::string& example) {
    if (!value.is_array() || value.size() != 3)
        refuse("'" + where + "' must be three numbers, got " + value.dump().substr(0, 40), example);
    return {number(value[0], where + "[0]", low, high, example), number(value[1], where + "[1]", low, high, example),
            number(value[2], where + "[2]", low, high, example)};
}

bool taken_away(const Json& value) { return value.is_null() || (value.is_boolean() && !value.get<bool>()); }

u64 next_serial() {
    static u64 serial = 0;  // the game's thread only
    return ++serial;
}

}  // namespace

SimulatedDepth xr_simulated_depth(const Json& value) {
    SimulatedDepth out;
    if (taken_away(value)) return out;
    known(value, {"meters", "boxes", "size", "offset"}, "depth", kDepthExample);
    int width = kSimulatedSide, height = kSimulatedSide;
    if (auto it = value.find("size"); it != value.end()) {
        if (!it->is_array() || it->size() != 2) refuse("'depth.size' must be [width, height]", kDepthExample);
        width = static_cast<int>(number((*it)[0], "depth.size[0]", 8, kMostSimulatedSide, kDepthExample));
        height = static_cast<int>(number((*it)[1], "depth.size[1]", 8, kMostSimulatedSide, kDepthExample));
    }
    float all = 0.0f;  // not measured
    if (auto it = value.find("meters"); it != value.end()) all = number(*it, "depth.meters", 0, 1000, kDepthExample);
    if (auto it = value.find("offset"); it != value.end())
        out.offset = vector(*it, "depth.offset", -1, 1, kDepthExample);
    const std::size_t side = static_cast<std::size_t>(width) * static_cast<std::size_t>(height);
    auto picture = std::make_shared<real_depth::Picture>();
    picture->width = width;
    picture->height = height;
    picture->meters.assign(side, all);
    if (auto it = value.find("boxes"); it != value.end()) {
        if (!it->is_array() || it->size() > kMostBoxes)
            refuse("'depth.boxes' must be a list of at most 256 boxes", kDepthExample);
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& box = (*it)[i];
            const std::string where = "depth.boxes[" + std::to_string(i) + "]";
            known(box, {"at", "meters"}, where, kDepthExample);
            if (!box.contains("at") || !box["at"].is_array() || box["at"].size() != 4 || !box.contains("meters"))
                refuse("'" + where + "' must be {\"at\": [left, top, right, bottom], \"meters\": m}", kDepthExample);
            std::array<float, 4> at{};
            for (std::size_t k = 0; k < at.size(); ++k)
                at[k] = number(box["at"][k], where + ".at[" + std::to_string(k) + "]", 0, 1, kDepthExample);
            const float meters = number(box["meters"], where + ".meters", 0, 1000, kDepthExample);
            // A texel is in the box when its centre is.
            for (int y = 0; y < height; ++y) {
                const float v = (static_cast<float>(y) + 0.5f) / static_cast<float>(height);
                if (v < at[1] || v > at[3]) continue;
                for (int x = 0; x < width; ++x) {
                    const float u = (static_cast<float>(x) + 0.5f) / static_cast<float>(width);
                    if (u >= at[0] && u <= at[2])
                        picture->meters[static_cast<std::size_t>(y) * static_cast<std::size_t>(width) +
                                        static_cast<std::size_t>(x)] = meters;
                }
            }
        }
    }
    picture->meters.insert(picture->meters.end(), picture->meters.begin(), picture->meters.end());  // the other eye's
    picture->serial = next_serial();
    out.picture = std::move(picture);
    return out;
}

real_light::Estimate xr_simulated_light(const Json& value) {
    real_light::Estimate out;
    if (taken_away(value)) return out;
    known(value, {"ambient", "direction", "color", "intensity"}, "light", kLightExample);
    out.valid = true;
    out.ambient = Vec3{0.2f, 0.2f, 0.2f};
    if (auto it = value.find("ambient"); it != value.end())
        out.ambient = vector(*it, "light.ambient", 0, 16, kLightExample);
    Vec3 color{1, 1, 1};
    if (auto it = value.find("color"); it != value.end()) color = vector(*it, "light.color", 0, 16, kLightExample);
    float intensity = 1.0f;
    if (auto it = value.find("intensity"); it != value.end())
        intensity = number(*it, "light.intensity", 0, 16, kLightExample);
    out.mainColor = real_light::clamped(color * intensity);
    if (auto it = value.find("direction"); it != value.end()) {
        const Vec3 to = vector(*it, "light.direction", -1.0e3, 1.0e3, kLightExample);
        if (!(dot(to, to) > 1.0e-8f))
            refuse("'light.direction' points nowhere", "It is the way to the light: [0, 1, 0] is straight above.");
        out.toMain = normalize(to);
        out.hasMain = true;
    }
    return out;
}

real_depth::Frame xr_simulated_depth_frame(const SimulatedDepth& depth, const xr::FrameData& data) {
    real_depth::Frame out;
    if (!depth.picture || data.eyeCount != 2) return out;
    out.picture = depth.picture;
    for (std::size_t i = 0; i < out.views.size(); ++i) {
        const xr::Eye& eye = data.eyes[i];
        real_depth::View& view = out.views[i];
        view.pose = eye.pose;
        view.pose.position = eye.pose.position + data.head.orientation.rotate(depth.offset);
        view.left = eye.fov.left;
        view.right = eye.fov.right;
        view.up = eye.fov.up;
        view.down = eye.fov.down;
    }
    return out;
}

namespace {

// The samples of one axis of a picture that the tangents lo..hi can fall on. `from` is the tangent of the picture's
// first edge and `extent` how far the tangents run to the other (negative downwards). None: first > last.
void samples_between(float lo, float hi, float from, float extent, int count, int& first, int& last) {
    const float n = static_cast<float>(count);
    const float a = (lo - from) / extent * n - 0.5f, b = (hi - from) / extent * n - 0.5f;
    first = static_cast<int>(std::clamp(std::floor(std::min(a, b)), 0.0f, n));
    last = static_cast<int>(std::clamp(std::ceil(std::max(a, b)), -1.0f, n - 1.0f));
}

}  // namespace

real_depth::Frame xr_without_hands(const real_depth::Frame& frame,
                                   const std::array<xr::HandState, xr::kHandCount>& hands) {
    if (!frame.picture || frame.picture->meters.empty()) return frame;
    // Balls that hold the hands: each joint of a tracked hand, or one around a controller's grip.
    struct Ball {
        Vec3 at;
        float radius;
    };
    constexpr float kMargin = 0.03f;  // a measured hand is wider than its bones say
    std::vector<Ball> balls;
    for (const xr::HandState& hand : hands) {
        if (hand.joints.active) {
            for (const xr::Joint& j : hand.joints.joints) balls.push_back({j.position, j.radius + kMargin});
        } else if (hand.grip.pose.positionValid) {
            balls.push_back({hand.grip.pose.position, 0.08f});
        }
    }
    if (balls.empty()) return frame;
    const real_depth::Picture& in = *frame.picture;
    const std::size_t side =
        static_cast<std::size_t>(std::max(in.width, 0)) * static_cast<std::size_t>(std::max(in.height, 0));
    if (side == 0 || in.meters.size() < 2 * side) return frame;
    std::shared_ptr<real_depth::Picture> out;
    for (std::size_t view = 0; view < frame.views.size(); ++view) {
        const real_depth::View& v = frame.views[view];
        const float left = det::tan(v.left), right = det::tan(v.right), up = det::tan(v.up), down = det::tan(v.down);
        const float across = right - left, downward = down - up;
        if (!std::isfinite(across) || !std::isfinite(downward) || across == 0.0f || downward == 0.0f) continue;
        const Quat back = v.pose.orientation.conjugate();
        for (const Ball& ball : balls) {
            // Only the samples the ball can fall on are visited: the rectangle around it, as this view sees it.
            const Vec3 c = back.rotate(ball.at - v.pose.position);
            const float ahead = -c.z, r = ball.radius;
            if (!std::isfinite(c.x) || !std::isfinite(c.y) || !(ahead + r > 0.0f)) continue;
            int x0 = 0, x1 = in.width - 1, y0 = 0, y1 = in.height - 1;
            if (ahead - r > 0.01f) {  // else it reaches the view's own place: anywhere in the picture
                const float nearest = ahead - r, farthest = ahead + r;
                samples_between(std::min((c.x - r) / nearest, (c.x - r) / farthest),
                                std::max((c.x + r) / nearest, (c.x + r) / farthest), left, across, in.width, x0, x1);
                samples_between(std::min((c.y - r) / nearest, (c.y - r) / farthest),
                                std::max((c.y + r) / nearest, (c.y + r) / farthest), up, downward, in.height, y0, y1);
            }
            for (int y = y0; y <= y1; ++y) {
                for (int x = x0; x <= x1; ++x) {
                    const std::size_t i = view * side +
                                          static_cast<std::size_t>(y) * static_cast<std::size_t>(in.width) +
                                          static_cast<std::size_t>(x);
                    const float z = out ? out->meters[i] : in.meters[i];
                    if (!(z > 0.0f)) continue;
                    const float u = (static_cast<float>(x) + 0.5f) / static_cast<float>(in.width);
                    const float w = (static_cast<float>(y) + 0.5f) / static_cast<float>(in.height);
                    const Vec3 ray{left + across * u, up + downward * w, -1.0f};
                    const Vec3 d = v.pose.position + v.pose.orientation.rotate(ray * z) - ball.at;
                    if (!(dot(d, d) <= r * r)) continue;
                    if (!out) out = std::make_shared<real_depth::Picture>(in);
                    out->meters[i] = 0.0f;
                }
            }
        }
    }
    if (!out) return frame;
    out->serial = next_serial();
    real_depth::Frame cut = frame;
    cut.picture = std::move(out);
    return cut;
}

void RealLightShown::update(const real_light::Estimate& now, bool wanted, double seconds) {
    constexpr double kSeconds = 0.4;  // two thirds of a change are done in this long
    const float k = static_cast<float>(1.0 - det::f64::exp(-std::clamp(seconds, 0.0, 0.25) / kSeconds));
    if (wanted && now.valid) {
        if (weight <= 0.0f) {
            light = now;
        } else {
            light.ambient = lerp(light.ambient, now.ambient, k);
            if (now.hasMain) {
                if (light.hasMain) {
                    const Vec3 to = lerp(light.toMain, now.toMain, k);
                    // Between two opposite ways there is no turn to follow: it takes the new one.
                    light.toMain = dot(light.toMain, now.toMain) > -0.99f ? normalize(to) : now.toMain;
                    light.mainColor = lerp(light.mainColor, now.mainColor, k);
                } else {
                    light.toMain = now.toMain;
                    light.mainColor = now.mainColor * k;
                }
            } else {
                light.mainColor = light.mainColor * (1.0f - k);
            }
            light.hasMain = light.hasMain || now.hasMain;
            light.valid = true;
        }
        weight += (1.0f - weight) * k;
        if (weight > 0.99f) weight = 1.0f;
        return;
    }
    weight *= 1.0f - k;
    if (weight < 0.01f) {
        weight = 0.0f;
        light = {};
    }
}

}  // namespace fa
