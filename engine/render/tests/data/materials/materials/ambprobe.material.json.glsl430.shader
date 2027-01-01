{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7253;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7253 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7253 = uv;\n    }\n    return _7253;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2083 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2090;\n    if (!_2083)\n    {\n        _2090 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2090 = _2083;\n    }\n    bool _2098;\n    if (!_2090)\n    {\n        _2098 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2098 = _2090;\n    }\n    bool _2105;\n    if (!_2098)\n    {\n        _2105 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2105 = _2098;\n    }\n    bool _2112;\n    if (!_2105)\n    {\n        _2112 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2112 = _2105;\n    }\n    if (_2112)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2121 = vec4(world_pos, 1.0);\n    float _2127 = dot(fa_mesh_fs_params[16], _2121);\n    if (!(_2127 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2149 = vec2(dot(fa_mesh_fs_params[14], _2121), dot(fa_mesh_fs_params[15], _2121)) / vec2(_2127);\n    int _2153 = int(fa_mesh_fs_params[18].x);\n    int _2157 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2157) + clamp(int(floor(((_2149.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2157 - 1)) * _2153)) + clamp(int(floor(((_2149.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2153 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2233 = fa_cluster_texel(param);\n    return ivec2(int(_2233.x), int(_2233.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6567 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6570 = fwidth(_6567);\n    bool _6573 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6580;\n    if (!_6573)\n    {\n        _6580 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6580 = _6573;\n    }\n    if (_6580)\n    {\n        fa_rt_slope = min(1.5 * _6570, 0.100000001490116119384765625 * _6567);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6595 = fa_cluster_lookup(param);\n    fa_cl_slot = _6595.x;\n    fa_cl_local = _6595.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6831;\n    if (info.x < 0.0)\n    {\n        _6831 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6831 = info.x;\n    }\n    int _6842 = int(_6831);\n    int param = _6842 + (level >> 1);\n    vec4 _6849 = fa_vt_texel(param);\n    vec2 _6854;\n    if ((level & 1) == 0)\n    {\n        _6854 = _6849.xy;\n    }\n    else\n    {\n        _6854 = _6849.zw;\n    }\n    vec2 _6872 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6875 = fract(uv);\n    vec2 _6889 = min(floor((_6875 * _6872) * vec2(0.0078125)), ceil(_6872 * vec2(0.0078125)) - vec2(1.0));\n    int _6905 = (int(_6854.x) + (int(_6889.y) * int(_6854.y))) + int(_6889.x);\n    int param_1 = (_6842 + 8) + (_6905 >> 2);\n    vec4 _6913 = fa_vt_texel(param_1);\n    int _6916 = _6905 & 3;\n    float _6920;\n    if (_6916 == 0)\n    {\n        _6920 = _6913.x;\n    }\n    else\n    {\n        float _6928;\n        if (_6916 == 1)\n        {\n            _6928 = _6913.y;\n        }\n        else\n        {\n            float _6936;\n            if (_6916 == 2)\n            {\n                _6936 = _6913.z;\n            }\n            else\n            {\n                _6936 = _6913.w;\n            }\n            _6928 = _6936;\n        }\n        _6920 = _6928;\n    }\n    float _6950 = max(_6920 - 1.0, 0.0);\n    float _6954 = floor(_6950 * 0.000244140625);\n    float _6959 = _6950 - (_6954 * 4096.0);\n    float _6963 = floor(_6959 * 0.015625);\n    vec2 _6979 = max(floor(info.yz * exp2(-_6954)), vec2(1.0));\n    return vec4((((vec2(_6959 - (_6963 * 64.0), _6963) * 136.0) + vec2(4.0)) + clamp((_6875 * _6979) - (min(floor(_6889 * exp2(float(level) - _6954)), ceil(_6979 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6979 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7032 = dx * info.yz;\n    vec2 _7037 = dy * info.yz;\n    float _7041 = dot(_7032, _7032);\n    float _7045 = dot(_7037, _7037);\n    float _7066 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7075 = clamp((0.5 * log2(max(max(min(_7041, _7045), max(_7041, _7045) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7066);\n    float _7078 = floor(_7075);\n    weight = _7075 - _7078;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7078);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7078 + 1.0, _7066));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7105 = dx * tap.zw;\n    vec2 _7110 = dy * tap.zw;\n    float _7118 = max(length(_7105), length(_7110)) * side;\n    float _7122;\n    if (_7118 > 4.0)\n    {\n        _7122 = 4.0 / _7118;\n    }\n    else\n    {\n        _7122 = 1.0;\n    }\n    return vec4(_7105 * _7122, _7110 * _7122);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _7164 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _7170 = min(_7164, vec2(128.0) - _7164);\n    vec3 _7184 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7192 = bvec3(min(_7170.x, _7170.y) < 2.0);\n    return vec4(vec3(_7192.x ? vec3(0.0).x : _7184.x, _7192.y ? vec3(0.0).y : _7184.y, _7192.z ? vec3(0.0).z : _7184.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7237 = fa_linear_to_srgb(param);\n        c = _7237;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7245 = fa_srgb_to_linear(param_1);\n            c = _7245;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _842;\n    if (i.front_facing)\n    {\n        _842 = i.world_normal;\n    }\n    else\n    {\n        _842 = -i.world_normal;\n    }\n    vec3 _865 = normalize(i.world_tangent.xyz - (_842 * dot(_842, i.world_tangent.xyz)));\n    vec3 _888 = normalize(((_865 * m.x) + ((cross(_842, _865) * i.world_tangent.w) * m.y)) + (_842 * m.z));\n    vec3 _891;\n    if (i.front_facing)\n    {\n        _891 = _888;\n    }\n    else\n    {\n        _891 = -_888;\n    }\n    return _891;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7382 = dFdx(i.uv);\n    vec2 _7386 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7382;\n        vec2 param_3 = _7386;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7382;\n        vec2 param_9 = _7386;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7426 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7382;\n        vec2 param_13 = _7386;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7437 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7426.xy, _7426.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7437.xy, _7437.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7496 = fa_tex_fix(param_21, param_22);\n    vec4 _12907 = base_t;\n    _12907.x = _7496.x;\n    _12907.y = _7496.y;\n    _12907.z = _7496.z;\n    base_t = _12907;\n    vec4 _7510 = (_12907 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12614 = i.world_normal;\n    vec2 _12637 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7530 = dFdx(i.uv);\n        vec2 _7534 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7530;\n            vec2 param_26 = _7534;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7530;\n            vec2 param_32 = _7534;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7573 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7530;\n            vec2 param_36 = _7534;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7584 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7573.xy, _7573.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7584.xy, _7584.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7643 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7643 * 2.0) - vec3(1.0);\n        bool _7650 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7657;\n        if (_7650)\n        {\n            _7657 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7657 = _7650;\n        }\n        if (_7657)\n        {\n            _12637 = m.xy;\n        }\n        else\n        {\n            vec3 _7666 = m;\n            vec2 _7668 = _7666.xy * fa_mesh_fs_params[6].x;\n            vec3 _12916 = _7666;\n            _12916.x = _7668.x;\n            _12916.y = _7668.y;\n            m = _12916;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12916;\n            _12614 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7682 = dFdx(i.uv);\n    vec2 _7686 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7682;\n        vec2 param_51 = _7686;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7682;\n        vec2 param_57 = _7686;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7725 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7682;\n        vec2 param_61 = _7686;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7736 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7725.xy, _7725.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7736.xy, _7736.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7794 = fa_tex_fix(param_69, param_70);\n    vec4 _12920 = mrt;\n    _12920.x = _7794.x;\n    _12920.y = _7794.y;\n    _12920.z = _7794.z;\n    mrt = _12920;\n    vec2 _7818 = dFdx(i.uv);\n    vec2 _7822 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7818;\n        vec2 param_74 = _7822;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7818;\n        vec2 param_80 = _7822;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7861 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7818;\n        vec2 param_84 = _7822;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7872 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7861.xy, _7861.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7872.xy, _7872.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7931 = fa_tex_fix(param_92, param_93);\n    vec2 _7943 = dFdx(i.uv);\n    vec2 _7947 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7943;\n        vec2 param_97 = _7947;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7943;\n        vec2 param_103 = _7947;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7986 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7943;\n        vec2 param_107 = _7947;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7997 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7986.xy, _7986.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7997.xy, _7997.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8067 = fa_tex_fix(param_115, param_116);\n    float _12619 = fa_mesh_fs_params[20].x;\n    float _12620 = fa_mesh_fs_params[20].y;\n    float _12623 = fa_mesh_fs_params[20].z;\n    float _12622 = fa_mesh_fs_params[21].w;\n    float _12625 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12619 *= _7931.y;\n            _12620 *= _7931.z;\n            _12622 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12623 *= mrt.x;\n            _12625 *= mrt.w;\n        }\n    }\n    return Surface(_7510.xyz, _7510.w, _12614, clamp(fa_mesh_fs_params[5].x * _7794.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7794.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7931.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8067), _12619, _12620, fa_mesh_fs_params[21].xyz, _12622, _12623, fa_mesh_fs_params[20].w, _12625, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12637);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10938 = fa_light_texel(param);\n    vec2 _10943;\n    if ((level & 1) == 0)\n    {\n        _10943 = _10938.xy;\n    }\n    else\n    {\n        _10943 = _10938.zw;\n    }\n    vec2 _10961 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10975 = min(floor((uv * _10961) * vec2(0.0078125)), ceil(_10961 * vec2(0.0078125)) - vec2(1.0));\n    int _10991 = (int(_10943.x) + (int(_10975.y) * int(_10943.y))) + int(_10975.x);\n    int param_1 = (base_levels + 8) + (_10991 >> 2);\n    vec4 _10999 = fa_light_texel(param_1);\n    int _11002 = _10991 & 3;\n    float _11006;\n    if (_11002 == 0)\n    {\n        _11006 = _10999.x;\n    }\n    else\n    {\n        float _11014;\n        if (_11002 == 1)\n        {\n            _11014 = _10999.y;\n        }\n        else\n        {\n            float _11022;\n            if (_11002 == 2)\n            {\n                _11022 = _10999.z;\n            }\n            else\n            {\n                _11022 = _10999.w;\n            }\n            _11014 = _11022;\n        }\n        _11006 = _11014;\n    }\n    float _11036 = max(_11006 - 1.0, 0.0);\n    float _11040 = floor(_11036 * 0.000244140625);\n    float _11045 = _11036 - (_11040 * 4096.0);\n    float _11049 = floor(_11045 * 0.015625);\n    vec2 _11065 = max(floor(g0.yz * exp2(-_11040)), vec2(1.0));\n    return vec4(((vec2(_11045 - (_11049 * 64.0), _11049) * 136.0) + vec2(4.0)) + clamp((uv * _11065) - (min(floor(_10975 * exp2(float(level) - _11040)), ceil(_11065 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _11065);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _11112 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _11112 - 1;\n    vec4 _11117 = fa_light_texel(param);\n    int param_1 = _11112;\n    vec4 _11122 = fa_light_texel(param_1);\n    int param_2 = _11112 + 1;\n    vec4 _11127 = fa_light_texel(param_2);\n    int param_3 = _11112 + 2;\n    vec4 _11132 = fa_light_texel(param_3);\n    int param_4 = _11112 + 3;\n    vec4 _11137 = fa_light_texel(param_4);\n    int param_5 = _11112 + 4;\n    vec4 _11142 = fa_light_texel(param_5);\n    vec4 _11148 = vec4(world, 1.0);\n    float _11155 = dot(_11122, _11148);\n    vec3 _11162 = dFdx(world);\n    vec3 _11165 = dFdy(world);\n    vec2 _11170 = _11137.xy;\n    vec2 _11173 = (vec3(dot(_11117, _11148), _11155, dot(_11127, _11148)).xz * _11170) + vec2(0.5);\n    bool _11177 = any(lessThan(_11173, vec2(0.0)));\n    bool _11184;\n    if (!_11177)\n    {\n        _11184 = any(greaterThan(_11173, vec2(1.0)));\n    }\n    else\n    {\n        _11184 = _11177;\n    }\n    if (_11184)\n    {\n        return;\n    }\n    vec3 _11190 = _11117.xyz;\n    vec3 _11194 = _11127.xyz;\n    vec2 _11202 = _11132.yz;\n    vec2 _11203 = (vec2(dot(_11190, _11162), dot(_11194, _11162)) * _11170) * _11202;\n    vec2 _11219 = (vec2(dot(_11190, _11165), dot(_11194, _11165)) * _11170) * _11202;\n    float _11223 = dot(_11203, _11203);\n    float _11227 = dot(_11219, _11219);\n    vec4 param_6 = _11132;\n    int param_7 = int(_11132.x + 0.5);\n    vec2 param_8 = _11173;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_11223, _11227), max(_11223, _11227) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11137.z - 1.0));\n    vec4 _11260 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _11265 = _11260.xy - vec2(0.5);\n    vec2 _11268 = floor(_11265);\n    ivec2 _11269 = ivec2(_11268);\n    vec2 _11280 = _11265 - _11268;\n    vec4 _11287 = texelFetch(fa_emissive_tex_fa_smp, _11269, 0);\n    vec4 _11295 = texelFetch(fa_emissive_tex_fa_smp, _11269 + ivec2(1, 0), 0);\n    vec4 _11303 = texelFetch(fa_emissive_tex_fa_smp, _11269 + ivec2(0, 1), 0);\n    vec4 _11311 = texelFetch(fa_emissive_tex_fa_smp, _11269 + ivec2(1), 0);\n    ivec2 _11318 = _11269 + ivec2(int(_11132.w + 0.5), 0);\n    vec4 _11320 = texelFetch(fa_emissive_tex_fa_smp, _11318, 0);\n    vec4 _11330 = texelFetch(fa_emissive_tex_fa_smp, _11318 + ivec2(1, 0), 0);\n    vec4 _11340 = texelFetch(fa_emissive_tex_fa_smp, _11318 + ivec2(0, 1), 0);\n    vec4 _11350 = texelFetch(fa_emissive_tex_fa_smp, _11318 + ivec2(1), 0);\n    float _11361 = ((_11287.w * 65280.0) + (_11320.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11370 = ((_11295.w * 65280.0) + (_11330.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11379 = ((_11303.w * 65280.0) + (_11340.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11388 = ((_11311.w * 65280.0) + (_11350.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11395 = _11280.x;\n    float _11403 = _11280.y;\n    float _11406 = _11142.y;\n    float _11421 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_11155 - (_11142.x + (mix(mix(_11361, _11370, _11395), mix(_11379, _11388, _11395), _11403) * _11406))) * _11142.z);\n    if (_11421 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11432 = vec4(_11395);\n    vec4 _11442 = vec4(_11403);\n    vec4 _11443 = mix(mix(_11287, _11295, _11432), mix(_11303, _11311, _11432), _11442);\n    vec4 _11460 = mix(mix(_11320, _11330, _11432), mix(_11340, _11350, _11432), _11442);\n    vec2 _11470 = vec2(1.0) / max(_11170 * _11260.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11508 = (_11460.xy * 2.0) - vec2(1.0);\n    vec3 _11528 = (normalize(vec3(-((mix(_11370 - _11361, _11388 - _11379, _11403) * _11406) / _11470.x), 1.0, -((mix(_11379 - _11361, _11388 - _11370, _11395) * _11406) / _11470.y))) * sqrt(max(1.0 - dot(_11508, _11508), 0.0))) + vec3(_11508.x, 0.0, _11508.y);\n    vec3 _11553;\n    if (_11137.w > 0.5)\n    {\n        vec3 param_10 = _11443.xyz;\n        float param_11 = 1.0;\n        vec3 _11560 = fa_tex_fix(param_10, param_11);\n        _11553 = _11560;\n    }\n    else\n    {\n        _11553 = _11443.xyz;\n    }\n    vec3 _11566 = vec3(_11421);\n    s.albedo = mix(s.albedo, _11553, _11566);\n    s.normal = normalize(mix(s.normal, normalize(((_11190 * _11528.x) + (_11122.xyz * _11528.y)) + (_11194 * _11528.z)), _11566));\n    s.roughness = mix(s.roughness, _11460.z, _11421);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2313 = rect.zw - rect.xy;\n    vec2 _2317 = _2313 * atlas;\n    vec2 _2321 = ddx * _2317;\n    vec2 _2325 = ddy * _2317;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2313), clamp(0.5 * log2(max(max(dot(_2321, _2321), dot(_2325, _2325)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2358 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2365;\n    if (!_2358)\n    {\n        _2365 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2365 = _2358;\n    }\n    if (_2365)\n    {\n        return;\n    }\n    vec3 _2371 = dFdx(world_pos);\n    vec3 _2374 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2378 = fa_cluster_texel(param);\n    int _2382 = int(_2378.w);\n    if (_2382 < 1)\n    {\n        return;\n    }\n    int _2392 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2392;\n    vec4 _2396 = fa_light_texel(param_1);\n    vec2 _2399 = _2396.yz;\n    int _2403 = int(_2396.w);\n    int param_2 = _2392 + 1;\n    vec4 _2408 = fa_light_texel(param_2);\n    float _2409 = _2408.x;\n    int _2415 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2419 = int(_2378.z);\n    vec3 _2684;\n    for (int k = 0; k < _2382; k++)\n    {\n        int _2432 = _2419 + k;\n        int param_3 = _2403 + (_2432 >> 2);\n        int _2449 = (_2392 + 2) + (int(fa_light_texel(param_3)[_2432 & 3]) * 7);\n        int param_4 = _2449 + 6;\n        vec4 _2454 = fa_light_texel(param_4);\n        if (((int(_2454.w + 0.5) >> _2415) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2449;\n        vec4 _2469 = fa_light_texel(param_5);\n        int param_6 = _2449 + 1;\n        vec4 _2474 = fa_light_texel(param_6);\n        int param_7 = _2449 + 2;\n        vec4 _2479 = fa_light_texel(param_7);\n        vec3 _2482 = _2469.xyz;\n        float _2487 = dot(_2482, world_pos) + _2469.w;\n        vec3 _2489 = _2474.xyz;\n        float _2494 = dot(_2489, world_pos) + _2474.w;\n        vec3 _2496 = _2479.xyz;\n        float _2501 = dot(_2496, world_pos) + _2479.w;\n        bool _2506 = abs(_2487) > 0.5;\n        bool _2514;\n        if (!_2506)\n        {\n            _2514 = abs(_2494) > 0.5;\n        }\n        else\n        {\n            _2514 = _2506;\n        }\n        bool _2522;\n        if (!_2514)\n        {\n            _2522 = abs(_2501) > 0.5;\n        }\n        else\n        {\n            _2522 = _2514;\n        }\n        if (_2522)\n        {\n            continue;\n        }\n        float _2537 = clamp(dot(geo_normal, normalize(_2496)) * _2454.z, 0.0, 1.0);\n        if (_2537 <= 0.0)\n        {\n            continue;\n        }\n        float _2557 = (clamp((0.5 - abs(_2501)) * 10.0, 0.0, 1.0) * _2537) * _2454.x;\n        vec2 _2565 = vec2(_2487 + 0.5, 0.5 - _2494);\n        vec2 _2575 = vec2(dot(_2482, _2371), dot(_2489, _2371));\n        vec2 _2585 = vec2(dot(_2482, _2374), dot(_2489, _2374));\n        int param_8 = _2449 + 5;\n        vec4 _2590 = fa_light_texel(param_8);\n        int param_9 = _2449 + 3;\n        vec4 _2595 = fa_light_texel(param_9);\n        int param_10 = _2449 + 4;\n        vec4 _2600 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2590.xyz;\n        bool _2610 = _2595.z > _2595.x;\n        if (_2610)\n        {\n            vec4 param_11 = _2595;\n            vec2 param_12 = _2565;\n            vec2 param_13 = _2399;\n            vec2 param_14 = _2575;\n            vec2 param_15 = _2585;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2409 > 0.5) && (_2409 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2636 = fa_dc_to_linear(param_16);\n                vec4 _12733 = tx;\n                _12733.x = _2636.x;\n                _12733.y = _2636.y;\n                _12733.z = _2636.z;\n                tx = _12733;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2557 * tex_a) * _2590.w, 0.0, 1.0)));\n        if (_2600.z > _2600.x)\n        {\n            vec4 param_17 = _2600;\n            vec2 param_18 = _2565;\n            vec2 param_19 = _2399;\n            vec2 param_20 = _2575;\n            vec2 param_21 = _2585;\n            vec4 _2680 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2409 > 1.5)\n            {\n                vec3 param_22 = _2680.xyz;\n                vec3 _2690 = fa_dc_to_srgb(param_22);\n                _2684 = _2690;\n            }\n            else\n            {\n                _2684 = _2680.xyz;\n            }\n            vec3 _2699 = (_2684 * 2.0) - vec3(1.0);\n            vec2 _2704 = _2699.xy * _2454.y;\n            vec3 _2726 = (normalize(_2482) * _2704.x) + (normalize(_2489) * _2704.y);\n            vec3 _2729 = normalize(normal);\n            normal = normalize(mix(_2729, normalize((_2729 * max(_2699.z, 0.0500000007450580596923828125)) + (_2726 - (_2729 * dot(_2729, _2726)))), vec3(clamp(_2557 * (_2610 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8402 = ix < org.x;\n    bool _8411;\n    if (!_8402)\n    {\n        _8411 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8411 = _8402;\n    }\n    bool _8419;\n    if (!_8411)\n    {\n        _8419 = iz < org.y;\n    }\n    else\n    {\n        _8419 = _8411;\n    }\n    bool _8428;\n    if (!_8419)\n    {\n        _8428 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8428 = _8419;\n    }\n    if (_8428)\n    {\n        return 0.0;\n    }\n    int _8438 = ((ix & 31) * 32) + (iz & 31);\n    int _8443 = base + (_8438 >> 2);\n    vec4 _8454 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8443 & 1023, _8443 >> 10), 0);\n    int _8457 = _8438 & 3;\n    float _8461;\n    if (_8457 == 0)\n    {\n        _8461 = _8454.x;\n    }\n    else\n    {\n        float _8469;\n        if (_8457 == 1)\n        {\n            _8469 = _8454.y;\n        }\n        else\n        {\n            float _8477;\n            if (_8457 == 2)\n            {\n                _8477 = _8454.z;\n            }\n            else\n            {\n                _8477 = _8454.w;\n            }\n            _8469 = _8477;\n        }\n        _8461 = _8469;\n    }\n    return float(y < (_8461 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8507 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8512 = _8507.xz - vec2(0.5);\n    vec2 _8515 = floor(_8512);\n    vec2 _8519 = _8512 - _8515;\n    int _8523 = int(_8515.x);\n    int _8527 = int(_8515.y);\n    int _8531 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8539 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8523;\n    int param_1 = _8527;\n    float _8547 = _8507.y;\n    float param_2 = _8547;\n    int param_3 = _8531;\n    ivec2 param_4 = _8539;\n    int _8555 = _8523 + 1;\n    int param_5 = _8555;\n    int param_6 = _8527;\n    float param_7 = _8547;\n    int param_8 = _8531;\n    ivec2 param_9 = _8539;\n    int _8569 = _8527 + 1;\n    int param_10 = _8523;\n    int param_11 = _8569;\n    float param_12 = _8547;\n    int param_13 = _8531;\n    ivec2 param_14 = _8539;\n    int param_15 = _8555;\n    int param_16 = _8569;\n    float param_17 = _8547;\n    int param_18 = _8531;\n    ivec2 param_19 = _8539;\n    float _8599 = _8519.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8599), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8599), _8519.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8189 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8199 = _8189 + vec3(dot(_8189, _8189.yzx + vec3(33.3300018310546875)));\n    return fract((_8199.x + _8199.y) * _8199.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8213 = floor(p);\n    vec2 _8216 = fract(p);\n    vec2 _8224 = (_8216 * _8216) * (vec2(3.0) - (_8216 * 2.0));\n    vec2 _8229 = mod(_8213, vec2(period));\n    vec2 _8236 = mod(_8213 + vec2(1.0), vec2(period));\n    vec2 param = _8229;\n    vec2 param_1 = vec2(_8236.x, _8229.y);\n    float _8248 = _8224.x;\n    vec2 param_2 = vec2(_8229.x, _8236.y);\n    vec2 param_3 = _8236;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8248), mix(fa_hash21(param_2), fa_hash21(param_3), _8248), _8224.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8291 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8291 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8299 = xz * 3.0;\n    vec2 _8305 = mod(floor(_8299), vec2(3840.0));\n    vec2 param = _8305 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8323 = fract(_8299) - vec2(0.5);\n    vec2 param_1 = _8305 + vec2(3.0);\n    vec2 param_2 = _8305 + vec2(29.0);\n    vec2 _8341 = _8323 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8305 + vec2(17.0);\n    float _8353 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8356 = length(_8341);\n    float _8361 = _8356 - (_8353 * 0.3499999940395355224609375);\n    return (_8341 / vec2(max(_8356, 9.9999997473787516355514526367188e-05))) * ((sin(_8361 * 70.0) * (((1.0 - _8353) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8361)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8323.x), abs(_8323.y))))) * _8291);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8615 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8615;\n    float _8619 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8619;\n    float _8623 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8623;\n    if (((_8615 <= 0.0) && (_8619 <= 0.0)) && (_8623 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8641 = 1.0 - fa_shelter(param);\n    float _8643 = wet;\n    float _8644 = _8643 * _8641;\n    wet = _8644;\n    float _8646 = snow;\n    float _8647 = _8646 * _8641;\n    snow = _8647;\n    float _8649 = pud;\n    float _8650 = _8649 * _8641;\n    pud = _8650;\n    if (((_8644 <= 0.0) && (_8647 <= 0.0)) && (_8650 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8665 = s.normal;\n    float _8669 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8665).y);\n    float _8672 = s.metallic;\n    float _8674 = 1.0 - clamp(_8672, 0.0, 1.0);\n    float _8678 = 1.0 - _8669;\n    float _8679 = wet * _8678;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8679) * _8674));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8679);\n    float _8702 = (0.300000011920928955078125 * _8679) * _8674;\n    if (_8702 > s.clearcoat)\n    {\n        s.clearcoat = _8702;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8715;\n    if (pud > 0.0)\n    {\n        _8715 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8715 = 0.0;\n    }\n    if (_8715 > 0.0)\n    {\n        vec2 _8733 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8733 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8733 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8766 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8715) * _8678;\n        if (_8766 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8766));\n            float _8781 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8781 > 0.0)\n            {\n                vec2 param_5 = _8733;\n                float param_6 = _8781;\n                float param_7 = fa_footprint;\n                vec2 _8793 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8793.x, 0.0, _8793.y) * _8766);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8766));\n            s.metallic *= (1.0 - _8766);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8766);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8766);\n            s.clearcoat = max(s.clearcoat, _8766);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8669 * 0.949999988079071044921875));\n    s.metallic *= _8678;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8669);\n    s.clearcoat *= _8678;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9501 = float(3 << rootLevel);\n    float span = _9501;\n    vec3 _9507 = floor(rel / vec3(_9501));\n    bool _9510 = any(lessThan(_9507, vec3(0.0)));\n    bool _9518;\n    if (!_9510)\n    {\n        _9518 = any(greaterThanEqual(_9507, dims));\n    }\n    else\n    {\n        _9518 = _9510;\n    }\n    if (_9518)\n    {\n        return 0;\n    }\n    int _9538 = int((_9507.x + (dims.x * (_9507.y + (dims.y * _9507.z)))) + 0.5);\n    int param = base + (_9538 / 4);\n    int code = int(fa_light_texel(param)[_9538 & 3]);\n    vec3 org = _9507 * span;\n    int _9556 = rootLevel + 2;\n    for (int k = 0; (k < _9556) && (code > 0); k++)\n    {\n        float _9569 = span;\n        float _9570 = _9569 * 0.5;\n        span = _9570;\n        vec3 _9572 = org;\n        vec3 _9577 = step(_9572 + vec3(_9570), rel);\n        org = _9572 + (_9577 * _9570);\n        int _9595 = int(((_9577.x + (2.0 * _9577.y)) + (4.0 * _9577.z)) + 0.5);\n        int param_1 = (base + code) + (_9595 / 4);\n        code = int(fa_light_texel(param_1)[_9595 & 3]);\n    }\n    int _9612;\n    if (code < 0)\n    {\n        _9612 = -code;\n    }\n    else\n    {\n        _9612 = 0;\n    }\n    return _9612;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5987 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5990 = _5987.x;\n    float _5992 = _5987.z;\n    vec2 e = vec2(_5990, _5992);\n    if (_5987.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5992)) * ((_5990 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5990)) * ((_5992 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9627 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9635 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9643 = fa_light_texel(param_2);\n    float _9647 = max(_9627.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9655 = (fa_world_pos - _9627.xyz) / vec3(_9647);\n    int _9662 = region + int(_9643.x + 0.5);\n    int param_3 = _9662;\n    vec3 param_4 = _9655;\n    vec3 param_5 = _9635.xyz;\n    int param_6 = int(_9635.w + 0.5);\n    int _9676 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9676 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9690 = _9655 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9694 = _9662 + _9676;\n    int param_7 = _9694;\n    vec4 _9696 = fa_light_texel(param_7);\n    bool _9700 = _9696.x < 0.0;\n    int _9703;\n    if (_9700)\n    {\n        _9703 = min(int(_9696.y + 0.5), 8);\n    }\n    else\n    {\n        _9703 = 1;\n    }\n    float _9717 = 0.3257350027561187744140625 * n.y;\n    float _9721 = 0.3257350027561187744140625 * n.z;\n    float _9725 = 0.3257350027561187744140625 * n.x;\n    float _9732 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9739 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9748 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9755 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9768 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9778 = 8 + int(_9643.w);\n    int _9790;\n    float _9946;\n    float _9959;\n    float _9973;\n    for (int i = 0; i < _9703; i++)\n    {\n        if (_9700)\n        {\n            int param_8 = (_9694 + 1) + (i / 4);\n            _9790 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9790 = _9676;\n        }\n        vec4 brick = _9696;\n        if (_9700)\n        {\n            int param_9 = _9662 + _9790;\n            brick = fa_light_texel(param_9);\n        }\n        int _9823 = int(brick.x + 0.5);\n        int _9826 = _9823 & 15;\n        float _9830 = float(1 << _9826);\n        bool _9833 = !_9700;\n        bool _9839;\n        if (_9833)\n        {\n            _9839 = (_9823 & 16) != 0;\n        }\n        else\n        {\n            _9839 = _9833;\n        }\n        bool _9843 = (_9823 & 32) != 0;\n        vec3 spot = _9655;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9700)\n        {\n            vec3 _9852 = spot;\n            vec3 _9861 = clamp(_9852, brick.yzw, brick.yzw + vec3(3.0 * _9830));\n            float _9868 = 1.0 - (length(_9852 - _9861) / _9830);\n            within = _9868;\n            spot = _9861;\n            if (!(_9868 > 0.0))\n            {\n                continue;\n            }\n            float _9878 = 1.0 - within;\n            pull = within / max(_9878 * _9878, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9647 * _9830;\n            info.x = float(_9826);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9905 = (spot - brick.yzw) / vec3(_9830);\n        vec3 _9908 = floor(_9905);\n        vec3 _9909 = clamp(_9908, vec3(0.0), vec3(2.0));\n        vec3 _9914 = clamp(_9905 - _9909, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9778; k++)\n        {\n            float _9932 = float(k & 1);\n            float _9936 = float((k >> 1) & 1);\n            float _9940 = float((k >> 2) & 1);\n            if (_9932 > 0.5)\n            {\n                _9946 = _9914.x;\n            }\n            else\n            {\n                _9946 = 1.0 - _9914.x;\n            }\n            if (_9936 > 0.5)\n            {\n                _9959 = _9914.y;\n            }\n            else\n            {\n                _9959 = 1.0 - _9914.y;\n            }\n            if (_9940 > 0.5)\n            {\n                _9973 = _9914.z;\n            }\n            else\n            {\n                _9973 = 1.0 - _9914.z;\n            }\n            float w = (_9946 * _9959) * _9973;\n            vec3 _9987 = _9909 + vec3(_9932, _9936, _9940);\n            int _10000 = int(((_9987.x + (4.0 * _9987.y)) + (16.0 * _9987.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9662 + _9790) + 1) + (_10000 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10020 = int(blocks[_10000 & 3]);\n            if (_10020 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10020 < 0))\n            {\n                continue;\n            }\n            vec2 _10047 = vec2(float(_10020 % 102) * 10.0, 1024.0 + (float(_10020 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9843)\n            {\n                vec2 param_11 = _10047 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10070 = ((_9690 - (brick.yzw + (_9987 * _9830))) * _9647) - moved;\n            float _10073 = length(_10070);\n            if (_10073 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10082 = _10070 / vec3(_10073);\n                float _10089 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10082, n)) * 0.5);\n                w *= (_10089 * _10089);\n                if (!_9839)\n                {\n                    vec3 param_12 = _10082;\n                    vec2 param_13 = (_10047 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10110 = fa_gi_fetch(param_13);\n                    float _10117 = min(_10073 / _9643.y, 1.0);\n                    float _10120 = _10110.x;\n                    if (_10117 > _10120)\n                    {\n                        float _10133 = max(_10110.y - (_10120 * _10120), 0.0);\n                        float _10138 = _10117 - _10120;\n                        float _10147 = _10133 / max(_10133 + (_10138 * _10138), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10147 * _10147) * _10147);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10047 + vec2(0.5, 10.5);\n            vec4 _10167 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10047 + vec2(1.5, 10.5);\n            vec4 _10172 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10047 + vec2(2.5, 10.5);\n            vec4 _10177 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10047 + vec2(3.5, 10.5);\n            vec4 _10182 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10047 + vec2(4.5, 10.5);\n            vec4 _10187 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10047 + vec2(5.5, 10.5);\n            vec4 _10192 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10047 + vec2(6.5, 10.5);\n            here += ((((((((((_10167.xyz * 0.2820948064327239990234375) + (vec3(_10167.w, _10172.xy) * _9717)) + (vec3(_10172.zw, _10177.x) * _9721)) + (_10177.yzw * _9725)) + (_10182.xyz * _9732)) + (vec3(_10182.w, _10187.xy) * _9739)) + (vec3(_10187.zw, _10192.x) * _9748)) + (_10192.yzw * _9755)) + (fa_gi_fetch(param_20).xyz * _9768)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10283 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10283 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10283 / total));\n        weights += _10283;\n        if (_9833 || (_10283 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9908, vec3(1.0)), 2.0);\n        }\n        if (_9700 && (_10283 > strongest))\n        {\n            strongest = _10283;\n            spacing = _9647 * _9830;\n            info.x = float(_9826);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9643.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10357 = !moving;\n    bool _10364;\n    if (_10357)\n    {\n        _10364 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10364 = _10357;\n    }\n    if (_10364)\n    {\n        return;\n    }\n    vec4 _10369 = slot;\n    float _10371 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10369;\n    spacing = _10371;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10380 = left * layer.w;\n    bool _10383 = !(left > 0.001000000047497451305389404296875);\n    bool _10390;\n    if (!_10383)\n    {\n        _10390 = !(_10380 > 0.0);\n    }\n    else\n    {\n        _10390 = _10383;\n    }\n    if (_10390)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10380);\n    left -= _10380;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10408 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10413 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10413) && (i < 8); i++)\n    {\n        int param = _10408;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10456 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10456;\n        if (!(_10456.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10413 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5967 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5967;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6083 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6088 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6083 > 0.0005000000237487256526947021484375)\n    {\n        if (_6088)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6083;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6083;\n        }\n    }\n    bool _6139 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6139)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6170 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6170)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6088 || _6139) || _6170)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8882 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8887 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8892 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8897 = fa_light_texel(param_3);\n    bool _8900 = _8897.z < 0.5;\n    bool _8908;\n    if (!_8900)\n    {\n        _8908 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8908 = _8900;\n    }\n    if (_8908)\n    {\n        return vec3(0.0);\n    }\n    float _8915 = max(_8882.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8918 = _8887.xyz;\n    vec3 _8922 = _8882.xyz;\n    vec3 _8926 = (fa_world_pos - _8922) / vec3(_8915);\n    vec3 _8935 = min(_8926 + vec3(0.5), (_8918 - vec3(0.5)) - _8926);\n    float _8944 = min(_8935.x, min(_8935.y, _8935.z));\n    if (!(_8944 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8959 = _8918 - vec3(1.0);\n    vec3 _8960 = clamp(_8926, vec3(0.0), _8959);\n    vec3 _8968 = min(floor(_8960), max(_8918 - vec3(2.0), vec3(0.0)));\n    vec3 _8972 = _8960 - _8968;\n    vec3 _8984 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8915));\n    int _8989 = int(_8892.y + 0.5);\n    float _8994 = 0.3257350027561187744140625 * n.y;\n    float _8998 = 0.3257350027561187744140625 * n.z;\n    float _9002 = 0.3257350027561187744140625 * n.x;\n    float _9009 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9016 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9025 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9032 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9045 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9052 = 8 + int(_8897.w);\n    float _9079;\n    float _9092;\n    float _9106;\n    for (int k = 0; k < _9052; k++)\n    {\n        float _9065 = float(k & 1);\n        float _9069 = float((k >> 1) & 1);\n        float _9073 = float((k >> 2) & 1);\n        if (_9065 > 0.5)\n        {\n            _9079 = _8972.x;\n        }\n        else\n        {\n            _9079 = 1.0 - _8972.x;\n        }\n        if (_9069 > 0.5)\n        {\n            _9092 = _8972.y;\n        }\n        else\n        {\n            _9092 = 1.0 - _8972.y;\n        }\n        if (_9073 > 0.5)\n        {\n            _9106 = _8972.z;\n        }\n        else\n        {\n            _9106 = 1.0 - _8972.z;\n        }\n        float _9116 = (_9079 * _9092) * _9106;\n        if (!(_9116 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9129 = min(_8968 + vec3(_9065, _9069, _9073), _8959);\n        int _9149 = int(((_8892.x + _9129.x) + (_8887.x * (_9129.y + (_8887.y * _9129.z)))) + 0.5);\n        vec2 _9163 = vec2(float(_9149 % _8989) * 10.0, 1024.0 + (float(_9149 / _8989) * 11.0));\n        vec2 param_4 = _9163 + vec2(9.5, 10.5);\n        vec4 _9171 = fa_gi_fetch(param_4);\n        bool _9174 = _9171.y < 0.5;\n        bool _9183;\n        if (!_9174)\n        {\n            _9183 = _9171.x > _8897.y;\n        }\n        else\n        {\n            _9183 = _9174;\n        }\n        if (_9183)\n        {\n            continue;\n        }\n        vec3 _9195 = _8984 - (_8922 + (_9129 * _8915));\n        float _9198 = length(_9195);\n        vec3 _9204 = _9195 / vec3(max(_9198, 9.9999997473787516355514526367188e-05));\n        float _9214 = max(9.9999997473787516355514526367188e-05, (dot(-_9204, n) + 1.0) * 0.5);\n        float w = _9116 * (_9214 * _9214);\n        vec3 param_5 = _9204;\n        vec2 param_6 = (_9163 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9234 = fa_gi_fetch(param_6);\n        float _9241 = _9198 / max(_8892.z, 9.9999997473787516355514526367188e-05);\n        float _9244 = _9234.x;\n        if (_9241 > _9244)\n        {\n            float _9257 = max(_9234.y - (_9244 * _9244), 0.0);\n            float _9262 = _9241 - _9244;\n            float _9271 = _9257 / max(_9257 + (_9262 * _9262), 9.9999999600419720025001879548654e-13);\n            w *= ((_9271 * _9271) * _9271);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9163 + vec2(0.5, 10.5);\n        vec2 param_8 = _9163 + vec2(1.5, 10.5);\n        vec2 param_9 = _9163 + vec2(2.5, 10.5);\n        vec2 param_10 = _9163 + vec2(3.5, 10.5);\n        vec2 param_11 = _9163 + vec2(4.5, 10.5);\n        vec2 param_12 = _9163 + vec2(5.5, 10.5);\n        vec2 param_13 = _9163 + vec2(6.5, 10.5);\n        vec2 param_14 = _9163 + vec2(7.5, 10.5);\n        vec2 param_15 = _9163 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8994)) + (fa_gi_fetch(param_9).xyz * _8998)) + (fa_gi_fetch(param_10).xyz * _9002)) + (fa_gi_fetch(param_11).xyz * _9009)) + (fa_gi_fetch(param_12).xyz * _9016)) + (fa_gi_fetch(param_13).xyz * _9025)) + (fa_gi_fetch(param_14).xyz * _9032)) + (fa_gi_fetch(param_15).xyz * _9045)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8944 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9398;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9398 = _8897.x;\n    }\n    else\n    {\n        _9398 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8892.w * _9398);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9418 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9426;\n    if (_9418)\n    {\n        _9426 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9426 = _9418;\n    }\n    vec4 _9427;\n    if (_9426)\n    {\n        _9427 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9427 = fa_mesh_fs_params[0];\n    }\n    vec3 _9439 = normalize(_9427.xyz - fa_world_pos);\n    int _9444 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9449 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9449) && (k < 8); k++)\n    {\n        int param = _9444 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9439;\n        vec3 _9474 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9479 = param_3 * left;\n        acc += (_9474 * _9479);\n        left -= _9479;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10757 = 1.0 - fa_pv_cover;\n    float left = _10757;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10757 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10772 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10772;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10813 = vec4(fa_world_pos, 1.0);\n        vec2 _10832 = vec2(dot(fa_mesh_fs_params[26], _10813), dot(fa_mesh_fs_params[27], _10813)) / vec2(max(dot(fa_mesh_fs_params[28], _10813), 9.9999997473787516355514526367188e-05));\n        float _10841;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10841 = (_10832.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10841 = 0.5 - (_10832.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10832.x * 0.5) + 0.5, _10841) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6497;\n    if (fa_lm.z > 0.5)\n    {\n        _6497 = 0.0;\n    }\n    else\n    {\n        _6497 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6513 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6497 >= 1.0) && (!_6513))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6528 = fa_light_texel(param_1);\n    bool _6543;\n    if (_6513)\n    {\n        _6543 = (int(_6528.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6543 = _6513;\n    }\n    if (_6543)\n    {\n        return 0.0;\n    }\n    bool _6548 = _6497 < 1.0;\n    bool _6554;\n    if (_6548)\n    {\n        _6554 = _6528.w > 0.5;\n    }\n    else\n    {\n        _6554 = _6548;\n    }\n    return _6554 ? _6497 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1277 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1290 = (c - (ru * hx)) - p;\n        vec3 _1296 = ru * (2.0 * hx);\n        float _1302 = max(dot(_1296, _1296), 9.9999999392252902907785028219223e-09);\n        float _1306 = dot(_1290, _1296);\n        float t = clamp((-_1306) / _1302, 0.0, 1.0);\n        if (_1277)\n        {\n            float _1321 = dot(r, _1296);\n            float _1327 = _1302 - (_1321 * _1321);\n            if (abs(_1327) > (9.9999997473787516355514526367188e-06 * _1302))\n            {\n                t = clamp(((dot(r, _1290) * _1321) - _1306) / _1327, 0.0, 1.0);\n            }\n        }\n        return (p + _1290) + (_1296 * t);\n    }\n    vec3 q = p;\n    float _1359 = dot(r, axis);\n    bool _1366;\n    if (_1277)\n    {\n        _1366 = abs(_1359) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1366 = _1277;\n    }\n    if (_1366)\n    {\n        float _1376 = dot(c - p, axis) / _1359;\n        if (_1376 > 0.0)\n        {\n            q = p + (r * _1376);\n        }\n    }\n    vec3 _1389 = q - c;\n    vec2 xy = vec2(dot(_1389, ru), dot(_1389, uu));\n    if (shape > 0.5)\n    {\n        float _1404 = length(xy);\n        if (_1404 > hx)\n        {\n            xy *= (hx / _1404);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1197 = dot(d, right);\n    float _1201 = dot(d, up);\n    float _1212;\n    if (((_1197 * _1197) + (_1201 * _1201)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1212 = atan(_1201, _1197) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1212 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1212 - floor(_1212)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _903 = abs(d);\n    float _905 = _903.x;\n    float _907 = _903.y;\n    bool _908 = _905 >= _907;\n    bool _916;\n    if (_908)\n    {\n        _916 = _905 >= _903.z;\n    }\n    else\n    {\n        _916 = _908;\n    }\n    int _917;\n    if (_916)\n    {\n        _917 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _930;\n        if (_907 >= _903.z)\n        {\n            _930 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _930 = (d.z > 0.0) ? 4 : 5;\n        }\n        _917 = _930;\n    }\n    return _917;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1123 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1136 = abs(_1123 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1142 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1142 * 4096.0), _1142);\n    vec2 param_1 = fract(_1123);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1136.x, _1136.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1442 = fa_light_base(param);\n    bool _1446 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1442;\n    vec4 _1450 = fa_light_texel(param_1);\n    int param_2 = _1442 + 1;\n    vec4 _1455 = fa_light_texel(param_2);\n    float _1458 = _1455.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1468 = _1446 && (_1458 > 2.5);\n    fa_light_is_area = _1468;\n    bool _1470 = _1458 < 0.5;\n    vec3 l;\n    if (_1470)\n    {\n        l = normalize(_1450.xyz);\n        if (_1446)\n        {\n            int param_3 = _1442 + 6;\n            vec4 _1484 = fa_light_texel(param_3);\n            float _1486 = _1484.z;\n            if (_1486 > 0.5)\n            {\n                int param_4 = _1442 + 4;\n                vec4 _1494 = fa_light_texel(param_4);\n                int param_5 = _1442 + 5;\n                vec4 _1499 = fa_light_texel(param_5);\n                bool _1520 = _1486 < 1.5;\n                bool _1527;\n                if (!_1520)\n                {\n                    _1527 = _1486 > 2.5;\n                }\n                else\n                {\n                    _1527 = _1520;\n                }\n                if (_1527)\n                {\n                    vec2 param_6 = _1484.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1494.xyz) * _1494.w, (-dot(world_pos, _1499.xyz)) * _1499.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1486 > 1.5)\n                {\n                    int param_8 = _1442 + 7;\n                    int param_9 = _1442 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1484.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1567 = _1450.xyz;\n        vec3 _1569 = _1567 - world_pos;\n        vec3 to_light = _1569;\n        float _1572 = length(_1569);\n        float reach = _1572;\n        bool front = true;\n        if (_1468)\n        {\n            int param_14 = _1442 + 7;\n            reach = max(_1572 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1442 + 4;\n            vec4 _1595 = fa_light_texel(param_15);\n            int param_16 = _1442 + 5;\n            vec4 _1600 = fa_light_texel(param_16);\n            int param_17 = _1442 + 6;\n            vec4 _1605 = fa_light_texel(param_17);\n            float _1606 = _1605.w;\n            int param_18 = _1442 + 2;\n            vec3 _1613 = normalize(fa_light_texel(param_18).xyz);\n            bool _1615 = _1606 > 1.5;\n            bool _1623;\n            if (!_1615)\n            {\n                _1623 = dot(_1613, to_light) < 0.0;\n            }\n            else\n            {\n                _1623 = _1615;\n            }\n            front = _1623;\n            vec3 r = vec3(0.0);\n            bool _1629 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1640;\n            if (_1629)\n            {\n                _1640 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1640 = _1629;\n            }\n            vec4 _1641;\n            if (_1640)\n            {\n                _1641 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1641 = fa_mesh_fs_params[0];\n            }\n            vec3 _1654 = _1641.xyz - world_pos;\n            bool _1658 = dot(n, n) > 0.5;\n            bool _1666;\n            if (_1658)\n            {\n                _1666 = dot(_1654, _1654) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1666 = _1658;\n            }\n            if (_1666)\n            {\n                r = reflect(-normalize(_1654), normalize(n));\n            }\n            vec3 param_19 = _1567;\n            vec3 param_20 = _1613;\n            vec3 param_21 = _1595.xyz;\n            vec3 param_22 = _1600.xyz;\n            float param_23 = _1595.w;\n            float param_24 = _1600.w;\n            float param_25 = _1606;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1702 = length(to_light);\n        dist = _1702;\n        l = to_light / vec3(max(_1702, 9.9999997473787516355514526367188e-05));\n        float _1716 = reach / max(_1450.w, 0.001000000047497451305389404296875);\n        float _1722 = clamp(1.0 - (_1716 * _1716), 0.0, 1.0);\n        float _1724;\n        if (front)\n        {\n            _1724 = _1722 * _1722;\n        }\n        else\n        {\n            _1724 = 0.0;\n        }\n        atten = _1724;\n        bool _1735 = _1458 < 2.5;\n        if ((_1458 > 1.5) && _1735)\n        {\n            int param_28 = _1442 + 2;\n            vec4 _1743 = fa_light_texel(param_28);\n            float _1753 = _1743.w;\n            int param_29 = _1442 + 3;\n            vec4 _1758 = fa_light_texel(param_29);\n            float _1759 = _1758.x;\n            float cos_inner = _1759;\n            if (_1759 > 1.5)\n            {\n                cos_inner = mix(_1753, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1753, cos_inner, dot(-l, normalize(_1743.xyz)));\n        }\n        if (_1446 && (_1458 < 1.5))\n        {\n            int param_30 = _1442 + 6;\n            vec4 _1783 = fa_light_texel(param_30);\n            if (_1783.z > 0.5)\n            {\n                vec3 _1791 = -to_light;\n                int param_31 = _1442 + 4;\n                int param_32 = _1442 + 5;\n                vec3 _1805 = fa_light_texel(param_31).xyz;\n                vec3 _1809 = fa_light_texel(param_32).xyz;\n                vec3 _1818 = vec3(dot(_1791, _1805), dot(_1791, _1809), dot(_1791, cross(_1805, _1809)));\n                vec3 param_33 = _1818;\n                int _1822 = fa_cube_face(param_33);\n                int param_34 = _1822;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1849 = vec2(dot(_1818, cross(param_35, param_36)), dot(_1818, param_36)) / vec2(max(dot(_1818, param_35), 9.9999997473787516355514526367188e-05));\n                int _1853 = _1822 / 3;\n                vec2 param_37 = _1783.xy + (vec2(float(_1822 - (_1853 * 3)), float(_1853)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1849.x), 0.5 - (0.5 * _1849.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1442 + 7;\n            vec4 _1883 = fa_light_texel(param_39);\n            if (_1883.z > 0.5)\n            {\n                int param_40 = _1442 + 2;\n                int param_41 = _1442 + 4;\n                int param_42 = _1442 + 5;\n                vec2 param_43 = _1883.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1446 && _1735)\n            {\n                int param_48 = _1442 + 6;\n                vec4 _1930 = fa_light_texel(param_48);\n                int param_49 = _1442 + 7;\n                vec4 _1935 = fa_light_texel(param_49);\n                bool _1938 = _1930.z > 0.5;\n                bool _1945;\n                if (!_1938)\n                {\n                    _1945 = _1935.z > 0.5;\n                }\n                else\n                {\n                    _1945 = _1938;\n                }\n                if (_1945)\n                {\n                    int param_50 = _1442 + 2;\n                    vec4 _1952 = fa_light_texel(param_50);\n                    vec3 _1956 = normalize(_1952.xyz);\n                    int param_51 = _1442 + 4;\n                    vec4 _1961 = fa_light_texel(param_51);\n                    int param_52 = _1442 + 5;\n                    vec4 _1966 = fa_light_texel(param_52);\n                    if (_1938)\n                    {\n                        vec3 _1974 = -to_light;\n                        float _1981 = _1952.w;\n                        float _1997 = 0.5 / max(dot(_1974, _1956) * (sqrt(max(1.0 - (_1981 * _1981), 0.0)) / max(_1981, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1930.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_1974, _1961.xyz) * _1997), 0.5 - (dot(_1974, _1966.xyz) * _1997));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1935.z > 0.5)\n                    {\n                        vec2 param_55 = _1935.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _1956;\n                        vec3 param_58 = _1961.xyz;\n                        vec3 param_59 = _1966.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12568 = _1455.xyz * atten;\n    if (_1446)\n    {\n        _12568 *= fa_light_tint;\n    }\n    int _2065;\n    if (_1470)\n    {\n        _2065 = 0;\n    }\n    else\n    {\n        _2065 = ((_1458 > 1.5) && (_1458 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12568, atten, 1.0, dist, _2065);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5457 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5464 = texelFetch(fa_screen_tex_fa_shadow_smp, _5457, 0);\n    bool _5467 = _5464.w > 0.5;\n    bool _5477;\n    if (_5467)\n    {\n        _5477 = abs(d - _5464.x) <= tol;\n    }\n    else\n    {\n        _5477 = _5467;\n    }\n    if (_5477)\n    {\n        best = min(best, mod(floor(_5464.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5457;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3654 = int(face.y + 0.5);\n    int _3665 = 32 >> _3654;\n    int _3668 = 32 >> ((want < _3654) ? _3654 : want);\n    int n = _3668;\n    vec2 _3680 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3692 = ivec2(clamp(floor(_3680 * float(_3668)), vec2(0.0), vec2(float(_3668 - 1))));\n    ivec2 page = _3692;\n    int _3710 = (((((_3665 * _3665) - (_3668 * _3668)) * 4) / 3) + (_3692.y * _3668)) + _3692.x;\n    int param = int(face.x + 0.5) + (_3710 >> 2);\n    vec4 _3720 = fa_light_texel(param);\n    int _3723 = _3710 & 3;\n    float _3727;\n    if (_3723 == 0)\n    {\n        _3727 = _3720.x;\n    }\n    else\n    {\n        float _3735;\n        if (_3723 == 1)\n        {\n            _3735 = _3720.y;\n        }\n        else\n        {\n            float _3743;\n            if (_3723 == 2)\n            {\n                _3743 = _3720.z;\n            }\n            else\n            {\n                _3743 = _3720.w;\n            }\n            _3735 = _3743;\n        }\n        _3727 = _3735;\n    }\n    if (_3727 < 0.5)\n    {\n        return -1;\n    }\n    int _3762 = int(_3727 + 0.5);\n    int _3766 = (_3762 >> 14) & 15;\n    int _3768 = 32 >> _3766;\n    n = _3768;\n    float _3771 = float(_3768);\n    page = ivec2(clamp(floor(_3680 * _3771), vec2(0.0), vec2(float(_3768 - 1))));\n    int _3783 = (_3762 & 16383) - 1;\n    int _3788 = int(fa_shadows[44].w + 0.5);\n    float _3799 = ((2.0 * face.z) * q.z) / (_3771 * 128.0);\n    float _3804;\n    if (biases.y > 0.0)\n    {\n        _3804 = biases.y;\n    }\n    else\n    {\n        _3804 = 1.5 * _3799;\n    }\n    vec3 _3818 = q + (dq * _3804);\n    float _3826 = _3818.z;\n    int _3846 = _3783 / _3788;\n    vec2 _3856 = vec2(float(_3783 - (_3846 * _3788)), float(_3846)) * 136.0;\n    uv = ((_3856 + vec2(4.0)) + clamp(((((_3818.xy / vec2((2.0 * face.z) * max(_3826, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3856 + vec2(0.5)) / fa_shadows[46].xy, (_3856 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3886;\n    if (biases.x > 0.0)\n    {\n        _3886 = biases.x;\n    }\n    else\n    {\n        _3886 = 1.5 * _3799;\n    }\n    z = vec4(_3826 - (_3886 * (1.0 + (0.5 * biases.z))), _3799, (_3799 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3762 >> 18);\n    return _3766;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2867 = fa_shadow_depth(param, param_1);\n    float _2871;\n    if (conv.x < 0.5)\n    {\n        _2871 = _2867;\n    }\n    else\n    {\n        _2871 = (conv.y * conv.z) / (conv.z - (_2867 * (conv.z - conv.y)));\n    }\n    return _2871;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2769;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2769 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2769 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2769, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2917 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2923 = vec2(cos(_2917), sin(_2917));\n    vec2 dir = _2923;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2932;\n        if (k < 0.0)\n        {\n            _2932 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2932 = k;\n        }\n        float _2955 = clamp((_2932 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2973 = sqrt((float(i) + 0.5) * 0.0625) * _2955;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2973));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2987 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2987 < (zr - (_2973 * plane)))\n            {\n                sum += _2987;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3015 = sum / cnt;\n        float _3025;\n        if (k < 0.0)\n        {\n            _3025 = (-k) / max(_3015, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3025 = k;\n        }\n        fa_shadow_want = ((max(zr - _3015, 0.0) * unit) * _3025) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2923;\n    }\n    float lit = 0.0;\n    int _3059 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3059; i_1++)\n    {\n        float _3078 = sqrt((float(i_1) + 0.5) / float(_3059)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3078));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3078 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3059);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3920 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3927;\n    if (!_3920)\n    {\n        _3927 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3927 = _3920;\n    }\n    if (_3927)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3940 = fa_light_texel(param);\n    float _3941 = _3940.x;\n    if (_3941 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3950 = int(_3941 + 0.5);\n    int param_1 = _3950;\n    vec4 _3954 = fa_light_texel(param_1);\n    int param_2 = _3950 + 1;\n    vec4 _3959 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3962 = _3954.y;\n    if (_3962 > 0.0)\n    {\n        float _3979 = 1.0 - smoothstep(0.75 * _3962, _3962, length(world - fa_shadows[27].xyz));\n        fade = _3979;\n        if (_3979 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3987 = _3954.x;\n    bool _3988 = _3987 > 2.5;\n    int face = 0;\n    bool _3992 = _3987 > 3.5;\n    bool _4004;\n    if (!_3992)\n    {\n        bool _3997 = !_3988;\n        bool _4003;\n        if (_3997)\n        {\n            _4003 = _3987 > 1.5;\n        }\n        else\n        {\n            _4003 = _3997;\n        }\n        _4004 = _4003;\n    }\n    else\n    {\n        _4004 = _3992;\n    }\n    if (_4004)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4018 = clamp(dot(n, l), 0.0, 1.0);\n    float _4024 = sqrt(1.0 - (_4018 * _4018));\n    int _4029 = int(_3954.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3988)\n    {\n        int param_4 = _3950 + 2;\n        vec4 _4048 = fa_light_texel(param_4);\n        int param_5 = (_3950 + 3) + face;\n        vec4 _4055 = fa_light_texel(param_5);\n        if (_4055.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4066 = world - lpos;\n        vec3 axis;\n        if (_3992)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4066;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4024;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3950 + 4;\n            vec3 _4096 = fa_light_texel(param_12).xyz;\n            int param_13 = _3950 + 5;\n            vec3 _4102 = fa_light_texel(param_13).xyz;\n            int param_14 = _3950 + 6;\n            vec3 _4108 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4066, _4096), dot(_4066, _4102), dot(_4066, _4108));\n            vec3 _4128 = vec3(dot(n, _4096), dot(n, _4102), dot(n, _4108));\n            axis = _4128;\n            dq = _4128 * _4024;\n        }\n        planes = _4048.xy;\n        bool _4138 = q.z < _4048.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = q.z > planes.y;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4160;\n        if (!_4147)\n        {\n            _4160 = abs(q.x) > (_4048.w * q.z);\n        }\n        else\n        {\n            _4160 = _4147;\n        }\n        bool _4173;\n        if (!_4160)\n        {\n            _4173 = abs(q.y) > (_4048.w * q.z);\n        }\n        else\n        {\n            _4173 = _4160;\n        }\n        if (_4173)\n        {\n            return 1.0;\n        }\n        float _4180 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3959.xy, min(sqrt(1.0 - (_4180 * _4180)) / max(abs(dot(n, _4066)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4055.xy, _4048.w, 0.0);\n        int _4253 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4048.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3959.z)), int(_4055.z + 0.5), 5);\n        own = _4253;\n        bool _4258 = (_4029 == 2) && (_4253 < 5);\n        wide = _4258;\n        tries = _4258 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4267 = (_3950 + 2) + (face * 6);\n        int param_15 = _4267;\n        int param_16 = _4267 + 1;\n        int param_17 = _4267 + 3;\n        vec4 _4281 = fa_light_texel(param_17);\n        int param_18 = _4267 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4267 + 5;\n        vec4 _4290 = fa_light_texel(param_19);\n        float _4302 = _4290.x * max(dot(_4281, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4319 = clamp(dot(n, _4281.xyz), -1.0, 1.0);\n        float _4338 = min(sqrt(1.0 - (_4319 * _4319)) / max(abs(dot(n, world - lpos)) / max(dot(_4281, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4341 = _3959.y;\n        float _4343;\n        if (_4341 > 0.0)\n        {\n            _4343 = _4341;\n        }\n        else\n        {\n            _4343 = 1.5 * _4302;\n        }\n        vec4 _4363 = vec4(world + (n * (_4343 * _4024)), 1.0);\n        float _4367 = dot(_4281, _4363);\n        if (_4367 < _4290.y)\n        {\n            return 1.0;\n        }\n        vec2 _4384 = vec2(dot(fa_light_texel(param_15), _4363), dot(fa_light_texel(param_16), _4363)) / vec2(_4367);\n        uv = _4384;\n        bool _4389 = _4384.x < rect.x;\n        bool _4398;\n        if (!_4389)\n        {\n            _4398 = uv.x > rect.z;\n        }\n        else\n        {\n            _4398 = _4389;\n        }\n        bool _4407;\n        if (!_4398)\n        {\n            _4407 = uv.y < rect.y;\n        }\n        else\n        {\n            _4407 = _4398;\n        }\n        bool _4416;\n        if (!_4407)\n        {\n            _4416 = uv.y > rect.w;\n        }\n        else\n        {\n            _4416 = _4407;\n        }\n        if (_4416)\n        {\n            return 1.0;\n        }\n        float _4422 = _3959.x;\n        float _4424;\n        if (_4422 > 0.0)\n        {\n            _4424 = _4422;\n        }\n        else\n        {\n            _4424 = 1.5 * _4302;\n        }\n        z = vec4(_4367 - (_4424 * (1.0 + (0.5 * _4338))), _4302, (_4302 * min(_4338, 3.0)) * 0.5, 0.0);\n        planes = _4290.yz;\n    }\n    float s = -1.0;\n    int _4464;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4496;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3988)\n        {\n            if (wide)\n            {\n                _4464 = min((own + 2), 5);\n            }\n            else\n            {\n                _4464 = own;\n            }\n            int param_20 = _4464;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4485 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4485;\n            if (_4485 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4496 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4496 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4029;\n        float param_37 = _3954.w;\n        float param_38 = _4496;\n        float _4539 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4539 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4539;\n        if (_3988)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4559;\n    if (s < 0.0)\n    {\n        _4559 = 1.0;\n    }\n    else\n    {\n        _4559 = mix(1.0, s, fade);\n    }\n    return _4559;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5497 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5503;\n    if (_5497)\n    {\n        _5503 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5503 = _5497;\n    }\n    bool _5509;\n    if (_5503)\n    {\n        _5509 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5509 = _5503;\n    }\n    if (_5509)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5521 = fa_light_texel(param);\n        float _5522 = _5521.z;\n        if (_5522 > 0.5)\n        {\n            traced = true;\n            float _5535 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5540 = fa_rt_slope;\n            float _5541 = ((0.00200000009499490261077880859375 * _5535) + 0.00999999977648258209228515625) + _5540;\n            vec4 _5547 = vec4(world, 1.0);\n            float _5552 = dot(fa_mesh_fs_params[28], _5547);\n            if (_5552 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5569 = vec2(dot(fa_mesh_fs_params[26], _5547), dot(fa_mesh_fs_params[27], _5547)) / vec2(_5552);\n                float _5574 = (_5569.x * 0.5) + 0.5;\n                float _5578;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5578 = (_5569.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5578 = 0.5 - (_5569.y * 0.5);\n                }\n                bool _5594 = _5574 >= 0.0;\n                bool _5600;\n                if (_5594)\n                {\n                    _5600 = _5574 < 1.0;\n                }\n                else\n                {\n                    _5600 = _5594;\n                }\n                bool _5606;\n                if (_5600)\n                {\n                    _5606 = _5578 >= 0.0;\n                }\n                else\n                {\n                    _5606 = _5600;\n                }\n                bool _5612;\n                if (_5606)\n                {\n                    _5612 = _5578 < 1.0;\n                }\n                else\n                {\n                    _5612 = _5606;\n                }\n                if (_5612)\n                {\n                    ivec2 _5619 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5630 = clamp(ivec2(vec2(_5574, _5578) * fa_mesh_fs_params[24].zw), ivec2(0), _5619 - ivec2(1));\n                    bool _5633 = _5522 < 1.5;\n                    float _5634;\n                    if (_5633)\n                    {\n                        _5634 = 1.0;\n                    }\n                    else\n                    {\n                        _5634 = (_5522 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5648 = texelFetch(fa_screen_tex_fa_shadow_smp, _5630, 0);\n                    bool _5651 = _5648.w > 0.5;\n                    bool _5661;\n                    if (_5651)\n                    {\n                        _5661 = abs(_5535 - _5648.x) <= _5541;\n                    }\n                    else\n                    {\n                        _5661 = _5651;\n                    }\n                    if (_5661)\n                    {\n                        best = mod(floor(_5648.z / _5634), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5630;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5630 + ivec2(-1);\n                        ivec2 param_2 = _5619;\n                        float param_3 = _5535;\n                        float param_4 = _5541;\n                        float param_5 = _5634;\n                        float param_6 = best;\n                        float _5686 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5686;\n                        ivec2 param_7 = _5630 + ivec2(0, -1);\n                        ivec2 param_8 = _5619;\n                        float param_9 = _5535;\n                        float param_10 = _5541;\n                        float param_11 = _5634;\n                        float param_12 = _5686;\n                        float _5701 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5701;\n                        ivec2 param_13 = _5630 + ivec2(1, -1);\n                        ivec2 param_14 = _5619;\n                        float param_15 = _5535;\n                        float param_16 = _5541;\n                        float param_17 = _5634;\n                        float param_18 = _5701;\n                        float _5716 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5716;\n                        ivec2 param_19 = _5630 + ivec2(-1, 0);\n                        ivec2 param_20 = _5619;\n                        float param_21 = _5535;\n                        float param_22 = _5541;\n                        float param_23 = _5634;\n                        float param_24 = _5716;\n                        float _5731 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5731;\n                        ivec2 param_25 = _5630 + ivec2(1, 0);\n                        ivec2 param_26 = _5619;\n                        float param_27 = _5535;\n                        float param_28 = _5541;\n                        float param_29 = _5634;\n                        float param_30 = _5731;\n                        float _5746 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5746;\n                        ivec2 param_31 = _5630 + ivec2(-1, 1);\n                        ivec2 param_32 = _5619;\n                        float param_33 = _5535;\n                        float param_34 = _5541;\n                        float param_35 = _5634;\n                        float param_36 = _5746;\n                        float _5761 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5761;\n                        ivec2 param_37 = _5630 + ivec2(0, 1);\n                        ivec2 param_38 = _5619;\n                        float param_39 = _5535;\n                        float param_40 = _5541;\n                        float param_41 = _5634;\n                        float param_42 = _5761;\n                        float _5776 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5776;\n                        ivec2 param_43 = _5630 + ivec2(1);\n                        ivec2 param_44 = _5619;\n                        float param_45 = _5535;\n                        float param_46 = _5541;\n                        float param_47 = _5634;\n                        float param_48 = _5776;\n                        float _5791 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5791;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5810 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5619.x, 0), 0);\n                        float _5814;\n                        if (_5633)\n                        {\n                            _5814 = _5810.y;\n                        }\n                        else\n                        {\n                            float _5822;\n                            if (_5522 < 2.5)\n                            {\n                                _5822 = _5810.z;\n                            }\n                            else\n                            {\n                                _5822 = _5810.w;\n                            }\n                            _5814 = _5822;\n                        }\n                        if (_5814 < 16777214.0)\n                        {\n                            float param_49 = _5814;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5841 = !traced;\n    bool _5848;\n    if (!_5841)\n    {\n        _5848 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5848 = _5841;\n    }\n    if (_5848)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5861 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5861;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2808;\n    if (i == 0)\n    {\n        _2808 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2826;\n        if (i == 1)\n        {\n            _2826 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2834;\n            if (i == 2)\n            {\n                _2834 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2834 = fa_shadows[24].w;\n            }\n            _2826 = _2834;\n        }\n        _2808 = _2826;\n    }\n    return _2808;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3124 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3129 = clamp(dot(n, l), 0.0, 1.0);\n    float _3135 = sqrt(1.0 - (_3129 * _3129));\n    float _3143 = min(_3135 / max(_3129, 0.20000000298023223876953125), 4.0);\n    float _3148;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3148 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3148 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3173 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3148 * _3135)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3173.xy;\n    z = vec4(0.0);\n    float _3181 = _3173.x;\n    bool _3184 = _3181 < rect.x;\n    bool _3193;\n    if (!_3184)\n    {\n        _3193 = _3181 > rect.z;\n    }\n    else\n    {\n        _3193 = _3184;\n    }\n    bool _3202;\n    if (!_3193)\n    {\n        _3202 = _3173.y < rect.y;\n    }\n    else\n    {\n        _3202 = _3193;\n    }\n    bool _3211;\n    if (!_3202)\n    {\n        _3211 = _3173.y > rect.w;\n    }\n    else\n    {\n        _3211 = _3202;\n    }\n    bool _3218;\n    if (!_3211)\n    {\n        _3218 = _3173.z > 1.0;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        return false;\n    }\n    float _3227;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3227 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3227 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3173.z - ((_3227 * (1.0 + (0.5 * _3143))) / _3124), fa_shadows[ci * 1 + 20].x, _3124, ((fa_shadows[ci * 1 + 20].x * min(_3143, 3.0)) * 0.5) / _3124);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3277 = fa_vsm_texel(param);\n    int _3280 = entry & 3;\n    float _3283;\n    if (_3280 == 0)\n    {\n        _3283 = _3277.x;\n    }\n    else\n    {\n        float _3291;\n        if (_3280 == 1)\n        {\n            _3291 = _3277.y;\n        }\n        else\n        {\n            float _3299;\n            if (_3280 == 2)\n            {\n                _3299 = _3277.z;\n            }\n            else\n            {\n                _3299 = _3277.w;\n            }\n            _3291 = _3299;\n        }\n        _3283 = _3291;\n    }\n    return _3283;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3326 = 0.125 * exp2(float(level));\n    float _3332 = exp2(float(got - level));\n    float _3355 = _3326 * _3332;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3326)) + vec2(0.5))) / vec2(_3332)) * _3355), _3355, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3374 = 0.125 * exp2(float(level));\n    vec2 _3383 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3374));\n    float _3385 = _3383.x;\n    bool _3386 = _3385 < 0.0;\n    bool _3393;\n    if (!_3386)\n    {\n        _3393 = _3383.y < 0.0;\n    }\n    else\n    {\n        _3393 = _3386;\n    }\n    bool _3400;\n    if (!_3393)\n    {\n        _3400 = _3385 >= 64.0;\n    }\n    else\n    {\n        _3400 = _3393;\n    }\n    bool _3407;\n    if (!_3400)\n    {\n        _3407 = _3383.y >= 64.0;\n    }\n    else\n    {\n        _3407 = _3400;\n    }\n    if (_3407)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3423 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3383)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3423.y * 64) + _3423.x;\n    float _3435 = fa_vsm_entry(param, param_1);\n    if (_3435 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3447 = (int(_3435 + 0.5) >> 14) & 15;\n    if (_3447 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3447;\n        vec2 param_4 = _3383;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3435);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3383 * _3374), _3374, _3435);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3484 = int(found.w + 0.5);\n    int _3492 = (_3484 & 16383) - 1;\n    int _3498 = int(fa_shadows[44].w + 0.5);\n    float _3502 = found.z * 0.0078125;\n    float _3507;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3507 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3507 = found.z * 0.01171875;\n    }\n    float _3520 = _3507 * b.z;\n    int _3546 = _3492 / _3498;\n    vec2 _3557 = vec2(float(_3492 - (_3546 * _3498)), float(_3546)) * 136.0;\n    uv = ((_3557 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3520)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3557 + vec2(0.5)) / fa_shadows[46].xy, (_3557 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3591 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3596;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3596 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3596 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3520)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3596 * (1.0 + (0.5 * b.w))) / _3591), _3502, _3591, ((_3502 * min(b.w, 3.0)) * 0.5) / _3591);\n    fa_vsm_fresh = float(_3484 >> 18);\n    return (_3484 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4579 = int(fa_shadows[25].x + 0.5);\n    if (_4579 < 1)\n    {\n        return 1.0;\n    }\n    bool _4588 = fa_shadows[29].y > 0.5;\n    float _4598 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4601;\n    if (_4588)\n    {\n        _4601 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4579 - 1;\n        _4601 = fa_shadow_split_at(param);\n    }\n    if (_4598 > _4601)\n    {\n        return 1.0;\n    }\n    int _4623 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4588)\n    {\n        int _4640 = int(fa_shadows[45].w + 0.5);\n        float _4655 = log2(max(((fa_shadows[45].x * _4598) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4660 = clamp(int(floor(_4655)), 0, _4640);\n        own = _4660;\n        if (((fa_shadows[25].y > 0.0) && (_4655 > 0.0)) && (_4660 < _4640))\n        {\n            t = clamp((fract(_4655) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4685 = (_4623 == 2) && (own < _4640);\n        wide = _4685;\n        int _4687;\n        if (_4685)\n        {\n            _4687 = min((own + 2), _4640);\n        }\n        else\n        {\n            _4687 = own;\n        }\n        m = _4687;\n        end = _4640 + 1;\n        tries = _4640 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4703 = _4579 > 1;\n        bool _4710;\n        if (_4703)\n        {\n            _4710 = _4598 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4710 = _4703;\n        }\n        if (_4710)\n        {\n            m = 1;\n        }\n        bool _4714 = _4579 > 2;\n        bool _4721;\n        if (_4714)\n        {\n            _4721 = _4598 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4721 = _4714;\n        }\n        if (_4721)\n        {\n            m = 2;\n        }\n        bool _4725 = _4579 > 3;\n        bool _4732;\n        if (_4725)\n        {\n            _4732 = _4598 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4732 = _4725;\n        }\n        if (_4732)\n        {\n            m = 3;\n        }\n        int _4736 = min(_4579, 4);\n        end = _4736;\n        tries = _4736;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4588)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4772 = clamp(dot(n, l), 0.0, 1.0);\n        float _4778 = sqrt(1.0 - (_4772 * _4772));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4778, min(_4778 / max(_4772, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4871;\n    int _4942;\n    float _4970;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4588)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4825 = fa_vsm_page_at(param_1, param_2);\n            float _4827 = _4825.w;\n            bool _4828 = _4827 >= 0.0;\n            has = _4828;\n            none = (_4827 > (-1.5)) && (!_4828);\n            if (_4828)\n            {\n                vec4 param_3 = _4825;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4848 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4848;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4864 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4864;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4871 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4871 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4623;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4871;\n            float _4913 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4913;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4942 = end;\n            }\n            else\n            {\n                _4942 = m + 1;\n            }\n            m = _4942;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4588)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4970 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4970 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4989 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4970, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4598 - (fa_shadow_split_at(param_29) - _4989)) / _4989, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4588)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4588)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5038 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4598 - (fa_shadows[24].x - _5038)) / _5038, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5059;\n        if ((found + 1) < _4579)\n        {\n            _5059 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5059 = 1.0;\n        }\n        s = mix(s, _5059, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5249 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5255;\n    if (_5249)\n    {\n        _5255 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5255 = _5249;\n    }\n    if (_5255)\n    {\n        float _5269 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5277 = vec4(fa_world_pos, 1.0);\n        float _5283 = dot(fa_mesh_fs_params[28], _5277);\n        if (_5283 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5302 = vec2(dot(fa_mesh_fs_params[26], _5277), dot(fa_mesh_fs_params[27], _5277)) / vec2(_5283);\n            float _5307 = (_5302.x * 0.5) + 0.5;\n            float _5311;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5311 = (_5302.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5311 = 0.5 - (_5302.y * 0.5);\n            }\n            bool _5327 = _5307 >= 0.0;\n            bool _5333;\n            if (_5327)\n            {\n                _5333 = _5307 < 1.0;\n            }\n            else\n            {\n                _5333 = _5327;\n            }\n            bool _5339;\n            if (_5333)\n            {\n                _5339 = _5311 >= 0.0;\n            }\n            else\n            {\n                _5339 = _5333;\n            }\n            bool _5345;\n            if (_5339)\n            {\n                _5345 = _5311 < 1.0;\n            }\n            else\n            {\n                _5345 = _5339;\n            }\n            if (_5345)\n            {\n                ivec2 _5361 = clamp(ivec2(vec2(_5307, _5311) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5368 = texelFetch(fa_screen_tex_fa_shadow_smp, _5361, 0);\n                bool _5371 = _5368.w > 0.5;\n                bool _5387;\n                if (_5371)\n                {\n                    _5387 = abs(_5269 - _5368.x) <= (((0.00200000009499490261077880859375 * _5269) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5387 = _5371;\n                }\n                if (_5387)\n                {\n                    rt_hit = true;\n                    rt_vis = _5368.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5407 = texelFetch(fa_screen_tex_fa_shadow_smp, _5361 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5408 = _5407.x;\n                        if (_5408 < 16777214.0)\n                        {\n                            float param = _5408;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5421 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5421)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5434 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5434;\n    }\n    if (rt_hit)\n    {\n        float _5439;\n        if (_5421)\n        {\n            _5439 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5439 = rt_vis;\n        }\n        return _5439;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6223 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6230;\n    if (!_6223)\n    {\n        _6230 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6230 = _6223;\n    }\n    if (_6230)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6243 = fa_light_texel(param);\n    float _6244 = _6243.y;\n    float len = _6244;\n    if (_6244 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6254 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6262;\n    if (_6254)\n    {\n        _6262 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6262 = _6254;\n    }\n    vec4 _6263;\n    if (_6262)\n    {\n        _6263 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6263 = fa_mesh_fs_params[0];\n    }\n    float _6274 = length(world - _6263.xyz);\n    float _6283 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6274);\n    if (_6283 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6289 = len;\n    float _6292 = min(_6289, 0.89999997615814208984375 * dist);\n    len = _6292;\n    float _6298 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6274);\n    float _6303 = _6298 + (0.5 * _6292);\n    vec3 _6309 = world + (gn * _6298);\n    float _6311 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6372;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6326 = (float(k) + _6311) * 0.083333335816860198974609375;\n        vec3 _6334 = _6309 + (l * (_6326 * len));\n        vec4 _6340 = vec4(_6334, 1.0);\n        float _6345 = dot(fa_mesh_fs_params[28], _6340);\n        if (_6345 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6363 = vec2(dot(fa_mesh_fs_params[26], _6340), dot(fa_mesh_fs_params[27], _6340)) / vec2(_6345);\n        float _6367 = _6363.x * 0.5;\n        float _6368 = _6367 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6372 = (_6363.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6372 = 0.5 - (_6363.y * 0.5);\n        }\n        bool _6388 = _6368 < 0.0;\n        bool _6395;\n        if (!_6388)\n        {\n            _6395 = _6368 >= 1.0;\n        }\n        else\n        {\n            _6395 = _6388;\n        }\n        bool _6402;\n        if (!_6395)\n        {\n            _6402 = _6372 < 0.0;\n        }\n        else\n        {\n            _6402 = _6395;\n        }\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6372 >= 1.0;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        if (_6409)\n        {\n            break;\n        }\n        vec4 _6433 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6368, _6372) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6433.w < 0.5)\n        {\n            continue;\n        }\n        float _6451 = (dot(fa_mesh_fs_params[29].xyz, _6334) + fa_mesh_fs_params[29].w) - _6433.x;\n        if ((_6451 > _6298) && (_6451 < _6303))\n        {\n            occ = max(occ, (1.0 - (_6326 * _6326)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6368, 0.5 - _6367), min(_6372, 1.0 - _6372))));\n        }\n    }\n    return 1.0 - (occ * _6283);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6621 = fa_baked_keep(param);\n    if (_6621 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6647 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12594 = _6647.color;\n    float _12595 = _6647.attenuation;\n    float _12596 = _6647.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6651 = shadow_always || fa_light_is_area;\n    bool _6658;\n    if (!_6651)\n    {\n        _6658 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6658 = _6651;\n    }\n    bool _6667;\n    if (!_6658)\n    {\n        _6667 = dot(seen, _6647.direction) > 0.0;\n    }\n    else\n    {\n        _6667 = _6658;\n    }\n    bool _6676;\n    if (!_6667)\n    {\n        _6676 = dot(coat, _6647.direction) > 0.0;\n    }\n    else\n    {\n        _6676 = _6667;\n    }\n    bool _6683;\n    if (_6676)\n    {\n        _6683 = _6647.type == 0;\n    }\n    else\n    {\n        _6683 = _6676;\n    }\n    if (_6683 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6647.direction;\n        float _6694 = fa_shadow_factor(param_5, param_6);\n        _12596 = _6694;\n        _12594 = (_12594 * _6694) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6711;\n        if (_6676)\n        {\n            _6711 = _6647.type != 0;\n        }\n        else\n        {\n            _6711 = _6676;\n        }\n        bool _6717;\n        if (_6711)\n        {\n            _6717 = _12595 > 0.0;\n        }\n        else\n        {\n            _6717 = _6711;\n        }\n        if (_6717)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6647.direction;\n            float _6736 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12596 = _6736;\n            _12594 = (_12594 * _6736) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6755;\n    if (_6676)\n    {\n        _6755 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6755 = _6676;\n    }\n    bool _6761;\n    if (_6755)\n    {\n        _6761 = _12595 > 0.0;\n    }\n    else\n    {\n        _6761 = _6755;\n    }\n    if (_6761)\n    {\n        float _6768;\n        if (_6647.type == 0)\n        {\n            _6768 = 1000000000.0;\n        }\n        else\n        {\n            _6768 = _6647._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6647.direction;\n        float param_18 = _6768;\n        float _6786 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12596 *= _6786;\n        _12594 *= _6786;\n    }\n    float _6799 = _12595;\n    float _6800 = _6799 * _6621;\n    _12595 = _6800;\n    vec3 _6804 = _12594;\n    vec3 _6805 = _6804 * _6621;\n    _12594 = _6805;\n    return LightSample(_6647.direction, _6805, _6800, _12596, _6647._distance, _6647.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5103 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5106;\n            if (_5103 == 0)\n            {\n                _5106 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5114;\n                if (_5103 == 1)\n                {\n                    _5114 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5122;\n                    if (_5103 == 2)\n                    {\n                        _5122 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5130;\n                        if (_5103 == 3)\n                        {\n                            _5130 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5140 = bvec3(_5103 == 4);\n                            _5130 = vec3(_5140.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5140.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5140.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5122 = _5130;\n                    }\n                    _5114 = _5122;\n                }\n                _5106 = _5114;\n            }\n            paint = mix(_5106, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5162 = int(fa_shadows[25].x + 0.5);\n    float _5172 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5175 = _5162 > 0;\n    bool _5184;\n    if (_5175)\n    {\n        int param = _5162 - 1;\n        _5184 = _5172 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5184 = _5175;\n    }\n    if (_5184)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5188 = _5162 > 1;\n        bool _5195;\n        if (_5188)\n        {\n            _5195 = _5172 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5195 = _5188;\n        }\n        if (_5195)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5199 = _5162 > 2;\n        bool _5206;\n        if (_5199)\n        {\n            _5206 = _5172 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5206 = _5199;\n        }\n        if (_5206)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5210 = _5162 > 3;\n        bool _5217;\n        if (_5210)\n        {\n            _5217 = _5172 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5217 = _5210;\n        }\n        if (_5217)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10705 = int(fa_pv_info.x + 0.5);\n    vec3 _10709;\n    if (_10705 == 0)\n    {\n        _10709 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10716;\n        if (_10705 == 1)\n        {\n            _10716 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10726 = bvec3(_10705 == 2);\n            _10716 = vec3(_10726.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10726.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10726.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10709 = _10716;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10709 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _553 = int(g0.w);\n    vec2 _567 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _570 = ivec2(_567);\n    ivec2 _581 = min((_570 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _586 = _567 - vec2(_570);\n    ivec2 _612 = ivec2((k - ((k / _553) * _553)) * int(g0.x), ((k / _553) * int(g0.y)) + int(g1.w));\n    vec4 _643 = vec4(_586.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _612 + _570, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _612 + ivec2(_581.x, _570.y), 0), _643), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _612 + ivec2(_570.x, _581.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _612 + _581, 0), _643), vec4(_586.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _689 = clamp(r, 0.0, g1.y);\n    float _694;\n    if (_689 < g1.x)\n    {\n        _694 = _689 / g1.x;\n    }\n    else\n    {\n        _694 = 1.0 + (((g0.z - 1.0) * log(_689 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _719 = g0.z - 1.0;\n    int _721 = int(clamp(floor(_694), 0.0, _719));\n    float _725;\n    if (_721 == 0)\n    {\n        _725 = 0.0;\n    }\n    else\n    {\n        _725 = g1.x * exp((g1.z * float(_721 - 1)) / _719);\n    }\n    float _763 = clamp((_689 - _725) / max((g1.x * exp((g1.z * float(_721)) / _719)) - _725, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_721 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _721 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _721;\n    vec2 param_7 = s;\n    vec4 _789 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _792 = _789.w;\n    float _796 = max(_792 - lo.w, 0.0);\n    float _800;\n    if (_796 > 9.9999997473787516355514526367188e-05)\n    {\n        float _804 = -_796;\n        _800 = (1.0 - exp(_804 * _763)) / (1.0 - exp(_804));\n    }\n    else\n    {\n        _800 = _763;\n    }\n    return vec4(mix(lo.xyz, _789.xyz, vec3(_800)), exp(-mix(lo.w, _792, _763)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7269 = ivec2(frag) & ivec2(3);\n    int _7272 = _7269.x;\n    int _7275 = _7269.y;\n    int _7276 = _7275 & 1;\n    int _7289 = _7275 >> 1;\n    return (float((4 * ((2 * ((_7272 & 1) ^ _7276)) + _7276)) + ((2 * ((_7272 >> 1) ^ _7289)) + _7289)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7312 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7312)\n    {\n        vec3 param = c;\n        vec3 _7317 = fa_linear_to_srgb(param);\n        c = _7317;\n    }\n    float _7322 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7327;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7337;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7337 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7337 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7337, 0.0);\n        _7327 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7327 = 0.5;\n    }\n    c = floor((c * _7322) + vec3(_7327)) / vec3(_7322);\n    if (_7312)\n    {\n        vec3 param_2 = c;\n        vec3 _7367 = fa_srgb_to_linear(param_2);\n        c = _7367;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12244 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12244 = -_12244;\n    }\n    vec2 param = fa_uv;\n    vec2 _11613 = fa_retro_uv(param);\n    bool _11620 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11628;\n    if (_11620)\n    {\n        _11628 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11628 = _11620;\n    }\n    vec4 _11629;\n    if (_11628)\n    {\n        _11629 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11629 = fa_mesh_fs_params[0];\n    }\n    vec3 _11641 = normalize(_11629.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12244, fa_world_tangent, _11613, fa_vertex_color, _11641, gl_FrontFacing);\n    Surface _11649 = fa_standard_surface(param_2);\n    vec3 _12283 = _11649.albedo;\n    float _12284 = _11649.alpha;\n    vec3 _12285 = _11649.normal;\n    float _12286 = _11649.metallic;\n    float _12287 = _11649.roughness;\n    float _12288 = _11649.occlusion;\n    vec3 _12289 = _11649.emission;\n    float _12290 = _11649.clearcoat;\n    float _12291 = _11649.clearcoat_roughness;\n    vec3 _12292 = _11649.sheen_color;\n    float _12293 = _11649.sheen_roughness;\n    float _12294 = _11649.anisotropy;\n    float _12295 = _11649.anisotropy_rotation;\n    float _12296 = _11649.specular;\n    float _12297 = _11649.ior;\n    vec3 _12298 = _11649.specular_color;\n    float _12299 = _11649.transmission;\n    float _12300 = _11649.thickness;\n    vec3 _12301 = _11649.attenuation_color;\n    float _12302 = _11649.attenuation_distance;\n    float _12303 = _11649.hair;\n    float _12304 = _11649.hair_shift;\n    float _12305 = _11649.hair_secondary_shift;\n    vec3 _12306 = _11649.hair_secondary_color;\n    float _12307 = _11649.hair_wrap;\n    vec2 _12308 = _11649.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12244, fa_world_tangent, _11613, fa_vertex_color, _11641, gl_FrontFacing);\n    Surface param_4 = _11649;\n    surface(param_3, param_4);\n    _12283 = param_4.albedo;\n    _12284 = param_4.alpha;\n    _12285 = param_4.normal;\n    _12286 = param_4.metallic;\n    _12287 = param_4.roughness;\n    _12288 = param_4.occlusion;\n    _12289 = param_4.emission;\n    _12290 = param_4.clearcoat;\n    _12291 = param_4.clearcoat_roughness;\n    _12292 = param_4.sheen_color;\n    _12293 = param_4.sheen_roughness;\n    _12294 = param_4.anisotropy;\n    _12295 = param_4.anisotropy_rotation;\n    _12296 = param_4.specular;\n    _12297 = param_4.ior;\n    _12298 = param_4.specular_color;\n    _12299 = param_4.transmission;\n    _12300 = param_4.thickness;\n    _12301 = param_4.attenuation_color;\n    _12302 = param_4.attenuation_distance;\n    _12303 = param_4.hair;\n    _12304 = param_4.hair_shift;\n    _12305 = param_4.hair_secondary_shift;\n    _12306 = param_4.hair_secondary_color;\n    _12307 = param_4.hair_wrap;\n    _12308 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308);\n        fa_ground_blend(param_5, param_6);\n        _12283 = param_6.albedo;\n        _12284 = param_6.alpha;\n        _12285 = param_6.normal;\n        _12286 = param_6.metallic;\n        _12287 = param_6.roughness;\n        _12288 = param_6.occlusion;\n        _12289 = param_6.emission;\n        _12290 = param_6.clearcoat;\n        _12291 = param_6.clearcoat_roughness;\n        _12292 = param_6.sheen_color;\n        _12293 = param_6.sheen_roughness;\n        _12294 = param_6.anisotropy;\n        _12295 = param_6.anisotropy_rotation;\n        _12296 = param_6.specular;\n        _12297 = param_6.ior;\n        _12298 = param_6.specular_color;\n        _12299 = param_6.transmission;\n        _12300 = param_6.thickness;\n        _12301 = param_6.attenuation_color;\n        _12302 = param_6.attenuation_distance;\n        _12303 = param_6.hair;\n        _12304 = param_6.hair_shift;\n        _12305 = param_6.hair_secondary_shift;\n        _12306 = param_6.hair_secondary_color;\n        _12307 = param_6.hair_wrap;\n        _12308 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _12244;\n    vec3 param_9 = _12283;\n    vec3 param_10 = _12285;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12283 = param_9;\n    _12285 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308);\n        vec3 param_12 = _12244;\n        fa_apply_weather(param_11, param_12);\n        _12283 = param_11.albedo;\n        _12284 = param_11.alpha;\n        _12285 = param_11.normal;\n        _12286 = param_11.metallic;\n        _12287 = param_11.roughness;\n        _12288 = param_11.occlusion;\n        _12289 = param_11.emission;\n        _12290 = param_11.clearcoat;\n        _12291 = param_11.clearcoat_roughness;\n        _12292 = param_11.sheen_color;\n        _12293 = param_11.sheen_roughness;\n        _12294 = param_11.anisotropy;\n        _12295 = param_11.anisotropy_rotation;\n        _12296 = param_11.specular;\n        _12297 = param_11.ior;\n        _12298 = param_11.specular_color;\n        _12299 = param_11.transmission;\n        _12300 = param_11.thickness;\n        _12301 = param_11.attenuation_color;\n        _12302 = param_11.attenuation_distance;\n        _12303 = param_11.hair;\n        _12304 = param_11.hair_shift;\n        _12305 = param_11.hair_secondary_shift;\n        _12306 = param_11.hair_secondary_color;\n        _12307 = param_11.hair_wrap;\n        _12308 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12283;\n    }\n    else\n    {\n        vec3 _11712 = _12285;\n        vec3 _11713 = normalize(_11712);\n        bool _11719 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11725;\n        if (_11719)\n        {\n            _11725 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11725 = _11719;\n        }\n        if (_11725)\n        {\n            vec3 param_13 = _11713;\n            vec3 param_14 = _11641;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12285 = _11713;\n        vec3 param_15 = _11713;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _12244, fa_world_tangent, _11613, fa_vertex_color, _11641, gl_FrontFacing);\n        Surface param_17 = Surface(_12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _11748 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11748; ln++)\n        {\n            int param_19 = ln;\n            int _11761 = fa_cl_light(param_19);\n            int param_20 = _11761;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _11761;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _12244;\n            vec3 param_24 = _12244;\n            vec3 param_25 = _12244;\n            bool param_26 = true;\n            LightSample _11782 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _12244, fa_world_tangent, _11613, fa_vertex_color, _11641, gl_FrontFacing);\n            Surface param_28 = Surface(_12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308);\n            LightSample param_29 = _11782;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _11797 = result;\n    vec3 _11798 = _11797 + _12289;\n    result = _11798;\n    vec3 param_30 = _11798;\n    vec3 param_31 = fa_world_pos;\n    vec3 _11804 = fa_shadow_debug(param_30, param_31);\n    result = _11804;\n    vec3 param_32 = _11804;\n    result = fa_pv_debug(param_32);\n    bool _11810 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11817;\n    if (!_11810)\n    {\n        _11817 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11817 = _11810;\n    }\n    if (_11817)\n    {\n        bool _11833;\n        if (_11620)\n        {\n            _11833 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11833 = _11620;\n        }\n        vec4 _11834;\n        if (_11833)\n        {\n            _11834 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11834 = fa_mesh_fs_params[0];\n        }\n        vec3 _11844 = fa_world_pos - _11834.xyz;\n        float _11850 = dot(_11844, fa_mesh_fs_params[9].xyz);\n        bool _11854 = fa_mesh_fs_params[9].w > 0.5;\n        float _11855;\n        if (_11854)\n        {\n            _11855 = _11850;\n        }\n        else\n        {\n            _11855 = length(_11844);\n        }\n        float _11867 = _11855 - fa_mesh_fs_params[8].x;\n        if (_11867 > 0.0)\n        {\n            float _11876 = fa_mesh_fs_params[7].w * _11867;\n            float tau = _11876 * _11876;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11892;\n                if (_11854)\n                {\n                    _11892 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11850);\n                }\n                else\n                {\n                    bool _11912;\n                    if (_11620)\n                    {\n                        _11912 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11912 = _11620;\n                    }\n                    vec4 _11913;\n                    if (_11912)\n                    {\n                        _11913 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11913 = fa_mesh_fs_params[0];\n                    }\n                    _11892 = _11913.y;\n                }\n                float _11932 = mix(_11892, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11855, 0.0, 1.0));\n                float _11936 = fa_world_pos.y - _11932;\n                float _11941 = _11932 - fa_mesh_fs_params[8].z;\n                float _11946 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11949 = _11941 <= 0.0;\n                bool _11950 = !_11949;\n                bool _11956;\n                if (_11950)\n                {\n                    _11956 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11956 = _11949;\n                }\n                float _11957;\n                if (_11956)\n                {\n                    _11957 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11957 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11941, 80.0));\n                }\n                bool _11984;\n                if (_11950)\n                {\n                    _11984 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11984 = _11949;\n                }\n                float _11985;\n                if (_11984)\n                {\n                    _11985 = fa_mesh_fs_params[8].y * _11941;\n                }\n                else\n                {\n                    _11985 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11941, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12010 = _11946 <= 0.0;\n                bool _12017;\n                if (!_12010)\n                {\n                    _12017 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12017 = _12010;\n                }\n                float _12018;\n                if (_12017)\n                {\n                    _12018 = fa_mesh_fs_params[8].y * _11946;\n                }\n                else\n                {\n                    _12018 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11946, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12045;\n                if (abs(_11936) < 0.001000000047497451305389404296875)\n                {\n                    _12045 = _11957;\n                }\n                else\n                {\n                    _12045 = (_12018 - _11985) / _11936;\n                }\n                tau += (_11867 * max(_12045, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11855 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _12139;\n        if (_11620)\n        {\n            _12139 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12139 = _11620;\n        }\n        vec4 _12140;\n        if (_12139)\n        {\n            _12140 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12140 = fa_mesh_fs_params[0];\n        }\n        vec4 param_33 = fa_mesh_fs_params[72];\n        vec4 param_34 = fa_mesh_fs_params[73];\n        vec2 param_35 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_36 = length(fa_world_pos - _12140.xyz);\n        vec4 _12160 = fa_fog_read(param_33, param_34, param_35, param_36);\n        result = (((result - fa_fog_behind) * _12160.w) + (_12160.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_37 = result;\n        vec3 _12183 = fa_retro_depth(param_37);\n        result = _12183;\n    }\n    fa_frag_color = vec4(result, _12284);\n}\n\n",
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
            "inst_name": "_57",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1030",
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
            "inst_name": "_2820",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 11,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _754 = _595.world_pos;\n    fa_world_pos = _754;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_754, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_93",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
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
            "inst_name": "_1030",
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
            "inst_name": "_2820",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_720, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_79",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_346",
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
            "inst_name": "_1030",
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
            "inst_name": "_2820",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 12,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1026 = _854.world_pos;\n    fa_world_pos = _1026;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1026, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_109",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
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
            "inst_name": "_1030",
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
            "inst_name": "_2820",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _661;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    vec4 _221 = fa_vt_texel(param);\n    vec2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    vec2 _245 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _248 = fract(uv);\n    vec2 _263 = min(floor((_248 * _245) * vec2(0.0078125)), ceil(_245 * vec2(0.0078125)) - vec2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    vec4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    vec2 _357 = max(floor(info.yz * exp2(-_331)), vec2(1.0));\n    return vec4((((vec2(_336 - (_341 * 64.0), _341) * 136.0) + vec2(4.0)) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _357 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _414 = dx * info.yz;\n    vec2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = clamp((0.5 * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _490 = dx * tap.zw;\n    vec2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return vec4(_490 * _507, _495 * _507);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _549 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _555 = min(_549, vec2(128.0) - _549);\n    vec3 _570 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _580 = bvec3(min(_555.x, _555.y) < 2.0);\n    return vec4(vec3(_580.x ? vec3(0.0).x : _570.x, _580.y ? vec3(0.0).y : _570.y, _580.z ? vec3(0.0).z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _688 = dFdx(i.uv);\n    vec2 _692 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _688;\n        vec2 param_3 = _692;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _688;\n        vec2 param_9 = _692;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _688;\n        vec2 param_13 = _692;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _734.xy, _734.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _745.xy, _745.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _804 = fa_tex_fix(param_21, param_22);\n    vec4 _1961 = base_t;\n    _1961.x = _804.x;\n    _1961.y = _804.y;\n    _1961.z = _804.z;\n    base_t = _1961;\n    vec4 _819 = (_1961 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1893 = i.world_normal;\n    vec2 _1916 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _841 = dFdx(i.uv);\n        vec2 _845 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _841;\n            vec2 param_26 = _845;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _841;\n            vec2 param_32 = _845;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _841;\n            vec2 param_36 = _845;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _884.xy, _884.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _895.xy, _895.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _954 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_954 * 2.0) - vec3(1.0);\n        bool _961 = fa_mesh_fs_params[58].w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1916 = m.xy;\n        }\n        else\n        {\n            vec3 _977 = m;\n            vec2 _979 = _977.xy * fa_mesh_fs_params[6].x;\n            vec3 _1970 = _977;\n            _1970.x = _979.x;\n            _1970.y = _979.y;\n            m = _1970;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1970;\n            _1893 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _993 = dFdx(i.uv);\n    vec2 _997 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _993;\n        vec2 param_51 = _997;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _993;\n        vec2 param_57 = _997;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _993;\n        vec2 param_61 = _997;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1036.xy, _1036.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1047.xy, _1047.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1105 = fa_tex_fix(param_69, param_70);\n    vec4 _1974 = mrt;\n    _1974.x = _1105.x;\n    _1974.y = _1105.y;\n    _1974.z = _1105.z;\n    mrt = _1974;\n    vec2 _1131 = dFdx(i.uv);\n    vec2 _1135 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1131;\n        vec2 param_74 = _1135;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1131;\n        vec2 param_80 = _1135;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1131;\n        vec2 param_84 = _1135;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1174.xy, _1174.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1185.xy, _1185.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1245 = fa_tex_fix(param_92, param_93);\n    vec2 _1257 = dFdx(i.uv);\n    vec2 _1261 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1257;\n        vec2 param_97 = _1261;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1257;\n        vec2 param_103 = _1261;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1257;\n        vec2 param_107 = _1261;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1300.xy, _1300.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1311.xy, _1311.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1898 = fa_mesh_fs_params[20].x;\n    float _1899 = fa_mesh_fs_params[20].y;\n    float _1902 = fa_mesh_fs_params[20].z;\n    float _1901 = fa_mesh_fs_params[21].w;\n    float _1904 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1898 *= _1245.y;\n            _1899 *= _1245.z;\n            _1901 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1902 *= mrt.x;\n            _1904 *= mrt.w;\n        }\n    }\n    return Surface(_819.xyz, _819.w, _1893, clamp(fa_mesh_fs_params[5].x * _1105.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1245.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1381), _1898, _1899, fa_mesh_fs_params[21].xyz, _1901, _1902, fa_mesh_fs_params[20].w, _1904, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1916);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1764 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1764 = -_1764;\n    }\n    vec2 param = fa_uv;\n    vec2 _1549 = fa_retro_uv(param);\n    bool _1557 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    vec4 _1566;\n    if (_1565)\n    {\n        _1566 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1566 = fa_mesh_fs_params[0];\n    }\n    vec3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1594 = normalize(param_3.normal);\n    vec3 _1609 = normalize(vec3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    vec2 e = _1609.xy / vec2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_75",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_343",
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
            "inst_name": "_655",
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1115 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1115, 1.0);\n    fa_world_pos = _1115;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1115 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_116",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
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
            "inst_name": "_824",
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
            "inst_name": "_655",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1150 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1150 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_105",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_375",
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
            "inst_name": "_855",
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
            "inst_name": "_655",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1617 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1617, 1.0);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1617 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_140",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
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
            "inst_name": "_1302",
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
            "inst_name": "_655",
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
          }
        ]
      },
      "fsFrom": "prepass"
    }
  }
}
