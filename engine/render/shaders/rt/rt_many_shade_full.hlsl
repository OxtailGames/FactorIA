// rt_many_shade.hlsl with real surfaces at every hit (M125: alpha-tested cutouts cast their holes' shadow; the setting
// rayTracing.surfaces "full"). The same kernel, built with FA_RT_SURFACES and the bindings of rt_surface.hlsli.
#define FA_RT_SURFACES 1
#include "rt_surface.hlsli"
#include "rt_many_shade.hlsl"
