void mask(in LightInput i, inout LightMask m) {
    m.color = step(vec3(0.0), i.direction);
}
