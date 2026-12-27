// FactorIA light function template (material kind "light", docs/design/ARCHITECTURE_RENDERING_LIGHTING.md, "Light functions"): the
// program that draws a Light.function into its tile of the light atlas, where the lit shaders and the volumetric fog read it as a
// cookie. Not compiled on its own (there is no engine program: without a material nothing is drawn): a material's generated top file
// defines the @block fa_user (its uniforms, textures and snippet: void mask(in LightInput i, inout LightMask m)), then
// `@include light_func_common.glsl` and declares `@program light_function vs fs`.
//
// The renderer binds the block by its size and slot (renderer_light_functions.cpp, LightFunctionParams): vec4 members only.
// Bindings. Uniform blocks: fragment 1 light_function_params (+ 5 for the material's own block, fa_material). The engine binds no
// texture of its own, so a material's textures are views 0.. and samplers 0.. (kMaterialSkyFirstView of render_internal.h).
//
// The tile is 256 x 256 texels with a border of one (a point light's: 3 x 2 such tiles, one per cube face). The viewport of the draw
// is the tile, and a texel is found from gl_FragCoord, which counts rows as the atlas is sampled on every backend.

// The snippet contract (docs/rendering/RENDERING_LIGHT_FUNCTIONS.md).
@block fa_light_function_types
struct LightInput {             // read-only, per texel of the light's picture
    vec2 uv;                    // 0..1 across the picture, v down: a spot's cone (its edge on the picture's edge), one tile of a directional light's Light.size, or the equirectangular picture of a point light's directions
    vec3 direction;             // from the light, in its own axes (x right, y up, -z forward), unit length; a directional light: (0, 0, -1)
    float time;                 // seconds of game time since the scene started (the same as fa_time.x)
};
struct LightMask {              // what the function draws
    vec3 color;                 // multiplies the light's colour (arrives white); above 1 brightens
};
@end

@include color_space.glsl

@vs vs
layout(location=0) in vec2 pos;
void main() { gl_Position = vec4(pos, 0.0, 1.0); }
@end

@fs fs
layout(binding=1) uniform light_function_params {
    vec4 fa_tile;               // xy = the origin of the tile in the atlas (texels), z = 0 spot, 1 directional, 2 point, w = tan of the spot's outer half angle
    vec4 fa_time;               // x = seconds of game time since the scene started
    vec4 fa_cspace;             // x = 1 in a linear scene (SceneSettings.colorSpace): fa_scene_rgb() converts sRGB colours to linear
};
out vec4 frag_color;

@include_block color_space
@include_block fa_light_function_types

// An sRGB colour of the author (a param of type color) in the scene's colour space.
vec3 fa_scene_rgb(vec3 c) {
    if (fa_cspace.x > 0.5) c = fa_srgb_to_linear(c);
    return c;
}

@include_block fa_user

void main() {
    vec2 t = gl_FragCoord.xy - fa_tile.xy;
    int mode = int(fa_tile.z + 0.5);
    LightInput fa_in;
    fa_in.time = fa_time.x;
    if (mode == 2) {
        // The six faces: column + 3 * row (the table of cube_face_basis, local_shadows.cpp). The border texel of a face continues on
        // the face's plane into its neighbour.
        vec2 cell = clamp(floor(t / 256.0), vec2(0.0), vec2(2.0, 1.0));
        vec2 p = (t - cell * 256.0 - vec2(1.0)) / 254.0;
        int face = int(cell.x + 3.0 * cell.y + 0.5);
        vec3 fwd = vec3(1.0, 0.0, 0.0);
        vec3 up = vec3(0.0, 1.0, 0.0);
        if (face == 1) { fwd = vec3(-1.0, 0.0, 0.0); }
        else if (face == 2) { fwd = vec3(0.0, 1.0, 0.0); up = vec3(0.0, 0.0, 1.0); }
        else if (face == 3) { fwd = vec3(0.0, -1.0, 0.0); up = vec3(0.0, 0.0, -1.0); }
        else if (face == 4) { fwd = vec3(0.0, 0.0, 1.0); }
        else if (face == 5) { fwd = vec3(0.0, 0.0, -1.0); }
        vec3 d = normalize(fwd + cross(fwd, up) * (2.0 * p.x - 1.0) + up * (1.0 - 2.0 * p.y));
        fa_in.direction = d;
        float lon = (abs(d.x) + abs(d.z) > 1e-6) ? atan(d.x, -d.z) : 0.0;
        fa_in.uv = vec2(0.5 + lon * 0.1591549431, 0.5 - asin(clamp(d.y, -1.0, 1.0)) * 0.3183098862);
    } else {
        vec2 p = (t - vec2(1.0)) / 254.0;
        if (mode == 1) {
            p = fract(p);
            fa_in.direction = vec3(0.0, 0.0, -1.0);
        } else {
            vec2 across = (p - vec2(0.5)) * (2.0 * fa_tile.w);
            fa_in.direction = normalize(vec3(across.x, -across.y, -1.0));
        }
        fa_in.uv = p;
    }
    LightMask fa_mask;
    fa_mask.color = vec3(1.0);
    mask(fa_in, fa_mask);
    // What an RGBA16F texel holds: a NaN, an infinity or a negative becomes 0.
    vec3 c = fa_mask.color;
    frag_color = vec4(c.x > 0.0 ? min(c.x, 60000.0) : 0.0, c.y > 0.0 ? min(c.y, 60000.0) : 0.0,
                      c.z > 0.0 ? min(c.z, 60000.0) : 0.0, 1.0);
}
@end
