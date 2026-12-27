// rt_many_shade.metal with real surfaces at every hit (M125: alpha-tested cutouts cast their holes' shadow; the setting
// rayTracing.surfaces "full"). The same kernel, built with FA_RT_SURFACES and the bindings of rt_surface.msli.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#define FA_RT_SURFACES 1
#include "rt_surface.msli"
#define rt_many_shade rt_many_shade_full
#include "rt_many_shade.metal"
