// The media a ray is inside (M125: glass in layers, nested volumes), for the refraction and path tracer kernels. HLSL twin of
// rt_media.msli. Included after rt_hit.hlsli (RtInstanceRecord, g_records, rt_closest_hit_ff).
//
// A volume is a closed transmissive mesh with a thickness above 0. The stack holds the volumes the ray is inside, each with its
// priority (MeshRenderer.volumePriority, the record's flags from bit kRtPriorityShift). The medium the ray travels in is the one
// of the highest priority, the last entered among equals. A surface of a volume with a lower priority than that medium, or the way
// out of a volume that is not that medium, bends nothing: the ray goes straight on and the stack notes the crossing. So a liquid
// may reach into the wall of its glass and ice into its water, and every interface is bent once, with the right two indices.

#ifndef FA_RT_MEDIA_HLSLI
#define FA_RT_MEDIA_HLSLI

static const uint kRtMaxMedia = 4u;
static const uint kRtMaxShadowLayers = 8u;  // glass surfaces a shadow ray is tinted by; the light passes the rest
static const uint kRtPriorityShift = 24u;
static const uint kRtMaxProbeHits = 8u;  // surfaces rt_media_at_origin walks
static const float kRtProbeReach = 10000.0f;  // how far a shadow ray looks for the walls of the volumes that hold its origin

struct RtMedium {
    uint record;
    uint priority;
    float ior;
    float3 coef;  // Beer-Lambert, per metre
};

struct RtMedia {
    RtMedium m[kRtMaxMedia];
    uint count;
};

RtMedium rt_medium_of(RtInstanceRecord r, uint record) {
    RtMedium x;
    x.record = record;
    x.priority = r.flags >> kRtPriorityShift;
    x.ior = clamp(r.volume.x, 1.0, 3.0);
    const float3 att = clamp(r.attenuation.rgb, float3(0.0001, 0.0001, 0.0001), float3(1.0, 1.0, 1.0));
    x.coef = r.volume.z > 0.0 ? -log(att) / r.volume.z : float3(0.0, 0.0, 0.0);
    return x;
}

RtMedia rt_media_none() {
    RtMedia media;
    for (uint i = 0u; i < kRtMaxMedia; ++i) {
        media.m[i].record = 0u;
        media.m[i].priority = 0u;
        media.m[i].ior = 1.0;
        media.m[i].coef = float3(0.0, 0.0, 0.0);
    }
    media.count = 0u;
    return media;
}

// The entry of the medium the ray travels in, -1 outside every volume. `skip`: an entry to leave out (-1: none).
int rt_media_top(RtMedia media, int skip) {
    int top = -1;
    for (uint i = 0u; i < media.count; ++i) {
        if (int(i) != skip) {
            if (top < 0) {
                top = int(i);
            } else if (media.m[i].priority >= media.m[top].priority) {
                top = int(i);
            }
        }
    }
    return top;
}

// A volume the stack has no room for is not noted: its way out reads as a second way in.
void rt_media_push(inout RtMedia media, RtMedium x) {
    if (media.count < kRtMaxMedia) {
        media.m[media.count] = x;
        media.count += 1u;
    }
}

void rt_media_remove(inout RtMedia media, int at) {
    for (uint i = uint(at); i + 1u < media.count; ++i) media.m[i] = media.m[i + 1u];
    media.count -= 1u;
}

// One surface of a volume as the ray meets it.
struct RtInterface {
    int at;      // the volume's entry when the ray leaves it, -1 when the ray enters it
    bool bends;  // false: the ray goes straight on (a volume of higher priority is around it)
    float n1;    // the index of refraction before the surface
    float n2;    // and past it
};

RtInterface rt_media_interface(RtMedia media, RtMedium x, bool front) {
    RtInterface f;
    f.at = -1;
    for (uint i = 0u; i < media.count; ++i) {
        if (media.m[i].record == x.record) f.at = int(i);
    }
    // One volume made of several parts: left through another part than it was entered by.
    if (f.at < 0 && !front) {
        for (uint j = 0u; j < media.count; ++j) {
            if (media.m[j].priority == x.priority && media.m[j].ior == x.ior && all(media.m[j].coef == x.coef)) f.at = int(j);
        }
    }
    const int top = rt_media_top(media, -1);
    if (f.at < 0) {
        f.bends = true;
        f.n1 = 1.0;
        if (top >= 0) {
            f.bends = x.priority >= media.m[top].priority;
            f.n1 = media.m[top].ior;
        }
        f.n2 = x.ior;
    } else {
        f.bends = f.at == top;
        const int after = rt_media_top(media, f.at);
        f.n1 = x.ior;
        f.n2 = 1.0;
        if (after >= 0) f.n2 = media.m[after].ior;
    }
    return f;
}

// The ray went past the surface (not reflected by it): in or out of the volume.
void rt_media_cross(inout RtMedia media, RtMedium x, RtInterface f) {
    if (f.at < 0) {
        rt_media_push(media, x);
    } else {
        rt_media_remove(media, f.at);
    }
}

// What Beer-Lambert lets through of `distance` metres in the medium the ray is in.
float3 rt_media_transmit(RtMedia media, float distance) {
    const int top = rt_media_top(media, -1);
    if (top < 0) return float3(1.0, 1.0, 1.0);
    return exp(-media.m[top].coef * distance);
}

