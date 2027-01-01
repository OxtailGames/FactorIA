{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _198 = cross(model[1].xyz, model[2].xyz);\n    float _202 = (dot(model[0].xyz, _198) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_198 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _202, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _202), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _281 = max(fa_material_vs[3].x, 0.0);\n    float _285 = length(v.world_normal);\n    if ((_281 <= 0.0) || (_285 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_285)) * _281);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _76 = fa_mesh_vs_params[11].x > 0.0;\n    bool _83;\n    if (_76)\n    {\n        _83 = p.w > 0.0;\n    }\n    else\n    {\n        _83 = _76;\n    }\n    if (_83)\n    {\n        vec2 _97 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _98 = p;\n        float _101 = p.w;\n        float _112 = p.w;\n        vec2 _113 = (floor(((_98.xy / vec2(_101)) * _97) + vec2(0.5)) / _97) * _112;\n        p.x = _113.x;\n        p.y = _113.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _125;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _125 = uv * p.w;\n    }\n    else\n    {\n        _125 = uv;\n    }\n    return _125;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _506 = _332.world_pos;\n    fa_world_pos = _506;\n    fa_world_normal = _332.world_normal;\n    fa_world_tangent = _332.world_tangent;\n    fa_vertex_color = _332.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_506, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _332;\n        vec4 param_7 = clip;\n        vec3 param_8 = _506;\n        vec4 _374 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _374;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _385 = fa_retro_snap(param_9);\n    clip = _385;\n    vec2 param_10 = _332.uv;\n    vec4 param_11 = _385;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 12) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7482;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7482 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7482 = uv;\n    }\n    return _7482;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2092 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2099;\n    if (!_2092)\n    {\n        _2099 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2099 = _2092;\n    }\n    bool _2107;\n    if (!_2099)\n    {\n        _2107 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2107 = _2099;\n    }\n    bool _2114;\n    if (!_2107)\n    {\n        _2114 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2114 = _2107;\n    }\n    bool _2121;\n    if (!_2114)\n    {\n        _2121 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2121 = _2114;\n    }\n    if (_2121)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2130 = vec4(world_pos, 1.0);\n    float _2136 = dot(fa_mesh_fs_params[16], _2130);\n    if (!(_2136 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2158 = vec2(dot(fa_mesh_fs_params[14], _2130), dot(fa_mesh_fs_params[15], _2130)) / vec2(_2136);\n    int _2162 = int(fa_mesh_fs_params[18].x);\n    int _2166 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2166) + clamp(int(floor(((_2158.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2166 - 1)) * _2162)) + clamp(int(floor(((_2158.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2162 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2242 = fa_cluster_texel(param);\n    return ivec2(int(_2242.x), int(_2242.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6578 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6581 = fwidth(_6578);\n    bool _6584 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6591;\n    if (!_6584)\n    {\n        _6591 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6591 = _6584;\n    }\n    if (_6591)\n    {\n        fa_rt_slope = min(1.5 * _6581, 0.100000001490116119384765625 * _6578);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6606 = fa_cluster_lookup(param);\n    fa_cl_slot = _6606.x;\n    fa_cl_local = _6606.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7060;\n    if (info.x < 0.0)\n    {\n        _7060 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7060 = info.x;\n    }\n    int _7071 = int(_7060);\n    int param = _7071 + (level >> 1);\n    vec4 _7078 = fa_vt_texel(param);\n    vec2 _7083;\n    if ((level & 1) == 0)\n    {\n        _7083 = _7078.xy;\n    }\n    else\n    {\n        _7083 = _7078.zw;\n    }\n    vec2 _7101 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7104 = fract(uv);\n    vec2 _7118 = min(floor((_7104 * _7101) * vec2(0.0078125)), ceil(_7101 * vec2(0.0078125)) - vec2(1.0));\n    int _7134 = (int(_7083.x) + (int(_7118.y) * int(_7083.y))) + int(_7118.x);\n    int param_1 = (_7071 + 8) + (_7134 >> 2);\n    vec4 _7142 = fa_vt_texel(param_1);\n    int _7145 = _7134 & 3;\n    float _7149;\n    if (_7145 == 0)\n    {\n        _7149 = _7142.x;\n    }\n    else\n    {\n        float _7157;\n        if (_7145 == 1)\n        {\n            _7157 = _7142.y;\n        }\n        else\n        {\n            float _7165;\n            if (_7145 == 2)\n            {\n                _7165 = _7142.z;\n            }\n            else\n            {\n                _7165 = _7142.w;\n            }\n            _7157 = _7165;\n        }\n        _7149 = _7157;\n    }\n    float _7179 = max(_7149 - 1.0, 0.0);\n    float _7183 = floor(_7179 * 0.000244140625);\n    float _7188 = _7179 - (_7183 * 4096.0);\n    float _7192 = floor(_7188 * 0.015625);\n    vec2 _7208 = max(floor(info.yz * exp2(-_7183)), vec2(1.0));\n    return vec4((((vec2(_7188 - (_7192 * 64.0), _7192) * 136.0) + vec2(4.0)) + clamp((_7104 * _7208) - (min(floor(_7118 * exp2(float(level) - _7183)), ceil(_7208 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7208 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7261 = dx * info.yz;\n    vec2 _7266 = dy * info.yz;\n    float _7270 = dot(_7261, _7261);\n    float _7274 = dot(_7266, _7266);\n    float _7295 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7304 = clamp((0.5 * log2(max(max(min(_7270, _7274), max(_7270, _7274) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7295);\n    float _7307 = floor(_7304);\n    weight = _7304 - _7307;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7307);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7307 + 1.0, _7295));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7334 = dx * tap.zw;\n    vec2 _7339 = dy * tap.zw;\n    float _7347 = max(length(_7334), length(_7339)) * side;\n    float _7351;\n    if (_7347 > 4.0)\n    {\n        _7351 = 4.0 / _7347;\n    }\n    else\n    {\n        _7351 = 1.0;\n    }\n    return vec4(_7334 * _7351, _7339 * _7351);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _7393 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _7399 = min(_7393, vec2(128.0) - _7393);\n    vec3 _7413 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7421 = bvec3(min(_7399.x, _7399.y) < 2.0);\n    return vec4(vec3(_7421.x ? vec3(0.0).x : _7413.x, _7421.y ? vec3(0.0).y : _7413.y, _7421.z ? vec3(0.0).z : _7413.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7466 = fa_linear_to_srgb(param);\n        c = _7466;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7474 = fa_srgb_to_linear(param_1);\n            c = _7474;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _825;\n    if (i.front_facing)\n    {\n        _825 = i.world_normal;\n    }\n    else\n    {\n        _825 = -i.world_normal;\n    }\n    vec3 _848 = normalize(i.world_tangent.xyz - (_825 * dot(_825, i.world_tangent.xyz)));\n    vec3 _871 = normalize(((_848 * m.x) + ((cross(_825, _848) * i.world_tangent.w) * m.y)) + (_825 * m.z));\n    vec3 _874;\n    if (i.front_facing)\n    {\n        _874 = _871;\n    }\n    else\n    {\n        _874 = -_871;\n    }\n    return _874;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7610 = dFdx(i.uv);\n    vec2 _7614 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7610;\n        vec2 param_3 = _7614;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7610;\n        vec2 param_9 = _7614;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7654 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7610;\n        vec2 param_13 = _7614;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7665 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7654.xy, _7654.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7665.xy, _7665.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7724 = fa_tex_fix(param_21, param_22);\n    vec4 _12287 = base_t;\n    _12287.x = _7724.x;\n    _12287.y = _7724.y;\n    _12287.z = _7724.z;\n    base_t = _12287;\n    vec4 _7738 = (_12287 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11992 = i.world_normal;\n    vec2 _12015 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7758 = dFdx(i.uv);\n        vec2 _7762 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7758;\n            vec2 param_26 = _7762;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7758;\n            vec2 param_32 = _7762;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7801 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7758;\n            vec2 param_36 = _7762;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7812 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7801.xy, _7801.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7812.xy, _7812.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7871 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7871 * 2.0) - vec3(1.0);\n        bool _7878 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7885;\n        if (_7878)\n        {\n            _7885 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7885 = _7878;\n        }\n        if (_7885)\n        {\n            _12015 = m.xy;\n        }\n        else\n        {\n            vec3 _7894 = m;\n            vec2 _7896 = _7894.xy * fa_mesh_fs_params[6].x;\n            vec3 _12296 = _7894;\n            _12296.x = _7896.x;\n            _12296.y = _7896.y;\n            m = _12296;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12296;\n            _11992 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7910 = dFdx(i.uv);\n    vec2 _7914 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7910;\n        vec2 param_51 = _7914;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7910;\n        vec2 param_57 = _7914;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7953 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7910;\n        vec2 param_61 = _7914;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7964 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7953.xy, _7953.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7964.xy, _7964.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8022 = fa_tex_fix(param_69, param_70);\n    vec4 _12300 = mrt;\n    _12300.x = _8022.x;\n    _12300.y = _8022.y;\n    _12300.z = _8022.z;\n    mrt = _12300;\n    vec2 _8046 = dFdx(i.uv);\n    vec2 _8050 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8046;\n        vec2 param_74 = _8050;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8046;\n        vec2 param_80 = _8050;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8089 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8046;\n        vec2 param_84 = _8050;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8100 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8089.xy, _8089.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8100.xy, _8100.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8159 = fa_tex_fix(param_92, param_93);\n    vec2 _8171 = dFdx(i.uv);\n    vec2 _8175 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8171;\n        vec2 param_97 = _8175;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8171;\n        vec2 param_103 = _8175;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8214 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8171;\n        vec2 param_107 = _8175;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8225 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8214.xy, _8214.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8225.xy, _8225.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8295 = fa_tex_fix(param_115, param_116);\n    float _11997 = fa_mesh_fs_params[20].x;\n    float _11998 = fa_mesh_fs_params[20].y;\n    float _12001 = fa_mesh_fs_params[20].z;\n    float _12000 = fa_mesh_fs_params[21].w;\n    float _12003 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11997 *= _8159.y;\n            _11998 *= _8159.z;\n            _12000 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12001 *= mrt.x;\n            _12003 *= mrt.w;\n        }\n    }\n    return Surface(_7738.xyz, _7738.w, _11992, clamp(fa_mesh_fs_params[5].x * _8022.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8022.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8159.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8295), _11997, _11998, fa_mesh_fs_params[21].xyz, _12000, _12001, fa_mesh_fs_params[20].w, _12003, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12015);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6805 = normalize(s.normal);\n    vec3 _6818 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6818, _6805), -dot(cross(i.view_dir, _6818), _6805)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10385 = fa_light_texel(param);\n    vec2 _10390;\n    if ((level & 1) == 0)\n    {\n        _10390 = _10385.xy;\n    }\n    else\n    {\n        _10390 = _10385.zw;\n    }\n    vec2 _10408 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10422 = min(floor((uv * _10408) * vec2(0.0078125)), ceil(_10408 * vec2(0.0078125)) - vec2(1.0));\n    int _10438 = (int(_10390.x) + (int(_10422.y) * int(_10390.y))) + int(_10422.x);\n    int param_1 = (base_levels + 8) + (_10438 >> 2);\n    vec4 _10446 = fa_light_texel(param_1);\n    int _10449 = _10438 & 3;\n    float _10453;\n    if (_10449 == 0)\n    {\n        _10453 = _10446.x;\n    }\n    else\n    {\n        float _10461;\n        if (_10449 == 1)\n        {\n            _10461 = _10446.y;\n        }\n        else\n        {\n            float _10469;\n            if (_10449 == 2)\n            {\n                _10469 = _10446.z;\n            }\n            else\n            {\n                _10469 = _10446.w;\n            }\n            _10461 = _10469;\n        }\n        _10453 = _10461;\n    }\n    float _10483 = max(_10453 - 1.0, 0.0);\n    float _10487 = floor(_10483 * 0.000244140625);\n    float _10492 = _10483 - (_10487 * 4096.0);\n    float _10496 = floor(_10492 * 0.015625);\n    vec2 _10512 = max(floor(g0.yz * exp2(-_10487)), vec2(1.0));\n    return vec4(((vec2(_10492 - (_10496 * 64.0), _10496) * 136.0) + vec2(4.0)) + clamp((uv * _10512) - (min(floor(_10422 * exp2(float(level) - _10487)), ceil(_10512 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10512);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10559 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10559 - 1;\n    vec4 _10564 = fa_light_texel(param);\n    int param_1 = _10559;\n    vec4 _10569 = fa_light_texel(param_1);\n    int param_2 = _10559 + 1;\n    vec4 _10574 = fa_light_texel(param_2);\n    int param_3 = _10559 + 2;\n    vec4 _10579 = fa_light_texel(param_3);\n    int param_4 = _10559 + 3;\n    vec4 _10584 = fa_light_texel(param_4);\n    int param_5 = _10559 + 4;\n    vec4 _10589 = fa_light_texel(param_5);\n    vec4 _10595 = vec4(world, 1.0);\n    float _10602 = dot(_10569, _10595);\n    vec3 _10609 = dFdx(world);\n    vec3 _10612 = dFdy(world);\n    vec2 _10617 = _10584.xy;\n    vec2 _10620 = (vec3(dot(_10564, _10595), _10602, dot(_10574, _10595)).xz * _10617) + vec2(0.5);\n    bool _10624 = any(lessThan(_10620, vec2(0.0)));\n    bool _10631;\n    if (!_10624)\n    {\n        _10631 = any(greaterThan(_10620, vec2(1.0)));\n    }\n    else\n    {\n        _10631 = _10624;\n    }\n    if (_10631)\n    {\n        return;\n    }\n    vec3 _10637 = _10564.xyz;\n    vec3 _10641 = _10574.xyz;\n    vec2 _10649 = _10579.yz;\n    vec2 _10650 = (vec2(dot(_10637, _10609), dot(_10641, _10609)) * _10617) * _10649;\n    vec2 _10666 = (vec2(dot(_10637, _10612), dot(_10641, _10612)) * _10617) * _10649;\n    float _10670 = dot(_10650, _10650);\n    float _10674 = dot(_10666, _10666);\n    vec4 param_6 = _10579;\n    int param_7 = int(_10579.x + 0.5);\n    vec2 param_8 = _10620;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10670, _10674), max(_10670, _10674) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10584.z - 1.0));\n    vec4 _10707 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10712 = _10707.xy - vec2(0.5);\n    vec2 _10715 = floor(_10712);\n    ivec2 _10716 = ivec2(_10715);\n    vec2 _10727 = _10712 - _10715;\n    vec4 _10734 = texelFetch(fa_emissive_tex_fa_smp, _10716, 0);\n    vec4 _10742 = texelFetch(fa_emissive_tex_fa_smp, _10716 + ivec2(1, 0), 0);\n    vec4 _10750 = texelFetch(fa_emissive_tex_fa_smp, _10716 + ivec2(0, 1), 0);\n    vec4 _10758 = texelFetch(fa_emissive_tex_fa_smp, _10716 + ivec2(1), 0);\n    ivec2 _10765 = _10716 + ivec2(int(_10579.w + 0.5), 0);\n    vec4 _10767 = texelFetch(fa_emissive_tex_fa_smp, _10765, 0);\n    vec4 _10777 = texelFetch(fa_emissive_tex_fa_smp, _10765 + ivec2(1, 0), 0);\n    vec4 _10787 = texelFetch(fa_emissive_tex_fa_smp, _10765 + ivec2(0, 1), 0);\n    vec4 _10797 = texelFetch(fa_emissive_tex_fa_smp, _10765 + ivec2(1), 0);\n    float _10808 = ((_10734.w * 65280.0) + (_10767.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10817 = ((_10742.w * 65280.0) + (_10777.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10826 = ((_10750.w * 65280.0) + (_10787.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10835 = ((_10758.w * 65280.0) + (_10797.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10842 = _10727.x;\n    float _10850 = _10727.y;\n    float _10853 = _10589.y;\n    float _10868 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10602 - (_10589.x + (mix(mix(_10808, _10817, _10842), mix(_10826, _10835, _10842), _10850) * _10853))) * _10589.z);\n    if (_10868 <= 0.0)\n    {\n        return;\n    }\n    vec4 _10879 = vec4(_10842);\n    vec4 _10889 = vec4(_10850);\n    vec4 _10890 = mix(mix(_10734, _10742, _10879), mix(_10750, _10758, _10879), _10889);\n    vec4 _10907 = mix(mix(_10767, _10777, _10879), mix(_10787, _10797, _10879), _10889);\n    vec2 _10917 = vec2(1.0) / max(_10617 * _10707.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _10955 = (_10907.xy * 2.0) - vec2(1.0);\n    vec3 _10975 = (normalize(vec3(-((mix(_10817 - _10808, _10835 - _10826, _10850) * _10853) / _10917.x), 1.0, -((mix(_10826 - _10808, _10835 - _10817, _10842) * _10853) / _10917.y))) * sqrt(max(1.0 - dot(_10955, _10955), 0.0))) + vec3(_10955.x, 0.0, _10955.y);\n    vec3 _11000;\n    if (_10584.w > 0.5)\n    {\n        vec3 param_10 = _10890.xyz;\n        float param_11 = 1.0;\n        vec3 _11007 = fa_tex_fix(param_10, param_11);\n        _11000 = _11007;\n    }\n    else\n    {\n        _11000 = _10890.xyz;\n    }\n    vec3 _11013 = vec3(_10868);\n    s.albedo = mix(s.albedo, _11000, _11013);\n    s.normal = normalize(mix(s.normal, normalize(((_10637 * _10975.x) + (_10569.xyz * _10975.y)) + (_10641 * _10975.z)), _11013));\n    s.roughness = mix(s.roughness, _10907.z, _10868);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2315 = rect.zw - rect.xy;\n    vec2 _2319 = _2315 * atlas;\n    vec2 _2323 = ddx * _2319;\n    vec2 _2327 = ddy * _2319;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2315), clamp(0.5 * log2(max(max(dot(_2323, _2323), dot(_2327, _2327)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2360 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2367;\n    if (!_2360)\n    {\n        _2367 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2367 = _2360;\n    }\n    if (_2367)\n    {\n        return;\n    }\n    vec3 _2373 = dFdx(world_pos);\n    vec3 _2376 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2380 = fa_cluster_texel(param);\n    int _2384 = int(_2380.w);\n    if (_2384 < 1)\n    {\n        return;\n    }\n    int _2394 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2394;\n    vec4 _2398 = fa_light_texel(param_1);\n    vec2 _2401 = _2398.yz;\n    int _2405 = int(_2398.w);\n    int param_2 = _2394 + 1;\n    vec4 _2410 = fa_light_texel(param_2);\n    float _2411 = _2410.x;\n    int _2417 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2421 = int(_2380.z);\n    vec3 _2686;\n    for (int k = 0; k < _2384; k++)\n    {\n        int _2434 = _2421 + k;\n        int param_3 = _2405 + (_2434 >> 2);\n        int _2451 = (_2394 + 2) + (int(fa_light_texel(param_3)[_2434 & 3]) * 7);\n        int param_4 = _2451 + 6;\n        vec4 _2456 = fa_light_texel(param_4);\n        if (((int(_2456.w + 0.5) >> _2417) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2451;\n        vec4 _2471 = fa_light_texel(param_5);\n        int param_6 = _2451 + 1;\n        vec4 _2476 = fa_light_texel(param_6);\n        int param_7 = _2451 + 2;\n        vec4 _2481 = fa_light_texel(param_7);\n        vec3 _2484 = _2471.xyz;\n        float _2489 = dot(_2484, world_pos) + _2471.w;\n        vec3 _2491 = _2476.xyz;\n        float _2496 = dot(_2491, world_pos) + _2476.w;\n        vec3 _2498 = _2481.xyz;\n        float _2503 = dot(_2498, world_pos) + _2481.w;\n        bool _2508 = abs(_2489) > 0.5;\n        bool _2516;\n        if (!_2508)\n        {\n            _2516 = abs(_2496) > 0.5;\n        }\n        else\n        {\n            _2516 = _2508;\n        }\n        bool _2524;\n        if (!_2516)\n        {\n            _2524 = abs(_2503) > 0.5;\n        }\n        else\n        {\n            _2524 = _2516;\n        }\n        if (_2524)\n        {\n            continue;\n        }\n        float _2539 = clamp(dot(geo_normal, normalize(_2498)) * _2456.z, 0.0, 1.0);\n        if (_2539 <= 0.0)\n        {\n            continue;\n        }\n        float _2559 = (clamp((0.5 - abs(_2503)) * 10.0, 0.0, 1.0) * _2539) * _2456.x;\n        vec2 _2567 = vec2(_2489 + 0.5, 0.5 - _2496);\n        vec2 _2577 = vec2(dot(_2484, _2373), dot(_2491, _2373));\n        vec2 _2587 = vec2(dot(_2484, _2376), dot(_2491, _2376));\n        int param_8 = _2451 + 5;\n        vec4 _2592 = fa_light_texel(param_8);\n        int param_9 = _2451 + 3;\n        vec4 _2597 = fa_light_texel(param_9);\n        int param_10 = _2451 + 4;\n        vec4 _2602 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2592.xyz;\n        bool _2612 = _2597.z > _2597.x;\n        if (_2612)\n        {\n            vec4 param_11 = _2597;\n            vec2 param_12 = _2567;\n            vec2 param_13 = _2401;\n            vec2 param_14 = _2577;\n            vec2 param_15 = _2587;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2411 > 0.5) && (_2411 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2638 = fa_dc_to_linear(param_16);\n                vec4 _12111 = tx;\n                _12111.x = _2638.x;\n                _12111.y = _2638.y;\n                _12111.z = _2638.z;\n                tx = _12111;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2559 * tex_a) * _2592.w, 0.0, 1.0)));\n        if (_2602.z > _2602.x)\n        {\n            vec4 param_17 = _2602;\n            vec2 param_18 = _2567;\n            vec2 param_19 = _2401;\n            vec2 param_20 = _2577;\n            vec2 param_21 = _2587;\n            vec4 _2682 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2411 > 1.5)\n            {\n                vec3 param_22 = _2682.xyz;\n                vec3 _2692 = fa_dc_to_srgb(param_22);\n                _2686 = _2692;\n            }\n            else\n            {\n                _2686 = _2682.xyz;\n            }\n            vec3 _2701 = (_2686 * 2.0) - vec3(1.0);\n            vec2 _2706 = _2701.xy * _2456.y;\n            vec3 _2728 = (normalize(_2484) * _2706.x) + (normalize(_2491) * _2706.y);\n            vec3 _2731 = normalize(normal);\n            normal = normalize(mix(_2731, normalize((_2731 * max(_2701.z, 0.0500000007450580596923828125)) + (_2728 - (_2731 * dot(_2731, _2728)))), vec3(clamp(_2559 * (_2612 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8629 = ix < org.x;\n    bool _8638;\n    if (!_8629)\n    {\n        _8638 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8638 = _8629;\n    }\n    bool _8646;\n    if (!_8638)\n    {\n        _8646 = iz < org.y;\n    }\n    else\n    {\n        _8646 = _8638;\n    }\n    bool _8655;\n    if (!_8646)\n    {\n        _8655 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8655 = _8646;\n    }\n    if (_8655)\n    {\n        return 0.0;\n    }\n    int _8665 = ((ix & 31) * 32) + (iz & 31);\n    int _8670 = base + (_8665 >> 2);\n    vec4 _8681 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8670 & 1023, _8670 >> 10), 0);\n    int _8684 = _8665 & 3;\n    float _8688;\n    if (_8684 == 0)\n    {\n        _8688 = _8681.x;\n    }\n    else\n    {\n        float _8696;\n        if (_8684 == 1)\n        {\n            _8696 = _8681.y;\n        }\n        else\n        {\n            float _8704;\n            if (_8684 == 2)\n            {\n                _8704 = _8681.z;\n            }\n            else\n            {\n                _8704 = _8681.w;\n            }\n            _8696 = _8704;\n        }\n        _8688 = _8696;\n    }\n    return float(y < (_8688 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8734 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8739 = _8734.xz - vec2(0.5);\n    vec2 _8742 = floor(_8739);\n    vec2 _8746 = _8739 - _8742;\n    int _8750 = int(_8742.x);\n    int _8754 = int(_8742.y);\n    int _8758 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8766 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8750;\n    int param_1 = _8754;\n    float _8774 = _8734.y;\n    float param_2 = _8774;\n    int param_3 = _8758;\n    ivec2 param_4 = _8766;\n    int _8782 = _8750 + 1;\n    int param_5 = _8782;\n    int param_6 = _8754;\n    float param_7 = _8774;\n    int param_8 = _8758;\n    ivec2 param_9 = _8766;\n    int _8796 = _8754 + 1;\n    int param_10 = _8750;\n    int param_11 = _8796;\n    float param_12 = _8774;\n    int param_13 = _8758;\n    ivec2 param_14 = _8766;\n    int param_15 = _8782;\n    int param_16 = _8796;\n    float param_17 = _8774;\n    int param_18 = _8758;\n    ivec2 param_19 = _8766;\n    float _8826 = _8746.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8826), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8826), _8746.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8416 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8426 = _8416 + vec3(dot(_8416, _8416.yzx + vec3(33.3300018310546875)));\n    return fract((_8426.x + _8426.y) * _8426.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8440 = floor(p);\n    vec2 _8443 = fract(p);\n    vec2 _8451 = (_8443 * _8443) * (vec2(3.0) - (_8443 * 2.0));\n    vec2 _8456 = mod(_8440, vec2(period));\n    vec2 _8463 = mod(_8440 + vec2(1.0), vec2(period));\n    vec2 param = _8456;\n    vec2 param_1 = vec2(_8463.x, _8456.y);\n    float _8475 = _8451.x;\n    vec2 param_2 = vec2(_8456.x, _8463.y);\n    vec2 param_3 = _8463;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8475), mix(fa_hash21(param_2), fa_hash21(param_3), _8475), _8451.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8518 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8518 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8526 = xz * 3.0;\n    vec2 _8532 = mod(floor(_8526), vec2(3840.0));\n    vec2 param = _8532 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8550 = fract(_8526) - vec2(0.5);\n    vec2 param_1 = _8532 + vec2(3.0);\n    vec2 param_2 = _8532 + vec2(29.0);\n    vec2 _8568 = _8550 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8532 + vec2(17.0);\n    float _8580 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8583 = length(_8568);\n    float _8588 = _8583 - (_8580 * 0.3499999940395355224609375);\n    return (_8568 / vec2(max(_8583, 9.9999997473787516355514526367188e-05))) * ((sin(_8588 * 70.0) * (((1.0 - _8580) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8588)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8550.x), abs(_8550.y))))) * _8518);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8842 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8842;\n    float _8846 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8846;\n    float _8850 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8850;\n    if (((_8842 <= 0.0) && (_8846 <= 0.0)) && (_8850 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8868 = 1.0 - fa_shelter(param);\n    float _8870 = wet;\n    float _8871 = _8870 * _8868;\n    wet = _8871;\n    float _8873 = snow;\n    float _8874 = _8873 * _8868;\n    snow = _8874;\n    float _8876 = pud;\n    float _8877 = _8876 * _8868;\n    pud = _8877;\n    if (((_8871 <= 0.0) && (_8874 <= 0.0)) && (_8877 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8892 = s.normal;\n    float _8896 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8892).y);\n    float _8899 = s.metallic;\n    float _8901 = 1.0 - clamp(_8899, 0.0, 1.0);\n    float _8905 = 1.0 - _8896;\n    float _8906 = wet * _8905;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8906) * _8901));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8906);\n    float _8929 = (0.300000011920928955078125 * _8906) * _8901;\n    if (_8929 > s.clearcoat)\n    {\n        s.clearcoat = _8929;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8942;\n    if (pud > 0.0)\n    {\n        _8942 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8942 = 0.0;\n    }\n    if (_8942 > 0.0)\n    {\n        vec2 _8960 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8960 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8960 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8993 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8942) * _8905;\n        if (_8993 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8993));\n            float _9008 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9008 > 0.0)\n            {\n                vec2 param_5 = _8960;\n                float param_6 = _9008;\n                float param_7 = fa_footprint;\n                vec2 _9020 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9020.x, 0.0, _9020.y) * _8993);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8993));\n            s.metallic *= (1.0 - _8993);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8993);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8993);\n            s.clearcoat = max(s.clearcoat, _8993);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8896 * 0.949999988079071044921875));\n    s.metallic *= _8905;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8896);\n    s.clearcoat *= _8905;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9109 = float(3 << rootLevel);\n    float span = _9109;\n    vec3 _9115 = floor(rel / vec3(_9109));\n    bool _9118 = any(lessThan(_9115, vec3(0.0)));\n    bool _9126;\n    if (!_9118)\n    {\n        _9126 = any(greaterThanEqual(_9115, dims));\n    }\n    else\n    {\n        _9126 = _9118;\n    }\n    if (_9126)\n    {\n        return 0;\n    }\n    int _9146 = int((_9115.x + (dims.x * (_9115.y + (dims.y * _9115.z)))) + 0.5);\n    int param = base + (_9146 / 4);\n    int code = int(fa_light_texel(param)[_9146 & 3]);\n    vec3 org = _9115 * span;\n    int _9164 = rootLevel + 2;\n    for (int k = 0; (k < _9164) && (code > 0); k++)\n    {\n        float _9177 = span;\n        float _9178 = _9177 * 0.5;\n        span = _9178;\n        vec3 _9180 = org;\n        vec3 _9185 = step(_9180 + vec3(_9178), rel);\n        org = _9180 + (_9185 * _9178);\n        int _9203 = int(((_9185.x + (2.0 * _9185.y)) + (4.0 * _9185.z)) + 0.5);\n        int param_1 = (base + code) + (_9203 / 4);\n        code = int(fa_light_texel(param_1)[_9203 & 3]);\n    }\n    int _9220;\n    if (code < 0)\n    {\n        _9220 = -code;\n    }\n    else\n    {\n        _9220 = 0;\n    }\n    return _9220;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5988 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5991 = _5988.x;\n    float _5993 = _5988.z;\n    vec2 e = vec2(_5991, _5993);\n    if (_5988.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5993)) * ((_5991 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5991)) * ((_5993 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9235 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9243 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9251 = fa_light_texel(param_2);\n    float _9255 = max(_9235.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9263 = (fa_world_pos - _9235.xyz) / vec3(_9255);\n    int _9270 = region + int(_9251.x + 0.5);\n    int param_3 = _9270;\n    vec3 param_4 = _9263;\n    vec3 param_5 = _9243.xyz;\n    int param_6 = int(_9243.w + 0.5);\n    int _9284 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9284 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9299 = _9263 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9303 = _9270 + _9284;\n    int param_7 = _9303;\n    vec4 _9305 = fa_light_texel(param_7);\n    bool _9309 = _9305.x < 0.0;\n    int _9312;\n    if (_9309)\n    {\n        _9312 = min(int(_9305.y + 0.5), 8);\n    }\n    else\n    {\n        _9312 = 1;\n    }\n    float _9326 = 0.3257350027561187744140625 * n.y;\n    float _9330 = 0.3257350027561187744140625 * n.z;\n    float _9334 = 0.3257350027561187744140625 * n.x;\n    float _9341 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9348 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9357 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9364 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9377 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9387 = 8 + int(_9251.w);\n    int _9399;\n    float _9556;\n    float _9569;\n    float _9583;\n    for (int i = 0; i < _9312; i++)\n    {\n        if (_9309)\n        {\n            int param_8 = (_9303 + 1) + (i / 4);\n            _9399 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9399 = _9284;\n        }\n        vec4 brick = _9305;\n        if (_9309)\n        {\n            int param_9 = _9270 + _9399;\n            brick = fa_light_texel(param_9);\n        }\n        int _9432 = int(brick.x + 0.5);\n        int _9435 = _9432 & 15;\n        float _9439 = float(1 << _9435);\n        bool _9442 = !_9309;\n        bool _9448;\n        if (_9442)\n        {\n            _9448 = (_9432 & 16) != 0;\n        }\n        else\n        {\n            _9448 = _9442;\n        }\n        bool _9452 = (_9432 & 32) != 0;\n        vec3 spot = _9263;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9309)\n        {\n            vec3 _9461 = spot;\n            vec3 _9470 = clamp(_9461, brick.yzw, brick.yzw + vec3(3.0 * _9439));\n            float _9477 = 1.0 - (length(_9461 - _9470) / _9439);\n            within = _9477;\n            spot = _9470;\n            if (!(_9477 > 0.0))\n            {\n                continue;\n            }\n            float _9487 = 1.0 - within;\n            pull = within / max(_9487 * _9487, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9255 * _9439;\n            info.x = float(_9435);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9514 = (spot - brick.yzw) / vec3(_9439);\n        vec3 _9517 = floor(_9514);\n        vec3 _9519 = clamp(_9517, vec3(0.0), vec3(2.0));\n        vec3 _9524 = clamp(_9514 - _9519, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9387; k++)\n        {\n            float _9542 = float(k & 1);\n            float _9546 = float((k >> 1) & 1);\n            float _9550 = float((k >> 2) & 1);\n            if (_9542 > 0.5)\n            {\n                _9556 = _9524.x;\n            }\n            else\n            {\n                _9556 = 1.0 - _9524.x;\n            }\n            if (_9546 > 0.5)\n            {\n                _9569 = _9524.y;\n            }\n            else\n            {\n                _9569 = 1.0 - _9524.y;\n            }\n            if (_9550 > 0.5)\n            {\n                _9583 = _9524.z;\n            }\n            else\n            {\n                _9583 = 1.0 - _9524.z;\n            }\n            float w = (_9556 * _9569) * _9583;\n            vec3 _9597 = _9519 + vec3(_9542, _9546, _9550);\n            int _9610 = int(((_9597.x + (4.0 * _9597.y)) + (16.0 * _9597.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9270 + _9399) + 1) + (_9610 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9630 = int(blocks[_9610 & 3]);\n            if (_9630 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9630 < 0))\n            {\n                continue;\n            }\n            vec2 _9658 = vec2(float(_9630 % 102) * 10.0, 1024.0 + (float(_9630 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9452)\n            {\n                vec2 param_11 = _9658 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9684 = ((_9299 - (brick.yzw + (_9597 * _9439))) * _9255) - moved;\n            float _9687 = length(_9684);\n            if (_9687 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9696 = _9684 / vec3(_9687);\n                float _9703 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9696, n)) * 0.5);\n                w *= (_9703 * _9703);\n                if (!_9448)\n                {\n                    vec3 param_12 = _9696;\n                    vec2 param_13 = (_9658 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9725 = fa_gi_fetch(param_13);\n                    float _9732 = min(_9687 / _9251.y, 1.0);\n                    float _9735 = _9725.x;\n                    if (_9732 > _9735)\n                    {\n                        float _9748 = max(_9725.y - (_9735 * _9735), 0.0);\n                        float _9753 = _9732 - _9735;\n                        float _9762 = _9748 / max(_9748 + (_9753 * _9753), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9762 * _9762) * _9762);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9658 + vec2(0.5, 10.5);\n            vec4 _9783 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9658 + vec2(1.5, 10.5);\n            vec4 _9789 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9658 + vec2(2.5, 10.5);\n            vec4 _9795 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9658 + vec2(3.5, 10.5);\n            vec4 _9801 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9658 + vec2(4.5, 10.5);\n            vec4 _9807 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9658 + vec2(5.5, 10.5);\n            vec4 _9814 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9658 + vec2(6.5, 10.5);\n            here += ((((((((((_9783.xyz * 0.2820948064327239990234375) + (vec3(_9783.w, _9789.xy) * _9326)) + (vec3(_9789.zw, _9795.x) * _9330)) + (_9795.yzw * _9334)) + (_9801.xyz * _9341)) + (vec3(_9801.w, _9807.xy) * _9348)) + (vec3(_9807.zw, _9814.x) * _9357)) + (_9814.yzw * _9364)) + (fa_gi_fetch(param_20).xyz * _9377)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9907 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9907 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9907 / total));\n        weights += _9907;\n        if (_9442 || (_9907 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9517, vec3(1.0)), 2.0);\n        }\n        if (_9309 && (_9907 > strongest))\n        {\n            strongest = _9907;\n            spacing = _9255 * _9439;\n            info.x = float(_9435);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9251.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9981 = !moving;\n    bool _9988;\n    if (_9981)\n    {\n        _9988 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9988 = _9981;\n    }\n    if (_9988)\n    {\n        return;\n    }\n    vec4 _9993 = slot;\n    float _9995 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9993;\n    spacing = _9995;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10004 = left * layer.w;\n    bool _10007 = !(left > 0.001000000047497451305389404296875);\n    bool _10014;\n    if (!_10007)\n    {\n        _10014 = !(_10004 > 0.0);\n    }\n    else\n    {\n        _10014 = _10007;\n    }\n    if (_10014)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10004);\n    left -= _10004;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10032 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10037 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10037) && (i < 8); i++)\n    {\n        int param = _10032;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10080 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10080;\n        if (!(_10080.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10037 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _886 = max(c, vec3(0.0));\n    vec3 _906 = mix(pow((_886 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _886 * vec3(0.077399380505084991455078125), step(_886, vec3(0.040449999272823333740234375)));\n    bvec3 _921 = bvec3(fa_mesh_fs_params[55].z > 0.5);\n    return vec3(_921.x ? _906.x : c.x, _921.y ? _906.y : c.y, _921.z ? _906.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6508;\n    if (fa_lm.z > 0.5)\n    {\n        _6508 = 0.0;\n    }\n    else\n    {\n        _6508 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6524 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6508 >= 1.0) && (!_6524))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6539 = fa_light_texel(param_1);\n    bool _6554;\n    if (_6524)\n    {\n        _6554 = (int(_6539.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6554 = _6524;\n    }\n    if (_6554)\n    {\n        return 0.0;\n    }\n    bool _6559 = _6508 < 1.0;\n    bool _6565;\n    if (_6559)\n    {\n        _6565 = _6539.w > 0.5;\n    }\n    else\n    {\n        _6565 = _6559;\n    }\n    return _6565 ? _6508 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1285 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1298 = (c - (ru * hx)) - p;\n        vec3 _1304 = ru * (2.0 * hx);\n        float _1310 = max(dot(_1304, _1304), 9.9999999392252902907785028219223e-09);\n        float _1314 = dot(_1298, _1304);\n        float t = clamp((-_1314) / _1310, 0.0, 1.0);\n        if (_1285)\n        {\n            float _1329 = dot(r, _1304);\n            float _1335 = _1310 - (_1329 * _1329);\n            if (abs(_1335) > (9.9999997473787516355514526367188e-06 * _1310))\n            {\n                t = clamp(((dot(r, _1298) * _1329) - _1314) / _1335, 0.0, 1.0);\n            }\n        }\n        return (p + _1298) + (_1304 * t);\n    }\n    vec3 q = p;\n    float _1367 = dot(r, axis);\n    bool _1374;\n    if (_1285)\n    {\n        _1374 = abs(_1367) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1374 = _1285;\n    }\n    if (_1374)\n    {\n        float _1384 = dot(c - p, axis) / _1367;\n        if (_1384 > 0.0)\n        {\n            q = p + (r * _1384);\n        }\n    }\n    vec3 _1397 = q - c;\n    vec2 xy = vec2(dot(_1397, ru), dot(_1397, uu));\n    if (shape > 0.5)\n    {\n        float _1412 = length(xy);\n        if (_1412 > hx)\n        {\n            xy *= (hx / _1412);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1205 = dot(d, right);\n    float _1209 = dot(d, up);\n    float _1220;\n    if (((_1205 * _1205) + (_1209 * _1209)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1220 = atan(_1209, _1205) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1220 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1220 - floor(_1220)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _927 = abs(d);\n    float _929 = _927.x;\n    float _931 = _927.y;\n    bool _932 = _929 >= _931;\n    bool _940;\n    if (_932)\n    {\n        _940 = _929 >= _927.z;\n    }\n    else\n    {\n        _940 = _932;\n    }\n    int _941;\n    if (_940)\n    {\n        _941 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _954;\n        if (_931 >= _927.z)\n        {\n            _954 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _954 = (d.z > 0.0) ? 4 : 5;\n        }\n        _941 = _954;\n    }\n    return _941;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1131 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1144 = abs(_1131 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1150 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1150 * 4096.0), _1150);\n    vec2 param_1 = fract(_1131);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1144.x, _1144.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1450 = fa_light_base(param);\n    bool _1454 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1450;\n    vec4 _1458 = fa_light_texel(param_1);\n    int param_2 = _1450 + 1;\n    vec4 _1463 = fa_light_texel(param_2);\n    float _1466 = _1463.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1476 = _1454 && (_1466 > 2.5);\n    fa_light_is_area = _1476;\n    bool _1478 = _1466 < 0.5;\n    vec3 l;\n    if (_1478)\n    {\n        l = normalize(_1458.xyz);\n        if (_1454)\n        {\n            int param_3 = _1450 + 6;\n            vec4 _1492 = fa_light_texel(param_3);\n            float _1494 = _1492.z;\n            if (_1494 > 0.5)\n            {\n                int param_4 = _1450 + 4;\n                vec4 _1502 = fa_light_texel(param_4);\n                int param_5 = _1450 + 5;\n                vec4 _1507 = fa_light_texel(param_5);\n                bool _1528 = _1494 < 1.5;\n                bool _1535;\n                if (!_1528)\n                {\n                    _1535 = _1494 > 2.5;\n                }\n                else\n                {\n                    _1535 = _1528;\n                }\n                if (_1535)\n                {\n                    vec2 param_6 = _1492.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1502.xyz) * _1502.w, (-dot(world_pos, _1507.xyz)) * _1507.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1494 > 1.5)\n                {\n                    int param_8 = _1450 + 7;\n                    int param_9 = _1450 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1492.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1575 = _1458.xyz;\n        vec3 _1577 = _1575 - world_pos;\n        vec3 to_light = _1577;\n        float _1580 = length(_1577);\n        float reach = _1580;\n        bool front = true;\n        if (_1476)\n        {\n            int param_14 = _1450 + 7;\n            reach = max(_1580 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1450 + 4;\n            vec4 _1603 = fa_light_texel(param_15);\n            int param_16 = _1450 + 5;\n            vec4 _1608 = fa_light_texel(param_16);\n            int param_17 = _1450 + 6;\n            vec4 _1613 = fa_light_texel(param_17);\n            float _1614 = _1613.w;\n            int param_18 = _1450 + 2;\n            vec3 _1621 = normalize(fa_light_texel(param_18).xyz);\n            bool _1623 = _1614 > 1.5;\n            bool _1631;\n            if (!_1623)\n            {\n                _1631 = dot(_1621, to_light) < 0.0;\n            }\n            else\n            {\n                _1631 = _1623;\n            }\n            front = _1631;\n            vec3 r = vec3(0.0);\n            bool _1637 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1648;\n            if (_1637)\n            {\n                _1648 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1648 = _1637;\n            }\n            vec4 _1649;\n            if (_1648)\n            {\n                _1649 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1649 = fa_mesh_fs_params[0];\n            }\n            vec3 _1662 = _1649.xyz - world_pos;\n            bool _1666 = dot(n, n) > 0.5;\n            bool _1674;\n            if (_1666)\n            {\n                _1674 = dot(_1662, _1662) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1674 = _1666;\n            }\n            if (_1674)\n            {\n                r = reflect(-normalize(_1662), normalize(n));\n            }\n            vec3 param_19 = _1575;\n            vec3 param_20 = _1621;\n            vec3 param_21 = _1603.xyz;\n            vec3 param_22 = _1608.xyz;\n            float param_23 = _1603.w;\n            float param_24 = _1608.w;\n            float param_25 = _1614;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1710 = length(to_light);\n        dist = _1710;\n        l = to_light / vec3(max(_1710, 9.9999997473787516355514526367188e-05));\n        float _1724 = reach / max(_1458.w, 0.001000000047497451305389404296875);\n        float _1730 = clamp(1.0 - (_1724 * _1724), 0.0, 1.0);\n        float _1732;\n        if (front)\n        {\n            _1732 = _1730 * _1730;\n        }\n        else\n        {\n            _1732 = 0.0;\n        }\n        atten = _1732;\n        bool _1743 = _1466 < 2.5;\n        if ((_1466 > 1.5) && _1743)\n        {\n            int param_28 = _1450 + 2;\n            vec4 _1751 = fa_light_texel(param_28);\n            float _1761 = _1751.w;\n            int param_29 = _1450 + 3;\n            vec4 _1766 = fa_light_texel(param_29);\n            float _1767 = _1766.x;\n            float cos_inner = _1767;\n            if (_1767 > 1.5)\n            {\n                cos_inner = mix(_1761, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1761, cos_inner, dot(-l, normalize(_1751.xyz)));\n        }\n        if (_1454 && (_1466 < 1.5))\n        {\n            int param_30 = _1450 + 6;\n            vec4 _1791 = fa_light_texel(param_30);\n            if (_1791.z > 0.5)\n            {\n                vec3 _1799 = -to_light;\n                int param_31 = _1450 + 4;\n                int param_32 = _1450 + 5;\n                vec3 _1813 = fa_light_texel(param_31).xyz;\n                vec3 _1817 = fa_light_texel(param_32).xyz;\n                vec3 _1826 = vec3(dot(_1799, _1813), dot(_1799, _1817), dot(_1799, cross(_1813, _1817)));\n                vec3 param_33 = _1826;\n                int _1830 = fa_cube_face(param_33);\n                int param_34 = _1830;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1857 = vec2(dot(_1826, cross(param_35, param_36)), dot(_1826, param_36)) / vec2(max(dot(_1826, param_35), 9.9999997473787516355514526367188e-05));\n                int _1861 = _1830 / 3;\n                vec2 param_37 = _1791.xy + (vec2(float(_1830 - (_1861 * 3)), float(_1861)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1857.x), 0.5 - (0.5 * _1857.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1450 + 7;\n            vec4 _1891 = fa_light_texel(param_39);\n            if (_1891.z > 0.5)\n            {\n                int param_40 = _1450 + 2;\n                int param_41 = _1450 + 4;\n                int param_42 = _1450 + 5;\n                vec2 param_43 = _1891.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1454 && _1743)\n            {\n                int param_48 = _1450 + 6;\n                vec4 _1938 = fa_light_texel(param_48);\n                int param_49 = _1450 + 7;\n                vec4 _1943 = fa_light_texel(param_49);\n                bool _1946 = _1938.z > 0.5;\n                bool _1953;\n                if (!_1946)\n                {\n                    _1953 = _1943.z > 0.5;\n                }\n                else\n                {\n                    _1953 = _1946;\n                }\n                if (_1953)\n                {\n                    int param_50 = _1450 + 2;\n                    vec4 _1960 = fa_light_texel(param_50);\n                    vec3 _1964 = normalize(_1960.xyz);\n                    int param_51 = _1450 + 4;\n                    vec4 _1969 = fa_light_texel(param_51);\n                    int param_52 = _1450 + 5;\n                    vec4 _1974 = fa_light_texel(param_52);\n                    if (_1946)\n                    {\n                        vec3 _1982 = -to_light;\n                        float _1989 = _1960.w;\n                        float _2005 = 0.5 / max(dot(_1982, _1964) * (sqrt(max(1.0 - (_1989 * _1989), 0.0)) / max(_1989, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1938.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_1982, _1969.xyz) * _2005), 0.5 - (dot(_1982, _1974.xyz) * _2005));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1943.z > 0.5)\n                    {\n                        vec2 param_55 = _1943.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _1964;\n                        vec3 param_58 = _1969.xyz;\n                        vec3 param_59 = _1974.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11939 = _1463.xyz * atten;\n    if (_1454)\n    {\n        _11939 *= fa_light_tint;\n    }\n    int _2074;\n    if (_1478)\n    {\n        _2074 = 0;\n    }\n    else\n    {\n        _2074 = ((_1466 > 1.5) && (_1466 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11939, atten, 1.0, dist, _2074);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6635 = n < 0;\n    bool _6642;\n    if (!_6635)\n    {\n        _6642 = n >= fa_light_count();\n    }\n    else\n    {\n        _6642 = _6635;\n    }\n    if (_6642)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6650 = fa_cl_light(param);\n    int param_1 = _6650;\n    float _6654 = fa_baked_keep(param_1);\n    if (_6654 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6650;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _6670 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_6670.direction, _6670.color * _6654, _6670.attenuation * _6654, _6670.shadow, _6670._distance, _6670.type);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5458 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5465 = texelFetch(fa_screen_tex_fa_shadow_smp, _5458, 0);\n    bool _5468 = _5465.w > 0.5;\n    bool _5478;\n    if (_5468)\n    {\n        _5478 = abs(d - _5465.x) <= tol;\n    }\n    else\n    {\n        _5478 = _5468;\n    }\n    if (_5478)\n    {\n        best = min(best, mod(floor(_5465.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5458;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3656 = int(face.y + 0.5);\n    int _3667 = 32 >> _3656;\n    int _3670 = 32 >> ((want < _3656) ? _3656 : want);\n    int n = _3670;\n    vec2 _3682 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3694 = ivec2(clamp(floor(_3682 * float(_3670)), vec2(0.0), vec2(float(_3670 - 1))));\n    ivec2 page = _3694;\n    int _3712 = (((((_3667 * _3667) - (_3670 * _3670)) * 4) / 3) + (_3694.y * _3670)) + _3694.x;\n    int param = int(face.x + 0.5) + (_3712 >> 2);\n    vec4 _3722 = fa_light_texel(param);\n    int _3725 = _3712 & 3;\n    float _3729;\n    if (_3725 == 0)\n    {\n        _3729 = _3722.x;\n    }\n    else\n    {\n        float _3737;\n        if (_3725 == 1)\n        {\n            _3737 = _3722.y;\n        }\n        else\n        {\n            float _3745;\n            if (_3725 == 2)\n            {\n                _3745 = _3722.z;\n            }\n            else\n            {\n                _3745 = _3722.w;\n            }\n            _3737 = _3745;\n        }\n        _3729 = _3737;\n    }\n    if (_3729 < 0.5)\n    {\n        return -1;\n    }\n    int _3764 = int(_3729 + 0.5);\n    int _3768 = (_3764 >> 14) & 15;\n    int _3770 = 32 >> _3768;\n    n = _3770;\n    float _3773 = float(_3770);\n    page = ivec2(clamp(floor(_3682 * _3773), vec2(0.0), vec2(float(_3770 - 1))));\n    int _3785 = (_3764 & 16383) - 1;\n    int _3790 = int(fa_shadows[44].w + 0.5);\n    float _3801 = ((2.0 * face.z) * q.z) / (_3773 * 128.0);\n    float _3806;\n    if (biases.y > 0.0)\n    {\n        _3806 = biases.y;\n    }\n    else\n    {\n        _3806 = 1.5 * _3801;\n    }\n    vec3 _3820 = q + (dq * _3806);\n    float _3828 = _3820.z;\n    int _3848 = _3785 / _3790;\n    vec2 _3858 = vec2(float(_3785 - (_3848 * _3790)), float(_3848)) * 136.0;\n    uv = ((_3858 + vec2(4.0)) + clamp(((((_3820.xy / vec2((2.0 * face.z) * max(_3828, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3858 + vec2(0.5)) / fa_shadows[46].xy, (_3858 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3888;\n    if (biases.x > 0.0)\n    {\n        _3888 = biases.x;\n    }\n    else\n    {\n        _3888 = 1.5 * _3801;\n    }\n    z = vec4(_3828 - (_3888 * (1.0 + (0.5 * biases.z))), _3801, (_3801 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3764 >> 18);\n    return _3768;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2869 = fa_shadow_depth(param, param_1);\n    float _2873;\n    if (conv.x < 0.5)\n    {\n        _2873 = _2869;\n    }\n    else\n    {\n        _2873 = (conv.y * conv.z) / (conv.z - (_2869 * (conv.z - conv.y)));\n    }\n    return _2873;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2771;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2771 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2771 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2771, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2919 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2925 = vec2(cos(_2919), sin(_2919));\n    vec2 dir = _2925;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2934;\n        if (k < 0.0)\n        {\n            _2934 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2934 = k;\n        }\n        float _2957 = clamp((_2934 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2975 = sqrt((float(i) + 0.5) * 0.0625) * _2957;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2975));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2989 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2989 < (zr - (_2975 * plane)))\n            {\n                sum += _2989;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3017 = sum / cnt;\n        float _3027;\n        if (k < 0.0)\n        {\n            _3027 = (-k) / max(_3017, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3027 = k;\n        }\n        fa_shadow_want = ((max(zr - _3017, 0.0) * unit) * _3027) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2925;\n    }\n    float lit = 0.0;\n    int _3061 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3061; i_1++)\n    {\n        float _3080 = sqrt((float(i_1) + 0.5) / float(_3061)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3080));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3080 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3061);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3922 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3929;\n    if (!_3922)\n    {\n        _3929 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3929 = _3922;\n    }\n    if (_3929)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3942 = fa_light_texel(param);\n    float _3943 = _3942.x;\n    if (_3943 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3952 = int(_3943 + 0.5);\n    int param_1 = _3952;\n    vec4 _3956 = fa_light_texel(param_1);\n    int param_2 = _3952 + 1;\n    vec4 _3961 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3964 = _3956.y;\n    if (_3964 > 0.0)\n    {\n        float _3981 = 1.0 - smoothstep(0.75 * _3964, _3964, length(world - fa_shadows[27].xyz));\n        fade = _3981;\n        if (_3981 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3989 = _3956.x;\n    bool _3990 = _3989 > 2.5;\n    int face = 0;\n    bool _3994 = _3989 > 3.5;\n    bool _4006;\n    if (!_3994)\n    {\n        bool _3999 = !_3990;\n        bool _4005;\n        if (_3999)\n        {\n            _4005 = _3989 > 1.5;\n        }\n        else\n        {\n            _4005 = _3999;\n        }\n        _4006 = _4005;\n    }\n    else\n    {\n        _4006 = _3994;\n    }\n    if (_4006)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4020 = clamp(dot(n, l), 0.0, 1.0);\n    float _4026 = sqrt(1.0 - (_4020 * _4020));\n    int _4031 = int(_3956.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3990)\n    {\n        int param_4 = _3952 + 2;\n        vec4 _4050 = fa_light_texel(param_4);\n        int param_5 = (_3952 + 3) + face;\n        vec4 _4057 = fa_light_texel(param_5);\n        if (_4057.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4068 = world - lpos;\n        vec3 axis;\n        if (_3994)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4068;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4026;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3952 + 4;\n            vec3 _4098 = fa_light_texel(param_12).xyz;\n            int param_13 = _3952 + 5;\n            vec3 _4104 = fa_light_texel(param_13).xyz;\n            int param_14 = _3952 + 6;\n            vec3 _4110 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4068, _4098), dot(_4068, _4104), dot(_4068, _4110));\n            vec3 _4130 = vec3(dot(n, _4098), dot(n, _4104), dot(n, _4110));\n            axis = _4130;\n            dq = _4130 * _4026;\n        }\n        planes = _4050.xy;\n        bool _4140 = q.z < _4050.x;\n        bool _4149;\n        if (!_4140)\n        {\n            _4149 = q.z > planes.y;\n        }\n        else\n        {\n            _4149 = _4140;\n        }\n        bool _4162;\n        if (!_4149)\n        {\n            _4162 = abs(q.x) > (_4050.w * q.z);\n        }\n        else\n        {\n            _4162 = _4149;\n        }\n        bool _4175;\n        if (!_4162)\n        {\n            _4175 = abs(q.y) > (_4050.w * q.z);\n        }\n        else\n        {\n            _4175 = _4162;\n        }\n        if (_4175)\n        {\n            return 1.0;\n        }\n        float _4182 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3961.xy, min(sqrt(1.0 - (_4182 * _4182)) / max(abs(dot(n, _4068)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4057.xy, _4050.w, 0.0);\n        int _4255 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4050.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3961.z)), int(_4057.z + 0.5), 5);\n        own = _4255;\n        bool _4260 = (_4031 == 2) && (_4255 < 5);\n        wide = _4260;\n        tries = _4260 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4269 = (_3952 + 2) + (face * 6);\n        int param_15 = _4269;\n        int param_16 = _4269 + 1;\n        int param_17 = _4269 + 3;\n        vec4 _4283 = fa_light_texel(param_17);\n        int param_18 = _4269 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4269 + 5;\n        vec4 _4292 = fa_light_texel(param_19);\n        float _4304 = _4292.x * max(dot(_4283, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4321 = clamp(dot(n, _4283.xyz), -1.0, 1.0);\n        float _4340 = min(sqrt(1.0 - (_4321 * _4321)) / max(abs(dot(n, world - lpos)) / max(dot(_4283, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4343 = _3961.y;\n        float _4345;\n        if (_4343 > 0.0)\n        {\n            _4345 = _4343;\n        }\n        else\n        {\n            _4345 = 1.5 * _4304;\n        }\n        vec4 _4365 = vec4(world + (n * (_4345 * _4026)), 1.0);\n        float _4369 = dot(_4283, _4365);\n        if (_4369 < _4292.y)\n        {\n            return 1.0;\n        }\n        vec2 _4386 = vec2(dot(fa_light_texel(param_15), _4365), dot(fa_light_texel(param_16), _4365)) / vec2(_4369);\n        uv = _4386;\n        bool _4391 = _4386.x < rect.x;\n        bool _4400;\n        if (!_4391)\n        {\n            _4400 = uv.x > rect.z;\n        }\n        else\n        {\n            _4400 = _4391;\n        }\n        bool _4409;\n        if (!_4400)\n        {\n            _4409 = uv.y < rect.y;\n        }\n        else\n        {\n            _4409 = _4400;\n        }\n        bool _4418;\n        if (!_4409)\n        {\n            _4418 = uv.y > rect.w;\n        }\n        else\n        {\n            _4418 = _4409;\n        }\n        if (_4418)\n        {\n            return 1.0;\n        }\n        float _4424 = _3961.x;\n        float _4426;\n        if (_4424 > 0.0)\n        {\n            _4426 = _4424;\n        }\n        else\n        {\n            _4426 = 1.5 * _4304;\n        }\n        z = vec4(_4369 - (_4426 * (1.0 + (0.5 * _4340))), _4304, (_4304 * min(_4340, 3.0)) * 0.5, 0.0);\n        planes = _4292.yz;\n    }\n    float s = -1.0;\n    int _4466;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4498;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3990)\n        {\n            if (wide)\n            {\n                _4466 = min((own + 2), 5);\n            }\n            else\n            {\n                _4466 = own;\n            }\n            int param_20 = _4466;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4487 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4487;\n            if (_4487 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4498 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4498 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4031;\n        float param_37 = _3956.w;\n        float param_38 = _4498;\n        float _4541 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4541 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4541;\n        if (_3990)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4561;\n    if (s < 0.0)\n    {\n        _4561 = 1.0;\n    }\n    else\n    {\n        _4561 = mix(1.0, s, fade);\n    }\n    return _4561;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5498 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5504;\n    if (_5498)\n    {\n        _5504 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5504 = _5498;\n    }\n    bool _5510;\n    if (_5504)\n    {\n        _5510 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5510 = _5504;\n    }\n    if (_5510)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5522 = fa_light_texel(param);\n        float _5523 = _5522.z;\n        if (_5523 > 0.5)\n        {\n            traced = true;\n            float _5536 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5541 = fa_rt_slope;\n            float _5542 = ((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + _5541;\n            vec4 _5548 = vec4(world, 1.0);\n            float _5553 = dot(fa_mesh_fs_params[28], _5548);\n            if (_5553 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5570 = vec2(dot(fa_mesh_fs_params[26], _5548), dot(fa_mesh_fs_params[27], _5548)) / vec2(_5553);\n                float _5575 = (_5570.x * 0.5) + 0.5;\n                float _5579;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5579 = (_5570.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5579 = 0.5 - (_5570.y * 0.5);\n                }\n                bool _5595 = _5575 >= 0.0;\n                bool _5601;\n                if (_5595)\n                {\n                    _5601 = _5575 < 1.0;\n                }\n                else\n                {\n                    _5601 = _5595;\n                }\n                bool _5607;\n                if (_5601)\n                {\n                    _5607 = _5579 >= 0.0;\n                }\n                else\n                {\n                    _5607 = _5601;\n                }\n                bool _5613;\n                if (_5607)\n                {\n                    _5613 = _5579 < 1.0;\n                }\n                else\n                {\n                    _5613 = _5607;\n                }\n                if (_5613)\n                {\n                    ivec2 _5620 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5631 = clamp(ivec2(vec2(_5575, _5579) * fa_mesh_fs_params[24].zw), ivec2(0), _5620 - ivec2(1));\n                    bool _5634 = _5523 < 1.5;\n                    float _5635;\n                    if (_5634)\n                    {\n                        _5635 = 1.0;\n                    }\n                    else\n                    {\n                        _5635 = (_5523 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5649 = texelFetch(fa_screen_tex_fa_shadow_smp, _5631, 0);\n                    bool _5652 = _5649.w > 0.5;\n                    bool _5662;\n                    if (_5652)\n                    {\n                        _5662 = abs(_5536 - _5649.x) <= _5542;\n                    }\n                    else\n                    {\n                        _5662 = _5652;\n                    }\n                    if (_5662)\n                    {\n                        best = mod(floor(_5649.z / _5635), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5631;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5631 + ivec2(-1);\n                        ivec2 param_2 = _5620;\n                        float param_3 = _5536;\n                        float param_4 = _5542;\n                        float param_5 = _5635;\n                        float param_6 = best;\n                        float _5687 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5687;\n                        ivec2 param_7 = _5631 + ivec2(0, -1);\n                        ivec2 param_8 = _5620;\n                        float param_9 = _5536;\n                        float param_10 = _5542;\n                        float param_11 = _5635;\n                        float param_12 = _5687;\n                        float _5702 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5702;\n                        ivec2 param_13 = _5631 + ivec2(1, -1);\n                        ivec2 param_14 = _5620;\n                        float param_15 = _5536;\n                        float param_16 = _5542;\n                        float param_17 = _5635;\n                        float param_18 = _5702;\n                        float _5717 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5717;\n                        ivec2 param_19 = _5631 + ivec2(-1, 0);\n                        ivec2 param_20 = _5620;\n                        float param_21 = _5536;\n                        float param_22 = _5542;\n                        float param_23 = _5635;\n                        float param_24 = _5717;\n                        float _5732 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5732;\n                        ivec2 param_25 = _5631 + ivec2(1, 0);\n                        ivec2 param_26 = _5620;\n                        float param_27 = _5536;\n                        float param_28 = _5542;\n                        float param_29 = _5635;\n                        float param_30 = _5732;\n                        float _5747 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5747;\n                        ivec2 param_31 = _5631 + ivec2(-1, 1);\n                        ivec2 param_32 = _5620;\n                        float param_33 = _5536;\n                        float param_34 = _5542;\n                        float param_35 = _5635;\n                        float param_36 = _5747;\n                        float _5762 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5762;\n                        ivec2 param_37 = _5631 + ivec2(0, 1);\n                        ivec2 param_38 = _5620;\n                        float param_39 = _5536;\n                        float param_40 = _5542;\n                        float param_41 = _5635;\n                        float param_42 = _5762;\n                        float _5777 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5777;\n                        ivec2 param_43 = _5631 + ivec2(1);\n                        ivec2 param_44 = _5620;\n                        float param_45 = _5536;\n                        float param_46 = _5542;\n                        float param_47 = _5635;\n                        float param_48 = _5777;\n                        float _5792 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5792;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5811 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5620.x, 0), 0);\n                        float _5815;\n                        if (_5634)\n                        {\n                            _5815 = _5811.y;\n                        }\n                        else\n                        {\n                            float _5823;\n                            if (_5523 < 2.5)\n                            {\n                                _5823 = _5811.z;\n                            }\n                            else\n                            {\n                                _5823 = _5811.w;\n                            }\n                            _5815 = _5823;\n                        }\n                        if (_5815 < 16777214.0)\n                        {\n                            float param_49 = _5815;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5842 = !traced;\n    bool _5849;\n    if (!_5842)\n    {\n        _5849 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5849 = _5842;\n    }\n    if (_5849)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5862 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5862;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2810;\n    if (i == 0)\n    {\n        _2810 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2828;\n        if (i == 1)\n        {\n            _2828 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2836;\n            if (i == 2)\n            {\n                _2836 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2836 = fa_shadows[24].w;\n            }\n            _2828 = _2836;\n        }\n        _2810 = _2828;\n    }\n    return _2810;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3126 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3131 = clamp(dot(n, l), 0.0, 1.0);\n    float _3137 = sqrt(1.0 - (_3131 * _3131));\n    float _3145 = min(_3137 / max(_3131, 0.20000000298023223876953125), 4.0);\n    float _3150;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3150 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3150 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3175 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3150 * _3137)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3175.xy;\n    z = vec4(0.0);\n    float _3183 = _3175.x;\n    bool _3186 = _3183 < rect.x;\n    bool _3195;\n    if (!_3186)\n    {\n        _3195 = _3183 > rect.z;\n    }\n    else\n    {\n        _3195 = _3186;\n    }\n    bool _3204;\n    if (!_3195)\n    {\n        _3204 = _3175.y < rect.y;\n    }\n    else\n    {\n        _3204 = _3195;\n    }\n    bool _3213;\n    if (!_3204)\n    {\n        _3213 = _3175.y > rect.w;\n    }\n    else\n    {\n        _3213 = _3204;\n    }\n    bool _3220;\n    if (!_3213)\n    {\n        _3220 = _3175.z > 1.0;\n    }\n    else\n    {\n        _3220 = _3213;\n    }\n    if (_3220)\n    {\n        return false;\n    }\n    float _3229;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3229 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3229 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3175.z - ((_3229 * (1.0 + (0.5 * _3145))) / _3126), fa_shadows[ci * 1 + 20].x, _3126, ((fa_shadows[ci * 1 + 20].x * min(_3145, 3.0)) * 0.5) / _3126);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3279 = fa_vsm_texel(param);\n    int _3282 = entry & 3;\n    float _3285;\n    if (_3282 == 0)\n    {\n        _3285 = _3279.x;\n    }\n    else\n    {\n        float _3293;\n        if (_3282 == 1)\n        {\n            _3293 = _3279.y;\n        }\n        else\n        {\n            float _3301;\n            if (_3282 == 2)\n            {\n                _3301 = _3279.z;\n            }\n            else\n            {\n                _3301 = _3279.w;\n            }\n            _3293 = _3301;\n        }\n        _3285 = _3293;\n    }\n    return _3285;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3328 = 0.125 * exp2(float(level));\n    float _3334 = exp2(float(got - level));\n    float _3357 = _3328 * _3334;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3328)) + vec2(0.5))) / vec2(_3334)) * _3357), _3357, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3376 = 0.125 * exp2(float(level));\n    vec2 _3385 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3376));\n    float _3387 = _3385.x;\n    bool _3388 = _3387 < 0.0;\n    bool _3395;\n    if (!_3388)\n    {\n        _3395 = _3385.y < 0.0;\n    }\n    else\n    {\n        _3395 = _3388;\n    }\n    bool _3402;\n    if (!_3395)\n    {\n        _3402 = _3387 >= 64.0;\n    }\n    else\n    {\n        _3402 = _3395;\n    }\n    bool _3409;\n    if (!_3402)\n    {\n        _3409 = _3385.y >= 64.0;\n    }\n    else\n    {\n        _3409 = _3402;\n    }\n    if (_3409)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3425 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3385)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3425.y * 64) + _3425.x;\n    float _3437 = fa_vsm_entry(param, param_1);\n    if (_3437 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3449 = (int(_3437 + 0.5) >> 14) & 15;\n    if (_3449 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3449;\n        vec2 param_4 = _3385;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3437);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3385 * _3376), _3376, _3437);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3486 = int(found.w + 0.5);\n    int _3494 = (_3486 & 16383) - 1;\n    int _3500 = int(fa_shadows[44].w + 0.5);\n    float _3504 = found.z * 0.0078125;\n    float _3509;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3509 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3509 = found.z * 0.01171875;\n    }\n    float _3522 = _3509 * b.z;\n    int _3548 = _3494 / _3500;\n    vec2 _3559 = vec2(float(_3494 - (_3548 * _3500)), float(_3548)) * 136.0;\n    uv = ((_3559 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3522)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3559 + vec2(0.5)) / fa_shadows[46].xy, (_3559 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3593 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3598;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3598 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3598 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3522)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3598 * (1.0 + (0.5 * b.w))) / _3593), _3504, _3593, ((_3504 * min(b.w, 3.0)) * 0.5) / _3593);\n    fa_vsm_fresh = float(_3486 >> 18);\n    return (_3486 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4581 = int(fa_shadows[25].x + 0.5);\n    if (_4581 < 1)\n    {\n        return 1.0;\n    }\n    bool _4590 = fa_shadows[29].y > 0.5;\n    float _4600 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4603;\n    if (_4590)\n    {\n        _4603 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4581 - 1;\n        _4603 = fa_shadow_split_at(param);\n    }\n    if (_4600 > _4603)\n    {\n        return 1.0;\n    }\n    int _4625 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4590)\n    {\n        int _4642 = int(fa_shadows[45].w + 0.5);\n        float _4657 = log2(max(((fa_shadows[45].x * _4600) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4662 = clamp(int(floor(_4657)), 0, _4642);\n        own = _4662;\n        if (((fa_shadows[25].y > 0.0) && (_4657 > 0.0)) && (_4662 < _4642))\n        {\n            t = clamp((fract(_4657) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4687 = (_4625 == 2) && (own < _4642);\n        wide = _4687;\n        int _4689;\n        if (_4687)\n        {\n            _4689 = min((own + 2), _4642);\n        }\n        else\n        {\n            _4689 = own;\n        }\n        m = _4689;\n        end = _4642 + 1;\n        tries = _4642 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4705 = _4581 > 1;\n        bool _4712;\n        if (_4705)\n        {\n            _4712 = _4600 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4712 = _4705;\n        }\n        if (_4712)\n        {\n            m = 1;\n        }\n        bool _4716 = _4581 > 2;\n        bool _4723;\n        if (_4716)\n        {\n            _4723 = _4600 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4723 = _4716;\n        }\n        if (_4723)\n        {\n            m = 2;\n        }\n        bool _4727 = _4581 > 3;\n        bool _4734;\n        if (_4727)\n        {\n            _4734 = _4600 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4734 = _4727;\n        }\n        if (_4734)\n        {\n            m = 3;\n        }\n        int _4738 = min(_4581, 4);\n        end = _4738;\n        tries = _4738;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4590)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4774 = clamp(dot(n, l), 0.0, 1.0);\n        float _4780 = sqrt(1.0 - (_4774 * _4774));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4780, min(_4780 / max(_4774, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4873;\n    int _4944;\n    float _4972;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4590)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4827 = fa_vsm_page_at(param_1, param_2);\n            float _4829 = _4827.w;\n            bool _4830 = _4829 >= 0.0;\n            has = _4830;\n            none = (_4829 > (-1.5)) && (!_4830);\n            if (_4830)\n            {\n                vec4 param_3 = _4827;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4850 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4850;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4866 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4866;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4873 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4873 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4625;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4873;\n            float _4915 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4915;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4944 = end;\n            }\n            else\n            {\n                _4944 = m + 1;\n            }\n            m = _4944;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4590)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4972 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4972 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4991 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4972, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4600 - (fa_shadow_split_at(param_29) - _4991)) / _4991, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4590)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4590)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5040 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4600 - (fa_shadows[24].x - _5040)) / _5040, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5061;\n        if ((found + 1) < _4581)\n        {\n            _5061 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5061 = 1.0;\n        }\n        s = mix(s, _5061, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5250 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5256;\n    if (_5250)\n    {\n        _5256 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5256 = _5250;\n    }\n    if (_5256)\n    {\n        float _5270 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5278 = vec4(fa_world_pos, 1.0);\n        float _5284 = dot(fa_mesh_fs_params[28], _5278);\n        if (_5284 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5303 = vec2(dot(fa_mesh_fs_params[26], _5278), dot(fa_mesh_fs_params[27], _5278)) / vec2(_5284);\n            float _5308 = (_5303.x * 0.5) + 0.5;\n            float _5312;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5312 = (_5303.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5312 = 0.5 - (_5303.y * 0.5);\n            }\n            bool _5328 = _5308 >= 0.0;\n            bool _5334;\n            if (_5328)\n            {\n                _5334 = _5308 < 1.0;\n            }\n            else\n            {\n                _5334 = _5328;\n            }\n            bool _5340;\n            if (_5334)\n            {\n                _5340 = _5312 >= 0.0;\n            }\n            else\n            {\n                _5340 = _5334;\n            }\n            bool _5346;\n            if (_5340)\n            {\n                _5346 = _5312 < 1.0;\n            }\n            else\n            {\n                _5346 = _5340;\n            }\n            if (_5346)\n            {\n                ivec2 _5362 = clamp(ivec2(vec2(_5308, _5312) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5369 = texelFetch(fa_screen_tex_fa_shadow_smp, _5362, 0);\n                bool _5372 = _5369.w > 0.5;\n                bool _5388;\n                if (_5372)\n                {\n                    _5388 = abs(_5270 - _5369.x) <= (((0.00200000009499490261077880859375 * _5270) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5388 = _5372;\n                }\n                if (_5388)\n                {\n                    rt_hit = true;\n                    rt_vis = _5369.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5408 = texelFetch(fa_screen_tex_fa_shadow_smp, _5362 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5409 = _5408.x;\n                        if (_5409 < 16777214.0)\n                        {\n                            float param = _5409;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5422 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5422)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5435 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5435;\n    }\n    if (rt_hit)\n    {\n        float _5440;\n        if (_5422)\n        {\n            _5440 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5440 = rt_vis;\n        }\n        return _5440;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6234 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6241;\n    if (!_6234)\n    {\n        _6241 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6241 = _6234;\n    }\n    if (_6241)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6254 = fa_light_texel(param);\n    float _6255 = _6254.y;\n    float len = _6255;\n    if (_6255 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6265 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6273;\n    if (_6265)\n    {\n        _6273 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6273 = _6265;\n    }\n    vec4 _6274;\n    if (_6273)\n    {\n        _6274 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6274 = fa_mesh_fs_params[0];\n    }\n    float _6285 = length(world - _6274.xyz);\n    float _6294 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6285);\n    if (_6294 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6300 = len;\n    float _6303 = min(_6300, 0.89999997615814208984375 * dist);\n    len = _6303;\n    float _6309 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6285);\n    float _6314 = _6309 + (0.5 * _6303);\n    vec3 _6320 = world + (gn * _6309);\n    float _6322 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6383;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6337 = (float(k) + _6322) * 0.083333335816860198974609375;\n        vec3 _6345 = _6320 + (l * (_6337 * len));\n        vec4 _6351 = vec4(_6345, 1.0);\n        float _6356 = dot(fa_mesh_fs_params[28], _6351);\n        if (_6356 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6374 = vec2(dot(fa_mesh_fs_params[26], _6351), dot(fa_mesh_fs_params[27], _6351)) / vec2(_6356);\n        float _6378 = _6374.x * 0.5;\n        float _6379 = _6378 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6383 = (_6374.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6383 = 0.5 - (_6374.y * 0.5);\n        }\n        bool _6399 = _6379 < 0.0;\n        bool _6406;\n        if (!_6399)\n        {\n            _6406 = _6379 >= 1.0;\n        }\n        else\n        {\n            _6406 = _6399;\n        }\n        bool _6413;\n        if (!_6406)\n        {\n            _6413 = _6383 < 0.0;\n        }\n        else\n        {\n            _6413 = _6406;\n        }\n        bool _6420;\n        if (!_6413)\n        {\n            _6420 = _6383 >= 1.0;\n        }\n        else\n        {\n            _6420 = _6413;\n        }\n        if (_6420)\n        {\n            break;\n        }\n        vec4 _6444 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6379, _6383) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6444.w < 0.5)\n        {\n            continue;\n        }\n        float _6462 = (dot(fa_mesh_fs_params[29].xyz, _6345) + fa_mesh_fs_params[29].w) - _6444.x;\n        if ((_6462 > _6309) && (_6462 < _6314))\n        {\n            occ = max(occ, (1.0 - (_6337 * _6337)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6379, 0.5 - _6378), min(_6383, 1.0 - _6383))));\n        }\n    }\n    return 1.0 - (occ * _6294);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6685 = n < 0;\n    bool _6692;\n    if (!_6685)\n    {\n        _6692 = n >= fa_light_count();\n    }\n    else\n    {\n        _6692 = _6685;\n    }\n    if (_6692)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6699 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6714 = normalize(fa_light_texel(param_1).xyz);\n        l = _6714;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6714;\n        float _6720 = fa_shadow_factor(param_2, param_3);\n        sh = _6720 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6699 < fa_cl_ndir)\n        {\n            int param_4 = _6699;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6699;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6749 = fa_light_texel(param_7).xyz;\n            vec3 _6754 = _6749 - i.world_pos;\n            float _6756 = length(_6754);\n            dist = _6756;\n            vec3 _6761 = _6754 / vec3(max(_6756, 9.9999997473787516355514526367188e-05));\n            l = _6761;\n            int param_8 = _6699;\n            vec3 param_9 = _6749;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6761;\n            float _6774 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6774 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _6699;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5968 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5968;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6084 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6089 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6084 > 0.0005000000237487256526947021484375)\n    {\n        if (_6089)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6084;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6084;\n        }\n    }\n    bool _6140 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6140)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6171 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6171)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6089 || _6140) || _6171)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6871 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6885 = toonShade;\n    vec3 _6892 = (fa_param_color(param) * _6885) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6897 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6901 = fa_light_count();\n    vec3 _6953;\n    for (int k = 0; k < _6901; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6916 = fa_light_unshadowed(param_1, param_2);\n        float _6932 = clamp((((dot(_6871, _6916.direction) + fa_material[10].x) + 1.0) - _6897) / (2.0 - (2.0 * _6897)), 0.0, 1.0);\n        float band = _6932;\n        if (_6932 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6941 = fa_light_shadow(param_3, param_4);\n            band *= _6941;\n        }\n        direct += (_6916.color * band);\n        if (_6916.type == 0)\n        {\n            _6953 = mix(_6892, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6953 = s.albedo * band;\n        }\n        lit += (_6953 * _6916.color);\n    }\n    vec3 param_5 = _6871;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6993 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6993 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6871, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6993, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5105 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5108;\n            if (_5105 == 0)\n            {\n                _5108 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5116;\n                if (_5105 == 1)\n                {\n                    _5116 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5124;\n                    if (_5105 == 2)\n                    {\n                        _5124 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5132;\n                        if (_5105 == 3)\n                        {\n                            _5132 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5141 = bvec3(_5105 == 4);\n                            _5132 = vec3(_5141.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5141.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5141.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5124 = _5132;\n                    }\n                    _5116 = _5124;\n                }\n                _5108 = _5116;\n            }\n            paint = mix(_5108, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5163 = int(fa_shadows[25].x + 0.5);\n    float _5173 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5176 = _5163 > 0;\n    bool _5185;\n    if (_5176)\n    {\n        int param = _5163 - 1;\n        _5185 = _5173 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5185 = _5176;\n    }\n    if (_5185)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5189 = _5163 > 1;\n        bool _5196;\n        if (_5189)\n        {\n            _5196 = _5173 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5196 = _5189;\n        }\n        if (_5196)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5200 = _5163 > 2;\n        bool _5207;\n        if (_5200)\n        {\n            _5207 = _5173 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5207 = _5200;\n        }\n        if (_5207)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5211 = _5163 > 3;\n        bool _5218;\n        if (_5211)\n        {\n            _5218 = _5173 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5218 = _5211;\n        }\n        if (_5218)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10329 = int(fa_pv_info.x + 0.5);\n    vec3 _10333;\n    if (_10329 == 0)\n    {\n        _10333 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10340;\n        if (_10329 == 1)\n        {\n            _10340 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10350 = bvec3(_10329 == 2);\n            _10340 = vec3(_10350.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10350.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10350.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10333 = _10340;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10333 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _536 = int(g0.w);\n    vec2 _550 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _553 = ivec2(_550);\n    ivec2 _564 = min((_553 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _569 = _550 - vec2(_553);\n    ivec2 _595 = ivec2((k - ((k / _536) * _536)) * int(g0.x), ((k / _536) * int(g0.y)) + int(g1.w));\n    vec4 _626 = vec4(_569.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _595 + _553, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _595 + ivec2(_564.x, _553.y), 0), _626), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _595 + ivec2(_553.x, _564.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _595 + _564, 0), _626), vec4(_569.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _672 = clamp(r, 0.0, g1.y);\n    float _677;\n    if (_672 < g1.x)\n    {\n        _677 = _672 / g1.x;\n    }\n    else\n    {\n        _677 = 1.0 + (((g0.z - 1.0) * log(_672 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _702 = g0.z - 1.0;\n    int _704 = int(clamp(floor(_677), 0.0, _702));\n    float _708;\n    if (_704 == 0)\n    {\n        _708 = 0.0;\n    }\n    else\n    {\n        _708 = g1.x * exp((g1.z * float(_704 - 1)) / _702);\n    }\n    float _746 = clamp((_672 - _708) / max((g1.x * exp((g1.z * float(_704)) / _702)) - _708, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_704 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _704 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _704;\n    vec2 param_7 = s;\n    vec4 _772 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _775 = _772.w;\n    float _779 = max(_775 - lo.w, 0.0);\n    float _783;\n    if (_779 > 9.9999997473787516355514526367188e-05)\n    {\n        float _787 = -_779;\n        _783 = (1.0 - exp(_787 * _746)) / (1.0 - exp(_787));\n    }\n    else\n    {\n        _783 = _746;\n    }\n    return vec4(mix(lo.xyz, _772.xyz, vec3(_783)), exp(-mix(lo.w, _775, _746)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7498 = ivec2(frag) & ivec2(3);\n    int _7501 = _7498.x;\n    int _7504 = _7498.y;\n    int _7505 = _7504 & 1;\n    int _7518 = _7504 >> 1;\n    return (float((4 * ((2 * ((_7501 & 1) ^ _7505)) + _7505)) + ((2 * ((_7501 >> 1) ^ _7518)) + _7518)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7540 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7540)\n    {\n        vec3 param = c;\n        vec3 _7545 = fa_linear_to_srgb(param);\n        c = _7545;\n    }\n    float _7550 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7555;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7565;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7565 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7565 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7565, 0.0);\n        _7555 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7555 = 0.5;\n    }\n    c = floor((c * _7550) + vec3(_7555)) / vec3(_7550);\n    if (_7540)\n    {\n        vec3 param_2 = c;\n        vec3 _7595 = fa_srgb_to_linear(param_2);\n        c = _7595;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11669 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11669 = -_11669;\n    }\n    vec2 param = fa_uv;\n    vec2 _11060 = fa_retro_uv(param);\n    vec4 _11672 = fa_vertex_color;\n    bool _11068 = fa_vertex_color.w < (-0.5);\n    if (_11068)\n    {\n        _11672 = vec4(1.0);\n    }\n    bool _11075 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11083;\n    if (_11075)\n    {\n        _11083 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11083 = _11075;\n    }\n    vec4 _11084;\n    if (_11083)\n    {\n        _11084 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11084 = fa_mesh_fs_params[0];\n    }\n    vec3 _11096 = normalize(_11084.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11669, fa_world_tangent, _11060, _11672, _11096, gl_FrontFacing);\n    Surface _11104 = fa_standard_surface(param_2);\n    vec3 _11700 = _11104.albedo;\n    float _11701 = _11104.alpha;\n    vec3 _11702 = _11104.normal;\n    float _11703 = _11104.metallic;\n    float _11704 = _11104.roughness;\n    float _11705 = _11104.occlusion;\n    vec3 _11706 = _11104.emission;\n    float _11707 = _11104.clearcoat;\n    float _11708 = _11104.clearcoat_roughness;\n    vec3 _11709 = _11104.sheen_color;\n    float _11710 = _11104.sheen_roughness;\n    float _11711 = _11104.anisotropy;\n    float _11712 = _11104.anisotropy_rotation;\n    float _11713 = _11104.specular;\n    float _11714 = _11104.ior;\n    vec3 _11715 = _11104.specular_color;\n    float _11716 = _11104.transmission;\n    float _11717 = _11104.thickness;\n    vec3 _11718 = _11104.attenuation_color;\n    float _11719 = _11104.attenuation_distance;\n    float _11720 = _11104.hair;\n    float _11721 = _11104.hair_shift;\n    float _11722 = _11104.hair_secondary_shift;\n    vec3 _11723 = _11104.hair_secondary_color;\n    float _11724 = _11104.hair_wrap;\n    vec2 _11725 = _11104.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11669, fa_world_tangent, _11060, _11672, _11096, gl_FrontFacing);\n    Surface param_4 = _11104;\n    surface(param_3, param_4);\n    _11700 = param_4.albedo;\n    _11701 = param_4.alpha;\n    _11702 = param_4.normal;\n    _11703 = param_4.metallic;\n    _11704 = param_4.roughness;\n    _11705 = param_4.occlusion;\n    _11706 = param_4.emission;\n    _11707 = param_4.clearcoat;\n    _11708 = param_4.clearcoat_roughness;\n    _11709 = param_4.sheen_color;\n    _11710 = param_4.sheen_roughness;\n    _11711 = param_4.anisotropy;\n    _11712 = param_4.anisotropy_rotation;\n    _11713 = param_4.specular;\n    _11714 = param_4.ior;\n    _11715 = param_4.specular_color;\n    _11716 = param_4.transmission;\n    _11717 = param_4.thickness;\n    _11718 = param_4.attenuation_color;\n    _11719 = param_4.attenuation_distance;\n    _11720 = param_4.hair;\n    _11721 = param_4.hair_shift;\n    _11722 = param_4.hair_secondary_shift;\n    _11723 = param_4.hair_secondary_color;\n    _11724 = param_4.hair_wrap;\n    _11725 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725);\n        fa_ground_blend(param_5, param_6);\n        _11700 = param_6.albedo;\n        _11701 = param_6.alpha;\n        _11702 = param_6.normal;\n        _11703 = param_6.metallic;\n        _11704 = param_6.roughness;\n        _11705 = param_6.occlusion;\n        _11706 = param_6.emission;\n        _11707 = param_6.clearcoat;\n        _11708 = param_6.clearcoat_roughness;\n        _11709 = param_6.sheen_color;\n        _11710 = param_6.sheen_roughness;\n        _11711 = param_6.anisotropy;\n        _11712 = param_6.anisotropy_rotation;\n        _11713 = param_6.specular;\n        _11714 = param_6.ior;\n        _11715 = param_6.specular_color;\n        _11716 = param_6.transmission;\n        _11717 = param_6.thickness;\n        _11718 = param_6.attenuation_color;\n        _11719 = param_6.attenuation_distance;\n        _11720 = param_6.hair;\n        _11721 = param_6.hair_shift;\n        _11722 = param_6.hair_secondary_shift;\n        _11723 = param_6.hair_secondary_color;\n        _11724 = param_6.hair_wrap;\n        _11725 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11669;\n    vec3 param_9 = _11700;\n    vec3 param_10 = _11702;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11700 = param_9;\n    _11702 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725);\n        vec3 param_12 = _11669;\n        fa_apply_weather(param_11, param_12);\n        _11700 = param_11.albedo;\n        _11701 = param_11.alpha;\n        _11702 = param_11.normal;\n        _11703 = param_11.metallic;\n        _11704 = param_11.roughness;\n        _11705 = param_11.occlusion;\n        _11706 = param_11.emission;\n        _11707 = param_11.clearcoat;\n        _11708 = param_11.clearcoat_roughness;\n        _11709 = param_11.sheen_color;\n        _11710 = param_11.sheen_roughness;\n        _11711 = param_11.anisotropy;\n        _11712 = param_11.anisotropy_rotation;\n        _11713 = param_11.specular;\n        _11714 = param_11.ior;\n        _11715 = param_11.specular_color;\n        _11716 = param_11.transmission;\n        _11717 = param_11.thickness;\n        _11718 = param_11.attenuation_color;\n        _11719 = param_11.attenuation_distance;\n        _11720 = param_11.hair;\n        _11721 = param_11.hair_shift;\n        _11722 = param_11.hair_secondary_shift;\n        _11723 = param_11.hair_secondary_color;\n        _11724 = param_11.hair_wrap;\n        _11725 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (_11068)\n    {\n        vec3 _11160;\n        if (fa_mesh_fs_params[55].z > 0.5)\n        {\n            vec3 param_13 = fa_vertex_color.xyz;\n            vec3 _11166 = fa_srgb_to_linear(param_13);\n            _11160 = _11166;\n        }\n        else\n        {\n            _11160 = fa_vertex_color.xyz;\n        }\n        result = _11160;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _11700;\n        }\n        else\n        {\n            vec3 _11185 = _11702;\n            vec3 _11186 = normalize(_11185);\n            bool _11192 = fa_mesh_fs_params[54].y > 0.5;\n            bool _11198;\n            if (_11192)\n            {\n                _11198 = fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _11198 = _11192;\n            }\n            if (_11198)\n            {\n                vec3 param_14 = _11186;\n                vec3 param_15 = _11096;\n                fa_pv_apply(param_14, param_15);\n            }\n            _11702 = _11186;\n            SurfaceInput param_16 = SurfaceInput(fa_world_pos, _11669, fa_world_tangent, _11060, _11672, _11096, gl_FrontFacing);\n            Surface param_17 = Surface(_11700, _11701, _11186, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725);\n            vec3 _11213 = lighting(param_16, param_17);\n            result = _11213;\n        }\n    }\n    if (!_11068)\n    {\n        result += _11706;\n    }\n    vec3 param_18 = result;\n    vec3 param_19 = fa_world_pos;\n    vec3 _11228 = fa_shadow_debug(param_18, param_19);\n    result = _11228;\n    vec3 param_20 = _11228;\n    result = fa_pv_debug(param_20);\n    bool _11234 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11241;\n    if (!_11234)\n    {\n        _11241 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11241 = _11234;\n    }\n    if (_11241)\n    {\n        bool _11257;\n        if (_11075)\n        {\n            _11257 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11257 = _11075;\n        }\n        vec4 _11258;\n        if (_11257)\n        {\n            _11258 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11258 = fa_mesh_fs_params[0];\n        }\n        vec3 _11268 = fa_world_pos - _11258.xyz;\n        float _11274 = dot(_11268, fa_mesh_fs_params[9].xyz);\n        bool _11278 = fa_mesh_fs_params[9].w > 0.5;\n        float _11279;\n        if (_11278)\n        {\n            _11279 = _11274;\n        }\n        else\n        {\n            _11279 = length(_11268);\n        }\n        float _11291 = _11279 - fa_mesh_fs_params[8].x;\n        if (_11291 > 0.0)\n        {\n            float _11300 = fa_mesh_fs_params[7].w * _11291;\n            float tau = _11300 * _11300;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11316;\n                if (_11278)\n                {\n                    _11316 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11274);\n                }\n                else\n                {\n                    bool _11336;\n                    if (_11075)\n                    {\n                        _11336 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11336 = _11075;\n                    }\n                    vec4 _11337;\n                    if (_11336)\n                    {\n                        _11337 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11337 = fa_mesh_fs_params[0];\n                    }\n                    _11316 = _11337.y;\n                }\n                float _11356 = mix(_11316, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11279, 0.0, 1.0));\n                float _11360 = fa_world_pos.y - _11356;\n                float _11365 = _11356 - fa_mesh_fs_params[8].z;\n                float _11370 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11373 = _11365 <= 0.0;\n                bool _11374 = !_11373;\n                bool _11380;\n                if (_11374)\n                {\n                    _11380 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11380 = _11373;\n                }\n                float _11381;\n                if (_11380)\n                {\n                    _11381 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11381 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11365, 80.0));\n                }\n                bool _11408;\n                if (_11374)\n                {\n                    _11408 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11408 = _11373;\n                }\n                float _11409;\n                if (_11408)\n                {\n                    _11409 = fa_mesh_fs_params[8].y * _11365;\n                }\n                else\n                {\n                    _11409 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11365, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11434 = _11370 <= 0.0;\n                bool _11441;\n                if (!_11434)\n                {\n                    _11441 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11441 = _11434;\n                }\n                float _11442;\n                if (_11441)\n                {\n                    _11442 = fa_mesh_fs_params[8].y * _11370;\n                }\n                else\n                {\n                    _11442 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11370, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11469;\n                if (abs(_11360) < 0.001000000047497451305389404296875)\n                {\n                    _11469 = _11381;\n                }\n                else\n                {\n                    _11469 = (_11442 - _11409) / _11360;\n                }\n                tau += (_11291 * max(_11469, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11279 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _11563;\n        if (_11075)\n        {\n            _11563 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11563 = _11075;\n        }\n        vec4 _11564;\n        if (_11563)\n        {\n            _11564 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11564 = fa_mesh_fs_params[0];\n        }\n        vec4 param_21 = fa_mesh_fs_params[72];\n        vec4 param_22 = fa_mesh_fs_params[73];\n        vec2 param_23 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_24 = length(fa_world_pos - _11564.xyz);\n        vec4 _11584 = fa_fog_read(param_21, param_22, param_23, param_24);\n        result = (((result - fa_fog_behind) * _11584.w) + (_11584.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_25 = result;\n        vec3 _11607 = fa_retro_depth(param_25);\n        result = _11607;\n    }\n    fa_frag_color = vec4(result, _11701);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_67",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    vec4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexID >= _442)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _499;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        vec4 _494 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _499 = _494.xy;\n        }\n        else\n        {\n            _499 = _494.zw;\n        }\n        int _517 = ((int(_499.x) * _442) + gl_VertexID) * _459;\n        int param_2 = _517;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _499.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _517 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _499.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _517 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _499.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _576 = tangent;\n    vec3 _578 = _576.xyz + dt;\n    tangent.x = _578.x;\n    tangent.y = _578.y;\n    tangent.z = _578.z;\n    bool _592;\n    if (shading)\n    {\n        _592 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _592 = shading;\n    }\n    if (_592)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            vec4 _608 = tangent;\n            vec4 _610 = tangent;\n            vec4 _615 = tangent;\n            vec3 _617 = _615.xyz * inversesqrt(max(dot(_608.xyz, _610.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _617.x;\n            tangent.y = _617.y;\n            tangent.z = _617.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _232 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _232) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_232 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _315 = max(fa_material_vs[3].x, 0.0);\n    float _319 = length(v.world_normal);\n    if ((_315 <= 0.0) || (_319 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_319)) * _315);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _649 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _837 = _649.world_pos;\n    fa_world_pos = _837;\n    fa_world_normal = _649.world_normal;\n    fa_world_tangent = _649.world_tangent;\n    fa_vertex_color = _649.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_837, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _649;\n        vec4 param_7 = clip;\n        vec3 param_8 = _837;\n        vec4 _691 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _691;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _702 = fa_retro_snap(param_9);\n    clip = _702;\n    vec2 param_10 = _649.uv;\n    vec4 param_11 = _702;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_103",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_311",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_414",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _366 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _366) & 65535u);\n    return float((weights[i >> 1] >> _366) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _413 = int(fa_skin[1].x);\n    if (_413 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _430 = uintBitsToFloat(weights[i]);\n            int _443 = base + ((int(joints[i]) + ((_430 < 0.0) ? 256 : 0)) * 3);\n            float _446 = abs(_430);\n            int param = _443;\n            r0 += (fa_pal_texel(param) * _446);\n            int param_1 = _443 + 1;\n            r1 += (fa_pal_texel(param_1) * _446);\n            int param_2 = _443 + 2;\n            r2 += (fa_pal_texel(param_2) * _446);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _413)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _497 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_497 == 0.0)\n            {\n                break;\n            }\n            int _508 = base + (param_6 * 3);\n            total += _497;\n            int param_7 = _508;\n            r0 += (fa_pal_texel(param_7) * _497);\n            int param_8 = _508 + 1;\n            r1 += (fa_pal_texel(param_8) * _497);\n            int param_9 = _508 + 2;\n            r2 += (fa_pal_texel(param_9) * _497);\n        }\n        if ((_413 < 8) && (total > 0.0))\n        {\n            vec4 _546 = vec4(total);\n            r0 /= _546;\n            r1 /= _546;\n            r2 /= _546;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _217 = cross(model[1].xyz, model[2].xyz);\n    float _221 = (dot(model[0].xyz, _217) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_217 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _221, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _221), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _300 = max(fa_material_vs[3].x, 0.0);\n    float _304 = length(v.world_normal);\n    if ((_300 <= 0.0) || (_304 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_304)) * _300);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _620 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _803 = _620.world_pos;\n    fa_world_pos = _803;\n    fa_world_normal = _620.world_normal;\n    fa_world_tangent = _620.world_tangent;\n    fa_vertex_color = _620.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_803, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _620;\n        vec4 param_7 = clip;\n        vec3 param_8 = _803;\n        vec4 _662 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _662;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _673 = fa_retro_snap(param_9);\n    clip = _673;\n    vec2 param_10 = _620.uv;\n    vec4 param_11 = _673;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _755 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _755;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_400",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _662;\n    if (h <= (-3))\n    {\n        _662 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _662 = h;\n    }\n    return _662;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _682 = fa_morph_header();\n    if (_682 < 0)\n    {\n        return;\n    }\n    int param = _682;\n    vec4 _691 = fa_pal_texel(param);\n    int _697 = min(int(_691.x), 64);\n    int _701 = int(_691.y);\n    int _706 = max(int(_691.z), 1);\n    int _710 = int(_691.w);\n    int _713 = _710 & 1;\n    int _714 = 1 + _713;\n    int _718 = _714 + ((_710 >> 1) & 1);\n    if (gl_VertexID >= _701)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _758;\n    for (int i = 0; i < _697; i++)\n    {\n        int param_1 = (_682 + 1) + (i >> 1);\n        vec4 _753 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _758 = _753.xy;\n        }\n        else\n        {\n            _758 = _753.zw;\n        }\n        int _776 = ((int(_758.x) * _701) + gl_VertexID) * _718;\n        int param_2 = _776;\n        int param_3 = _706;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _758.y);\n        if (shading)\n        {\n            if (_713 != 0)\n            {\n                int param_4 = _776 + 1;\n                int param_5 = _706;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _758.y);\n            }\n            if ((_710 & 2) != 0)\n            {\n                int param_6 = _776 + _714;\n                int param_7 = _706;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _758.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _835 = tangent;\n    vec3 _837 = _835.xyz + dt;\n    tangent.x = _837.x;\n    tangent.y = _837.y;\n    tangent.z = _837.z;\n    bool _851;\n    if (shading)\n    {\n        _851 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _851 = shading;\n    }\n    if (_851)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_710 & 2) != 0)\n        {\n            vec4 _867 = tangent;\n            vec4 _869 = tangent;\n            vec4 _874 = tangent;\n            vec3 _876 = _874.xyz * inversesqrt(max(dot(_867.xyz, _869.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _876.x;\n            tangent.y = _876.y;\n            tangent.z = _876.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _396 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _396) & 65535u);\n    return float((weights[i >> 1] >> _396) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _443 = int(fa_skin[1].x);\n    if (_443 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _460 = uintBitsToFloat(weights[i]);\n            int _473 = base + ((int(joints[i]) + ((_460 < 0.0) ? 256 : 0)) * 3);\n            float _476 = abs(_460);\n            int param = _473;\n            r0 += (fa_pal_texel(param) * _476);\n            int param_1 = _473 + 1;\n            r1 += (fa_pal_texel(param_1) * _476);\n            int param_2 = _473 + 2;\n            r2 += (fa_pal_texel(param_2) * _476);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _443)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _527 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_527 == 0.0)\n            {\n                break;\n            }\n            int _538 = base + (param_6 * 3);\n            total += _527;\n            int param_7 = _538;\n            r0 += (fa_pal_texel(param_7) * _527);\n            int param_8 = _538 + 1;\n            r1 += (fa_pal_texel(param_8) * _527);\n            int param_9 = _538 + 2;\n            r2 += (fa_pal_texel(param_9) * _527);\n        }\n        if ((_443 < 8) && (total > 0.0))\n        {\n            vec4 _576 = vec4(total);\n            r0 /= _576;\n            r1 /= _576;\n            r2 /= _576;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _330 = max(fa_material_vs[3].x, 0.0);\n    float _334 = length(v.world_normal);\n    if ((_330 <= 0.0) || (_334 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_334)) * _330);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _908 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1109 = _908.world_pos;\n    fa_world_pos = _1109;\n    fa_world_normal = _908.world_normal;\n    fa_world_tangent = _908.world_tangent;\n    fa_vertex_color = _908.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1109, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _908;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1109;\n        vec4 _950 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _950;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _961 = fa_retro_snap(param_9);\n    clip = _961;\n    vec2 param_10 = _908.uv;\n    vec4 param_11 = _961;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _986 = int(fa_inst_m0.w);\n    fa_anim_header = _986;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _986;\n    mat4 _1066 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1066;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_326",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_430",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _302 = max(fa_material_vs[3].x, 0.0);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0) || (_306 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_306)) * _302);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _690 = _416.world_pos;\n    mat4 _419 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _426 = vec4(_690, 1.0);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _426;\n    vec3 seen = _690;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _416;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    vec2 param_10 = _416.uv;\n    vec4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_419 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_419[0].x, _419[1].x, _419[2].x);\n    fa_pre_r1 = vec3(_419[0].y, _419[1].y, _419[2].y);\n    fa_pre_r2 = vec3(_419[0].z, _419[1].z, _419[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_401)\n    {\n        vec4 _530 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _426).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_690 + (fa_prev_model() * _530).xyz) - (model * _530).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _734;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _734 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _734 = uv;\n    }\n    return _734;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _286;\n    if (info.x < 0.0)\n    {\n        _286 = (-1.0) - info.x;\n    }\n    else\n    {\n        _286 = info.x;\n    }\n    int _297 = int(_286);\n    int param = _297 + (level >> 1);\n    vec4 _304 = fa_vt_texel(param);\n    vec2 _309;\n    if ((level & 1) == 0)\n    {\n        _309 = _304.xy;\n    }\n    else\n    {\n        _309 = _304.zw;\n    }\n    vec2 _328 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _331 = fract(uv);\n    vec2 _346 = min(floor((_331 * _328) * vec2(0.0078125)), ceil(_328 * vec2(0.0078125)) - vec2(1.0));\n    int _362 = (int(_309.x) + (int(_346.y) * int(_309.y))) + int(_346.x);\n    int param_1 = (_297 + 8) + (_362 >> 2);\n    vec4 _371 = fa_vt_texel(param_1);\n    int _374 = _362 & 3;\n    float _378;\n    if (_374 == 0)\n    {\n        _378 = _371.x;\n    }\n    else\n    {\n        float _386;\n        if (_374 == 1)\n        {\n            _386 = _371.y;\n        }\n        else\n        {\n            float _394;\n            if (_374 == 2)\n            {\n                _394 = _371.z;\n            }\n            else\n            {\n                _394 = _371.w;\n            }\n            _386 = _394;\n        }\n        _378 = _386;\n    }\n    float _408 = max(_378 - 1.0, 0.0);\n    float _413 = floor(_408 * 0.000244140625);\n    float _418 = _408 - (_413 * 4096.0);\n    float _423 = floor(_418 * 0.015625);\n    vec2 _439 = max(floor(info.yz * exp2(-_413)), vec2(1.0));\n    return vec4((((vec2(_418 - (_423 * 64.0), _423) * 136.0) + vec2(4.0)) + clamp((_331 * _439) - (min(floor(_346 * exp2(float(level) - _413)), ceil(_439 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _439 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _496 = dx * info.yz;\n    vec2 _501 = dy * info.yz;\n    float _505 = dot(_496, _496);\n    float _509 = dot(_501, _501);\n    float _531 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _541 = clamp((0.5 * log2(max(max(min(_505, _509), max(_505, _509) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _531);\n    float _544 = floor(_541);\n    weight = _541 - _544;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_544);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_544 + 1.0, _531));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _571 = dx * tap.zw;\n    vec2 _576 = dy * tap.zw;\n    float _584 = max(length(_571), length(_576)) * side;\n    float _588;\n    if (_584 > 4.0)\n    {\n        _588 = 4.0 / _584;\n    }\n    else\n    {\n        _588 = 1.0;\n    }\n    return vec4(_571 * _588, _576 * _588);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _630 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _636 = min(_630, vec2(128.0) - _630);\n    vec3 _651 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _661 = bvec3(min(_636.x, _636.y) < 2.0);\n    return vec4(vec3(_661.x ? vec3(0.0).x : _651.x, _661.y ? vec3(0.0).y : _651.y, _661.z ? vec3(0.0).z : _651.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _718 = fa_linear_to_srgb(param);\n        c = _718;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _726 = fa_srgb_to_linear(param_1);\n            c = _726;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _115;\n    if (i.front_facing)\n    {\n        _115 = i.world_normal;\n    }\n    else\n    {\n        _115 = -i.world_normal;\n    }\n    vec3 _139 = normalize(i.world_tangent.xyz - (_115 * dot(_115, i.world_tangent.xyz)));\n    vec3 _167 = normalize(((_139 * m.x) + ((cross(_115, _139) * i.world_tangent.w) * m.y)) + (_115 * m.z));\n    vec3 _170;\n    if (i.front_facing)\n    {\n        _170 = _167;\n    }\n    else\n    {\n        _170 = -_167;\n    }\n    return _170;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _761 = dFdx(i.uv);\n    vec2 _765 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _761;\n        vec2 param_3 = _765;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _761;\n        vec2 param_9 = _765;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _806 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _761;\n        vec2 param_13 = _765;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _817 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _806.xy, _806.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _817.xy, _817.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _876 = fa_tex_fix(param_21, param_22);\n    vec4 _2036 = base_t;\n    _2036.x = _876.x;\n    _2036.y = _876.y;\n    _2036.z = _876.z;\n    base_t = _2036;\n    vec4 _891 = (_2036 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1966 = i.world_normal;\n    vec2 _1989 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _913 = dFdx(i.uv);\n        vec2 _917 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _913;\n            vec2 param_26 = _917;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _913;\n            vec2 param_32 = _917;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _956 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _913;\n            vec2 param_36 = _917;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _967 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _956.xy, _956.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _967.xy, _967.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1026 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1026 * 2.0) - vec3(1.0);\n        bool _1033 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1040;\n        if (_1033)\n        {\n            _1040 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1040 = _1033;\n        }\n        if (_1040)\n        {\n            _1989 = m.xy;\n        }\n        else\n        {\n            vec3 _1049 = m;\n            vec2 _1051 = _1049.xy * fa_mesh_fs_params[6].x;\n            vec3 _2045 = _1049;\n            _2045.x = _1051.x;\n            _2045.y = _1051.y;\n            m = _2045;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2045;\n            _1966 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1065 = dFdx(i.uv);\n    vec2 _1069 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1065;\n        vec2 param_51 = _1069;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1065;\n        vec2 param_57 = _1069;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1108 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1065;\n        vec2 param_61 = _1069;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1119 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1108.xy, _1108.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1119.xy, _1119.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1177 = fa_tex_fix(param_69, param_70);\n    vec4 _2049 = mrt;\n    _2049.x = _1177.x;\n    _2049.y = _1177.y;\n    _2049.z = _1177.z;\n    mrt = _2049;\n    vec2 _1202 = dFdx(i.uv);\n    vec2 _1206 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1202;\n        vec2 param_74 = _1206;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1202;\n        vec2 param_80 = _1206;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1245 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1202;\n        vec2 param_84 = _1206;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1256 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1245.xy, _1245.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1256.xy, _1256.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1316 = fa_tex_fix(param_92, param_93);\n    vec2 _1328 = dFdx(i.uv);\n    vec2 _1332 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1328;\n        vec2 param_97 = _1332;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1328;\n        vec2 param_103 = _1332;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1371 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1328;\n        vec2 param_107 = _1332;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1382 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1371.xy, _1371.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1382.xy, _1382.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1452 = fa_tex_fix(param_115, param_116);\n    float _1971 = fa_mesh_fs_params[20].x;\n    float _1972 = fa_mesh_fs_params[20].y;\n    float _1975 = fa_mesh_fs_params[20].z;\n    float _1974 = fa_mesh_fs_params[21].w;\n    float _1977 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1971 *= _1316.y;\n            _1972 *= _1316.z;\n            _1974 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1975 *= mrt.x;\n            _1977 *= mrt.w;\n        }\n    }\n    return Surface(_891.xyz, _891.w, _1966, clamp(fa_mesh_fs_params[5].x * _1177.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1177.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1316.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1452), _1971, _1972, fa_mesh_fs_params[21].xyz, _1974, _1975, fa_mesh_fs_params[20].w, _1977, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1989);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _183 = normalize(s.normal);\n    vec3 _198 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_198, _183), -dot(cross(i.view_dir, _198), _183)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1837 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1837 = -_1837;\n    }\n    vec2 param = fa_uv;\n    vec2 _1620 = fa_retro_uv(param);\n    bool _1628 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1636;\n    if (_1628)\n    {\n        _1636 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1636 = _1628;\n    }\n    vec4 _1637;\n    if (_1636)\n    {\n        _1637 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1637 = fa_mesh_fs_params[0];\n    }\n    vec3 _1650 = normalize(_1637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1837, fa_world_tangent, _1620, fa_vertex_color, _1650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1837, fa_world_tangent, _1620, fa_vertex_color, _1650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1665 = normalize(param_3.normal);\n    vec3 _1680 = normalize(vec3(dot(fa_pre_r0, _1665), dot(fa_pre_r1, _1665), dot(fa_pre_r2, _1665)));\n    float _1692 = _1680.z;\n    vec2 e = _1680.xy / vec2((abs(_1680.x) + abs(_1680.y)) + abs(_1692));\n    if (_1692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1734 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1741;\n    if (_1734)\n    {\n        _1741 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1741 = _1734;\n    }\n    if (_1741)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_85",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_397",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _426;\n    if (h <= (-3))\n    {\n        _426 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _426 = h;\n    }\n    return _426;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _449 = fa_morph_header();\n    if (_449 < 0)\n    {\n        return;\n    }\n    int param = _449;\n    vec4 _458 = fa_pal_texel(param);\n    int _464 = min(int(_458.x), 64);\n    int _468 = int(_458.y);\n    int _473 = max(int(_458.z), 1);\n    int _477 = int(_458.w);\n    int _480 = _477 & 1;\n    int _481 = 1 + _480;\n    int _485 = _481 + ((_477 >> 1) & 1);\n    if (gl_VertexID >= _468)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _525;\n    for (int i = 0; i < _464; i++)\n    {\n        int param_1 = (_449 + 1) + (i >> 1);\n        vec4 _520 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _525 = _520.xy;\n        }\n        else\n        {\n            _525 = _520.zw;\n        }\n        int _543 = ((int(_525.x) * _468) + gl_VertexID) * _485;\n        int param_2 = _543;\n        int param_3 = _473;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _525.y);\n        if (shading)\n        {\n            if (_480 != 0)\n            {\n                int param_4 = _543 + 1;\n                int param_5 = _473;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _525.y);\n            }\n            if ((_477 & 2) != 0)\n            {\n                int param_6 = _543 + _481;\n                int param_7 = _473;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _525.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _602 = tangent;\n    vec3 _604 = _602.xyz + dt;\n    tangent.x = _604.x;\n    tangent.y = _604.y;\n    tangent.z = _604.z;\n    bool _618;\n    if (shading)\n    {\n        _618 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _618 = shading;\n    }\n    if (_618)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_477 & 2) != 0)\n        {\n            vec4 _634 = tangent;\n            vec4 _636 = tangent;\n            vec4 _641 = tangent;\n            vec3 _643 = _641.xyz * inversesqrt(max(dot(_634.xyz, _636.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _643.x;\n            tangent.y = _643.y;\n            tangent.z = _643.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _260 = cross(model[1].xyz, model[2].xyz);\n    float _264 = (dot(model[0].xyz, _260) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_260 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _264, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _264), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _341 = max(fa_material_vs[3].x, 0.0);\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_345)) * _341);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _133 = fa_mesh_vs_params[11].x > 0.0;\n    bool _140;\n    if (_133)\n    {\n        _140 = p.w > 0.0;\n    }\n    else\n    {\n        _140 = _133;\n    }\n    if (_140)\n    {\n        vec2 _154 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        vec2 _170 = (floor(((_155.xy / vec2(_158)) * _154) + vec2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _182;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _670 = fa_pal_texel(param);\n    int _675 = min(int(_670.x), 64);\n    int _679 = int(_670.y);\n    int _684 = max(int(_670.z), 1);\n    int _688 = int(_670.w);\n    int _696 = (1 + (_688 & 1)) + ((_688 >> 1) & 1);\n    if (gl_VertexID >= _679)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _727;\n    for (int i = 0; i < _675; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _722 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _727 = _722.xy;\n        }\n        else\n        {\n            _727 = _722.zw;\n        }\n        int param_2 = ((int(_727.x) * _679) + gl_VertexID) * _696;\n        int param_3 = _684;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _727.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _763 = int(fa_skin[0].z);\n    int hp = _763;\n    int _766;\n    if (_763 == (-2))\n    {\n        _766 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _766 = fa_morph_at(param);\n    }\n    hp = _766;\n    if (_766 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _882;\n    if (has_prev)\n    {\n        _882 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _882 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _897 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1189 = _897.world_pos;\n    mat4 _900 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _907 = vec4(_1189, 1.0);\n    fa_world_pos = _1189;\n    fa_world_normal = _897.world_normal;\n    fa_world_tangent = _897.world_tangent;\n    fa_vertex_color = _897.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _907;\n    vec3 seen = _1189;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _897;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _942 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _942;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _947 = fa_retro_snap(param_9);\n    clip = _947;\n    vec2 param_10 = _897.uv;\n    vec4 param_11 = _947;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_900 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_900[0].x, _900[1].x, _900[2].x);\n    fa_pre_r1 = vec3(_900[0].y, _900[1].y, _900[2].y);\n    fa_pre_r2 = vec3(_900[0].z, _900[1].z, _900[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_882)\n    {\n        vec4 _1010 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _907).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1189 + (fa_prev_model() * _1010).xyz) - (model * _1010).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_126",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_337",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_440",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _329 = max(fa_material_vs[3].x, 0.0);\n    float _333 = length(v.world_normal);\n    if ((_329 <= 0.0) || (_333 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_333)) * _329);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _121 = fa_mesh_vs_params[11].x > 0.0;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        vec2 _142 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        vec2 _158 = (floor(((_143.xy / vec2(_146)) * _142) + vec2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _170;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1113;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1224 = _928.world_pos;\n    mat4 _931 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _938 = vec4(_1224, 1.0);\n    fa_world_pos = _1224;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _938;\n    vec3 seen = _1224;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _928;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    vec2 param_10 = _928.uv;\n    vec4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_931 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_931[0].x, _931[1].x, _931[2].x);\n    fa_pre_r1 = vec3(_931[0].y, _931[1].y, _931[2].y);\n    fa_pre_r2 = vec3(_931[0].z, _931[1].z, _931[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_913)\n    {\n        vec4 _1042 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _938).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1224 + (fa_prev_model() * _1042).xyz) - (model * _1042).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1173;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_115",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_909",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _228 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_228 >> 16) & 255), float((_228 >> 8) & 255), float(_228 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _912;\n    if (h <= (-3))\n    {\n        _912 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _912 = h;\n    }\n    return _912;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _932 = fa_morph_header();\n    if (_932 < 0)\n    {\n        return;\n    }\n    int param = _932;\n    vec4 _941 = fa_pal_texel(param);\n    int _947 = min(int(_941.x), 64);\n    int _951 = int(_941.y);\n    int _956 = max(int(_941.z), 1);\n    int _960 = int(_941.w);\n    int _963 = _960 & 1;\n    int _964 = 1 + _963;\n    int _968 = _964 + ((_960 >> 1) & 1);\n    if (gl_VertexID >= _951)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _1008;\n    for (int i = 0; i < _947; i++)\n    {\n        int param_1 = (_932 + 1) + (i >> 1);\n        vec4 _1003 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1008 = _1003.xy;\n        }\n        else\n        {\n            _1008 = _1003.zw;\n        }\n        int _1026 = ((int(_1008.x) * _951) + gl_VertexID) * _968;\n        int param_2 = _1026;\n        int param_3 = _956;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1008.y);\n        if (shading)\n        {\n            if (_963 != 0)\n            {\n                int param_4 = _1026 + 1;\n                int param_5 = _956;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1008.y);\n            }\n            if ((_960 & 2) != 0)\n            {\n                int param_6 = _1026 + _964;\n                int param_7 = _956;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1008.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1085 = tangent;\n    vec3 _1087 = _1085.xyz + dt;\n    tangent.x = _1087.x;\n    tangent.y = _1087.y;\n    tangent.z = _1087.z;\n    bool _1101;\n    if (shading)\n    {\n        _1101 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1101 = shading;\n    }\n    if (_1101)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_960 & 2) != 0)\n        {\n            vec4 _1117 = tangent;\n            vec4 _1119 = tangent;\n            vec4 _1124 = tangent;\n            vec3 _1126 = _1124.xyz * inversesqrt(max(dot(_1117.xyz, _1119.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1126.x;\n            tangent.y = _1126.y;\n            tangent.z = _1126.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _430 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _430) & 65535u);\n    return float((weights[i >> 1] >> _430) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _476 = int(fa_skin[1].x);\n    if (_476 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _493 = uintBitsToFloat(weights[i]);\n            int _506 = base + ((int(joints[i]) + ((_493 < 0.0) ? 256 : 0)) * 3);\n            float _509 = abs(_493);\n            int param = _506;\n            r0 += (fa_pal_texel(param) * _509);\n            int param_1 = _506 + 1;\n            r1 += (fa_pal_texel(param_1) * _509);\n            int param_2 = _506 + 2;\n            r2 += (fa_pal_texel(param_2) * _509);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _476)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _560 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_560 == 0.0)\n            {\n                break;\n            }\n            int _571 = base + (param_6 * 3);\n            total += _560;\n            int param_7 = _571;\n            r0 += (fa_pal_texel(param_7) * _560);\n            int param_8 = _571 + 1;\n            r1 += (fa_pal_texel(param_8) * _560);\n            int param_9 = _571 + 2;\n            r2 += (fa_pal_texel(param_9) * _560);\n        }\n        if ((_476 < 8) && (total > 0.0))\n        {\n            vec4 _609 = vec4(total);\n            r0 /= _609;\n            r1 /= _609;\n            r2 /= _609;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _283 = cross(model[1].xyz, model[2].xyz);\n    float _287 = (dot(model[0].xyz, _283) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_283 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _287, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _287), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _364 = max(fa_material_vs[3].x, 0.0);\n    float _368 = length(v.world_normal);\n    if ((_364 <= 0.0) || (_368 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_368)) * _364);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _156 = fa_mesh_vs_params[11].x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        vec2 _177 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _178 = p;\n        float _181 = p.w;\n        float _192 = p.w;\n        vec2 _193 = (floor(((_178.xy / vec2(_181)) * _177) + vec2(0.5)) / _177) * _192;\n        p.x = _193.x;\n        p.y = _193.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _205;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _205 = uv * p.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _694 = int(fa_skin[1].x);\n    if (_694 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _711 = uintBitsToFloat(weights[i]);\n            int _723 = base + ((int(joints[i]) + ((_711 < 0.0) ? 256 : 0)) * 3);\n            float _726 = abs(_711);\n            int param = _723;\n            r0 += (fa_prev_pal_texel(param) * _726);\n            int param_1 = _723 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _726);\n            int param_2 = _723 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _726);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _694)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _777 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_777 == 0.0)\n            {\n                break;\n            }\n            int _788 = base + (param_6 * 3);\n            total += _777;\n            int param_7 = _788;\n            r0 += (fa_prev_pal_texel(param_7) * _777);\n            int param_8 = _788 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _777);\n            int param_9 = _788 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _777);\n        }\n        if ((_694 < 8) && (total > 0.0))\n        {\n            vec4 _826 = vec4(total);\n            r0 /= _826;\n            r1 /= _826;\n            r2 /= _826;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1153 = fa_pal_texel(param);\n    int _1158 = min(int(_1153.x), 64);\n    int _1162 = int(_1153.y);\n    int _1167 = max(int(_1153.z), 1);\n    int _1171 = int(_1153.w);\n    int _1179 = (1 + (_1171 & 1)) + ((_1171 >> 1) & 1);\n    if (gl_VertexID >= _1162)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1210;\n    for (int i = 0; i < _1158; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1205 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1210 = _1205.xy;\n        }\n        else\n        {\n            _1210 = _1205.zw;\n        }\n        int param_2 = ((int(_1210.x) * _1162) + gl_VertexID) * _1179;\n        int param_3 = _1167;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1210.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1246 = int(fa_skin[0].z);\n    int hp = _1246;\n    int _1249;\n    if (_1246 == (-2))\n    {\n        _1249 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1249 = fa_morph_at(param);\n    }\n    hp = _1249;\n    if (_1249 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1559 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1559) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1360;\n    if (has_prev)\n    {\n        _1360 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1360 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1375 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1691 = _1375.world_pos;\n    mat4 _1378 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1385 = vec4(_1691, 1.0);\n    fa_world_pos = _1691;\n    fa_world_normal = _1375.world_normal;\n    fa_world_tangent = _1375.world_tangent;\n    fa_vertex_color = _1375.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1385;\n    vec3 seen = _1691;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1375;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1420 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1420;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1425 = fa_retro_snap(param_9);\n    clip = _1425;\n    vec2 param_10 = _1375.uv;\n    vec4 param_11 = _1425;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1378 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1378[0].x, _1378[1].x, _1378[2].x);\n    fa_pre_r1 = vec3(_1378[0].y, _1378[1].y, _1378[2].y);\n    fa_pre_r2 = vec3(_1378[0].z, _1378[1].z, _1378[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1360)\n    {\n        vec4 _1488 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1385).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1691 + (fa_prev_model() * _1488).xyz) - (model * _1488).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1568 = int(fa_inst_m0.w);\n    fa_anim_header = _1568;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1568;\n    mat4 _1644 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1644;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_150",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_360",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_464",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1356",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
