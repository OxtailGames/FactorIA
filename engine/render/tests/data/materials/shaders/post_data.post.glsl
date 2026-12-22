void post(in PostInput i, inout PostSurface s) {
    vec3 n = texture(sampler2D(normalTex, normalTex_smp), vec2(0.5)).rgb * 2.0 - 1.0;
    float r = texture(sampler2D(roughTex, roughTex_smp), vec2(0.5)).r;
    // Pure colours, so the picture is the same in a gamma and a linear scene: red = the normal is flat, green = the
    // roughness is the file's.
    s.color.rgb = vec3(step(abs(n.x), 0.02) * step(abs(n.y), 0.02), step(abs(r - 64.0 / 255.0), 0.01), 0.0);
}
