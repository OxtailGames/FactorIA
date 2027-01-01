{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6835;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6835 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6835 = uv;\n    }\n    return _6835;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1661 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1676;\n    if (!_1668)\n    {\n        _1676 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1676 = _1668;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    if (_1690)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1700 = vec4(world_pos, 1.0);\n    float _1706 = dot(fa_mesh_fs_params[16], _1700);\n    if (!(_1706 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1728 = vec2(dot(fa_mesh_fs_params[14], _1700), dot(fa_mesh_fs_params[15], _1700)) / vec2(_1706);\n    int _1732 = int(fa_mesh_fs_params[18].x);\n    int _1736 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1736) + clamp(int(floor(((_1728.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1736 - 1)) * _1732)) + clamp(int(floor(((_1728.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1732 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1812 = fa_cluster_texel(param);\n    return ivec2(int(_1812.x), int(_1812.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6148 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6151 = fwidth(_6148);\n    bool _6154 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6161;\n    if (!_6154)\n    {\n        _6161 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6161 = _6154;\n    }\n    if (_6161)\n    {\n        fa_rt_slope = min(1.5 * _6151, 0.100000001490116119384765625 * _6148);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6176 = fa_cluster_lookup(param);\n    fa_cl_slot = _6176.x;\n    fa_cl_local = _6176.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6412;\n    if (info.x < 0.0)\n    {\n        _6412 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6412 = info.x;\n    }\n    int _6423 = int(_6412);\n    int param = _6423 + (level >> 1);\n    vec4 _6430 = fa_vt_texel(param);\n    vec2 _6435;\n    if ((level & 1) == 0)\n    {\n        _6435 = _6430.xy;\n    }\n    else\n    {\n        _6435 = _6430.zw;\n    }\n    vec2 _6453 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6456 = fract(uv);\n    vec2 _6470 = min(floor((_6456 * _6453) * vec2(0.0078125)), ceil(_6453 * vec2(0.0078125)) - vec2(1.0));\n    int _6486 = (int(_6435.x) + (int(_6470.y) * int(_6435.y))) + int(_6470.x);\n    int param_1 = (_6423 + 8) + (_6486 >> 2);\n    vec4 _6494 = fa_vt_texel(param_1);\n    int _6497 = _6486 & 3;\n    float _6501;\n    if (_6497 == 0)\n    {\n        _6501 = _6494.x;\n    }\n    else\n    {\n        float _6509;\n        if (_6497 == 1)\n        {\n            _6509 = _6494.y;\n        }\n        else\n        {\n            float _6517;\n            if (_6497 == 2)\n            {\n                _6517 = _6494.z;\n            }\n            else\n            {\n                _6517 = _6494.w;\n            }\n            _6509 = _6517;\n        }\n        _6501 = _6509;\n    }\n    float _6531 = max(_6501 - 1.0, 0.0);\n    float _6536 = floor(_6531 * 0.000244140625);\n    float _6541 = _6531 - (_6536 * 4096.0);\n    float _6545 = floor(_6541 * 0.015625);\n    vec2 _6561 = max(floor(info.yz * exp2(-_6536)), vec2(1.0));\n    return vec4((((vec2(_6541 - (_6545 * 64.0), _6545) * 136.0) + vec2(4.0)) + clamp((_6456 * _6561) - (min(floor(_6470 * exp2(float(level) - _6536)), ceil(_6561 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6561 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6614 = dx * info.yz;\n    vec2 _6619 = dy * info.yz;\n    float _6623 = dot(_6614, _6614);\n    float _6627 = dot(_6619, _6619);\n    float _6648 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6657 = clamp((0.5 * log2(max(max(min(_6623, _6627), max(_6623, _6627) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6648);\n    float _6660 = floor(_6657);\n    weight = _6657 - _6660;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6660);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6660 + 1.0, _6648));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6687 = dx * tap.zw;\n    vec2 _6692 = dy * tap.zw;\n    float _6700 = max(length(_6687), length(_6692)) * side;\n    float _6704;\n    if (_6700 > 4.0)\n    {\n        _6704 = 4.0 / _6700;\n    }\n    else\n    {\n        _6704 = 1.0;\n    }\n    return vec4(_6687 * _6704, _6692 * _6704);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6746 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6752 = min(_6746, vec2(128.0) - _6746);\n    vec3 _6766 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6774 = bvec3(min(_6752.x, _6752.y) < 2.0);\n    return vec4(vec3(_6774.x ? vec3(0.0).x : _6766.x, _6774.y ? vec3(0.0).y : _6766.y, _6774.z ? vec3(0.0).z : _6766.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6819 = fa_linear_to_srgb(param);\n        c = _6819;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6827 = fa_srgb_to_linear(param_1);\n            c = _6827;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _531;\n    if (i.front_facing)\n    {\n        _531 = i.world_normal;\n    }\n    else\n    {\n        _531 = -i.world_normal;\n    }\n    vec3 _555 = normalize(i.world_tangent.xyz - (_531 * dot(_531, i.world_tangent.xyz)));\n    vec3 _582 = normalize(((_555 * m.x) + ((cross(_531, _555) * i.world_tangent.w) * m.y)) + (_531 * m.z));\n    vec3 _585;\n    if (i.front_facing)\n    {\n        _585 = _582;\n    }\n    else\n    {\n        _585 = -_582;\n    }\n    return _585;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6964 = dFdx(i.uv);\n    vec2 _6968 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6964;\n        vec2 param_3 = _6968;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6964;\n        vec2 param_9 = _6968;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7008 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6964;\n        vec2 param_13 = _6968;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7019 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7008.xy, _7008.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7019.xy, _7019.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7078 = fa_tex_fix(param_21, param_22);\n    vec4 _12409 = base_t;\n    _12409.x = _7078.x;\n    _12409.y = _7078.y;\n    _12409.z = _7078.z;\n    base_t = _12409;\n    vec4 _7092 = (_12409 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12134 = i.world_normal;\n    vec2 _12157 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7112 = dFdx(i.uv);\n        vec2 _7116 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7112;\n            vec2 param_26 = _7116;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7112;\n            vec2 param_32 = _7116;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7155 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7112;\n            vec2 param_36 = _7116;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7166 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7155.xy, _7155.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7166.xy, _7166.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7225 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7225 * 2.0) - vec3(1.0);\n        bool _7232 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7239;\n        if (_7232)\n        {\n            _7239 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7239 = _7232;\n        }\n        if (_7239)\n        {\n            _12157 = m.xy;\n        }\n        else\n        {\n            vec3 _7248 = m;\n            vec2 _7250 = _7248.xy * fa_mesh_fs_params[6].x;\n            vec3 _12418 = _7248;\n            _12418.x = _7250.x;\n            _12418.y = _7250.y;\n            m = _12418;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12418;\n            _12134 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7264 = dFdx(i.uv);\n    vec2 _7268 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7264;\n        vec2 param_51 = _7268;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7264;\n        vec2 param_57 = _7268;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7307 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7264;\n        vec2 param_61 = _7268;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7318 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7307.xy, _7307.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7318.xy, _7318.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7376 = fa_tex_fix(param_69, param_70);\n    vec4 _12422 = mrt;\n    _12422.x = _7376.x;\n    _12422.y = _7376.y;\n    _12422.z = _7376.z;\n    mrt = _12422;\n    vec2 _7400 = dFdx(i.uv);\n    vec2 _7404 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7400;\n        vec2 param_74 = _7404;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7400;\n        vec2 param_80 = _7404;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7443 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7400;\n        vec2 param_84 = _7404;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7454 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7443.xy, _7443.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7454.xy, _7454.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7513 = fa_tex_fix(param_92, param_93);\n    vec2 _7525 = dFdx(i.uv);\n    vec2 _7529 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7525;\n        vec2 param_97 = _7529;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7525;\n        vec2 param_103 = _7529;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7568 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7525;\n        vec2 param_107 = _7529;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7579 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7568.xy, _7568.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7579.xy, _7579.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7649 = fa_tex_fix(param_115, param_116);\n    float _12139 = fa_mesh_fs_params[20].x;\n    float _12140 = fa_mesh_fs_params[20].y;\n    float _12143 = fa_mesh_fs_params[20].z;\n    float _12142 = fa_mesh_fs_params[21].w;\n    float _12145 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12139 *= _7513.y;\n            _12140 *= _7513.z;\n            _12142 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12143 *= mrt.x;\n            _12145 *= mrt.w;\n        }\n    }\n    return Surface(_7092.xyz, _7092.w, _12134, clamp(fa_mesh_fs_params[5].x * _7376.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7376.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7513.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7649), _12139, _12140, fa_mesh_fs_params[21].xyz, _12142, _12143, fa_mesh_fs_params[20].w, _12145, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12157);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10521 = fa_light_texel(param);\n    vec2 _10526;\n    if ((level & 1) == 0)\n    {\n        _10526 = _10521.xy;\n    }\n    else\n    {\n        _10526 = _10521.zw;\n    }\n    vec2 _10544 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10558 = min(floor((uv * _10544) * vec2(0.0078125)), ceil(_10544 * vec2(0.0078125)) - vec2(1.0));\n    int _10574 = (int(_10526.x) + (int(_10558.y) * int(_10526.y))) + int(_10558.x);\n    int param_1 = (base_levels + 8) + (_10574 >> 2);\n    vec4 _10582 = fa_light_texel(param_1);\n    int _10585 = _10574 & 3;\n    float _10589;\n    if (_10585 == 0)\n    {\n        _10589 = _10582.x;\n    }\n    else\n    {\n        float _10597;\n        if (_10585 == 1)\n        {\n            _10597 = _10582.y;\n        }\n        else\n        {\n            float _10605;\n            if (_10585 == 2)\n            {\n                _10605 = _10582.z;\n            }\n            else\n            {\n                _10605 = _10582.w;\n            }\n            _10597 = _10605;\n        }\n        _10589 = _10597;\n    }\n    float _10619 = max(_10589 - 1.0, 0.0);\n    float _10623 = floor(_10619 * 0.000244140625);\n    float _10628 = _10619 - (_10623 * 4096.0);\n    float _10632 = floor(_10628 * 0.015625);\n    vec2 _10648 = max(floor(g0.yz * exp2(-_10623)), vec2(1.0));\n    return vec4(((vec2(_10628 - (_10632 * 64.0), _10632) * 136.0) + vec2(4.0)) + clamp((uv * _10648) - (min(floor(_10558 * exp2(float(level) - _10623)), ceil(_10648 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10648);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10695 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10695 - 1;\n    vec4 _10700 = fa_light_texel(param);\n    int param_1 = _10695;\n    vec4 _10705 = fa_light_texel(param_1);\n    int param_2 = _10695 + 1;\n    vec4 _10710 = fa_light_texel(param_2);\n    int param_3 = _10695 + 2;\n    vec4 _10715 = fa_light_texel(param_3);\n    int param_4 = _10695 + 3;\n    vec4 _10720 = fa_light_texel(param_4);\n    int param_5 = _10695 + 4;\n    vec4 _10725 = fa_light_texel(param_5);\n    vec4 _10731 = vec4(world, 1.0);\n    float _10738 = dot(_10705, _10731);\n    vec3 _10745 = dFdx(world);\n    vec3 _10748 = dFdy(world);\n    vec2 _10753 = _10720.xy;\n    vec2 _10756 = (vec3(dot(_10700, _10731), _10738, dot(_10710, _10731)).xz * _10753) + vec2(0.5);\n    bool _10760 = any(lessThan(_10756, vec2(0.0)));\n    bool _10767;\n    if (!_10760)\n    {\n        _10767 = any(greaterThan(_10756, vec2(1.0)));\n    }\n    else\n    {\n        _10767 = _10760;\n    }\n    if (_10767)\n    {\n        return;\n    }\n    vec3 _10773 = _10700.xyz;\n    vec3 _10777 = _10710.xyz;\n    vec2 _10785 = _10715.yz;\n    vec2 _10786 = (vec2(dot(_10773, _10745), dot(_10777, _10745)) * _10753) * _10785;\n    vec2 _10802 = (vec2(dot(_10773, _10748), dot(_10777, _10748)) * _10753) * _10785;\n    float _10806 = dot(_10786, _10786);\n    float _10810 = dot(_10802, _10802);\n    vec4 param_6 = _10715;\n    int param_7 = int(_10715.x + 0.5);\n    vec2 param_8 = _10756;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10806, _10810), max(_10806, _10810) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10720.z - 1.0));\n    vec4 _10843 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10848 = _10843.xy - vec2(0.5);\n    vec2 _10851 = floor(_10848);\n    ivec2 _10852 = ivec2(_10851);\n    vec2 _10863 = _10848 - _10851;\n    vec4 _10870 = texelFetch(fa_emissive_tex_fa_smp, _10852, 0);\n    vec4 _10878 = texelFetch(fa_emissive_tex_fa_smp, _10852 + ivec2(1, 0), 0);\n    vec4 _10886 = texelFetch(fa_emissive_tex_fa_smp, _10852 + ivec2(0, 1), 0);\n    vec4 _10894 = texelFetch(fa_emissive_tex_fa_smp, _10852 + ivec2(1), 0);\n    ivec2 _10901 = _10852 + ivec2(int(_10715.w + 0.5), 0);\n    vec4 _10903 = texelFetch(fa_emissive_tex_fa_smp, _10901, 0);\n    vec4 _10913 = texelFetch(fa_emissive_tex_fa_smp, _10901 + ivec2(1, 0), 0);\n    vec4 _10923 = texelFetch(fa_emissive_tex_fa_smp, _10901 + ivec2(0, 1), 0);\n    vec4 _10933 = texelFetch(fa_emissive_tex_fa_smp, _10901 + ivec2(1), 0);\n    float _10944 = ((_10870.w * 65280.0) + (_10903.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10953 = ((_10878.w * 65280.0) + (_10913.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10962 = ((_10886.w * 65280.0) + (_10923.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10971 = ((_10894.w * 65280.0) + (_10933.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10978 = _10863.x;\n    float _10986 = _10863.y;\n    float _10989 = _10725.y;\n    float _11004 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10738 - (_10725.x + (mix(mix(_10944, _10953, _10978), mix(_10962, _10971, _10978), _10986) * _10989))) * _10725.z);\n    if (_11004 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11015 = vec4(_10978);\n    vec4 _11025 = vec4(_10986);\n    vec4 _11026 = mix(mix(_10870, _10878, _11015), mix(_10886, _10894, _11015), _11025);\n    vec4 _11043 = mix(mix(_10903, _10913, _11015), mix(_10923, _10933, _11015), _11025);\n    vec2 _11053 = vec2(1.0) / max(_10753 * _10843.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11091 = (_11043.xy * 2.0) - vec2(1.0);\n    vec3 _11111 = (normalize(vec3(-((mix(_10953 - _10944, _10971 - _10962, _10986) * _10989) / _11053.x), 1.0, -((mix(_10962 - _10944, _10971 - _10953, _10978) * _10989) / _11053.y))) * sqrt(max(1.0 - dot(_11091, _11091), 0.0))) + vec3(_11091.x, 0.0, _11091.y);\n    vec3 _11136;\n    if (_10720.w > 0.5)\n    {\n        vec3 param_10 = _11026.xyz;\n        float param_11 = 1.0;\n        vec3 _11143 = fa_tex_fix(param_10, param_11);\n        _11136 = _11143;\n    }\n    else\n    {\n        _11136 = _11026.xyz;\n    }\n    vec3 _11149 = vec3(_11004);\n    s.albedo = mix(s.albedo, _11136, _11149);\n    s.normal = normalize(mix(s.normal, normalize(((_10773 * _11111.x) + (_10705.xyz * _11111.y)) + (_10777 * _11111.z)), _11149));\n    s.roughness = mix(s.roughness, _11043.z, _11004);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1892 = rect.zw - rect.xy;\n    vec2 _1896 = _1892 * atlas;\n    vec2 _1900 = ddx * _1896;\n    vec2 _1904 = ddy * _1896;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1892), clamp(0.5 * log2(max(max(dot(_1900, _1900), dot(_1904, _1904)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1937 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    if (_1944)\n    {\n        return;\n    }\n    vec3 _1950 = dFdx(world_pos);\n    vec3 _1953 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1957 = fa_cluster_texel(param);\n    int _1961 = int(_1957.w);\n    if (_1961 < 1)\n    {\n        return;\n    }\n    int _1971 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1971;\n    vec4 _1975 = fa_light_texel(param_1);\n    vec2 _1978 = _1975.yz;\n    int _1982 = int(_1975.w);\n    int param_2 = _1971 + 1;\n    vec4 _1987 = fa_light_texel(param_2);\n    float _1988 = _1987.x;\n    int _1994 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1998 = int(_1957.z);\n    vec3 _2263;\n    for (int k = 0; k < _1961; k++)\n    {\n        int _2011 = _1998 + k;\n        int param_3 = _1982 + (_2011 >> 2);\n        int _2028 = (_1971 + 2) + (int(fa_light_texel(param_3)[_2011 & 3]) * 7);\n        int param_4 = _2028 + 6;\n        vec4 _2033 = fa_light_texel(param_4);\n        if (((int(_2033.w + 0.5) >> _1994) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2028;\n        vec4 _2048 = fa_light_texel(param_5);\n        int param_6 = _2028 + 1;\n        vec4 _2053 = fa_light_texel(param_6);\n        int param_7 = _2028 + 2;\n        vec4 _2058 = fa_light_texel(param_7);\n        vec3 _2061 = _2048.xyz;\n        float _2066 = dot(_2061, world_pos) + _2048.w;\n        vec3 _2068 = _2053.xyz;\n        float _2073 = dot(_2068, world_pos) + _2053.w;\n        vec3 _2075 = _2058.xyz;\n        float _2080 = dot(_2075, world_pos) + _2058.w;\n        bool _2085 = abs(_2066) > 0.5;\n        bool _2093;\n        if (!_2085)\n        {\n            _2093 = abs(_2073) > 0.5;\n        }\n        else\n        {\n            _2093 = _2085;\n        }\n        bool _2101;\n        if (!_2093)\n        {\n            _2101 = abs(_2080) > 0.5;\n        }\n        else\n        {\n            _2101 = _2093;\n        }\n        if (_2101)\n        {\n            continue;\n        }\n        float _2116 = clamp(dot(geo_normal, normalize(_2075)) * _2033.z, 0.0, 1.0);\n        if (_2116 <= 0.0)\n        {\n            continue;\n        }\n        float _2136 = (clamp((0.5 - abs(_2080)) * 10.0, 0.0, 1.0) * _2116) * _2033.x;\n        vec2 _2144 = vec2(_2066 + 0.5, 0.5 - _2073);\n        vec2 _2154 = vec2(dot(_2061, _1950), dot(_2068, _1950));\n        vec2 _2164 = vec2(dot(_2061, _1953), dot(_2068, _1953));\n        int param_8 = _2028 + 5;\n        vec4 _2169 = fa_light_texel(param_8);\n        int param_9 = _2028 + 3;\n        vec4 _2174 = fa_light_texel(param_9);\n        int param_10 = _2028 + 4;\n        vec4 _2179 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2169.xyz;\n        bool _2189 = _2174.z > _2174.x;\n        if (_2189)\n        {\n            vec4 param_11 = _2174;\n            vec2 param_12 = _2144;\n            vec2 param_13 = _1978;\n            vec2 param_14 = _2154;\n            vec2 param_15 = _2164;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1988 > 0.5) && (_1988 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2215 = fa_dc_to_linear(param_16);\n                vec4 _12235 = tx;\n                _12235.x = _2215.x;\n                _12235.y = _2215.y;\n                _12235.z = _2215.z;\n                tx = _12235;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2136 * tex_a) * _2169.w, 0.0, 1.0)));\n        if (_2179.z > _2179.x)\n        {\n            vec4 param_17 = _2179;\n            vec2 param_18 = _2144;\n            vec2 param_19 = _1978;\n            vec2 param_20 = _2154;\n            vec2 param_21 = _2164;\n            vec4 _2259 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1988 > 1.5)\n            {\n                vec3 param_22 = _2259.xyz;\n                vec3 _2269 = fa_dc_to_srgb(param_22);\n                _2263 = _2269;\n            }\n            else\n            {\n                _2263 = _2259.xyz;\n            }\n            vec3 _2278 = (_2263 * 2.0) - vec3(1.0);\n            vec2 _2283 = _2278.xy * _2033.y;\n            vec3 _2305 = (normalize(_2061) * _2283.x) + (normalize(_2068) * _2283.y);\n            vec3 _2308 = normalize(normal);\n            normal = normalize(mix(_2308, normalize((_2308 * max(_2278.z, 0.0500000007450580596923828125)) + (_2305 - (_2308 * dot(_2308, _2305)))), vec3(clamp(_2136 * (_2189 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7984 = ix < org.x;\n    bool _7993;\n    if (!_7984)\n    {\n        _7993 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7993 = _7984;\n    }\n    bool _8001;\n    if (!_7993)\n    {\n        _8001 = iz < org.y;\n    }\n    else\n    {\n        _8001 = _7993;\n    }\n    bool _8010;\n    if (!_8001)\n    {\n        _8010 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8010 = _8001;\n    }\n    if (_8010)\n    {\n        return 0.0;\n    }\n    int _8020 = ((ix & 31) * 32) + (iz & 31);\n    int _8025 = base + (_8020 >> 2);\n    vec4 _8036 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8025 & 1023, _8025 >> 10), 0);\n    int _8039 = _8020 & 3;\n    float _8043;\n    if (_8039 == 0)\n    {\n        _8043 = _8036.x;\n    }\n    else\n    {\n        float _8051;\n        if (_8039 == 1)\n        {\n            _8051 = _8036.y;\n        }\n        else\n        {\n            float _8059;\n            if (_8039 == 2)\n            {\n                _8059 = _8036.z;\n            }\n            else\n            {\n                _8059 = _8036.w;\n            }\n            _8051 = _8059;\n        }\n        _8043 = _8051;\n    }\n    return float(y < (_8043 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8089 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8094 = _8089.xz - vec2(0.5);\n    vec2 _8097 = floor(_8094);\n    vec2 _8101 = _8094 - _8097;\n    int _8105 = int(_8097.x);\n    int _8109 = int(_8097.y);\n    int _8113 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8121 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8105;\n    int param_1 = _8109;\n    float _8129 = _8089.y;\n    float param_2 = _8129;\n    int param_3 = _8113;\n    ivec2 param_4 = _8121;\n    int _8137 = _8105 + 1;\n    int param_5 = _8137;\n    int param_6 = _8109;\n    float param_7 = _8129;\n    int param_8 = _8113;\n    ivec2 param_9 = _8121;\n    int _8151 = _8109 + 1;\n    int param_10 = _8105;\n    int param_11 = _8151;\n    float param_12 = _8129;\n    int param_13 = _8113;\n    ivec2 param_14 = _8121;\n    int param_15 = _8137;\n    int param_16 = _8151;\n    float param_17 = _8129;\n    int param_18 = _8113;\n    ivec2 param_19 = _8121;\n    float _8181 = _8101.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8181), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8181), _8101.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7771 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7781 = _7771 + vec3(dot(_7771, _7771.yzx + vec3(33.3300018310546875)));\n    return fract((_7781.x + _7781.y) * _7781.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7795 = floor(p);\n    vec2 _7798 = fract(p);\n    vec2 _7806 = (_7798 * _7798) * (vec2(3.0) - (_7798 * 2.0));\n    vec2 _7811 = mod(_7795, vec2(period));\n    vec2 _7818 = mod(_7795 + vec2(1.0), vec2(period));\n    vec2 param = _7811;\n    vec2 param_1 = vec2(_7818.x, _7811.y);\n    float _7830 = _7806.x;\n    vec2 param_2 = vec2(_7811.x, _7818.y);\n    vec2 param_3 = _7818;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7830), mix(fa_hash21(param_2), fa_hash21(param_3), _7830), _7806.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7873 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7873 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7881 = xz * 3.0;\n    vec2 _7887 = mod(floor(_7881), vec2(3840.0));\n    vec2 param = _7887 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7905 = fract(_7881) - vec2(0.5);\n    vec2 param_1 = _7887 + vec2(3.0);\n    vec2 param_2 = _7887 + vec2(29.0);\n    vec2 _7923 = _7905 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7887 + vec2(17.0);\n    float _7935 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7938 = length(_7923);\n    float _7943 = _7938 - (_7935 * 0.3499999940395355224609375);\n    return (_7923 / vec2(max(_7938, 9.9999997473787516355514526367188e-05))) * ((sin(_7943 * 70.0) * (((1.0 - _7935) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7943)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7905.x), abs(_7905.y))))) * _7873);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8197 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8197;\n    float _8201 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8201;\n    float _8205 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8205;\n    if (((_8197 <= 0.0) && (_8201 <= 0.0)) && (_8205 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8223 = 1.0 - fa_shelter(param);\n    float _8225 = wet;\n    float _8226 = _8225 * _8223;\n    wet = _8226;\n    float _8228 = snow;\n    float _8229 = _8228 * _8223;\n    snow = _8229;\n    float _8231 = pud;\n    float _8232 = _8231 * _8223;\n    pud = _8232;\n    if (((_8226 <= 0.0) && (_8229 <= 0.0)) && (_8232 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8247 = s.normal;\n    float _8251 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8247).y);\n    float _8254 = s.metallic;\n    float _8256 = 1.0 - clamp(_8254, 0.0, 1.0);\n    float _8260 = 1.0 - _8251;\n    float _8261 = wet * _8260;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8261) * _8256));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8261);\n    float _8284 = (0.300000011920928955078125 * _8261) * _8256;\n    if (_8284 > s.clearcoat)\n    {\n        s.clearcoat = _8284;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8297;\n    if (pud > 0.0)\n    {\n        _8297 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8297 = 0.0;\n    }\n    if (_8297 > 0.0)\n    {\n        vec2 _8315 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8315 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8315 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8349 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8297) * _8260;\n        if (_8349 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8349));\n            float _8364 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8364 > 0.0)\n            {\n                vec2 param_5 = _8315;\n                float param_6 = _8364;\n                float param_7 = fa_footprint;\n                vec2 _8376 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8376.x, 0.0, _8376.y) * _8349);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8349));\n            s.metallic *= (1.0 - _8349);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8349);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8349);\n            s.clearcoat = max(s.clearcoat, _8349);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8251 * 0.949999988079071044921875));\n    s.metallic *= _8260;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8251);\n    s.clearcoat *= _8260;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9084 = float(3 << rootLevel);\n    float span = _9084;\n    vec3 _9090 = floor(rel / vec3(_9084));\n    bool _9093 = any(lessThan(_9090, vec3(0.0)));\n    bool _9101;\n    if (!_9093)\n    {\n        _9101 = any(greaterThanEqual(_9090, dims));\n    }\n    else\n    {\n        _9101 = _9093;\n    }\n    if (_9101)\n    {\n        return 0;\n    }\n    int _9121 = int((_9090.x + (dims.x * (_9090.y + (dims.y * _9090.z)))) + 0.5);\n    int param = base + (_9121 / 4);\n    int code = int(fa_light_texel(param)[_9121 & 3]);\n    vec3 org = _9090 * span;\n    int _9139 = rootLevel + 2;\n    for (int k = 0; (k < _9139) && (code > 0); k++)\n    {\n        float _9152 = span;\n        float _9153 = _9152 * 0.5;\n        span = _9153;\n        vec3 _9155 = org;\n        vec3 _9160 = step(_9155 + vec3(_9153), rel);\n        org = _9155 + (_9160 * _9153);\n        int _9178 = int(((_9160.x + (2.0 * _9160.y)) + (4.0 * _9160.z)) + 0.5);\n        int param_1 = (base + code) + (_9178 / 4);\n        code = int(fa_light_texel(param_1)[_9178 & 3]);\n    }\n    int _9195;\n    if (code < 0)\n    {\n        _9195 = -code;\n    }\n    else\n    {\n        _9195 = 0;\n    }\n    return _9195;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5568 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5571 = _5568.x;\n    float _5573 = _5568.z;\n    vec2 e = vec2(_5571, _5573);\n    if (_5568.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5573)) * ((_5571 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5571)) * ((_5573 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9210 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9218 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9226 = fa_light_texel(param_2);\n    float _9230 = max(_9210.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9238 = (fa_world_pos - _9210.xyz) / vec3(_9230);\n    int _9245 = region + int(_9226.x + 0.5);\n    int param_3 = _9245;\n    vec3 param_4 = _9238;\n    vec3 param_5 = _9218.xyz;\n    int param_6 = int(_9218.w + 0.5);\n    int _9259 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9259 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9273 = _9238 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9277 = _9245 + _9259;\n    int param_7 = _9277;\n    vec4 _9279 = fa_light_texel(param_7);\n    bool _9283 = _9279.x < 0.0;\n    int _9286;\n    if (_9283)\n    {\n        _9286 = min(int(_9279.y + 0.5), 8);\n    }\n    else\n    {\n        _9286 = 1;\n    }\n    float _9300 = 0.3257350027561187744140625 * n.y;\n    float _9304 = 0.3257350027561187744140625 * n.z;\n    float _9308 = 0.3257350027561187744140625 * n.x;\n    float _9315 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9322 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9331 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9338 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9351 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9361 = 8 + int(_9226.w);\n    int _9373;\n    float _9529;\n    float _9542;\n    float _9556;\n    for (int i = 0; i < _9286; i++)\n    {\n        if (_9283)\n        {\n            int param_8 = (_9277 + 1) + (i / 4);\n            _9373 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9373 = _9259;\n        }\n        vec4 brick = _9279;\n        if (_9283)\n        {\n            int param_9 = _9245 + _9373;\n            brick = fa_light_texel(param_9);\n        }\n        int _9406 = int(brick.x + 0.5);\n        int _9409 = _9406 & 15;\n        float _9413 = float(1 << _9409);\n        bool _9416 = !_9283;\n        bool _9422;\n        if (_9416)\n        {\n            _9422 = (_9406 & 16) != 0;\n        }\n        else\n        {\n            _9422 = _9416;\n        }\n        bool _9426 = (_9406 & 32) != 0;\n        vec3 spot = _9238;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9283)\n        {\n            vec3 _9435 = spot;\n            vec3 _9444 = clamp(_9435, brick.yzw, brick.yzw + vec3(3.0 * _9413));\n            float _9451 = 1.0 - (length(_9435 - _9444) / _9413);\n            within = _9451;\n            spot = _9444;\n            if (!(_9451 > 0.0))\n            {\n                continue;\n            }\n            float _9461 = 1.0 - within;\n            pull = within / max(_9461 * _9461, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9230 * _9413;\n            info.x = float(_9409);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9488 = (spot - brick.yzw) / vec3(_9413);\n        vec3 _9491 = floor(_9488);\n        vec3 _9492 = clamp(_9491, vec3(0.0), vec3(2.0));\n        vec3 _9497 = clamp(_9488 - _9492, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9361; k++)\n        {\n            float _9515 = float(k & 1);\n            float _9519 = float((k >> 1) & 1);\n            float _9523 = float((k >> 2) & 1);\n            if (_9515 > 0.5)\n            {\n                _9529 = _9497.x;\n            }\n            else\n            {\n                _9529 = 1.0 - _9497.x;\n            }\n            if (_9519 > 0.5)\n            {\n                _9542 = _9497.y;\n            }\n            else\n            {\n                _9542 = 1.0 - _9497.y;\n            }\n            if (_9523 > 0.5)\n            {\n                _9556 = _9497.z;\n            }\n            else\n            {\n                _9556 = 1.0 - _9497.z;\n            }\n            float w = (_9529 * _9542) * _9556;\n            vec3 _9570 = _9492 + vec3(_9515, _9519, _9523);\n            int _9583 = int(((_9570.x + (4.0 * _9570.y)) + (16.0 * _9570.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9245 + _9373) + 1) + (_9583 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9603 = int(blocks[_9583 & 3]);\n            if (_9603 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9603 < 0))\n            {\n                continue;\n            }\n            vec2 _9630 = vec2(float(_9603 % 102) * 10.0, 1024.0 + (float(_9603 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9426)\n            {\n                vec2 param_11 = _9630 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9653 = ((_9273 - (brick.yzw + (_9570 * _9413))) * _9230) - moved;\n            float _9656 = length(_9653);\n            if (_9656 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9665 = _9653 / vec3(_9656);\n                float _9672 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9665, n)) * 0.5);\n                w *= (_9672 * _9672);\n                if (!_9422)\n                {\n                    vec3 param_12 = _9665;\n                    vec2 param_13 = (_9630 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9693 = fa_gi_fetch(param_13);\n                    float _9700 = min(_9656 / _9226.y, 1.0);\n                    float _9703 = _9693.x;\n                    if (_9700 > _9703)\n                    {\n                        float _9716 = max(_9693.y - (_9703 * _9703), 0.0);\n                        float _9721 = _9700 - _9703;\n                        float _9730 = _9716 / max(_9716 + (_9721 * _9721), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9730 * _9730) * _9730);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9630 + vec2(0.5, 10.5);\n            vec4 _9750 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9630 + vec2(1.5, 10.5);\n            vec4 _9755 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9630 + vec2(2.5, 10.5);\n            vec4 _9760 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9630 + vec2(3.5, 10.5);\n            vec4 _9765 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9630 + vec2(4.5, 10.5);\n            vec4 _9770 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9630 + vec2(5.5, 10.5);\n            vec4 _9775 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9630 + vec2(6.5, 10.5);\n            here += ((((((((((_9750.xyz * 0.2820948064327239990234375) + (vec3(_9750.w, _9755.xy) * _9300)) + (vec3(_9755.zw, _9760.x) * _9304)) + (_9760.yzw * _9308)) + (_9765.xyz * _9315)) + (vec3(_9765.w, _9770.xy) * _9322)) + (vec3(_9770.zw, _9775.x) * _9331)) + (_9775.yzw * _9338)) + (fa_gi_fetch(param_20).xyz * _9351)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9866 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9866 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9866 / total));\n        weights += _9866;\n        if (_9416 || (_9866 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9491, vec3(1.0)), 2.0);\n        }\n        if (_9283 && (_9866 > strongest))\n        {\n            strongest = _9866;\n            spacing = _9230 * _9413;\n            info.x = float(_9409);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9226.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9940 = !moving;\n    bool _9947;\n    if (_9940)\n    {\n        _9947 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9947 = _9940;\n    }\n    if (_9947)\n    {\n        return;\n    }\n    vec4 _9952 = slot;\n    float _9954 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9952;\n    spacing = _9954;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9963 = left * layer.w;\n    bool _9966 = !(left > 0.001000000047497451305389404296875);\n    bool _9973;\n    if (!_9966)\n    {\n        _9973 = !(_9963 > 0.0);\n    }\n    else\n    {\n        _9973 = _9966;\n    }\n    if (_9973)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9963);\n    left -= _9963;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9991 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9996 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9996) && (i < 8); i++)\n    {\n        int param = _9991;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10039 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10039;\n        if (!(_10039.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9996 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5548 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5548;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5664 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5669 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5664 > 0.0005000000237487256526947021484375)\n    {\n        if (_5669)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5664;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5664;\n        }\n    }\n    bool _5720 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5720)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5751 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5751)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5669 || _5720) || _5751)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8465 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8470 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8475 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8480 = fa_light_texel(param_3);\n    bool _8483 = _8480.z < 0.5;\n    bool _8491;\n    if (!_8483)\n    {\n        _8491 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8491 = _8483;\n    }\n    if (_8491)\n    {\n        return vec3(0.0);\n    }\n    float _8498 = max(_8465.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8501 = _8470.xyz;\n    vec3 _8505 = _8465.xyz;\n    vec3 _8509 = (fa_world_pos - _8505) / vec3(_8498);\n    vec3 _8518 = min(_8509 + vec3(0.5), (_8501 - vec3(0.5)) - _8509);\n    float _8527 = min(_8518.x, min(_8518.y, _8518.z));\n    if (!(_8527 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8542 = _8501 - vec3(1.0);\n    vec3 _8543 = clamp(_8509, vec3(0.0), _8542);\n    vec3 _8551 = min(floor(_8543), max(_8501 - vec3(2.0), vec3(0.0)));\n    vec3 _8555 = _8543 - _8551;\n    vec3 _8567 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8498));\n    int _8572 = int(_8475.y + 0.5);\n    float _8577 = 0.3257350027561187744140625 * n.y;\n    float _8581 = 0.3257350027561187744140625 * n.z;\n    float _8585 = 0.3257350027561187744140625 * n.x;\n    float _8592 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8599 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8608 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8615 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8628 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8635 = 8 + int(_8480.w);\n    float _8662;\n    float _8675;\n    float _8689;\n    for (int k = 0; k < _8635; k++)\n    {\n        float _8648 = float(k & 1);\n        float _8652 = float((k >> 1) & 1);\n        float _8656 = float((k >> 2) & 1);\n        if (_8648 > 0.5)\n        {\n            _8662 = _8555.x;\n        }\n        else\n        {\n            _8662 = 1.0 - _8555.x;\n        }\n        if (_8652 > 0.5)\n        {\n            _8675 = _8555.y;\n        }\n        else\n        {\n            _8675 = 1.0 - _8555.y;\n        }\n        if (_8656 > 0.5)\n        {\n            _8689 = _8555.z;\n        }\n        else\n        {\n            _8689 = 1.0 - _8555.z;\n        }\n        float _8699 = (_8662 * _8675) * _8689;\n        if (!(_8699 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8712 = min(_8551 + vec3(_8648, _8652, _8656), _8542);\n        int _8732 = int(((_8475.x + _8712.x) + (_8470.x * (_8712.y + (_8470.y * _8712.z)))) + 0.5);\n        vec2 _8746 = vec2(float(_8732 % _8572) * 10.0, 1024.0 + (float(_8732 / _8572) * 11.0));\n        vec2 param_4 = _8746 + vec2(9.5, 10.5);\n        vec4 _8754 = fa_gi_fetch(param_4);\n        bool _8757 = _8754.y < 0.5;\n        bool _8766;\n        if (!_8757)\n        {\n            _8766 = _8754.x > _8480.y;\n        }\n        else\n        {\n            _8766 = _8757;\n        }\n        if (_8766)\n        {\n            continue;\n        }\n        vec3 _8778 = _8567 - (_8505 + (_8712 * _8498));\n        float _8781 = length(_8778);\n        vec3 _8787 = _8778 / vec3(max(_8781, 9.9999997473787516355514526367188e-05));\n        float _8797 = max(9.9999997473787516355514526367188e-05, (dot(-_8787, n) + 1.0) * 0.5);\n        float w = _8699 * (_8797 * _8797);\n        vec3 param_5 = _8787;\n        vec2 param_6 = (_8746 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8817 = fa_gi_fetch(param_6);\n        float _8824 = _8781 / max(_8475.z, 9.9999997473787516355514526367188e-05);\n        float _8827 = _8817.x;\n        if (_8824 > _8827)\n        {\n            float _8840 = max(_8817.y - (_8827 * _8827), 0.0);\n            float _8845 = _8824 - _8827;\n            float _8854 = _8840 / max(_8840 + (_8845 * _8845), 9.9999999600419720025001879548654e-13);\n            w *= ((_8854 * _8854) * _8854);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8746 + vec2(0.5, 10.5);\n        vec2 param_8 = _8746 + vec2(1.5, 10.5);\n        vec2 param_9 = _8746 + vec2(2.5, 10.5);\n        vec2 param_10 = _8746 + vec2(3.5, 10.5);\n        vec2 param_11 = _8746 + vec2(4.5, 10.5);\n        vec2 param_12 = _8746 + vec2(5.5, 10.5);\n        vec2 param_13 = _8746 + vec2(6.5, 10.5);\n        vec2 param_14 = _8746 + vec2(7.5, 10.5);\n        vec2 param_15 = _8746 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8577)) + (fa_gi_fetch(param_9).xyz * _8581)) + (fa_gi_fetch(param_10).xyz * _8585)) + (fa_gi_fetch(param_11).xyz * _8592)) + (fa_gi_fetch(param_12).xyz * _8599)) + (fa_gi_fetch(param_13).xyz * _8608)) + (fa_gi_fetch(param_14).xyz * _8615)) + (fa_gi_fetch(param_15).xyz * _8628)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8527 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8981;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8981 = _8480.x;\n    }\n    else\n    {\n        _8981 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8475.w * _8981);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9001 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9009;\n    if (_9001)\n    {\n        _9009 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9009 = _9001;\n    }\n    vec4 _9010;\n    if (_9009)\n    {\n        _9010 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9010 = fa_mesh_fs_params[0];\n    }\n    vec3 _9022 = normalize(_9010.xyz - fa_world_pos);\n    int _9027 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9032 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9032) && (k < 8); k++)\n    {\n        int param = _9027 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9022;\n        vec3 _9057 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9062 = param_3 * left;\n        acc += (_9057 * _9062);\n        left -= _9062;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10340 = 1.0 - fa_pv_cover;\n    float left = _10340;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10340 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10355 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10355;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10396 = vec4(fa_world_pos, 1.0);\n        vec2 _10415 = vec2(dot(fa_mesh_fs_params[26], _10396), dot(fa_mesh_fs_params[27], _10396)) / vec2(max(dot(fa_mesh_fs_params[28], _10396), 9.9999997473787516355514526367188e-05));\n        float _10424;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10424 = (_10415.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10424 = 0.5 - (_10415.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10415.x * 0.5) + 0.5, _10424) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6078;\n    if (fa_lm.z > 0.5)\n    {\n        _6078 = 0.0;\n    }\n    else\n    {\n        _6078 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6094 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6078 >= 1.0) && (!_6094))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6109 = fa_light_texel(param_1);\n    bool _6124;\n    if (_6094)\n    {\n        _6124 = (int(_6109.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6124 = _6094;\n    }\n    if (_6124)\n    {\n        return 0.0;\n    }\n    bool _6129 = _6078 < 1.0;\n    bool _6135;\n    if (_6129)\n    {\n        _6135 = _6109.w > 0.5;\n    }\n    else\n    {\n        _6135 = _6129;\n    }\n    return _6135 ? _6078 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _891 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _904 = (c - (ru * hx)) - p;\n        vec3 _910 = ru * (2.0 * hx);\n        float _916 = max(dot(_910, _910), 9.9999999392252902907785028219223e-09);\n        float _920 = dot(_904, _910);\n        float t = clamp((-_920) / _916, 0.0, 1.0);\n        if (_891)\n        {\n            float _935 = dot(r, _910);\n            float _941 = _916 - (_935 * _935);\n            if (abs(_941) > (9.9999997473787516355514526367188e-06 * _916))\n            {\n                t = clamp(((dot(r, _904) * _935) - _920) / _941, 0.0, 1.0);\n            }\n        }\n        return (p + _904) + (_910 * t);\n    }\n    vec3 q = p;\n    float _973 = dot(r, axis);\n    bool _981;\n    if (_891)\n    {\n        _981 = abs(_973) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _981 = _891;\n    }\n    if (_981)\n    {\n        float _991 = dot(c - p, axis) / _973;\n        if (_991 > 0.0)\n        {\n            q = p + (r * _991);\n        }\n    }\n    vec3 _1004 = q - c;\n    vec2 xy = vec2(dot(_1004, ru), dot(_1004, uu));\n    if (shape > 0.5)\n    {\n        float _1019 = length(xy);\n        if (_1019 > hx)\n        {\n            xy *= (hx / _1019);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _597 = abs(d);\n    float _599 = _597.x;\n    float _601 = _597.y;\n    bool _602 = _599 >= _601;\n    bool _610;\n    if (_602)\n    {\n        _610 = _599 >= _597.z;\n    }\n    else\n    {\n        _610 = _602;\n    }\n    int _611;\n    if (_610)\n    {\n        _611 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _624;\n        if (_601 >= _597.z)\n        {\n            _624 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _624 = (d.z > 0.0) ? 4 : 5;\n        }\n        _611 = _624;\n    }\n    return _611;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _810 = dot(d, right);\n    float _814 = dot(d, up);\n    float _825;\n    if (((_810 * _810) + (_814 * _814)) > 1.0000000133514319600180897396058e-10)\n    {\n        _825 = atan(_814, _810) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _825 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_825 - floor(_825)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1057 = fa_light_base(param);\n    bool _1061 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1057;\n    vec4 _1065 = fa_light_texel(param_1);\n    int param_2 = _1057 + 1;\n    vec4 _1070 = fa_light_texel(param_2);\n    float _1073 = _1070.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1083 = _1061 && (_1073 > 2.5);\n    fa_light_is_area = _1083;\n    bool _1085 = _1073 < 0.5;\n    vec3 l;\n    if (_1085)\n    {\n        l = normalize(_1065.xyz);\n        if (_1061)\n        {\n            int param_3 = _1057 + 6;\n            vec4 _1099 = fa_light_texel(param_3);\n            if (_1099.z > 0.5)\n            {\n                int param_4 = _1057 + 4;\n                vec4 _1109 = fa_light_texel(param_4);\n                int param_5 = _1057 + 5;\n                vec4 _1114 = fa_light_texel(param_5);\n                vec2 param_6 = _1099.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1109.xyz) * _1109.w, (-dot(world_pos, _1114.xyz)) * _1114.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1144 = _1065.xyz;\n        vec3 _1146 = _1144 - world_pos;\n        vec3 to_light = _1146;\n        float _1149 = length(_1146);\n        float reach = _1149;\n        bool front = true;\n        if (_1083)\n        {\n            int param_8 = _1057 + 7;\n            reach = max(_1149 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1057 + 4;\n            vec4 _1173 = fa_light_texel(param_9);\n            int param_10 = _1057 + 5;\n            vec4 _1178 = fa_light_texel(param_10);\n            int param_11 = _1057 + 6;\n            vec4 _1183 = fa_light_texel(param_11);\n            float _1184 = _1183.w;\n            int param_12 = _1057 + 2;\n            vec3 _1191 = normalize(fa_light_texel(param_12).xyz);\n            bool _1193 = _1184 > 1.5;\n            bool _1201;\n            if (!_1193)\n            {\n                _1201 = dot(_1191, to_light) < 0.0;\n            }\n            else\n            {\n                _1201 = _1193;\n            }\n            front = _1201;\n            vec3 r = vec3(0.0);\n            bool _1207 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1218;\n            if (_1207)\n            {\n                _1218 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1218 = _1207;\n            }\n            vec4 _1219;\n            if (_1218)\n            {\n                _1219 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1219 = fa_mesh_fs_params[0];\n            }\n            vec3 _1232 = _1219.xyz - world_pos;\n            bool _1236 = dot(n, n) > 0.5;\n            bool _1244;\n            if (_1236)\n            {\n                _1244 = dot(_1232, _1232) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1244 = _1236;\n            }\n            if (_1244)\n            {\n                r = reflect(-normalize(_1232), normalize(n));\n            }\n            vec3 param_13 = _1144;\n            vec3 param_14 = _1191;\n            vec3 param_15 = _1173.xyz;\n            vec3 param_16 = _1178.xyz;\n            float param_17 = _1173.w;\n            float param_18 = _1178.w;\n            float param_19 = _1184;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1280 = length(to_light);\n        dist = _1280;\n        l = to_light / vec3(max(_1280, 9.9999997473787516355514526367188e-05));\n        float _1294 = reach / max(_1065.w, 0.001000000047497451305389404296875);\n        float _1300 = clamp(1.0 - (_1294 * _1294), 0.0, 1.0);\n        float _1302;\n        if (front)\n        {\n            _1302 = _1300 * _1300;\n        }\n        else\n        {\n            _1302 = 0.0;\n        }\n        atten = _1302;\n        bool _1313 = _1073 < 2.5;\n        if ((_1073 > 1.5) && _1313)\n        {\n            int param_22 = _1057 + 2;\n            vec4 _1321 = fa_light_texel(param_22);\n            float _1331 = _1321.w;\n            int param_23 = _1057 + 3;\n            vec4 _1336 = fa_light_texel(param_23);\n            float _1337 = _1336.x;\n            float cos_inner = _1337;\n            if (_1337 > 1.5)\n            {\n                cos_inner = mix(_1331, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1331, cos_inner, dot(-l, normalize(_1321.xyz)));\n        }\n        if (_1061 && (_1073 < 1.5))\n        {\n            int param_24 = _1057 + 6;\n            vec4 _1361 = fa_light_texel(param_24);\n            if (_1361.z > 0.5)\n            {\n                vec3 _1369 = -to_light;\n                int param_25 = _1057 + 4;\n                int param_26 = _1057 + 5;\n                vec3 _1383 = fa_light_texel(param_25).xyz;\n                vec3 _1387 = fa_light_texel(param_26).xyz;\n                vec3 _1396 = vec3(dot(_1369, _1383), dot(_1369, _1387), dot(_1369, cross(_1383, _1387)));\n                vec3 param_27 = _1396;\n                int _1400 = fa_cube_face(param_27);\n                int param_28 = _1400;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1427 = vec2(dot(_1396, cross(param_29, param_30)), dot(_1396, param_30)) / vec2(max(dot(_1396, param_29), 9.9999997473787516355514526367188e-05));\n                int _1431 = _1400 / 3;\n                vec2 param_31 = _1361.xy + (vec2(float(_1400 - (_1431 * 3)), float(_1431)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1427.x), 0.5 - (0.5 * _1427.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1057 + 7;\n            vec4 _1461 = fa_light_texel(param_33);\n            if (_1461.z > 0.5)\n            {\n                int param_34 = _1057 + 2;\n                int param_35 = _1057 + 4;\n                int param_36 = _1057 + 5;\n                vec2 param_37 = _1461.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1061 && _1313)\n            {\n                int param_42 = _1057 + 6;\n                vec4 _1508 = fa_light_texel(param_42);\n                int param_43 = _1057 + 7;\n                vec4 _1513 = fa_light_texel(param_43);\n                bool _1516 = _1508.z > 0.5;\n                bool _1523;\n                if (!_1516)\n                {\n                    _1523 = _1513.z > 0.5;\n                }\n                else\n                {\n                    _1523 = _1516;\n                }\n                if (_1523)\n                {\n                    int param_44 = _1057 + 2;\n                    vec4 _1530 = fa_light_texel(param_44);\n                    vec3 _1534 = normalize(_1530.xyz);\n                    int param_45 = _1057 + 4;\n                    vec4 _1539 = fa_light_texel(param_45);\n                    int param_46 = _1057 + 5;\n                    vec4 _1544 = fa_light_texel(param_46);\n                    if (_1516)\n                    {\n                        vec3 _1552 = -to_light;\n                        float _1559 = _1530.w;\n                        float _1575 = 0.5 / max(dot(_1552, _1534) * (sqrt(max(1.0 - (_1559 * _1559), 0.0)) / max(_1559, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1508.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1552, _1539.xyz) * _1575), 0.5 - (dot(_1552, _1544.xyz) * _1575));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1513.z > 0.5)\n                    {\n                        vec2 param_49 = _1513.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1534;\n                        vec3 param_52 = _1539.xyz;\n                        vec3 param_53 = _1544.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12088 = _1070.xyz * atten;\n    if (_1061)\n    {\n        _12088 *= fa_light_tint;\n    }\n    int _1643;\n    if (_1085)\n    {\n        _1643 = 0;\n    }\n    else\n    {\n        _1643 = ((_1073 > 1.5) && (_1073 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12088, atten, 1.0, dist, _1643);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2387;\n    if (i == 0)\n    {\n        _2387 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2405;\n        if (i == 1)\n        {\n            _2405 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2413;\n            if (i == 2)\n            {\n                _2413 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2413 = fa_shadows[24].w;\n            }\n            _2405 = _2413;\n        }\n        _2387 = _2405;\n    }\n    return _2387;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2856 = fa_vsm_texel(param);\n    int _2859 = entry & 3;\n    float _2862;\n    if (_2859 == 0)\n    {\n        _2862 = _2856.x;\n    }\n    else\n    {\n        float _2870;\n        if (_2859 == 1)\n        {\n            _2870 = _2856.y;\n        }\n        else\n        {\n            float _2878;\n            if (_2859 == 2)\n            {\n                _2878 = _2856.z;\n            }\n            else\n            {\n                _2878 = _2856.w;\n            }\n            _2870 = _2878;\n        }\n        _2862 = _2870;\n    }\n    return _2862;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2905 = 0.125 * exp2(float(level));\n    float _2911 = exp2(float(got - level));\n    float _2934 = _2905 * _2911;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2905)) + vec2(0.5))) / vec2(_2911)) * _2934), _2934, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2953 = 0.125 * exp2(float(level));\n    vec2 _2962 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2953));\n    float _2964 = _2962.x;\n    bool _2965 = _2964 < 0.0;\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2962.y < 0.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2964 >= 64.0;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    bool _2986;\n    if (!_2979)\n    {\n        _2986 = _2962.y >= 64.0;\n    }\n    else\n    {\n        _2986 = _2979;\n    }\n    if (_2986)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3002 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2962)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3002.y * 64) + _3002.x;\n    float _3014 = fa_vsm_entry(param, param_1);\n    if (_3014 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3026 = (int(_3014 + 0.5) >> 14) & 15;\n    if (_3026 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3026;\n        vec2 param_4 = _2962;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3014);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2962 * _2953), _2953, _3014);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3063 = int(found.w + 0.5);\n    int _3071 = (_3063 & 16383) - 1;\n    int _3077 = int(fa_shadows[44].w + 0.5);\n    float _3081 = found.z * 0.0078125;\n    float _3086;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3086 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3086 = found.z * 0.01171875;\n    }\n    float _3099 = _3086 * b.z;\n    int _3125 = _3071 / _3077;\n    vec2 _3136 = vec2(float(_3071 - (_3125 * _3077)), float(_3125)) * 136.0;\n    uv = ((_3136 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3099)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3136 + vec2(0.5)) / fa_shadows[46].xy, (_3136 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3170 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3175;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3175 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3175 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3099)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3175 * (1.0 + (0.5 * b.w))) / _3170), _3081, _3170, ((_3081 * min(b.w, 3.0)) * 0.5) / _3170);\n    fa_vsm_fresh = float(_3063 >> 18);\n    return (_3063 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2703 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2708 = clamp(dot(n, l), 0.0, 1.0);\n    float _2714 = sqrt(1.0 - (_2708 * _2708));\n    float _2722 = min(_2714 / max(_2708, 0.20000000298023223876953125), 4.0);\n    float _2727;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2727 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2727 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2752 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2727 * _2714)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2752.xy;\n    z = vec4(0.0);\n    float _2760 = _2752.x;\n    bool _2763 = _2760 < rect.x;\n    bool _2772;\n    if (!_2763)\n    {\n        _2772 = _2760 > rect.z;\n    }\n    else\n    {\n        _2772 = _2763;\n    }\n    bool _2781;\n    if (!_2772)\n    {\n        _2781 = _2752.y < rect.y;\n    }\n    else\n    {\n        _2781 = _2772;\n    }\n    bool _2790;\n    if (!_2781)\n    {\n        _2790 = _2752.y > rect.w;\n    }\n    else\n    {\n        _2790 = _2781;\n    }\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2752.z > 1.0;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return false;\n    }\n    float _2806;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2806 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2806 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2752.z - ((_2806 * (1.0 + (0.5 * _2722))) / _2703), fa_shadows[ci * 1 + 20].x, _2703, ((fa_shadows[ci * 1 + 20].x * min(_2722, 3.0)) * 0.5) / _2703);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2446 = fa_shadow_depth(param, param_1);\n    float _2450;\n    if (conv.x < 0.5)\n    {\n        _2450 = _2446;\n    }\n    else\n    {\n        _2450 = (conv.y * conv.z) / (conv.z - (_2446 * (conv.z - conv.y)));\n    }\n    return _2450;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2348;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2348 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2348 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2348, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2496 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2502 = vec2(cos(_2496), sin(_2496));\n    vec2 dir = _2502;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2511;\n        if (k < 0.0)\n        {\n            _2511 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2511 = k;\n        }\n        float _2534 = clamp((_2511 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2552 = sqrt((float(i) + 0.5) * 0.0625) * _2534;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2552));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2566 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2566 < (zr - (_2552 * plane)))\n            {\n                sum += _2566;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2594 = sum / cnt;\n        float _2604;\n        if (k < 0.0)\n        {\n            _2604 = (-k) / max(_2594, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2604 = k;\n        }\n        fa_shadow_want = ((max(zr - _2594, 0.0) * unit) * _2604) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2502;\n    }\n    float lit = 0.0;\n    int _2638 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2638; i_1++)\n    {\n        float _2657 = sqrt((float(i_1) + 0.5) / float(_2638)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2657));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2657 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2638);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4159 = int(fa_shadows[25].x + 0.5);\n    if (_4159 < 1)\n    {\n        return 1.0;\n    }\n    bool _4168 = fa_shadows[29].y > 0.5;\n    float _4178 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4181;\n    if (_4168)\n    {\n        _4181 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4159 - 1;\n        _4181 = fa_shadow_split_at(param);\n    }\n    if (_4178 > _4181)\n    {\n        return 1.0;\n    }\n    int _4203 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4168)\n    {\n        int _4220 = int(fa_shadows[45].w + 0.5);\n        float _4235 = log2(max(((fa_shadows[45].x * _4178) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4240 = clamp(int(floor(_4235)), 0, _4220);\n        own = _4240;\n        if (((fa_shadows[25].y > 0.0) && (_4235 > 0.0)) && (_4240 < _4220))\n        {\n            t = clamp((fract(_4235) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4265 = (_4203 == 2) && (own < _4220);\n        wide = _4265;\n        int _4267;\n        if (_4265)\n        {\n            _4267 = min((own + 2), _4220);\n        }\n        else\n        {\n            _4267 = own;\n        }\n        m = _4267;\n        end = _4220 + 1;\n        tries = _4220 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4283 = _4159 > 1;\n        bool _4290;\n        if (_4283)\n        {\n            _4290 = _4178 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4290 = _4283;\n        }\n        if (_4290)\n        {\n            m = 1;\n        }\n        bool _4294 = _4159 > 2;\n        bool _4301;\n        if (_4294)\n        {\n            _4301 = _4178 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4301 = _4294;\n        }\n        if (_4301)\n        {\n            m = 2;\n        }\n        bool _4305 = _4159 > 3;\n        bool _4312;\n        if (_4305)\n        {\n            _4312 = _4178 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4312 = _4305;\n        }\n        if (_4312)\n        {\n            m = 3;\n        }\n        int _4316 = min(_4159, 4);\n        end = _4316;\n        tries = _4316;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4168)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4352 = clamp(dot(n, l), 0.0, 1.0);\n        float _4358 = sqrt(1.0 - (_4352 * _4352));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4358, min(_4358 / max(_4352, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4451;\n    int _4522;\n    float _4550;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4168)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4405 = fa_vsm_page_at(param_1, param_2);\n            float _4407 = _4405.w;\n            bool _4408 = _4407 >= 0.0;\n            has = _4408;\n            none = (_4407 > (-1.5)) && (!_4408);\n            if (_4408)\n            {\n                vec4 param_3 = _4405;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4428 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4428;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4444 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4444;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4451 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4451 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4203;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4451;\n            float _4493 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4493;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4522 = end;\n            }\n            else\n            {\n                _4522 = m + 1;\n            }\n            m = _4522;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4168)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4550 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4550 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4569 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4550, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4178 - (fa_shadow_split_at(param_29) - _4569)) / _4569, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4168)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4168)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4618 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4178 - (fa_shadows[24].x - _4618)) / _4618, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4639;\n        if ((found + 1) < _4159)\n        {\n            _4639 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4639 = 1.0;\n        }\n        s = mix(s, _4639, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4829 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4835;\n    if (_4829)\n    {\n        _4835 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4835 = _4829;\n    }\n    if (_4835)\n    {\n        float _4849 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4857 = vec4(fa_world_pos, 1.0);\n        float _4863 = dot(fa_mesh_fs_params[28], _4857);\n        if (_4863 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4882 = vec2(dot(fa_mesh_fs_params[26], _4857), dot(fa_mesh_fs_params[27], _4857)) / vec2(_4863);\n            float _4887 = (_4882.x * 0.5) + 0.5;\n            float _4891;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4891 = (_4882.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4891 = 0.5 - (_4882.y * 0.5);\n            }\n            bool _4907 = _4887 >= 0.0;\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4887 < 1.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4891 >= 0.0;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            bool _4925;\n            if (_4919)\n            {\n                _4925 = _4891 < 1.0;\n            }\n            else\n            {\n                _4925 = _4919;\n            }\n            if (_4925)\n            {\n                ivec2 _4941 = clamp(ivec2(vec2(_4887, _4891) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4949 = texelFetch(fa_screen_tex_fa_shadow_smp, _4941, 0);\n                bool _4952 = _4949.w > 0.5;\n                bool _4968;\n                if (_4952)\n                {\n                    _4968 = abs(_4849 - _4949.x) <= (((0.00200000009499490261077880859375 * _4849) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4968 = _4952;\n                }\n                if (_4968)\n                {\n                    rt_hit = true;\n                    rt_vis = _4949.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4988 = texelFetch(fa_screen_tex_fa_shadow_smp, _4941 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4989 = _4988.x;\n                        if (_4989 < 16777214.0)\n                        {\n                            float param = _4989;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5002 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5002)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5015 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5015;\n    }\n    if (rt_hit)\n    {\n        float _5020;\n        if (_5002)\n        {\n            _5020 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5020 = rt_vis;\n        }\n        return _5020;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5038 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5045 = texelFetch(fa_screen_tex_fa_shadow_smp, _5038, 0);\n    bool _5048 = _5045.w > 0.5;\n    bool _5058;\n    if (_5048)\n    {\n        _5058 = abs(d - _5045.x) <= tol;\n    }\n    else\n    {\n        _5058 = _5048;\n    }\n    if (_5058)\n    {\n        best = min(best, mod(floor(_5045.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5038;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3234 = int(face.y + 0.5);\n    int _3245 = 32 >> _3234;\n    int _3248 = 32 >> ((want < _3234) ? _3234 : want);\n    int n = _3248;\n    vec2 _3260 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3272 = ivec2(clamp(floor(_3260 * float(_3248)), vec2(0.0), vec2(float(_3248 - 1))));\n    ivec2 page = _3272;\n    int _3290 = (((((_3245 * _3245) - (_3248 * _3248)) * 4) / 3) + (_3272.y * _3248)) + _3272.x;\n    int param = int(face.x + 0.5) + (_3290 >> 2);\n    vec4 _3300 = fa_light_texel(param);\n    int _3303 = _3290 & 3;\n    float _3307;\n    if (_3303 == 0)\n    {\n        _3307 = _3300.x;\n    }\n    else\n    {\n        float _3315;\n        if (_3303 == 1)\n        {\n            _3315 = _3300.y;\n        }\n        else\n        {\n            float _3323;\n            if (_3303 == 2)\n            {\n                _3323 = _3300.z;\n            }\n            else\n            {\n                _3323 = _3300.w;\n            }\n            _3315 = _3323;\n        }\n        _3307 = _3315;\n    }\n    if (_3307 < 0.5)\n    {\n        return -1;\n    }\n    int _3342 = int(_3307 + 0.5);\n    int _3346 = (_3342 >> 14) & 15;\n    int _3348 = 32 >> _3346;\n    n = _3348;\n    float _3351 = float(_3348);\n    page = ivec2(clamp(floor(_3260 * _3351), vec2(0.0), vec2(float(_3348 - 1))));\n    int _3363 = (_3342 & 16383) - 1;\n    int _3368 = int(fa_shadows[44].w + 0.5);\n    float _3379 = ((2.0 * face.z) * q.z) / (_3351 * 128.0);\n    float _3384;\n    if (biases.y > 0.0)\n    {\n        _3384 = biases.y;\n    }\n    else\n    {\n        _3384 = 1.5 * _3379;\n    }\n    vec3 _3398 = q + (dq * _3384);\n    float _3406 = _3398.z;\n    int _3426 = _3363 / _3368;\n    vec2 _3436 = vec2(float(_3363 - (_3426 * _3368)), float(_3426)) * 136.0;\n    uv = ((_3436 + vec2(4.0)) + clamp(((((_3398.xy / vec2((2.0 * face.z) * max(_3406, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3436 + vec2(0.5)) / fa_shadows[46].xy, (_3436 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3466;\n    if (biases.x > 0.0)\n    {\n        _3466 = biases.x;\n    }\n    else\n    {\n        _3466 = 1.5 * _3379;\n    }\n    z = vec4(_3406 - (_3466 * (1.0 + (0.5 * biases.z))), _3379, (_3379 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3342 >> 18);\n    return _3346;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3500 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3507;\n    if (!_3500)\n    {\n        _3507 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3507 = _3500;\n    }\n    if (_3507)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3520 = fa_light_texel(param);\n    float _3521 = _3520.x;\n    if (_3521 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3530 = int(_3521 + 0.5);\n    int param_1 = _3530;\n    vec4 _3534 = fa_light_texel(param_1);\n    int param_2 = _3530 + 1;\n    vec4 _3539 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3542 = _3534.y;\n    if (_3542 > 0.0)\n    {\n        float _3559 = 1.0 - smoothstep(0.75 * _3542, _3542, length(world - fa_shadows[27].xyz));\n        fade = _3559;\n        if (_3559 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3567 = _3534.x;\n    bool _3568 = _3567 > 2.5;\n    int face = 0;\n    bool _3572 = _3567 > 3.5;\n    bool _3584;\n    if (!_3572)\n    {\n        bool _3577 = !_3568;\n        bool _3583;\n        if (_3577)\n        {\n            _3583 = _3567 > 1.5;\n        }\n        else\n        {\n            _3583 = _3577;\n        }\n        _3584 = _3583;\n    }\n    else\n    {\n        _3584 = _3572;\n    }\n    if (_3584)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3598 = clamp(dot(n, l), 0.0, 1.0);\n    float _3604 = sqrt(1.0 - (_3598 * _3598));\n    int _3609 = int(_3534.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3568)\n    {\n        int param_4 = _3530 + 2;\n        vec4 _3628 = fa_light_texel(param_4);\n        int param_5 = (_3530 + 3) + face;\n        vec4 _3635 = fa_light_texel(param_5);\n        if (_3635.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3646 = world - lpos;\n        vec3 axis;\n        if (_3572)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3646;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3604;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3530 + 4;\n            vec3 _3676 = fa_light_texel(param_12).xyz;\n            int param_13 = _3530 + 5;\n            vec3 _3682 = fa_light_texel(param_13).xyz;\n            int param_14 = _3530 + 6;\n            vec3 _3688 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3646, _3676), dot(_3646, _3682), dot(_3646, _3688));\n            vec3 _3708 = vec3(dot(n, _3676), dot(n, _3682), dot(n, _3688));\n            axis = _3708;\n            dq = _3708 * _3604;\n        }\n        planes = _3628.xy;\n        bool _3718 = q.z < _3628.x;\n        bool _3727;\n        if (!_3718)\n        {\n            _3727 = q.z > planes.y;\n        }\n        else\n        {\n            _3727 = _3718;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.x) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        bool _3753;\n        if (!_3740)\n        {\n            _3753 = abs(q.y) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3753 = _3740;\n        }\n        if (_3753)\n        {\n            return 1.0;\n        }\n        float _3760 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3539.xy, min(sqrt(1.0 - (_3760 * _3760)) / max(abs(dot(n, _3646)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3635.xy, _3628.w, 0.0);\n        int _3833 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3628.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3539.z)), int(_3635.z + 0.5), 5);\n        own = _3833;\n        bool _3838 = (_3609 == 2) && (_3833 < 5);\n        wide = _3838;\n        tries = _3838 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3847 = (_3530 + 2) + (face * 6);\n        int param_15 = _3847;\n        int param_16 = _3847 + 1;\n        int param_17 = _3847 + 3;\n        vec4 _3861 = fa_light_texel(param_17);\n        int param_18 = _3847 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3847 + 5;\n        vec4 _3870 = fa_light_texel(param_19);\n        float _3882 = _3870.x * max(dot(_3861, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3899 = clamp(dot(n, _3861.xyz), -1.0, 1.0);\n        float _3918 = min(sqrt(1.0 - (_3899 * _3899)) / max(abs(dot(n, world - lpos)) / max(dot(_3861, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3921 = _3539.y;\n        float _3923;\n        if (_3921 > 0.0)\n        {\n            _3923 = _3921;\n        }\n        else\n        {\n            _3923 = 1.5 * _3882;\n        }\n        vec4 _3943 = vec4(world + (n * (_3923 * _3604)), 1.0);\n        float _3947 = dot(_3861, _3943);\n        if (_3947 < _3870.y)\n        {\n            return 1.0;\n        }\n        vec2 _3964 = vec2(dot(fa_light_texel(param_15), _3943), dot(fa_light_texel(param_16), _3943)) / vec2(_3947);\n        uv = _3964;\n        bool _3969 = _3964.x < rect.x;\n        bool _3978;\n        if (!_3969)\n        {\n            _3978 = uv.x > rect.z;\n        }\n        else\n        {\n            _3978 = _3969;\n        }\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = uv.y < rect.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _3996;\n        if (!_3987)\n        {\n            _3996 = uv.y > rect.w;\n        }\n        else\n        {\n            _3996 = _3987;\n        }\n        if (_3996)\n        {\n            return 1.0;\n        }\n        float _4002 = _3539.x;\n        float _4004;\n        if (_4002 > 0.0)\n        {\n            _4004 = _4002;\n        }\n        else\n        {\n            _4004 = 1.5 * _3882;\n        }\n        z = vec4(_3947 - (_4004 * (1.0 + (0.5 * _3918))), _3882, (_3882 * min(_3918, 3.0)) * 0.5, 0.0);\n        planes = _3870.yz;\n    }\n    float s = -1.0;\n    int _4044;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4076;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3568)\n        {\n            if (wide)\n            {\n                _4044 = min((own + 2), 5);\n            }\n            else\n            {\n                _4044 = own;\n            }\n            int param_20 = _4044;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4065 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4065;\n            if (_4065 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4076 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4076 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3609;\n        float param_37 = _3534.w;\n        float param_38 = _4076;\n        float _4119 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4119 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4119;\n        if (_3568)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4139;\n    if (s < 0.0)\n    {\n        _4139 = 1.0;\n    }\n    else\n    {\n        _4139 = mix(1.0, s, fade);\n    }\n    return _4139;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5078 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    bool _5090;\n    if (_5084)\n    {\n        _5090 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5090 = _5084;\n    }\n    if (_5090)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5102 = fa_light_texel(param);\n        float _5103 = _5102.z;\n        if (_5103 > 0.5)\n        {\n            traced = true;\n            float _5116 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5121 = fa_rt_slope;\n            float _5122 = ((0.00200000009499490261077880859375 * _5116) + 0.00999999977648258209228515625) + _5121;\n            vec4 _5128 = vec4(world, 1.0);\n            float _5133 = dot(fa_mesh_fs_params[28], _5128);\n            if (_5133 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5150 = vec2(dot(fa_mesh_fs_params[26], _5128), dot(fa_mesh_fs_params[27], _5128)) / vec2(_5133);\n                float _5155 = (_5150.x * 0.5) + 0.5;\n                float _5159;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5159 = (_5150.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5159 = 0.5 - (_5150.y * 0.5);\n                }\n                bool _5175 = _5155 >= 0.0;\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5155 < 1.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5159 >= 0.0;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                bool _5193;\n                if (_5187)\n                {\n                    _5193 = _5159 < 1.0;\n                }\n                else\n                {\n                    _5193 = _5187;\n                }\n                if (_5193)\n                {\n                    ivec2 _5200 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5211 = clamp(ivec2(vec2(_5155, _5159) * fa_mesh_fs_params[24].zw), ivec2(0), _5200 - ivec2(1));\n                    bool _5214 = _5103 < 1.5;\n                    float _5215;\n                    if (_5214)\n                    {\n                        _5215 = 1.0;\n                    }\n                    else\n                    {\n                        _5215 = (_5103 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5229 = texelFetch(fa_screen_tex_fa_shadow_smp, _5211, 0);\n                    bool _5232 = _5229.w > 0.5;\n                    bool _5242;\n                    if (_5232)\n                    {\n                        _5242 = abs(_5116 - _5229.x) <= _5122;\n                    }\n                    else\n                    {\n                        _5242 = _5232;\n                    }\n                    if (_5242)\n                    {\n                        best = mod(floor(_5229.z / _5215), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5211;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5211 + ivec2(-1);\n                        ivec2 param_2 = _5200;\n                        float param_3 = _5116;\n                        float param_4 = _5122;\n                        float param_5 = _5215;\n                        float param_6 = best;\n                        float _5267 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5267;\n                        ivec2 param_7 = _5211 + ivec2(0, -1);\n                        ivec2 param_8 = _5200;\n                        float param_9 = _5116;\n                        float param_10 = _5122;\n                        float param_11 = _5215;\n                        float param_12 = _5267;\n                        float _5282 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5282;\n                        ivec2 param_13 = _5211 + ivec2(1, -1);\n                        ivec2 param_14 = _5200;\n                        float param_15 = _5116;\n                        float param_16 = _5122;\n                        float param_17 = _5215;\n                        float param_18 = _5282;\n                        float _5297 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5297;\n                        ivec2 param_19 = _5211 + ivec2(-1, 0);\n                        ivec2 param_20 = _5200;\n                        float param_21 = _5116;\n                        float param_22 = _5122;\n                        float param_23 = _5215;\n                        float param_24 = _5297;\n                        float _5312 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5312;\n                        ivec2 param_25 = _5211 + ivec2(1, 0);\n                        ivec2 param_26 = _5200;\n                        float param_27 = _5116;\n                        float param_28 = _5122;\n                        float param_29 = _5215;\n                        float param_30 = _5312;\n                        float _5327 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5327;\n                        ivec2 param_31 = _5211 + ivec2(-1, 1);\n                        ivec2 param_32 = _5200;\n                        float param_33 = _5116;\n                        float param_34 = _5122;\n                        float param_35 = _5215;\n                        float param_36 = _5327;\n                        float _5342 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5342;\n                        ivec2 param_37 = _5211 + ivec2(0, 1);\n                        ivec2 param_38 = _5200;\n                        float param_39 = _5116;\n                        float param_40 = _5122;\n                        float param_41 = _5215;\n                        float param_42 = _5342;\n                        float _5357 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5357;\n                        ivec2 param_43 = _5211 + ivec2(1);\n                        ivec2 param_44 = _5200;\n                        float param_45 = _5116;\n                        float param_46 = _5122;\n                        float param_47 = _5215;\n                        float param_48 = _5357;\n                        float _5372 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5372;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5391 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5200.x, 0), 0);\n                        float _5395;\n                        if (_5214)\n                        {\n                            _5395 = _5391.y;\n                        }\n                        else\n                        {\n                            float _5403;\n                            if (_5103 < 2.5)\n                            {\n                                _5403 = _5391.z;\n                            }\n                            else\n                            {\n                                _5403 = _5391.w;\n                            }\n                            _5395 = _5403;\n                        }\n                        if (_5395 < 16777214.0)\n                        {\n                            float param_49 = _5395;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5422 = !traced;\n    bool _5429;\n    if (!_5422)\n    {\n        _5429 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5429 = _5422;\n    }\n    if (_5429)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5442 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5442;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5804 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5811;\n    if (!_5804)\n    {\n        _5811 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5811 = _5804;\n    }\n    if (_5811)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5824 = fa_light_texel(param);\n    float _5825 = _5824.y;\n    float len = _5825;\n    if (_5825 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5835 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5843;\n    if (_5835)\n    {\n        _5843 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5843 = _5835;\n    }\n    vec4 _5844;\n    if (_5843)\n    {\n        _5844 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5844 = fa_mesh_fs_params[0];\n    }\n    float _5855 = length(world - _5844.xyz);\n    float _5864 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5855);\n    if (_5864 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5870 = len;\n    float _5873 = min(_5870, 0.89999997615814208984375 * dist);\n    len = _5873;\n    float _5879 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5855);\n    float _5884 = _5879 + (0.5 * _5873);\n    vec3 _5890 = world + (gn * _5879);\n    float _5892 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5953;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5907 = (float(k) + _5892) * 0.083333335816860198974609375;\n        vec3 _5915 = _5890 + (l * (_5907 * len));\n        vec4 _5921 = vec4(_5915, 1.0);\n        float _5926 = dot(fa_mesh_fs_params[28], _5921);\n        if (_5926 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5944 = vec2(dot(fa_mesh_fs_params[26], _5921), dot(fa_mesh_fs_params[27], _5921)) / vec2(_5926);\n        float _5948 = _5944.x * 0.5;\n        float _5949 = _5948 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5953 = (_5944.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5953 = 0.5 - (_5944.y * 0.5);\n        }\n        bool _5969 = _5949 < 0.0;\n        bool _5976;\n        if (!_5969)\n        {\n            _5976 = _5949 >= 1.0;\n        }\n        else\n        {\n            _5976 = _5969;\n        }\n        bool _5983;\n        if (!_5976)\n        {\n            _5983 = _5953 < 0.0;\n        }\n        else\n        {\n            _5983 = _5976;\n        }\n        bool _5990;\n        if (!_5983)\n        {\n            _5990 = _5953 >= 1.0;\n        }\n        else\n        {\n            _5990 = _5983;\n        }\n        if (_5990)\n        {\n            break;\n        }\n        vec4 _6014 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5949, _5953) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6014.w < 0.5)\n        {\n            continue;\n        }\n        float _6032 = (dot(fa_mesh_fs_params[29].xyz, _5915) + fa_mesh_fs_params[29].w) - _6014.x;\n        if ((_6032 > _5879) && (_6032 < _5884))\n        {\n            occ = max(occ, (1.0 - (_5907 * _5907)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5949, 0.5 - _5948), min(_5953, 1.0 - _5953))));\n        }\n    }\n    return 1.0 - (occ * _5864);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6202 = fa_baked_keep(param);\n    if (_6202 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6228 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12114 = _6228.color;\n    float _12115 = _6228.attenuation;\n    float _12116 = _6228.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6232 = shadow_always || fa_light_is_area;\n    bool _6239;\n    if (!_6232)\n    {\n        _6239 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6239 = _6232;\n    }\n    bool _6248;\n    if (!_6239)\n    {\n        _6248 = dot(seen, _6228.direction) > 0.0;\n    }\n    else\n    {\n        _6248 = _6239;\n    }\n    bool _6257;\n    if (!_6248)\n    {\n        _6257 = dot(coat, _6228.direction) > 0.0;\n    }\n    else\n    {\n        _6257 = _6248;\n    }\n    bool _6264;\n    if (_6257)\n    {\n        _6264 = _6228.type == 0;\n    }\n    else\n    {\n        _6264 = _6257;\n    }\n    if (_6264 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6228.direction;\n        float _6275 = fa_shadow_factor(param_5, param_6);\n        _12116 = _6275;\n        _12114 = (_12114 * _6275) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6292;\n        if (_6257)\n        {\n            _6292 = _6228.type != 0;\n        }\n        else\n        {\n            _6292 = _6257;\n        }\n        bool _6298;\n        if (_6292)\n        {\n            _6298 = _12115 > 0.0;\n        }\n        else\n        {\n            _6298 = _6292;\n        }\n        if (_6298)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6228.direction;\n            float _6317 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12116 = _6317;\n            _12114 = (_12114 * _6317) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6336;\n    if (_6257)\n    {\n        _6336 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6336 = _6257;\n    }\n    bool _6342;\n    if (_6336)\n    {\n        _6342 = _12115 > 0.0;\n    }\n    else\n    {\n        _6342 = _6336;\n    }\n    if (_6342)\n    {\n        float _6349;\n        if (_6228.type == 0)\n        {\n            _6349 = 1000000000.0;\n        }\n        else\n        {\n            _6349 = _6228._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6228.direction;\n        float param_18 = _6349;\n        float _6367 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12116 *= _6367;\n        _12114 *= _6367;\n    }\n    float _6380 = _12115;\n    float _6381 = _6380 * _6202;\n    _12115 = _6381;\n    vec3 _6385 = _12114;\n    vec3 _6386 = _6385 * _6202;\n    _12114 = _6386;\n    return LightSample(_6228.direction, _6386, _6381, _12116, _6228._distance, _6228.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4683 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4686;\n            if (_4683 == 0)\n            {\n                _4686 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4694;\n                if (_4683 == 1)\n                {\n                    _4694 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4702;\n                    if (_4683 == 2)\n                    {\n                        _4702 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4710;\n                        if (_4683 == 3)\n                        {\n                            _4710 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4720 = bvec3(_4683 == 4);\n                            _4710 = vec3(_4720.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4720.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4720.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4702 = _4710;\n                    }\n                    _4694 = _4702;\n                }\n                _4686 = _4694;\n            }\n            paint = mix(_4686, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4742 = int(fa_shadows[25].x + 0.5);\n    float _4752 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4755 = _4742 > 0;\n    bool _4764;\n    if (_4755)\n    {\n        int param = _4742 - 1;\n        _4764 = _4752 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4764 = _4755;\n    }\n    if (_4764)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4768 = _4742 > 1;\n        bool _4775;\n        if (_4768)\n        {\n            _4775 = _4752 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4775 = _4768;\n        }\n        if (_4775)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4779 = _4742 > 2;\n        bool _4786;\n        if (_4779)\n        {\n            _4786 = _4752 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4786 = _4779;\n        }\n        if (_4786)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4790 = _4742 > 3;\n        bool _4797;\n        if (_4790)\n        {\n            _4797 = _4752 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4797 = _4790;\n        }\n        if (_4797)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10288 = int(fa_pv_info.x + 0.5);\n    vec3 _10292;\n    if (_10288 == 0)\n    {\n        _10292 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10299;\n        if (_10288 == 1)\n        {\n            _10299 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10309 = bvec3(_10288 == 2);\n            _10299 = vec3(_10309.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10309.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10309.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10292 = _10299;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10292 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6851 = ivec2(frag) & ivec2(3);\n    int _6854 = _6851.x;\n    int _6857 = _6851.y;\n    int _6858 = _6857 & 1;\n    int _6871 = _6857 >> 1;\n    return (float((4 * ((2 * ((_6854 & 1) ^ _6858)) + _6858)) + ((2 * ((_6854 >> 1) ^ _6871)) + _6871)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6894 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6894)\n    {\n        vec3 param = c;\n        vec3 _6899 = fa_linear_to_srgb(param);\n        c = _6899;\n    }\n    float _6904 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6909;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6919;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _6919 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _6919 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6919, 0.0);\n        _6909 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6909 = 0.5;\n    }\n    c = floor((c * _6904) + vec3(_6909)) / vec3(_6904);\n    if (_6894)\n    {\n        vec3 param_2 = c;\n        vec3 _6949 = fa_srgb_to_linear(param_2);\n        c = _6949;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11764 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11764 = -_11764;\n    }\n    vec2 param = fa_uv;\n    vec2 _11196 = fa_retro_uv(param);\n    bool _11203 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11211;\n    if (_11203)\n    {\n        _11211 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11211 = _11203;\n    }\n    vec4 _11212;\n    if (_11211)\n    {\n        _11212 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11212 = fa_mesh_fs_params[0];\n    }\n    vec3 _11224 = normalize(_11212.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing);\n    Surface _11232 = fa_standard_surface(param_2);\n    vec3 _11803 = _11232.albedo;\n    float _11804 = _11232.alpha;\n    vec3 _11805 = _11232.normal;\n    float _11806 = _11232.metallic;\n    float _11807 = _11232.roughness;\n    float _11808 = _11232.occlusion;\n    vec3 _11809 = _11232.emission;\n    float _11810 = _11232.clearcoat;\n    float _11811 = _11232.clearcoat_roughness;\n    vec3 _11812 = _11232.sheen_color;\n    float _11813 = _11232.sheen_roughness;\n    float _11814 = _11232.anisotropy;\n    float _11815 = _11232.anisotropy_rotation;\n    float _11816 = _11232.specular;\n    float _11817 = _11232.ior;\n    vec3 _11818 = _11232.specular_color;\n    float _11819 = _11232.transmission;\n    float _11820 = _11232.thickness;\n    vec3 _11821 = _11232.attenuation_color;\n    float _11822 = _11232.attenuation_distance;\n    float _11823 = _11232.hair;\n    float _11824 = _11232.hair_shift;\n    float _11825 = _11232.hair_secondary_shift;\n    vec3 _11826 = _11232.hair_secondary_color;\n    float _11827 = _11232.hair_wrap;\n    vec2 _11828 = _11232.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing);\n    Surface param_4 = _11232;\n    surface(param_3, param_4);\n    _11803 = param_4.albedo;\n    _11804 = param_4.alpha;\n    _11805 = param_4.normal;\n    _11806 = param_4.metallic;\n    _11807 = param_4.roughness;\n    _11808 = param_4.occlusion;\n    _11809 = param_4.emission;\n    _11810 = param_4.clearcoat;\n    _11811 = param_4.clearcoat_roughness;\n    _11812 = param_4.sheen_color;\n    _11813 = param_4.sheen_roughness;\n    _11814 = param_4.anisotropy;\n    _11815 = param_4.anisotropy_rotation;\n    _11816 = param_4.specular;\n    _11817 = param_4.ior;\n    _11818 = param_4.specular_color;\n    _11819 = param_4.transmission;\n    _11820 = param_4.thickness;\n    _11821 = param_4.attenuation_color;\n    _11822 = param_4.attenuation_distance;\n    _11823 = param_4.hair;\n    _11824 = param_4.hair_shift;\n    _11825 = param_4.hair_secondary_shift;\n    _11826 = param_4.hair_secondary_color;\n    _11827 = param_4.hair_wrap;\n    _11828 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828);\n        fa_ground_blend(param_5, param_6);\n        _11803 = param_6.albedo;\n        _11804 = param_6.alpha;\n        _11805 = param_6.normal;\n        _11806 = param_6.metallic;\n        _11807 = param_6.roughness;\n        _11808 = param_6.occlusion;\n        _11809 = param_6.emission;\n        _11810 = param_6.clearcoat;\n        _11811 = param_6.clearcoat_roughness;\n        _11812 = param_6.sheen_color;\n        _11813 = param_6.sheen_roughness;\n        _11814 = param_6.anisotropy;\n        _11815 = param_6.anisotropy_rotation;\n        _11816 = param_6.specular;\n        _11817 = param_6.ior;\n        _11818 = param_6.specular_color;\n        _11819 = param_6.transmission;\n        _11820 = param_6.thickness;\n        _11821 = param_6.attenuation_color;\n        _11822 = param_6.attenuation_distance;\n        _11823 = param_6.hair;\n        _11824 = param_6.hair_shift;\n        _11825 = param_6.hair_secondary_shift;\n        _11826 = param_6.hair_secondary_color;\n        _11827 = param_6.hair_wrap;\n        _11828 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11764;\n    vec3 param_9 = _11803;\n    vec3 param_10 = _11805;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11803 = param_9;\n    _11805 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828);\n        vec3 param_12 = _11764;\n        fa_apply_weather(param_11, param_12);\n        _11803 = param_11.albedo;\n        _11804 = param_11.alpha;\n        _11805 = param_11.normal;\n        _11806 = param_11.metallic;\n        _11807 = param_11.roughness;\n        _11808 = param_11.occlusion;\n        _11809 = param_11.emission;\n        _11810 = param_11.clearcoat;\n        _11811 = param_11.clearcoat_roughness;\n        _11812 = param_11.sheen_color;\n        _11813 = param_11.sheen_roughness;\n        _11814 = param_11.anisotropy;\n        _11815 = param_11.anisotropy_rotation;\n        _11816 = param_11.specular;\n        _11817 = param_11.ior;\n        _11818 = param_11.specular_color;\n        _11819 = param_11.transmission;\n        _11820 = param_11.thickness;\n        _11821 = param_11.attenuation_color;\n        _11822 = param_11.attenuation_distance;\n        _11823 = param_11.hair;\n        _11824 = param_11.hair_shift;\n        _11825 = param_11.hair_secondary_shift;\n        _11826 = param_11.hair_secondary_color;\n        _11827 = param_11.hair_wrap;\n        _11828 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11803;\n    }\n    else\n    {\n        vec3 _11295 = _11805;\n        vec3 _11296 = normalize(_11295);\n        bool _11302 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11308;\n        if (_11302)\n        {\n            _11308 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11308 = _11302;\n        }\n        if (_11308)\n        {\n            vec3 param_13 = _11296;\n            vec3 param_14 = _11224;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11805 = _11296;\n        vec3 param_15 = _11296;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing);\n        Surface param_17 = Surface(_11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _11331 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11331; ln++)\n        {\n            int param_19 = ln;\n            int _11344 = fa_cl_light(param_19);\n            int param_20 = _11344;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _11344;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _11764;\n            vec3 param_24 = _11764;\n            vec3 param_25 = _11764;\n            bool param_26 = true;\n            LightSample _11365 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing);\n            Surface param_28 = Surface(_11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828);\n            LightSample param_29 = _11365;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _11380 = result;\n    vec3 _11381 = _11380 + _11809;\n    result = _11381;\n    vec3 param_30 = _11381;\n    vec3 param_31 = fa_world_pos;\n    vec3 _11387 = fa_shadow_debug(param_30, param_31);\n    result = _11387;\n    vec3 param_32 = _11387;\n    result = fa_pv_debug(param_32);\n    bool _11393 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11400;\n    if (!_11393)\n    {\n        _11400 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11400 = _11393;\n    }\n    if (_11400)\n    {\n        bool _11416;\n        if (_11203)\n        {\n            _11416 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11416 = _11203;\n        }\n        vec4 _11417;\n        if (_11416)\n        {\n            _11417 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11417 = fa_mesh_fs_params[0];\n        }\n        vec3 _11427 = fa_world_pos - _11417.xyz;\n        float _11433 = dot(_11427, fa_mesh_fs_params[9].xyz);\n        bool _11437 = fa_mesh_fs_params[9].w > 0.5;\n        float _11438;\n        if (_11437)\n        {\n            _11438 = _11433;\n        }\n        else\n        {\n            _11438 = length(_11427);\n        }\n        float _11450 = _11438 - fa_mesh_fs_params[8].x;\n        if (_11450 > 0.0)\n        {\n            float _11459 = fa_mesh_fs_params[7].w * _11450;\n            float tau = _11459 * _11459;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11475;\n                if (_11437)\n                {\n                    _11475 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11433);\n                }\n                else\n                {\n                    bool _11495;\n                    if (_11203)\n                    {\n                        _11495 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11495 = _11203;\n                    }\n                    vec4 _11496;\n                    if (_11495)\n                    {\n                        _11496 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11496 = fa_mesh_fs_params[0];\n                    }\n                    _11475 = _11496.y;\n                }\n                float _11515 = mix(_11475, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11438, 0.0, 1.0));\n                float _11519 = fa_world_pos.y - _11515;\n                float _11524 = _11515 - fa_mesh_fs_params[8].z;\n                float _11529 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11532 = _11524 <= 0.0;\n                bool _11533 = !_11532;\n                bool _11539;\n                if (_11533)\n                {\n                    _11539 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11539 = _11532;\n                }\n                float _11540;\n                if (_11539)\n                {\n                    _11540 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11540 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11524, 80.0));\n                }\n                bool _11567;\n                if (_11533)\n                {\n                    _11567 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11567 = _11532;\n                }\n                float _11568;\n                if (_11567)\n                {\n                    _11568 = fa_mesh_fs_params[8].y * _11524;\n                }\n                else\n                {\n                    _11568 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11524, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11593 = _11529 <= 0.0;\n                bool _11600;\n                if (!_11593)\n                {\n                    _11600 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11600 = _11593;\n                }\n                float _11601;\n                if (_11600)\n                {\n                    _11601 = fa_mesh_fs_params[8].y * _11529;\n                }\n                else\n                {\n                    _11601 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11529, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11628;\n                if (abs(_11519) < 0.001000000047497451305389404296875)\n                {\n                    _11628 = _11540;\n                }\n                else\n                {\n                    _11628 = (_11601 - _11568) / _11519;\n                }\n                tau += (_11450 * max(_11628, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11438 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11676 = fa_tr_blend;\n    float _11680 = max(_11676, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11680;\n    if (_11680 > 0.0)\n    {\n        float _11686 = 1.0 - fa_tr_blend;\n        result /= vec3(_11686);\n        _11804 *= _11686;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_33 = result;\n        vec3 _11703 = fa_retro_depth(param_33);\n        result = _11703;\n    }\n    fa_frag_color = vec4(result, _11804);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_724",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2399",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_724",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2399",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_724",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2399",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_724",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2399",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _660;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _660 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _660 = uv;\n    }\n    return _660;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0)\n    {\n        _201 = (-1.0) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    vec4 _220 = fa_vt_texel(param);\n    vec2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    vec2 _244 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _247 = fract(uv);\n    vec2 _262 = min(floor((_247 * _244) * vec2(0.0078125)), ceil(_244 * vec2(0.0078125)) - vec2(1.0));\n    int _278 = (int(_225.x) + (int(_262.y) * int(_225.y))) + int(_262.x);\n    int param_1 = (_213 + 8) + (_278 >> 2);\n    vec4 _287 = fa_vt_texel(param_1);\n    int _291 = _278 & 3;\n    float _295;\n    if (_291 == 0)\n    {\n        _295 = _287.x;\n    }\n    else\n    {\n        float _303;\n        if (_291 == 1)\n        {\n            _303 = _287.y;\n        }\n        else\n        {\n            float _311;\n            if (_291 == 2)\n            {\n                _311 = _287.z;\n            }\n            else\n            {\n                _311 = _287.w;\n            }\n            _303 = _311;\n        }\n        _295 = _303;\n    }\n    float _325 = max(_295 - 1.0, 0.0);\n    float _330 = floor(_325 * 0.000244140625);\n    float _335 = _325 - (_330 * 4096.0);\n    float _340 = floor(_335 * 0.015625);\n    vec2 _356 = max(floor(info.yz * exp2(-_330)), vec2(1.0));\n    return vec4((((vec2(_335 - (_340 * 64.0), _340) * 136.0) + vec2(4.0)) + clamp((_247 * _356) - (min(floor(_262 * exp2(float(level) - _330)), ceil(_356 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _356 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _413 = dx * info.yz;\n    vec2 _418 = dy * info.yz;\n    float _422 = dot(_413, _413);\n    float _426 = dot(_418, _418);\n    float _448 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _459 = clamp((0.5 * log2(max(max(min(_422, _426), max(_422, _426) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _448);\n    float _462 = floor(_459);\n    weight = _459 - _462;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_462);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_462 + 1.0, _448));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _489 = dx * tap.zw;\n    vec2 _494 = dy * tap.zw;\n    float _502 = max(length(_489), length(_494)) * side;\n    float _506;\n    if (_502 > 4.0)\n    {\n        _506 = 4.0 / _502;\n    }\n    else\n    {\n        _506 = 1.0;\n    }\n    return vec4(_489 * _506, _494 * _506);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _548 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _554 = min(_548, vec2(128.0) - _548);\n    vec3 _569 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _579 = bvec3(min(_554.x, _554.y) < 2.0);\n    return vec4(vec3(_579.x ? vec3(0.0).x : _569.x, _579.y ? vec3(0.0).y : _569.y, _579.z ? vec3(0.0).z : _569.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _636 = fa_linear_to_srgb(param);\n        c = _636;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _644 = fa_srgb_to_linear(param_1);\n            c = _644;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    vec3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    vec3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    vec3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _687 = dFdx(i.uv);\n    vec2 _691 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _687;\n        vec2 param_3 = _691;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _687;\n        vec2 param_9 = _691;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _733 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _687;\n        vec2 param_13 = _691;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _744 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _733.xy, _733.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _744.xy, _744.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _803 = fa_tex_fix(param_21, param_22);\n    vec4 _1960 = base_t;\n    _1960.x = _803.x;\n    _1960.y = _803.y;\n    _1960.z = _803.z;\n    base_t = _1960;\n    vec4 _818 = (_1960 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1892 = i.world_normal;\n    vec2 _1915 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _840 = dFdx(i.uv);\n        vec2 _844 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _840;\n            vec2 param_26 = _844;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _840;\n            vec2 param_32 = _844;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _883 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _840;\n            vec2 param_36 = _844;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _894 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _883.xy, _883.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _894.xy, _894.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _953 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_953 * 2.0) - vec3(1.0);\n        bool _960 = fa_mesh_fs_params[58].w > 0.5;\n        bool _967;\n        if (_960)\n        {\n            _967 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _967 = _960;\n        }\n        if (_967)\n        {\n            _1915 = m.xy;\n        }\n        else\n        {\n            vec3 _976 = m;\n            vec2 _978 = _976.xy * fa_mesh_fs_params[6].x;\n            vec3 _1969 = _976;\n            _1969.x = _978.x;\n            _1969.y = _978.y;\n            m = _1969;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1969;\n            _1892 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _992 = dFdx(i.uv);\n    vec2 _996 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _992;\n        vec2 param_51 = _996;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _992;\n        vec2 param_57 = _996;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1035 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _992;\n        vec2 param_61 = _996;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1046 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1035.xy, _1035.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1046.xy, _1046.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1104 = fa_tex_fix(param_69, param_70);\n    vec4 _1973 = mrt;\n    _1973.x = _1104.x;\n    _1973.y = _1104.y;\n    _1973.z = _1104.z;\n    mrt = _1973;\n    vec2 _1130 = dFdx(i.uv);\n    vec2 _1134 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1130;\n        vec2 param_74 = _1134;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1130;\n        vec2 param_80 = _1134;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1173 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1130;\n        vec2 param_84 = _1134;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1184 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1173.xy, _1173.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1184.xy, _1184.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1244 = fa_tex_fix(param_92, param_93);\n    vec2 _1256 = dFdx(i.uv);\n    vec2 _1260 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1256;\n        vec2 param_97 = _1260;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1256;\n        vec2 param_103 = _1260;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1299 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1256;\n        vec2 param_107 = _1260;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1310 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1299.xy, _1299.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1310.xy, _1310.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1380 = fa_tex_fix(param_115, param_116);\n    float _1897 = fa_mesh_fs_params[20].x;\n    float _1898 = fa_mesh_fs_params[20].y;\n    float _1901 = fa_mesh_fs_params[20].z;\n    float _1900 = fa_mesh_fs_params[21].w;\n    float _1903 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1897 *= _1244.y;\n            _1898 *= _1244.z;\n            _1900 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1901 *= mrt.x;\n            _1903 *= mrt.w;\n        }\n    }\n    return Surface(_818.xyz, _818.w, _1892, clamp(fa_mesh_fs_params[5].x * _1104.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1104.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1244.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1380), _1897, _1898, fa_mesh_fs_params[21].xyz, _1900, _1901, fa_mesh_fs_params[20].w, _1903, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1915);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1763 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1763 = -_1763;\n    }\n    vec2 param = fa_uv;\n    vec2 _1548 = fa_retro_uv(param);\n    bool _1556 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1564;\n    if (_1556)\n    {\n        _1564 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1564 = _1556;\n    }\n    vec4 _1565;\n    if (_1564)\n    {\n        _1565 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1565 = fa_mesh_fs_params[0];\n    }\n    vec3 _1578 = normalize(_1565.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1763, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1763, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1593 = normalize(param_3.normal);\n    vec3 _1608 = normalize(vec3(dot(fa_pre_r0, _1593), dot(fa_pre_r1, _1593), dot(fa_pre_r2, _1593)));\n    float _1620 = _1608.z;\n    vec2 e = _1608.xy / vec2((abs(_1608.x) + abs(_1608.y)) + abs(_1620));\n    if (_1620 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1663 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1670;\n    if (_1663)\n    {\n        _1670 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    if (_1670)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_654",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_654",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_654",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_654",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
