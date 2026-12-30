#include "fa/scene/component_features.h"

#include <array>

#include "fa/core/reflect.h"

namespace fa {

namespace {
constexpr auto kComponentFeatures = std::to_array<ComponentFeature>({
    // Mesh3D: 3D meshes, lights, decals, 3D inverse kinematics, crowds, motion matching, occlusion. The Animator is not here: its keyframed 2D clips are in every
    // profile and only its glTF skeleton needs Mesh3D (animation.cpp).
    {"MeshRenderer", Feature::Mesh3D},
    {"Billboard", Feature::Mesh3D},
    {"VoxelVolume", Feature::Mesh3D},
    {"LevelGeometry", Feature::Mesh3D},
    {"Light", Feature::Mesh3D},
    {"Decal", Feature::Mesh3D},
    {"BoneAttachment", Feature::Mesh3D},
    {"IK3D", Feature::Mesh3D},
    {"BoneConstraints", Feature::Mesh3D},
    {"Crowd", Feature::Mesh3D},
    {"MotionMatcher", Feature::Mesh3D},
    {"MorphWeights", Feature::Mesh3D},
    {"LodGroup", Feature::Mesh3D},
    {"Occluder", Feature::Mesh3D},
    {"OcclusionArea", Feature::Mesh3D},
    {"OcclusionPortal", Feature::Mesh3D},
    {"SpringBones", Feature::Mesh3D},
    {"SplineJunction", Feature::Mesh3D},
    {"FollowCamera", Feature::Mesh3D},
    {"SplineMesh", Feature::Mesh3D},
    {"Water", Feature::Mesh3D},
    {"Shells", Feature::Mesh3D},
    {"GeometryCache", Feature::Mesh3D},
    {"WorldCanvas", Feature::Mesh3D},
    // XR: headsets.
    {"XROrigin", Feature::XR},
    {"XRGrabber", Feature::XR},
    {"XRGrabbable", Feature::XR},
    {"XRSocket", Feature::XR},
    {"XRMechanism", Feature::XR},
    {"XRLocomotion", Feature::XR},
    {"RealSurface", Feature::XR},
    {"RealRoom", Feature::XR},
    {"RealPiece", Feature::XR},
    {"RealAnchor", Feature::XR},
    // Lighting3D: global illumination and probes.
    {"ReflectionProbe", Feature::Lighting3D},
    {"LightProbeGroup", Feature::Lighting3D},
    {"RealtimeGI", Feature::Lighting3D},
    {"ProbeVolume", Feature::Lighting3D},
    // Terrain: terrain, foliage and the streamed big world (the Terrain3D struct is registered as "Terrain").
    {"Terrain", Feature::Terrain},
    {"Foliage", Feature::Terrain},
    {"ScatterRule", Feature::Terrain},
    {"StreamedWorld", Feature::Terrain},
    {"StreamingAnchor", Feature::Terrain},
    // Physics3D: bodies, colliders, joints, character controller, navigation.
    {"RigidBody3D", Feature::Physics3D},
    {"Collider3D", Feature::Physics3D},
    {"Heightfield3D", Feature::Physics3D},
    {"Joint3D", Feature::Physics3D},
    {"Ragdoll", Feature::Physics3D},
    {"CharacterController3D", Feature::Physics3D},
    {"NavMesh3D", Feature::Physics3D},
    {"NavLink3D", Feature::Physics3D},
    {"Buoyancy", Feature::Physics3D},
    {"Vehicle", Feature::Physics3D},
    {"Wheel", Feature::Physics3D},
    {"VehicleEffects", Feature::Physics3D},
    {"Propeller", Feature::Physics3D},
    {"Sail", Feature::Physics3D},
    {"Tracks", Feature::Physics3D},
    {"HoverCushion", Feature::Physics3D},
    {"AeroSurface", Feature::Physics3D},
    {"Rotor", Feature::Physics3D},
    {"Aircraft", Feature::Physics3D},
    // Video.
    {"Video", Feature::Video},
});
}  // namespace

std::span<const ComponentFeature> component_features() { return kComponentFeatures; }

bool component_feature_of(std::string_view name, Feature& out) {
    for (const ComponentFeature& c : kComponentFeatures)
        if (c.name == name) {
            out = c.feature;
            return true;
        }
    return false;
}

Error component_unavailable_error(std::string_view name, Feature feature, std::string_view at) {
    return feature_unavailable_error(name, feature, "it from " + std::string(at));
}

void mark_feature_components_unavailable(TypeRegistry& r, Feature feature) {
    for (const ComponentFeature& c : kComponentFeatures)
        if (c.feature == feature) r.mark_unavailable(c.name, feature);
}

}  // namespace fa
