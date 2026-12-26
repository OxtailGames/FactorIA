// rt_gi_pixel_full.metal that records the hits of the materials whose surface() runs at them (M125, rt_custom.hlsli): phase 0
// traces and records, the material passes fill the records, phase 1 lights them.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#define FA_RT_SURFACES 1
#define FA_RT_SCENE_LIGHT 1
#define FA_RT_CUSTOM 1
#include "rt_scene_light.msli"
#include "rt_surface.msli"
#include "rt_hit.msli"
#include "rt_custom.msli"
#define rt_gi_pixel rt_gi_pixel_custom
#include "rt_gi_pixel.metal"
#include "rt_scene_light_fn.msli"