// The volumes around the ray's origin (a camera inside glass or water, a shadow ray that starts under water): a volume of `mask`
// whose first surface along the ray shows its back holds the origin. The renderer asks for it only when the camera is inside
// the box of a volume, and for shadow rays when the scene has tinted volumes.
void rt_media_at_origin(float3 origin, float3 dir, float tmax, uint mask, RtRayCone cone, inout RtMedia media) {
    uint seen[kRtMaxProbeHits] = {0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u};
    RtMedia found = rt_media_none();
    uint seenCount = 0u;
    float3 from = origin;
    for (uint i = 0u; i < kRtMaxProbeHits; ++i) {
        float t;
        uint record, prim;
        float2 bary;
        bool front;
        if (!rt_closest_hit_ff(from, dir, 0.0, tmax, mask, cone, t, record, prim, bary, front)) break;
        bool first = true;
        for (uint j = 0u; j < seenCount; ++j) {
            if (seen[j] == record) first = false;
        }
        if (first) {
            seen[seenCount] = record;
            seenCount += 1u;
            const RtInstanceRecord r = g_records[NonUniformResourceIndex(record)];
            if (!front && r.volume.y > 0.0) rt_media_push(found, rt_medium_of(r, record));
        }
        from += dir * (t + 0.001 + 0.0001 * t);
    }
    // The innermost is left first: pushed last, so it wins among equal priorities.
    for (uint k = found.count; k > 0u; --k) rt_media_push(media, found.m[k - 1u]);
}

// The share a surface between the two indices of refraction reflects, looked at head on.
float rt_media_f0(float n1, float n2) {
    const float k = (n1 - n2) / (n1 + n2);
    return k * k;
}

// What the glass along a shadow ray (kRtMaskTint) lets through, in colour: each surface its tint (the base colour times the
// transmission) and the reflection head on, each volume Beer-Lambert over the distance travelled inside the medium that wins
// there. The ray goes straight on (no caustics). `volumes`: the scene has tinted volumes, so the walk starts inside those that
// hold the origin (a floor under water); the way out of one of them takes its tint too, the light crossed that surface.
// Below 1 once it has met any glass, which is how the lit pass knows a tinted texel.
float3 rt_glass_shadow(float3 origin, float3 dir, float tmax, RtRayCone cone, bool volumes) {
    float3 through = float3(1.0, 1.0, 1.0);
    RtMedia media = rt_media_none();
    // Looking for the volumes around the origin costs a ray or more, and hardly any ray starts in one. A long ray that does
    // meets the inside of a wall it never entered by: only then does it look, and starts again. A short one may end inside
    // (a light in the same water) without meeting any wall, so it looks first.
    // One call for both, at the top of the walk: with two, Metal's compiler leaves black pixels in the path tracer.
    bool look = volumes && tmax < kRtProbeReach;
    bool looked = !volumes || look;
    RtMedia held = media;  // the volumes around the origin the ray has not left
    float3 from = origin;
    float gone = 0.0;
    uint layer = 0u;
    while (layer < kRtMaxShadowLayers) {
        if (look) {
            look = false;
            rt_media_at_origin(origin, dir, max(tmax, kRtProbeReach), kRtMaskTint, cone, media);
            held = media;
        }
        layer += 1u;
        float t;
        uint record, prim;
        float2 bary;
        bool front;
        if (!(tmax > gone) ||
            !rt_closest_hit_ff(from, dir, 0.0, tmax - gone, kRtMaskTint, cone, t, record, prim, bary, front))
            break;
        const RtInstanceRecord r = g_records[NonUniformResourceIndex(record)];
        through *= rt_media_transmit(media, t);
        const float3 tint = saturate(r.albedo.rgb) * (saturate(r.volume.w) * (1.0 - saturate(r.metalness)));
        if (r.volume.y > 0.0) {
            const RtMedium x = rt_medium_of(r, record);
            const RtInterface f = rt_media_interface(media, x, front);
            if (!looked && !front && f.at < 0) {  // the ray started inside this one
                looked = true;
                look = true;
                media.count = 0u;
                through = float3(1.0, 1.0, 1.0);
                from = origin;
                gone = 0.0;
                layer = 0u;
                continue;
            }
            if (front || f.at >= 0) {  // else the way out of a volume the stack had no room for: nothing to undo
                int left = -1;  // the entry of `held` the ray leaves here
                if (!front) {
                    for (uint k = 0u; k < held.count; ++k) {
                        if (held.m[k].record == media.m[f.at].record) left = int(k);
                    }
                }
                if (front || left >= 0) through *= tint;
                if (f.bends) through *= 1.0 - rt_media_f0(f.n1, f.n2);
                rt_media_cross(media, x, f);
                if (left >= 0) rt_media_remove(held, left);
            }
        } else {
            through *= tint * (1.0 - rt_media_f0(1.0, clamp(r.volume.x, 1.0, 3.0)));
        }
        through = min(through, float3(254.0 / 255.0, 254.0 / 255.0, 254.0 / 255.0));
        const float step = t + 0.001 + 0.0001 * t;
        from += dir * step;
        gone += step;
    }
    // A light inside a volume that holds the origin too: the rest of the way is in it.
    if (held.count > 0u && tmax > gone) through *= rt_media_transmit(media, tmax - gone);
    return through;
}

#endif
