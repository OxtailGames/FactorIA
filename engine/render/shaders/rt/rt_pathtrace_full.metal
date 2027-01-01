// rt_pathtrace.metal with real surfaces at every hit (M125: textures, smooth and mapped normals, alpha-tested cutouts; the setting
// rayTracing.surfaces "full"). The same kernel, built with FA_RT_SURFACES and the arguments of rt_surface.msli.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#define FA_RT_SURFACES 1
#define FA_RT_SCENE_LIGHT 1
#include "rt_scene_light.msli"
#include "rt_surface.msli"
#define rt_pathtrace rt_pathtrace_full
#include "rt_pathtrace.metal"
#include "rt_scene_light_fn.msli"
