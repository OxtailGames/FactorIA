// A World answers get/has/each of a component type nobody registered with null/false/nothing, in every build (a player that cut a
// feature relies on it). The same answer would hide a built-in component that a full player forgot to register, so this lists
// every built-in component type and checks the full profile registers each one.
#include <doctest.h>

#include <string>
#include <typeinfo>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/follow_camera.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/shells.h"
#include "fa/scene/hover.h"
#include "fa/scene/thrust.h"
#include "fa/scene/tracks.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/water.h"
#include "fa/scene/weather.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
template <class... T>
std::vector<std::string> unregistered_among() {
    std::vector<std::string> missing;
    const char* names[] = {typeid(T).name()...};
    const TypeInfo* types[] = {World::type_of_or_null<T>()...};
    for (std::size_t i = 0; i < sizeof...(T); ++i)
        if (!types[i]) missing.emplace_back(names[i]);
    return missing;
}
}  // namespace

TEST_CASE("components: under the full profile every built-in component type is registered") {
    ensure_builtin_components();
    if (!player_features().has(Feature::Mesh3D) || !player_features().has(Feature::Terrain) ||
        !player_features().has(Feature::Physics3D) || !player_features().has(Feature::Video))
        return;  // a slim tree leaves types out on purpose: the playable executable checks that half
    // One entry per `r.add<T>` of engine/scene/src/components.cpp (and the other register_* of the scene module).
    const std::vector<std::string> missing = unregistered_among<
        Animator, AudioListener, AudioSource, Billboard, Bone2D, Button, Camera, CameraView, Captions,
        CharacterAppearance, CharacterController3D, Chart, Collider2D, Collider3D, Decal, DistortionZone2D, EntityInfo,
        Face, Foliage, GlobalIllumination2D, Heightfield3D, IK2D, IK3D, Interactable, InteractableVisual, Interpolation,
        Joint2D, Joint3D, Light2D, Light, LightProbeGroup, LipSync, LodGroup, MeshRenderer, MorphWeights, MusicPlayer,
        NavLink3D, NavMesh3D, Occluder, OcclusionArea, OcclusionPortal, Panel, Parallax, ParticleEmitter, PostProcess,
        ProbeVolumeComponent,
        Puppet2D, RealtimeGI, ReflectionProbe, RigidBody2D, RigidBody3D, ScatterRule, SceneSettings, Script, ScrollList,
        ShadowCaster2D, Shape2D, Shells, Slider, SpringBones2D, SpringBones, Sprite, SpriteAnimator, SpriteFx,
        SpriteSkin, StreamedWorld, StreamingAnchor, Terrain3D, Text, TextField, Tilemap, TileMemory, TimeOfDay,
        Timeline, Tint, Toggle, TouchButton, TouchStick, Transform, Vfx, Video, Water, Water2D, Weather, Buoyancy,
        Crowd, MotionMatcher, FollowCamera, VehicleEffects, Propeller, Sail, Tracks, HoverCushion, AeroSurface, Rotor,
        Aircraft>();
    for (const std::string& n : missing) CHECK_MESSAGE(false, n, " is not registered under the full profile");
    CHECK(missing.empty());
}
