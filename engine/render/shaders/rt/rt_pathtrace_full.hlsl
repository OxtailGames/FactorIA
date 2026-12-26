// rt_pathtrace.hlsl with real surfaces at every hit (M125: textures, smooth and mapped normals, alpha-tested cutouts; the setting
// rayTracing.surfaces "full"). The same kernel, built with FA_RT_SURFACES and the bindings of rt_surface.hlsli.
#define FA_RT_SURFACES 1
#define FA_RT_SCENE_LIGHT 1
#include "rt_surface.hlsli"
#include "rt_pathtrace.hlsl"
