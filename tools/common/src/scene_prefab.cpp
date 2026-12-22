#include "scene_prefab.h"

#include <algorithm>
#include <cmath>

#include "fa/core/image_float.h"
#include "fa/core/math.h"

namespace fa::assets_detail {

namespace {

double rounded(double v) {
    const double r = std::round(v * 1e5) / 1e5;
    return r == 0.0 ? 0.0 : r;  // never -0
}

Json triple(Vec3 v) { return Json::array({rounded(v.x), rounded(v.y), rounded(v.z)}); }

struct Placed {
    Vec3 position{0, 0, 0};
    Quat rotation;
};

// Where a node is at rest, in the space of the model.
Placed placed(const GltfScene& scene, int node) {
    Placed out;
    for (int at = node; at >= 0; at = scene.nodes[std::size_t(at)].parent) {
        const GltfSceneNode& n = scene.nodes[std::size_t(at)];
        const Vec3 scaled{out.position.x * n.scale.x, out.position.y * n.scale.y, out.position.z * n.scale.z};
        const Vec3 turned = n.rotation.rotate(scaled);
        out.position = {turned.x + n.translation.x, turned.y + n.translation.y, turned.z + n.translation.z};
        out.rotation = normalize(n.rotation * out.rotation);
    }
    return out;
}

double clamped(double v, double low, double high) { return rounded(std::clamp(v, low, high)); }

constexpr double kDegrees = 180.0 / 3.141592653589793;

Json camera_component(const GltfSceneCamera& c) {
    Json out = Json::object({{"projection", c.orthographic ? "orthographic" : "perspective"}, {"primary", false}});
    if (c.orthographic)
        out["orthoSize"] = clamped(c.ymag, 0.0, 100000.0);
    else
        out["fov"] = clamped(double(c.yfov) * kDegrees, 1.0, 179.0);
    out["nearPlane"] = clamped(c.znear, 0.001, 100000.0);
    if (c.zfar > c.znear) out["farPlane"] = clamped(c.zfar, 0.01, 1000000.0);
    return out;
}

Json light_component(const GltfSceneLight& l) {
    const char* type = l.type == GltfLightType::Directional ? "directional"
                       : l.type == GltfLightType::Spot      ? "spot"
                                                            : "point";
    // GltfSceneLight's colour is linear, Light.color is sRGB like every colour of a component.
    Json color = Json::array({rounded(linear_to_srgb(l.color.r)), rounded(linear_to_srgb(l.color.g)),
                              rounded(linear_to_srgb(l.color.b)), 1.0});
    Json out =
        Json::object({{"type", type}, {"color", std::move(color)}, {"intensity", clamped(l.intensity, 0.0, 1000.0)}});
    if (l.type != GltfLightType::Directional && l.range > 0) out["range"] = clamped(l.range, 0.01, 100000.0);
    if (l.type == GltfLightType::Spot) {
        out["spotAngle"] = clamped(double(l.outerCone) * kDegrees, 1.0, 89.0);
        out["innerAngle"] = clamped(double(l.innerCone) * kDegrees, 0.0, 89.0);
    }
    return out;
}

}  // namespace

Json scene_prefab(const GltfScene& scene, const std::string& name, const std::string& modelPath) {
    Json components = Json::object({{"Transform", Json::object()}});
    if (!scene.meshes.empty()) components["MeshRenderer"] = Json::object({{"mesh", modelPath}});
    if (!scene.clips.empty()) {
        Json animator = Json::object({{"clip", scene.clips.front().name}});
        if (scene.meshes.empty()) animator["model"] = modelPath;
        components["Animator"] = std::move(animator);
    }
    Json children = Json::array();
    for (std::size_t i = 0; i < scene.nodes.size(); ++i) {
        const GltfSceneNode& node = scene.nodes[i];
        auto child = [&](const char* component, Json value, const std::string& label) {
            const Placed at = placed(scene, int(i));
            Json transform =
                Json::object({{"position", triple(at.position)}, {"rotation", triple(at.rotation.to_euler_deg())}});
            Json parts = Json::object({{"Transform", std::move(transform)}});
            parts[component] = std::move(value);
            children.push_back(Json::object({{"name", label}, {"components", std::move(parts)}}));
        };
        if (node.camera >= 0) {
            const GltfSceneCamera& camera = scene.cameras[std::size_t(node.camera)];
            child("Camera", camera_component(camera), camera.name.empty() ? "Camera" : camera.name);
        }
        if (node.light >= 0) {
            const GltfSceneLight& light = scene.lights[std::size_t(node.light)];
            child("Light", light_component(light), light.name.empty() ? "Light" : light.name);
        }
    }
    Json entity = Json::object({{"name", name}, {"components", std::move(components)}});
    if (!children.empty()) entity["children"] = std::move(children);
    return Json::object({{"format", "factoria.prefab/1"}, {"entity", std::move(entity)}});
}

}  // namespace fa::assets_detail
