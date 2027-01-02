void mask(in LightInput i, inout LightMask m) {
    vec3 c = i.uv.x < 0.5 ? vec3(1.0, 0.05, 0.05) : vec3(0.05, 1.0, 0.05);
    if (i.uv.y < 0.25) c.b = 1.0;
    m.color = c * tint.rgb;
}
