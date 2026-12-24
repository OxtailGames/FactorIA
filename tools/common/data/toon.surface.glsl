// FactorIA's stock toon material (docs/SHADERS.md, "Toon"). Written by material.toon and by the VRM importer; edit it
// freely, it is yours once it is in the project.
//
// Two tones per light (lit and shaded, the edge set by shadingShift and shadingToony), a rim light, a matcap, and the
// emission of the model. The outline is the material file's "outline" key, not part of this snippet.

// The textures, read where mips work; lighting() runs after surface() for the same fragment.
vec3 toonShade = vec3(1.0);
vec3 toonMatcap = vec3(1.0);
vec3 toonRim = vec3(1.0);

void surface(in SurfaceInput i, inout Surface s) {
    vec3 n = normalize(s.normal);
    vec3 v = i.view_dir;
    // The matcap's frame follows the view: x to the right of the picture, y up (the top of the image faces up).
    vec3 x = normalize(vec3(v.z, 0.0, -v.x) + vec3(1.0e-5, 0.0, 0.0));
    vec3 y = cross(v, x);
    vec2 cap = vec2(dot(x, n), -dot(y, n)) * 0.495 + 0.5;
    toonShade = texture(sampler2D(shadeTex, shadeTex_smp), i.uv, fa_mip_bias).rgb;
    toonMatcap = texture(sampler2D(matcapTex, matcapTex_smp), cap, fa_mip_bias).rgb;
    toonRim = texture(sampler2D(rimTex, rimTex_smp), i.uv, fa_mip_bias).rgb;
}

vec3 lighting(in SurfaceInput i, in Surface s) {
    vec3 n = normalize(s.normal);
    vec3 base = s.albedo;
    vec3 shade = fa_param_color(shadeColor.rgb) * toonShade * mix(vec3(1.0), base, shadeFromBase);
    float toony = clamp(shadingToony, 0.0, 0.999);
    vec3 lit = vec3(0.0);
    vec3 direct = vec3(0.0);  // the light that reaches the lit side, for the rim
    int count = fa_light_count();
    for (int k = 0; k < count; ++k) {
        LightSample l = fa_light_unshadowed(k, i);
        float band = clamp((dot(n, l.direction) + shadingShift + 1.0 - toony) / (2.0 - 2.0 * toony), 0.0, 1.0);
        if (band > 0.0) { band *= fa_light_shadow(k, i); }  // a shadow is the shaded tone
        direct += l.color * band;
        // Every directional light has a shaded side; a point or spot light only adds where it lights.
        lit += (l.type == 0 ? mix(shade, base, band) : base * band) * l.color;
    }
    // The ambient light, evened out between up and down by ambientFlat so that it does not shade the model.
    vec3 around = fa_ambient_light(n);
    vec3 even = 0.5 * (fa_ambient_light(vec3(0.0, 1.0, 0.0)) + fa_ambient_light(vec3(0.0, -1.0, 0.0)));
    vec3 ambient = mix(around, even, ambientFlat) * s.occlusion;

    float edge = pow(clamp(1.0 - dot(n, i.view_dir) + rimLift, 0.0, 1.0), max(rimPower, 0.001));
    vec3 rim = fa_param_color(matcapColor.rgb) * toonMatcap + fa_param_color(rimColor.rgb) * edge;
    rim *= toonRim * mix(vec3(1.0), direct + ambient, rimLighting);
    return lit + ambient * base + rim;
}
