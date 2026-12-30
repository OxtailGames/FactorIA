void mask(in LightInput i, inout LightMask m) {
    m.color = vec3(0.5 + 0.5 * sin(i.time * 3.0), fract(i.time), 0.25);
}
