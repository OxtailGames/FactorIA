// A ray's footprint (M125; docs/design/ARCHITECTURE_RT_SURFACE.md, "The mip level"), shared by rt_hit.hlsli and
// rt_surface.hlsli. The Metal twin is rt_cone.msli.
#ifndef FA_RT_CONE_HLSLI
#define FA_RT_CONE_HLSLI

// The ray's footprint: its width (metres) at the origin and how much it grows per metre.
struct RtRayCone {
    float width;
    float spread;
};

// What a diffuse bounce adds to a cone's spread (radians): one of its few rays stands for a wide part of the hemisphere.
static const float kRtDiffuseSpread = 0.2;

// The cone of one pixel at view depth `depth`: originStep and dirStep are the ray basis' change per unit of ndc.y, invHeight
// one over the image's height.
RtRayCone rt_pixel_cone(float3 originStep, float3 dirStep, float depth, float invHeight) {
    RtRayCone c;
    c.width = length(originStep + dirStep * depth) * 2.0 * invHeight;
    c.spread = length(dirStep) * 2.0 * invHeight;
    return c;
}

// The cone of a ray that starts where a ray of cone `c` is after `t` metres, `more` radians wider.
RtRayCone rt_cone_at(RtRayCone c, float t, float more) {
    c.width += c.spread * t;
    c.spread += more;
    return c;
}

#endif
