// rt_gi_pixel_full.hlsl that records the hits of the materials whose surface() runs at them (M125, rt_custom.hlsli): phase 0
// traces and records, the material passes fill the records, phase 1 lights them.
#define FA_RT_SURFACES 1
#define FA_RT_SCENE_LIGHT 1
#define FA_RT_CUSTOM 1
#include "rt_surface.hlsli"
#include "rt_hit.hlsli"
#include "rt_custom.hlsli"
#include "rt_gi_pixel.hlsl"
