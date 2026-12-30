{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6834;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6834 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6834 = uv;\n    }\n    return _6834;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1660 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1667;\n    if (!_1660)\n    {\n        _1667 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1667 = _1660;\n    }\n    bool _1675;\n    if (!_1667)\n    {\n        _1675 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1675 = _1667;\n    }\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    bool _1689;\n    if (!_1682)\n    {\n        _1689 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1689 = _1682;\n    }\n    if (_1689)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1699 = vec4(world_pos, 1.0);\n    float _1705 = dot(fa_mesh_fs_params[16], _1699);\n    if (!(_1705 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1727 = vec2(dot(fa_mesh_fs_params[14], _1699), dot(fa_mesh_fs_params[15], _1699)) / vec2(_1705);\n    int _1731 = int(fa_mesh_fs_params[18].x);\n    int _1735 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1735) + clamp(int(floor(((_1727.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1735 - 1)) * _1731)) + clamp(int(floor(((_1727.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1731 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1811 = fa_cluster_texel(param);\n    return ivec2(int(_1811.x), int(_1811.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6147 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6150 = fwidth(_6147);\n    bool _6153 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6160;\n    if (!_6153)\n    {\n        _6160 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6160 = _6153;\n    }\n    if (_6160)\n    {\n        fa_rt_slope = min(1.5 * _6150, 0.100000001490116119384765625 * _6147);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6175 = fa_cluster_lookup(param);\n    fa_cl_slot = _6175.x;\n    fa_cl_local = _6175.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6411;\n    if (info.x < 0.0)\n    {\n        _6411 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6411 = info.x;\n    }\n    int _6422 = int(_6411);\n    int param = _6422 + (level >> 1);\n    vec4 _6429 = fa_vt_texel(param);\n    vec2 _6434;\n    if ((level & 1) == 0)\n    {\n        _6434 = _6429.xy;\n    }\n    else\n    {\n        _6434 = _6429.zw;\n    }\n    vec2 _6452 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6455 = fract(uv);\n    vec2 _6469 = min(floor((_6455 * _6452) * vec2(0.0078125)), ceil(_6452 * vec2(0.0078125)) - vec2(1.0));\n    int _6485 = (int(_6434.x) + (int(_6469.y) * int(_6434.y))) + int(_6469.x);\n    int param_1 = (_6422 + 8) + (_6485 >> 2);\n    vec4 _6493 = fa_vt_texel(param_1);\n    int _6496 = _6485 & 3;\n    float _6500;\n    if (_6496 == 0)\n    {\n        _6500 = _6493.x;\n    }\n    else\n    {\n        float _6508;\n        if (_6496 == 1)\n        {\n            _6508 = _6493.y;\n        }\n        else\n        {\n            float _6516;\n            if (_6496 == 2)\n            {\n                _6516 = _6493.z;\n            }\n            else\n            {\n                _6516 = _6493.w;\n            }\n            _6508 = _6516;\n        }\n        _6500 = _6508;\n    }\n    float _6530 = max(_6500 - 1.0, 0.0);\n    float _6535 = floor(_6530 * 0.000244140625);\n    float _6540 = _6530 - (_6535 * 4096.0);\n    float _6544 = floor(_6540 * 0.015625);\n    vec2 _6560 = max(floor(info.yz * exp2(-_6535)), vec2(1.0));\n    return vec4((((vec2(_6540 - (_6544 * 64.0), _6544) * 136.0) + vec2(4.0)) + clamp((_6455 * _6560) - (min(floor(_6469 * exp2(float(level) - _6535)), ceil(_6560 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6560 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6613 = dx * info.yz;\n    vec2 _6618 = dy * info.yz;\n    float _6622 = dot(_6613, _6613);\n    float _6626 = dot(_6618, _6618);\n    float _6647 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6656 = clamp((0.5 * log2(max(max(min(_6622, _6626), max(_6622, _6626) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6647);\n    float _6659 = floor(_6656);\n    weight = _6656 - _6659;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6659);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6659 + 1.0, _6647));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6686 = dx * tap.zw;\n    vec2 _6691 = dy * tap.zw;\n    float _6699 = max(length(_6686), length(_6691)) * side;\n    float _6703;\n    if (_6699 > 4.0)\n    {\n        _6703 = 4.0 / _6699;\n    }\n    else\n    {\n        _6703 = 1.0;\n    }\n    return vec4(_6686 * _6703, _6691 * _6703);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6745 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6751 = min(_6745, vec2(128.0) - _6745);\n    vec3 _6765 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6773 = bvec3(min(_6751.x, _6751.y) < 2.0);\n    return vec4(vec3(_6773.x ? vec3(0.0).x : _6765.x, _6773.y ? vec3(0.0).y : _6765.y, _6773.z ? vec3(0.0).z : _6765.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6818 = fa_linear_to_srgb(param);\n        c = _6818;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6826 = fa_srgb_to_linear(param_1);\n            c = _6826;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _530;\n    if (i.front_facing)\n    {\n        _530 = i.world_normal;\n    }\n    else\n    {\n        _530 = -i.world_normal;\n    }\n    vec3 _554 = normalize(i.world_tangent.xyz - (_530 * dot(_530, i.world_tangent.xyz)));\n    vec3 _581 = normalize(((_554 * m.x) + ((cross(_530, _554) * i.world_tangent.w) * m.y)) + (_530 * m.z));\n    vec3 _584;\n    if (i.front_facing)\n    {\n        _584 = _581;\n    }\n    else\n    {\n        _584 = -_581;\n    }\n    return _584;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6963 = dFdx(i.uv);\n    vec2 _6967 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6963;\n        vec2 param_3 = _6967;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6963;\n        vec2 param_9 = _6967;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7007 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6963;\n        vec2 param_13 = _6967;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7018 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7007.xy, _7007.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7018.xy, _7018.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7077 = fa_tex_fix(param_21, param_22);\n    vec4 _12403 = base_t;\n    _12403.x = _7077.x;\n    _12403.y = _7077.y;\n    _12403.z = _7077.z;\n    base_t = _12403;\n    vec4 _7091 = (_12403 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12128 = i.world_normal;\n    vec2 _12151 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7111 = dFdx(i.uv);\n        vec2 _7115 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7111;\n            vec2 param_26 = _7115;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7111;\n            vec2 param_32 = _7115;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7154 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7111;\n            vec2 param_36 = _7115;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7165 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7154.xy, _7154.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7165.xy, _7165.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7224 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7224 * 2.0) - vec3(1.0);\n        bool _7231 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7238;\n        if (_7231)\n        {\n            _7238 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7238 = _7231;\n        }\n        if (_7238)\n        {\n            _12151 = m.xy;\n        }\n        else\n        {\n            vec3 _7247 = m;\n            vec2 _7249 = _7247.xy * fa_mesh_fs_params[6].x;\n            vec3 _12412 = _7247;\n            _12412.x = _7249.x;\n            _12412.y = _7249.y;\n            m = _12412;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12412;\n            _12128 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7263 = dFdx(i.uv);\n    vec2 _7267 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7263;\n        vec2 param_51 = _7267;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7263;\n        vec2 param_57 = _7267;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7306 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7263;\n        vec2 param_61 = _7267;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7317 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7306.xy, _7306.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7317.xy, _7317.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7375 = fa_tex_fix(param_69, param_70);\n    vec4 _12416 = mrt;\n    _12416.x = _7375.x;\n    _12416.y = _7375.y;\n    _12416.z = _7375.z;\n    mrt = _12416;\n    vec2 _7399 = dFdx(i.uv);\n    vec2 _7403 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7399;\n        vec2 param_74 = _7403;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7399;\n        vec2 param_80 = _7403;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7442 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7399;\n        vec2 param_84 = _7403;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7453 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7442.xy, _7442.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7453.xy, _7453.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7512 = fa_tex_fix(param_92, param_93);\n    vec2 _7524 = dFdx(i.uv);\n    vec2 _7528 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7524;\n        vec2 param_97 = _7528;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7524;\n        vec2 param_103 = _7528;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7567 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7524;\n        vec2 param_107 = _7528;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7578 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7567.xy, _7567.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7578.xy, _7578.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7648 = fa_tex_fix(param_115, param_116);\n    float _12133 = fa_mesh_fs_params[20].x;\n    float _12134 = fa_mesh_fs_params[20].y;\n    float _12137 = fa_mesh_fs_params[20].z;\n    float _12136 = fa_mesh_fs_params[21].w;\n    float _12139 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12133 *= _7512.y;\n            _12134 *= _7512.z;\n            _12136 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12137 *= mrt.x;\n            _12139 *= mrt.w;\n        }\n    }\n    return Surface(_7091.xyz, _7091.w, _12128, clamp(fa_mesh_fs_params[5].x * _7375.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7375.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7512.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7648), _12133, _12134, fa_mesh_fs_params[21].xyz, _12136, _12137, fa_mesh_fs_params[20].w, _12139, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12151);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10520 = fa_light_texel(param);\n    vec2 _10525;\n    if ((level & 1) == 0)\n    {\n        _10525 = _10520.xy;\n    }\n    else\n    {\n        _10525 = _10520.zw;\n    }\n    vec2 _10543 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10557 = min(floor((uv * _10543) * vec2(0.0078125)), ceil(_10543 * vec2(0.0078125)) - vec2(1.0));\n    int _10573 = (int(_10525.x) + (int(_10557.y) * int(_10525.y))) + int(_10557.x);\n    int param_1 = (base_levels + 8) + (_10573 >> 2);\n    vec4 _10581 = fa_light_texel(param_1);\n    int _10584 = _10573 & 3;\n    float _10588;\n    if (_10584 == 0)\n    {\n        _10588 = _10581.x;\n    }\n    else\n    {\n        float _10596;\n        if (_10584 == 1)\n        {\n            _10596 = _10581.y;\n        }\n        else\n        {\n            float _10604;\n            if (_10584 == 2)\n            {\n                _10604 = _10581.z;\n            }\n            else\n            {\n                _10604 = _10581.w;\n            }\n            _10596 = _10604;\n        }\n        _10588 = _10596;\n    }\n    float _10618 = max(_10588 - 1.0, 0.0);\n    float _10622 = floor(_10618 * 0.000244140625);\n    float _10627 = _10618 - (_10622 * 4096.0);\n    float _10631 = floor(_10627 * 0.015625);\n    vec2 _10647 = max(floor(g0.yz * exp2(-_10622)), vec2(1.0));\n    return vec4(((vec2(_10627 - (_10631 * 64.0), _10631) * 136.0) + vec2(4.0)) + clamp((uv * _10647) - (min(floor(_10557 * exp2(float(level) - _10622)), ceil(_10647 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10647);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10694 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10694 - 1;\n    vec4 _10699 = fa_light_texel(param);\n    int param_1 = _10694;\n    vec4 _10704 = fa_light_texel(param_1);\n    int param_2 = _10694 + 1;\n    vec4 _10709 = fa_light_texel(param_2);\n    int param_3 = _10694 + 2;\n    vec4 _10714 = fa_light_texel(param_3);\n    int param_4 = _10694 + 3;\n    vec4 _10719 = fa_light_texel(param_4);\n    int param_5 = _10694 + 4;\n    vec4 _10724 = fa_light_texel(param_5);\n    vec4 _10730 = vec4(world, 1.0);\n    float _10737 = dot(_10704, _10730);\n    vec3 _10744 = dFdx(world);\n    vec3 _10747 = dFdy(world);\n    vec2 _10752 = _10719.xy;\n    vec2 _10755 = (vec3(dot(_10699, _10730), _10737, dot(_10709, _10730)).xz * _10752) + vec2(0.5);\n    bool _10759 = any(lessThan(_10755, vec2(0.0)));\n    bool _10766;\n    if (!_10759)\n    {\n        _10766 = any(greaterThan(_10755, vec2(1.0)));\n    }\n    else\n    {\n        _10766 = _10759;\n    }\n    if (_10766)\n    {\n        return;\n    }\n    vec3 _10772 = _10699.xyz;\n    vec3 _10776 = _10709.xyz;\n    vec2 _10784 = _10714.yz;\n    vec2 _10785 = (vec2(dot(_10772, _10744), dot(_10776, _10744)) * _10752) * _10784;\n    vec2 _10801 = (vec2(dot(_10772, _10747), dot(_10776, _10747)) * _10752) * _10784;\n    float _10805 = dot(_10785, _10785);\n    float _10809 = dot(_10801, _10801);\n    vec4 param_6 = _10714;\n    int param_7 = int(_10714.x + 0.5);\n    vec2 param_8 = _10755;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10805, _10809), max(_10805, _10809) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10719.z - 1.0));\n    vec4 _10842 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10847 = _10842.xy - vec2(0.5);\n    vec2 _10850 = floor(_10847);\n    ivec2 _10851 = ivec2(_10850);\n    vec2 _10862 = _10847 - _10850;\n    vec4 _10869 = texelFetch(fa_emissive_tex_fa_smp, _10851, 0);\n    vec4 _10877 = texelFetch(fa_emissive_tex_fa_smp, _10851 + ivec2(1, 0), 0);\n    vec4 _10885 = texelFetch(fa_emissive_tex_fa_smp, _10851 + ivec2(0, 1), 0);\n    vec4 _10893 = texelFetch(fa_emissive_tex_fa_smp, _10851 + ivec2(1), 0);\n    ivec2 _10900 = _10851 + ivec2(int(_10714.w + 0.5), 0);\n    vec4 _10902 = texelFetch(fa_emissive_tex_fa_smp, _10900, 0);\n    vec4 _10912 = texelFetch(fa_emissive_tex_fa_smp, _10900 + ivec2(1, 0), 0);\n    vec4 _10922 = texelFetch(fa_emissive_tex_fa_smp, _10900 + ivec2(0, 1), 0);\n    vec4 _10932 = texelFetch(fa_emissive_tex_fa_smp, _10900 + ivec2(1), 0);\n    float _10943 = ((_10869.w * 65280.0) + (_10902.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10952 = ((_10877.w * 65280.0) + (_10912.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10961 = ((_10885.w * 65280.0) + (_10922.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10970 = ((_10893.w * 65280.0) + (_10932.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10977 = _10862.x;\n    float _10985 = _10862.y;\n    float _10988 = _10724.y;\n    float _11003 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10737 - (_10724.x + (mix(mix(_10943, _10952, _10977), mix(_10961, _10970, _10977), _10985) * _10988))) * _10724.z);\n    if (_11003 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11014 = vec4(_10977);\n    vec4 _11024 = vec4(_10985);\n    vec4 _11025 = mix(mix(_10869, _10877, _11014), mix(_10885, _10893, _11014), _11024);\n    vec4 _11042 = mix(mix(_10902, _10912, _11014), mix(_10922, _10932, _11014), _11024);\n    vec2 _11052 = vec2(1.0) / max(_10752 * _10842.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11090 = (_11042.xy * 2.0) - vec2(1.0);\n    vec3 _11110 = (normalize(vec3(-((mix(_10952 - _10943, _10970 - _10961, _10985) * _10988) / _11052.x), 1.0, -((mix(_10961 - _10943, _10970 - _10952, _10977) * _10988) / _11052.y))) * sqrt(max(1.0 - dot(_11090, _11090), 0.0))) + vec3(_11090.x, 0.0, _11090.y);\n    vec3 _11135;\n    if (_10719.w > 0.5)\n    {\n        vec3 param_10 = _11025.xyz;\n        float param_11 = 1.0;\n        vec3 _11142 = fa_tex_fix(param_10, param_11);\n        _11135 = _11142;\n    }\n    else\n    {\n        _11135 = _11025.xyz;\n    }\n    vec3 _11148 = vec3(_11003);\n    s.albedo = mix(s.albedo, _11135, _11148);\n    s.normal = normalize(mix(s.normal, normalize(((_10772 * _11110.x) + (_10704.xyz * _11110.y)) + (_10776 * _11110.z)), _11148));\n    s.roughness = mix(s.roughness, _11042.z, _11003);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1891 = rect.zw - rect.xy;\n    vec2 _1895 = _1891 * atlas;\n    vec2 _1899 = ddx * _1895;\n    vec2 _1903 = ddy * _1895;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1891), clamp(0.5 * log2(max(max(dot(_1899, _1899), dot(_1903, _1903)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1936 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1943;\n    if (!_1936)\n    {\n        _1943 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1943 = _1936;\n    }\n    if (_1943)\n    {\n        return;\n    }\n    vec3 _1949 = dFdx(world_pos);\n    vec3 _1952 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1956 = fa_cluster_texel(param);\n    int _1960 = int(_1956.w);\n    if (_1960 < 1)\n    {\n        return;\n    }\n    int _1970 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1970;\n    vec4 _1974 = fa_light_texel(param_1);\n    vec2 _1977 = _1974.yz;\n    int _1981 = int(_1974.w);\n    int param_2 = _1970 + 1;\n    vec4 _1986 = fa_light_texel(param_2);\n    float _1987 = _1986.x;\n    int _1993 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1997 = int(_1956.z);\n    vec3 _2262;\n    for (int k = 0; k < _1960; k++)\n    {\n        int _2010 = _1997 + k;\n        int param_3 = _1981 + (_2010 >> 2);\n        int _2027 = (_1970 + 2) + (int(fa_light_texel(param_3)[_2010 & 3]) * 7);\n        int param_4 = _2027 + 6;\n        vec4 _2032 = fa_light_texel(param_4);\n        if (((int(_2032.w + 0.5) >> _1993) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2027;\n        vec4 _2047 = fa_light_texel(param_5);\n        int param_6 = _2027 + 1;\n        vec4 _2052 = fa_light_texel(param_6);\n        int param_7 = _2027 + 2;\n        vec4 _2057 = fa_light_texel(param_7);\n        vec3 _2060 = _2047.xyz;\n        float _2065 = dot(_2060, world_pos) + _2047.w;\n        vec3 _2067 = _2052.xyz;\n        float _2072 = dot(_2067, world_pos) + _2052.w;\n        vec3 _2074 = _2057.xyz;\n        float _2079 = dot(_2074, world_pos) + _2057.w;\n        bool _2084 = abs(_2065) > 0.5;\n        bool _2092;\n        if (!_2084)\n        {\n            _2092 = abs(_2072) > 0.5;\n        }\n        else\n        {\n            _2092 = _2084;\n        }\n        bool _2100;\n        if (!_2092)\n        {\n            _2100 = abs(_2079) > 0.5;\n        }\n        else\n        {\n            _2100 = _2092;\n        }\n        if (_2100)\n        {\n            continue;\n        }\n        float _2115 = clamp(dot(geo_normal, normalize(_2074)) * _2032.z, 0.0, 1.0);\n        if (_2115 <= 0.0)\n        {\n            continue;\n        }\n        float _2135 = (clamp((0.5 - abs(_2079)) * 10.0, 0.0, 1.0) * _2115) * _2032.x;\n        vec2 _2143 = vec2(_2065 + 0.5, 0.5 - _2072);\n        vec2 _2153 = vec2(dot(_2060, _1949), dot(_2067, _1949));\n        vec2 _2163 = vec2(dot(_2060, _1952), dot(_2067, _1952));\n        int param_8 = _2027 + 5;\n        vec4 _2168 = fa_light_texel(param_8);\n        int param_9 = _2027 + 3;\n        vec4 _2173 = fa_light_texel(param_9);\n        int param_10 = _2027 + 4;\n        vec4 _2178 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2168.xyz;\n        bool _2188 = _2173.z > _2173.x;\n        if (_2188)\n        {\n            vec4 param_11 = _2173;\n            vec2 param_12 = _2143;\n            vec2 param_13 = _1977;\n            vec2 param_14 = _2153;\n            vec2 param_15 = _2163;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1987 > 0.5) && (_1987 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2214 = fa_dc_to_linear(param_16);\n                vec4 _12229 = tx;\n                _12229.x = _2214.x;\n                _12229.y = _2214.y;\n                _12229.z = _2214.z;\n                tx = _12229;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2135 * tex_a) * _2168.w, 0.0, 1.0)));\n        if (_2178.z > _2178.x)\n        {\n            vec4 param_17 = _2178;\n            vec2 param_18 = _2143;\n            vec2 param_19 = _1977;\n            vec2 param_20 = _2153;\n            vec2 param_21 = _2163;\n            vec4 _2258 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1987 > 1.5)\n            {\n                vec3 param_22 = _2258.xyz;\n                vec3 _2268 = fa_dc_to_srgb(param_22);\n                _2262 = _2268;\n            }\n            else\n            {\n                _2262 = _2258.xyz;\n            }\n            vec3 _2277 = (_2262 * 2.0) - vec3(1.0);\n            vec2 _2282 = _2277.xy * _2032.y;\n            vec3 _2304 = (normalize(_2060) * _2282.x) + (normalize(_2067) * _2282.y);\n            vec3 _2307 = normalize(normal);\n            normal = normalize(mix(_2307, normalize((_2307 * max(_2277.z, 0.0500000007450580596923828125)) + (_2304 - (_2307 * dot(_2307, _2304)))), vec3(clamp(_2135 * (_2188 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7983 = ix < org.x;\n    bool _7992;\n    if (!_7983)\n    {\n        _7992 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7992 = _7983;\n    }\n    bool _8000;\n    if (!_7992)\n    {\n        _8000 = iz < org.y;\n    }\n    else\n    {\n        _8000 = _7992;\n    }\n    bool _8009;\n    if (!_8000)\n    {\n        _8009 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8009 = _8000;\n    }\n    if (_8009)\n    {\n        return 0.0;\n    }\n    int _8019 = ((ix & 31) * 32) + (iz & 31);\n    int _8024 = base + (_8019 >> 2);\n    vec4 _8035 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8024 & 1023, _8024 >> 10), 0);\n    int _8038 = _8019 & 3;\n    float _8042;\n    if (_8038 == 0)\n    {\n        _8042 = _8035.x;\n    }\n    else\n    {\n        float _8050;\n        if (_8038 == 1)\n        {\n            _8050 = _8035.y;\n        }\n        else\n        {\n            float _8058;\n            if (_8038 == 2)\n            {\n                _8058 = _8035.z;\n            }\n            else\n            {\n                _8058 = _8035.w;\n            }\n            _8050 = _8058;\n        }\n        _8042 = _8050;\n    }\n    return float(y < (_8042 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8088 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8093 = _8088.xz - vec2(0.5);\n    vec2 _8096 = floor(_8093);\n    vec2 _8100 = _8093 - _8096;\n    int _8104 = int(_8096.x);\n    int _8108 = int(_8096.y);\n    int _8112 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8120 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8104;\n    int param_1 = _8108;\n    float _8128 = _8088.y;\n    float param_2 = _8128;\n    int param_3 = _8112;\n    ivec2 param_4 = _8120;\n    int _8136 = _8104 + 1;\n    int param_5 = _8136;\n    int param_6 = _8108;\n    float param_7 = _8128;\n    int param_8 = _8112;\n    ivec2 param_9 = _8120;\n    int _8150 = _8108 + 1;\n    int param_10 = _8104;\n    int param_11 = _8150;\n    float param_12 = _8128;\n    int param_13 = _8112;\n    ivec2 param_14 = _8120;\n    int param_15 = _8136;\n    int param_16 = _8150;\n    float param_17 = _8128;\n    int param_18 = _8112;\n    ivec2 param_19 = _8120;\n    float _8180 = _8100.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8180), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8180), _8100.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7770 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7780 = _7770 + vec3(dot(_7770, _7770.yzx + vec3(33.3300018310546875)));\n    return fract((_7780.x + _7780.y) * _7780.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7794 = floor(p);\n    vec2 _7797 = fract(p);\n    vec2 _7805 = (_7797 * _7797) * (vec2(3.0) - (_7797 * 2.0));\n    vec2 _7810 = mod(_7794, vec2(period));\n    vec2 _7817 = mod(_7794 + vec2(1.0), vec2(period));\n    vec2 param = _7810;\n    vec2 param_1 = vec2(_7817.x, _7810.y);\n    float _7829 = _7805.x;\n    vec2 param_2 = vec2(_7810.x, _7817.y);\n    vec2 param_3 = _7817;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7829), mix(fa_hash21(param_2), fa_hash21(param_3), _7829), _7805.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7872 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7872 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7880 = xz * 3.0;\n    vec2 _7886 = mod(floor(_7880), vec2(3840.0));\n    vec2 param = _7886 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7904 = fract(_7880) - vec2(0.5);\n    vec2 param_1 = _7886 + vec2(3.0);\n    vec2 param_2 = _7886 + vec2(29.0);\n    vec2 _7922 = _7904 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7886 + vec2(17.0);\n    float _7934 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7937 = length(_7922);\n    float _7942 = _7937 - (_7934 * 0.3499999940395355224609375);\n    return (_7922 / vec2(max(_7937, 9.9999997473787516355514526367188e-05))) * ((sin(_7942 * 70.0) * (((1.0 - _7934) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7942)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7904.x), abs(_7904.y))))) * _7872);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8196 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8196;\n    float _8200 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8200;\n    float _8204 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8204;\n    if (((_8196 <= 0.0) && (_8200 <= 0.0)) && (_8204 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8222 = 1.0 - fa_shelter(param);\n    float _8224 = wet;\n    float _8225 = _8224 * _8222;\n    wet = _8225;\n    float _8227 = snow;\n    float _8228 = _8227 * _8222;\n    snow = _8228;\n    float _8230 = pud;\n    float _8231 = _8230 * _8222;\n    pud = _8231;\n    if (((_8225 <= 0.0) && (_8228 <= 0.0)) && (_8231 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8246 = s.normal;\n    float _8250 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8246).y);\n    float _8253 = s.metallic;\n    float _8255 = 1.0 - clamp(_8253, 0.0, 1.0);\n    float _8259 = 1.0 - _8250;\n    float _8260 = wet * _8259;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8260) * _8255));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8260);\n    float _8283 = (0.300000011920928955078125 * _8260) * _8255;\n    if (_8283 > s.clearcoat)\n    {\n        s.clearcoat = _8283;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8296;\n    if (pud > 0.0)\n    {\n        _8296 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8296 = 0.0;\n    }\n    if (_8296 > 0.0)\n    {\n        vec2 _8314 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8314 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8314 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8348 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8296) * _8259;\n        if (_8348 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8348));\n            float _8363 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8363 > 0.0)\n            {\n                vec2 param_5 = _8314;\n                float param_6 = _8363;\n                float param_7 = fa_footprint;\n                vec2 _8375 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8375.x, 0.0, _8375.y) * _8348);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8348));\n            s.metallic *= (1.0 - _8348);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8348);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8348);\n            s.clearcoat = max(s.clearcoat, _8348);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8250 * 0.949999988079071044921875));\n    s.metallic *= _8259;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8250);\n    s.clearcoat *= _8259;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9083 = float(3 << rootLevel);\n    float span = _9083;\n    vec3 _9089 = floor(rel / vec3(_9083));\n    bool _9092 = any(lessThan(_9089, vec3(0.0)));\n    bool _9100;\n    if (!_9092)\n    {\n        _9100 = any(greaterThanEqual(_9089, dims));\n    }\n    else\n    {\n        _9100 = _9092;\n    }\n    if (_9100)\n    {\n        return 0;\n    }\n    int _9120 = int((_9089.x + (dims.x * (_9089.y + (dims.y * _9089.z)))) + 0.5);\n    int param = base + (_9120 / 4);\n    int code = int(fa_light_texel(param)[_9120 & 3]);\n    vec3 org = _9089 * span;\n    int _9138 = rootLevel + 2;\n    for (int k = 0; (k < _9138) && (code > 0); k++)\n    {\n        float _9151 = span;\n        float _9152 = _9151 * 0.5;\n        span = _9152;\n        vec3 _9154 = org;\n        vec3 _9159 = step(_9154 + vec3(_9152), rel);\n        org = _9154 + (_9159 * _9152);\n        int _9177 = int(((_9159.x + (2.0 * _9159.y)) + (4.0 * _9159.z)) + 0.5);\n        int param_1 = (base + code) + (_9177 / 4);\n        code = int(fa_light_texel(param_1)[_9177 & 3]);\n    }\n    int _9194;\n    if (code < 0)\n    {\n        _9194 = -code;\n    }\n    else\n    {\n        _9194 = 0;\n    }\n    return _9194;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5567 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5570 = _5567.x;\n    float _5572 = _5567.z;\n    vec2 e = vec2(_5570, _5572);\n    if (_5567.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5572)) * ((_5570 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5570)) * ((_5572 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9209 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9217 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9225 = fa_light_texel(param_2);\n    float _9229 = max(_9209.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9237 = (fa_world_pos - _9209.xyz) / vec3(_9229);\n    int _9244 = region + int(_9225.x + 0.5);\n    int param_3 = _9244;\n    vec3 param_4 = _9237;\n    vec3 param_5 = _9217.xyz;\n    int param_6 = int(_9217.w + 0.5);\n    int _9258 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9258 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9272 = _9237 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9276 = _9244 + _9258;\n    int param_7 = _9276;\n    vec4 _9278 = fa_light_texel(param_7);\n    bool _9282 = _9278.x < 0.0;\n    int _9285;\n    if (_9282)\n    {\n        _9285 = min(int(_9278.y + 0.5), 8);\n    }\n    else\n    {\n        _9285 = 1;\n    }\n    float _9299 = 0.3257350027561187744140625 * n.y;\n    float _9303 = 0.3257350027561187744140625 * n.z;\n    float _9307 = 0.3257350027561187744140625 * n.x;\n    float _9314 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9321 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9330 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9337 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9350 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9360 = 8 + int(_9225.w);\n    int _9372;\n    float _9528;\n    float _9541;\n    float _9555;\n    for (int i = 0; i < _9285; i++)\n    {\n        if (_9282)\n        {\n            int param_8 = (_9276 + 1) + (i / 4);\n            _9372 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9372 = _9258;\n        }\n        vec4 brick = _9278;\n        if (_9282)\n        {\n            int param_9 = _9244 + _9372;\n            brick = fa_light_texel(param_9);\n        }\n        int _9405 = int(brick.x + 0.5);\n        int _9408 = _9405 & 15;\n        float _9412 = float(1 << _9408);\n        bool _9415 = !_9282;\n        bool _9421;\n        if (_9415)\n        {\n            _9421 = (_9405 & 16) != 0;\n        }\n        else\n        {\n            _9421 = _9415;\n        }\n        bool _9425 = (_9405 & 32) != 0;\n        vec3 spot = _9237;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9282)\n        {\n            vec3 _9434 = spot;\n            vec3 _9443 = clamp(_9434, brick.yzw, brick.yzw + vec3(3.0 * _9412));\n            float _9450 = 1.0 - (length(_9434 - _9443) / _9412);\n            within = _9450;\n            spot = _9443;\n            if (!(_9450 > 0.0))\n            {\n                continue;\n            }\n            float _9460 = 1.0 - within;\n            pull = within / max(_9460 * _9460, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9229 * _9412;\n            info.x = float(_9408);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9487 = (spot - brick.yzw) / vec3(_9412);\n        vec3 _9490 = floor(_9487);\n        vec3 _9491 = clamp(_9490, vec3(0.0), vec3(2.0));\n        vec3 _9496 = clamp(_9487 - _9491, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9360; k++)\n        {\n            float _9514 = float(k & 1);\n            float _9518 = float((k >> 1) & 1);\n            float _9522 = float((k >> 2) & 1);\n            if (_9514 > 0.5)\n            {\n                _9528 = _9496.x;\n            }\n            else\n            {\n                _9528 = 1.0 - _9496.x;\n            }\n            if (_9518 > 0.5)\n            {\n                _9541 = _9496.y;\n            }\n            else\n            {\n                _9541 = 1.0 - _9496.y;\n            }\n            if (_9522 > 0.5)\n            {\n                _9555 = _9496.z;\n            }\n            else\n            {\n                _9555 = 1.0 - _9496.z;\n            }\n            float w = (_9528 * _9541) * _9555;\n            vec3 _9569 = _9491 + vec3(_9514, _9518, _9522);\n            int _9582 = int(((_9569.x + (4.0 * _9569.y)) + (16.0 * _9569.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9244 + _9372) + 1) + (_9582 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9602 = int(blocks[_9582 & 3]);\n            if (_9602 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9602 < 0))\n            {\n                continue;\n            }\n            vec2 _9629 = vec2(float(_9602 % 102) * 10.0, 1024.0 + (float(_9602 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9425)\n            {\n                vec2 param_11 = _9629 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9652 = ((_9272 - (brick.yzw + (_9569 * _9412))) * _9229) - moved;\n            float _9655 = length(_9652);\n            if (_9655 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9664 = _9652 / vec3(_9655);\n                float _9671 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9664, n)) * 0.5);\n                w *= (_9671 * _9671);\n                if (!_9421)\n                {\n                    vec3 param_12 = _9664;\n                    vec2 param_13 = (_9629 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9692 = fa_gi_fetch(param_13);\n                    float _9699 = min(_9655 / _9225.y, 1.0);\n                    float _9702 = _9692.x;\n                    if (_9699 > _9702)\n                    {\n                        float _9715 = max(_9692.y - (_9702 * _9702), 0.0);\n                        float _9720 = _9699 - _9702;\n                        float _9729 = _9715 / max(_9715 + (_9720 * _9720), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9729 * _9729) * _9729);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9629 + vec2(0.5, 10.5);\n            vec4 _9749 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9629 + vec2(1.5, 10.5);\n            vec4 _9754 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9629 + vec2(2.5, 10.5);\n            vec4 _9759 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9629 + vec2(3.5, 10.5);\n            vec4 _9764 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9629 + vec2(4.5, 10.5);\n            vec4 _9769 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9629 + vec2(5.5, 10.5);\n            vec4 _9774 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9629 + vec2(6.5, 10.5);\n            here += ((((((((((_9749.xyz * 0.2820948064327239990234375) + (vec3(_9749.w, _9754.xy) * _9299)) + (vec3(_9754.zw, _9759.x) * _9303)) + (_9759.yzw * _9307)) + (_9764.xyz * _9314)) + (vec3(_9764.w, _9769.xy) * _9321)) + (vec3(_9769.zw, _9774.x) * _9330)) + (_9774.yzw * _9337)) + (fa_gi_fetch(param_20).xyz * _9350)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9865 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9865 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9865 / total));\n        weights += _9865;\n        if (_9415 || (_9865 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9490, vec3(1.0)), 2.0);\n        }\n        if (_9282 && (_9865 > strongest))\n        {\n            strongest = _9865;\n            spacing = _9229 * _9412;\n            info.x = float(_9408);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9225.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9939 = !moving;\n    bool _9946;\n    if (_9939)\n    {\n        _9946 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9946 = _9939;\n    }\n    if (_9946)\n    {\n        return;\n    }\n    vec4 _9951 = slot;\n    float _9953 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9951;\n    spacing = _9953;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9962 = left * layer.w;\n    bool _9965 = !(left > 0.001000000047497451305389404296875);\n    bool _9972;\n    if (!_9965)\n    {\n        _9972 = !(_9962 > 0.0);\n    }\n    else\n    {\n        _9972 = _9965;\n    }\n    if (_9972)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9962);\n    left -= _9962;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9990 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9995 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9995) && (i < 8); i++)\n    {\n        int param = _9990;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10038 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10038;\n        if (!(_10038.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9995 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5547 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5547;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5663 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5668 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5663 > 0.0005000000237487256526947021484375)\n    {\n        if (_5668)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5663;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5663;\n        }\n    }\n    bool _5719 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5719)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5750 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5750)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5668 || _5719) || _5750)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8464 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8469 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8474 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8479 = fa_light_texel(param_3);\n    bool _8482 = _8479.z < 0.5;\n    bool _8490;\n    if (!_8482)\n    {\n        _8490 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8490 = _8482;\n    }\n    if (_8490)\n    {\n        return vec3(0.0);\n    }\n    float _8497 = max(_8464.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8500 = _8469.xyz;\n    vec3 _8504 = _8464.xyz;\n    vec3 _8508 = (fa_world_pos - _8504) / vec3(_8497);\n    vec3 _8517 = min(_8508 + vec3(0.5), (_8500 - vec3(0.5)) - _8508);\n    float _8526 = min(_8517.x, min(_8517.y, _8517.z));\n    if (!(_8526 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8541 = _8500 - vec3(1.0);\n    vec3 _8542 = clamp(_8508, vec3(0.0), _8541);\n    vec3 _8550 = min(floor(_8542), max(_8500 - vec3(2.0), vec3(0.0)));\n    vec3 _8554 = _8542 - _8550;\n    vec3 _8566 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8497));\n    int _8571 = int(_8474.y + 0.5);\n    float _8576 = 0.3257350027561187744140625 * n.y;\n    float _8580 = 0.3257350027561187744140625 * n.z;\n    float _8584 = 0.3257350027561187744140625 * n.x;\n    float _8591 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8598 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8607 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8614 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8627 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8634 = 8 + int(_8479.w);\n    float _8661;\n    float _8674;\n    float _8688;\n    for (int k = 0; k < _8634; k++)\n    {\n        float _8647 = float(k & 1);\n        float _8651 = float((k >> 1) & 1);\n        float _8655 = float((k >> 2) & 1);\n        if (_8647 > 0.5)\n        {\n            _8661 = _8554.x;\n        }\n        else\n        {\n            _8661 = 1.0 - _8554.x;\n        }\n        if (_8651 > 0.5)\n        {\n            _8674 = _8554.y;\n        }\n        else\n        {\n            _8674 = 1.0 - _8554.y;\n        }\n        if (_8655 > 0.5)\n        {\n            _8688 = _8554.z;\n        }\n        else\n        {\n            _8688 = 1.0 - _8554.z;\n        }\n        float _8698 = (_8661 * _8674) * _8688;\n        if (!(_8698 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8711 = min(_8550 + vec3(_8647, _8651, _8655), _8541);\n        int _8731 = int(((_8474.x + _8711.x) + (_8469.x * (_8711.y + (_8469.y * _8711.z)))) + 0.5);\n        vec2 _8745 = vec2(float(_8731 % _8571) * 10.0, 1024.0 + (float(_8731 / _8571) * 11.0));\n        vec2 param_4 = _8745 + vec2(9.5, 10.5);\n        vec4 _8753 = fa_gi_fetch(param_4);\n        bool _8756 = _8753.y < 0.5;\n        bool _8765;\n        if (!_8756)\n        {\n            _8765 = _8753.x > _8479.y;\n        }\n        else\n        {\n            _8765 = _8756;\n        }\n        if (_8765)\n        {\n            continue;\n        }\n        vec3 _8777 = _8566 - (_8504 + (_8711 * _8497));\n        float _8780 = length(_8777);\n        vec3 _8786 = _8777 / vec3(max(_8780, 9.9999997473787516355514526367188e-05));\n        float _8796 = max(9.9999997473787516355514526367188e-05, (dot(-_8786, n) + 1.0) * 0.5);\n        float w = _8698 * (_8796 * _8796);\n        vec3 param_5 = _8786;\n        vec2 param_6 = (_8745 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8816 = fa_gi_fetch(param_6);\n        float _8823 = _8780 / max(_8474.z, 9.9999997473787516355514526367188e-05);\n        float _8826 = _8816.x;\n        if (_8823 > _8826)\n        {\n            float _8839 = max(_8816.y - (_8826 * _8826), 0.0);\n            float _8844 = _8823 - _8826;\n            float _8853 = _8839 / max(_8839 + (_8844 * _8844), 9.9999999600419720025001879548654e-13);\n            w *= ((_8853 * _8853) * _8853);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8745 + vec2(0.5, 10.5);\n        vec2 param_8 = _8745 + vec2(1.5, 10.5);\n        vec2 param_9 = _8745 + vec2(2.5, 10.5);\n        vec2 param_10 = _8745 + vec2(3.5, 10.5);\n        vec2 param_11 = _8745 + vec2(4.5, 10.5);\n        vec2 param_12 = _8745 + vec2(5.5, 10.5);\n        vec2 param_13 = _8745 + vec2(6.5, 10.5);\n        vec2 param_14 = _8745 + vec2(7.5, 10.5);\n        vec2 param_15 = _8745 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8576)) + (fa_gi_fetch(param_9).xyz * _8580)) + (fa_gi_fetch(param_10).xyz * _8584)) + (fa_gi_fetch(param_11).xyz * _8591)) + (fa_gi_fetch(param_12).xyz * _8598)) + (fa_gi_fetch(param_13).xyz * _8607)) + (fa_gi_fetch(param_14).xyz * _8614)) + (fa_gi_fetch(param_15).xyz * _8627)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8526 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8980;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8980 = _8479.x;\n    }\n    else\n    {\n        _8980 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8474.w * _8980);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9000 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9008;\n    if (_9000)\n    {\n        _9008 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9008 = _9000;\n    }\n    vec4 _9009;\n    if (_9008)\n    {\n        _9009 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9009 = fa_mesh_fs_params[0];\n    }\n    vec3 _9021 = normalize(_9009.xyz - fa_world_pos);\n    int _9026 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9031 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9031) && (k < 8); k++)\n    {\n        int param = _9026 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9021;\n        vec3 _9056 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9061 = param_3 * left;\n        acc += (_9056 * _9061);\n        left -= _9061;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10339 = 1.0 - fa_pv_cover;\n    float left = _10339;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10339 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10354 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10354;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10395 = vec4(fa_world_pos, 1.0);\n        vec2 _10414 = vec2(dot(fa_mesh_fs_params[26], _10395), dot(fa_mesh_fs_params[27], _10395)) / vec2(max(dot(fa_mesh_fs_params[28], _10395), 9.9999997473787516355514526367188e-05));\n        float _10423;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10423 = (_10414.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10423 = 0.5 - (_10414.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10414.x * 0.5) + 0.5, _10423) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6077;\n    if (fa_lm.z > 0.5)\n    {\n        _6077 = 0.0;\n    }\n    else\n    {\n        _6077 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6093 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6077 >= 1.0) && (!_6093))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6108 = fa_light_texel(param_1);\n    bool _6123;\n    if (_6093)\n    {\n        _6123 = (int(_6108.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6123 = _6093;\n    }\n    if (_6123)\n    {\n        return 0.0;\n    }\n    bool _6128 = _6077 < 1.0;\n    bool _6134;\n    if (_6128)\n    {\n        _6134 = _6108.w > 0.5;\n    }\n    else\n    {\n        _6134 = _6128;\n    }\n    return _6134 ? _6077 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _890 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _903 = (c - (ru * hx)) - p;\n        vec3 _909 = ru * (2.0 * hx);\n        float _915 = max(dot(_909, _909), 9.9999999392252902907785028219223e-09);\n        float _919 = dot(_903, _909);\n        float t = clamp((-_919) / _915, 0.0, 1.0);\n        if (_890)\n        {\n            float _934 = dot(r, _909);\n            float _940 = _915 - (_934 * _934);\n            if (abs(_940) > (9.9999997473787516355514526367188e-06 * _915))\n            {\n                t = clamp(((dot(r, _903) * _934) - _919) / _940, 0.0, 1.0);\n            }\n        }\n        return (p + _903) + (_909 * t);\n    }\n    vec3 q = p;\n    float _972 = dot(r, axis);\n    bool _980;\n    if (_890)\n    {\n        _980 = abs(_972) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _980 = _890;\n    }\n    if (_980)\n    {\n        float _990 = dot(c - p, axis) / _972;\n        if (_990 > 0.0)\n        {\n            q = p + (r * _990);\n        }\n    }\n    vec3 _1003 = q - c;\n    vec2 xy = vec2(dot(_1003, ru), dot(_1003, uu));\n    if (shape > 0.5)\n    {\n        float _1018 = length(xy);\n        if (_1018 > hx)\n        {\n            xy *= (hx / _1018);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _809 = dot(d, right);\n    float _813 = dot(d, up);\n    float _824;\n    if (((_809 * _809) + (_813 * _813)) > 1.0000000133514319600180897396058e-10)\n    {\n        _824 = atan(_813, _809) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _824 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_824 - floor(_824)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _596 = abs(d);\n    float _598 = _596.x;\n    float _600 = _596.y;\n    bool _601 = _598 >= _600;\n    bool _609;\n    if (_601)\n    {\n        _609 = _598 >= _596.z;\n    }\n    else\n    {\n        _609 = _601;\n    }\n    int _610;\n    if (_609)\n    {\n        _610 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _623;\n        if (_600 >= _596.z)\n        {\n            _623 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _623 = (d.z > 0.0) ? 4 : 5;\n        }\n        _610 = _623;\n    }\n    return _610;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1056 = fa_light_base(param);\n    bool _1060 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1056;\n    vec4 _1064 = fa_light_texel(param_1);\n    int param_2 = _1056 + 1;\n    vec4 _1069 = fa_light_texel(param_2);\n    float _1072 = _1069.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1082 = _1060 && (_1072 > 2.5);\n    fa_light_is_area = _1082;\n    bool _1084 = _1072 < 0.5;\n    vec3 l;\n    if (_1084)\n    {\n        l = normalize(_1064.xyz);\n        if (_1060)\n        {\n            int param_3 = _1056 + 6;\n            vec4 _1098 = fa_light_texel(param_3);\n            if (_1098.z > 0.5)\n            {\n                int param_4 = _1056 + 4;\n                vec4 _1108 = fa_light_texel(param_4);\n                int param_5 = _1056 + 5;\n                vec4 _1113 = fa_light_texel(param_5);\n                vec2 param_6 = _1098.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1108.xyz) * _1108.w, (-dot(world_pos, _1113.xyz)) * _1113.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1143 = _1064.xyz;\n        vec3 _1145 = _1143 - world_pos;\n        vec3 to_light = _1145;\n        float _1148 = length(_1145);\n        float reach = _1148;\n        bool front = true;\n        if (_1082)\n        {\n            int param_8 = _1056 + 7;\n            reach = max(_1148 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1056 + 4;\n            vec4 _1172 = fa_light_texel(param_9);\n            int param_10 = _1056 + 5;\n            vec4 _1177 = fa_light_texel(param_10);\n            int param_11 = _1056 + 6;\n            vec4 _1182 = fa_light_texel(param_11);\n            float _1183 = _1182.w;\n            int param_12 = _1056 + 2;\n            vec3 _1190 = normalize(fa_light_texel(param_12).xyz);\n            bool _1192 = _1183 > 1.5;\n            bool _1200;\n            if (!_1192)\n            {\n                _1200 = dot(_1190, to_light) < 0.0;\n            }\n            else\n            {\n                _1200 = _1192;\n            }\n            front = _1200;\n            vec3 r = vec3(0.0);\n            bool _1206 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1217;\n            if (_1206)\n            {\n                _1217 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1217 = _1206;\n            }\n            vec4 _1218;\n            if (_1217)\n            {\n                _1218 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1218 = fa_mesh_fs_params[0];\n            }\n            vec3 _1231 = _1218.xyz - world_pos;\n            bool _1235 = dot(n, n) > 0.5;\n            bool _1243;\n            if (_1235)\n            {\n                _1243 = dot(_1231, _1231) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1243 = _1235;\n            }\n            if (_1243)\n            {\n                r = reflect(-normalize(_1231), normalize(n));\n            }\n            vec3 param_13 = _1143;\n            vec3 param_14 = _1190;\n            vec3 param_15 = _1172.xyz;\n            vec3 param_16 = _1177.xyz;\n            float param_17 = _1172.w;\n            float param_18 = _1177.w;\n            float param_19 = _1183;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1279 = length(to_light);\n        dist = _1279;\n        l = to_light / vec3(max(_1279, 9.9999997473787516355514526367188e-05));\n        float _1293 = reach / max(_1064.w, 0.001000000047497451305389404296875);\n        float _1299 = clamp(1.0 - (_1293 * _1293), 0.0, 1.0);\n        float _1301;\n        if (front)\n        {\n            _1301 = _1299 * _1299;\n        }\n        else\n        {\n            _1301 = 0.0;\n        }\n        atten = _1301;\n        bool _1312 = _1072 < 2.5;\n        if ((_1072 > 1.5) && _1312)\n        {\n            int param_22 = _1056 + 2;\n            vec4 _1320 = fa_light_texel(param_22);\n            float _1330 = _1320.w;\n            int param_23 = _1056 + 3;\n            vec4 _1335 = fa_light_texel(param_23);\n            float _1336 = _1335.x;\n            float cos_inner = _1336;\n            if (_1336 > 1.5)\n            {\n                cos_inner = mix(_1330, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1330, cos_inner, dot(-l, normalize(_1320.xyz)));\n        }\n        if (_1060 && (_1072 < 1.5))\n        {\n            int param_24 = _1056 + 6;\n            vec4 _1360 = fa_light_texel(param_24);\n            if (_1360.z > 0.5)\n            {\n                vec3 _1368 = -to_light;\n                int param_25 = _1056 + 4;\n                int param_26 = _1056 + 5;\n                vec3 _1382 = fa_light_texel(param_25).xyz;\n                vec3 _1386 = fa_light_texel(param_26).xyz;\n                vec3 _1395 = vec3(dot(_1368, _1382), dot(_1368, _1386), dot(_1368, cross(_1382, _1386)));\n                vec3 param_27 = _1395;\n                int _1399 = fa_cube_face(param_27);\n                int param_28 = _1399;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1426 = vec2(dot(_1395, cross(param_29, param_30)), dot(_1395, param_30)) / vec2(max(dot(_1395, param_29), 9.9999997473787516355514526367188e-05));\n                int _1430 = _1399 / 3;\n                vec2 param_31 = _1360.xy + (vec2(float(_1399 - (_1430 * 3)), float(_1430)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1426.x), 0.5 - (0.5 * _1426.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1056 + 7;\n            vec4 _1460 = fa_light_texel(param_33);\n            if (_1460.z > 0.5)\n            {\n                int param_34 = _1056 + 2;\n                int param_35 = _1056 + 4;\n                int param_36 = _1056 + 5;\n                vec2 param_37 = _1460.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1060 && _1312)\n            {\n                int param_42 = _1056 + 6;\n                vec4 _1507 = fa_light_texel(param_42);\n                int param_43 = _1056 + 7;\n                vec4 _1512 = fa_light_texel(param_43);\n                bool _1515 = _1507.z > 0.5;\n                bool _1522;\n                if (!_1515)\n                {\n                    _1522 = _1512.z > 0.5;\n                }\n                else\n                {\n                    _1522 = _1515;\n                }\n                if (_1522)\n                {\n                    int param_44 = _1056 + 2;\n                    vec4 _1529 = fa_light_texel(param_44);\n                    vec3 _1533 = normalize(_1529.xyz);\n                    int param_45 = _1056 + 4;\n                    vec4 _1538 = fa_light_texel(param_45);\n                    int param_46 = _1056 + 5;\n                    vec4 _1543 = fa_light_texel(param_46);\n                    if (_1515)\n                    {\n                        vec3 _1551 = -to_light;\n                        float _1558 = _1529.w;\n                        float _1574 = 0.5 / max(dot(_1551, _1533) * (sqrt(max(1.0 - (_1558 * _1558), 0.0)) / max(_1558, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1507.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1551, _1538.xyz) * _1574), 0.5 - (dot(_1551, _1543.xyz) * _1574));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1512.z > 0.5)\n                    {\n                        vec2 param_49 = _1512.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1533;\n                        vec3 param_52 = _1538.xyz;\n                        vec3 param_53 = _1543.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12082 = _1069.xyz * atten;\n    if (_1060)\n    {\n        _12082 *= fa_light_tint;\n    }\n    int _1642;\n    if (_1084)\n    {\n        _1642 = 0;\n    }\n    else\n    {\n        _1642 = ((_1072 > 1.5) && (_1072 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12082, atten, 1.0, dist, _1642);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5037 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5044 = texelFetch(fa_screen_tex_fa_shadow_smp, _5037, 0);\n    bool _5047 = _5044.w > 0.5;\n    bool _5057;\n    if (_5047)\n    {\n        _5057 = abs(d - _5044.x) <= tol;\n    }\n    else\n    {\n        _5057 = _5047;\n    }\n    if (_5057)\n    {\n        best = min(best, mod(floor(_5044.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5037;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3233 = int(face.y + 0.5);\n    int _3244 = 32 >> _3233;\n    int _3247 = 32 >> ((want < _3233) ? _3233 : want);\n    int n = _3247;\n    vec2 _3259 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3271 = ivec2(clamp(floor(_3259 * float(_3247)), vec2(0.0), vec2(float(_3247 - 1))));\n    ivec2 page = _3271;\n    int _3289 = (((((_3244 * _3244) - (_3247 * _3247)) * 4) / 3) + (_3271.y * _3247)) + _3271.x;\n    int param = int(face.x + 0.5) + (_3289 >> 2);\n    vec4 _3299 = fa_light_texel(param);\n    int _3302 = _3289 & 3;\n    float _3306;\n    if (_3302 == 0)\n    {\n        _3306 = _3299.x;\n    }\n    else\n    {\n        float _3314;\n        if (_3302 == 1)\n        {\n            _3314 = _3299.y;\n        }\n        else\n        {\n            float _3322;\n            if (_3302 == 2)\n            {\n                _3322 = _3299.z;\n            }\n            else\n            {\n                _3322 = _3299.w;\n            }\n            _3314 = _3322;\n        }\n        _3306 = _3314;\n    }\n    if (_3306 < 0.5)\n    {\n        return -1;\n    }\n    int _3341 = int(_3306 + 0.5);\n    int _3345 = (_3341 >> 14) & 15;\n    int _3347 = 32 >> _3345;\n    n = _3347;\n    float _3350 = float(_3347);\n    page = ivec2(clamp(floor(_3259 * _3350), vec2(0.0), vec2(float(_3347 - 1))));\n    int _3362 = (_3341 & 16383) - 1;\n    int _3367 = int(fa_shadows[44].w + 0.5);\n    float _3378 = ((2.0 * face.z) * q.z) / (_3350 * 128.0);\n    float _3383;\n    if (biases.y > 0.0)\n    {\n        _3383 = biases.y;\n    }\n    else\n    {\n        _3383 = 1.5 * _3378;\n    }\n    vec3 _3397 = q + (dq * _3383);\n    float _3405 = _3397.z;\n    int _3425 = _3362 / _3367;\n    vec2 _3435 = vec2(float(_3362 - (_3425 * _3367)), float(_3425)) * 136.0;\n    uv = ((_3435 + vec2(4.0)) + clamp(((((_3397.xy / vec2((2.0 * face.z) * max(_3405, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3435 + vec2(0.5)) / fa_shadows[46].xy, (_3435 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3465;\n    if (biases.x > 0.0)\n    {\n        _3465 = biases.x;\n    }\n    else\n    {\n        _3465 = 1.5 * _3378;\n    }\n    z = vec4(_3405 - (_3465 * (1.0 + (0.5 * biases.z))), _3378, (_3378 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3341 >> 18);\n    return _3345;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2445 = fa_shadow_depth(param, param_1);\n    float _2449;\n    if (conv.x < 0.5)\n    {\n        _2449 = _2445;\n    }\n    else\n    {\n        _2449 = (conv.y * conv.z) / (conv.z - (_2445 * (conv.z - conv.y)));\n    }\n    return _2449;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2347;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2347 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2347 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2347, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2495 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2501 = vec2(cos(_2495), sin(_2495));\n    vec2 dir = _2501;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2510;\n        if (k < 0.0)\n        {\n            _2510 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2510 = k;\n        }\n        float _2533 = clamp((_2510 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2551 = sqrt((float(i) + 0.5) * 0.0625) * _2533;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2551));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2565 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2565 < (zr - (_2551 * plane)))\n            {\n                sum += _2565;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2593 = sum / cnt;\n        float _2603;\n        if (k < 0.0)\n        {\n            _2603 = (-k) / max(_2593, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2603 = k;\n        }\n        fa_shadow_want = ((max(zr - _2593, 0.0) * unit) * _2603) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2501;\n    }\n    float lit = 0.0;\n    int _2637 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2637; i_1++)\n    {\n        float _2656 = sqrt((float(i_1) + 0.5) / float(_2637)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2656));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2656 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2637);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3499 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3506;\n    if (!_3499)\n    {\n        _3506 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3506 = _3499;\n    }\n    if (_3506)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3519 = fa_light_texel(param);\n    float _3520 = _3519.x;\n    if (_3520 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3529 = int(_3520 + 0.5);\n    int param_1 = _3529;\n    vec4 _3533 = fa_light_texel(param_1);\n    int param_2 = _3529 + 1;\n    vec4 _3538 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3541 = _3533.y;\n    if (_3541 > 0.0)\n    {\n        float _3558 = 1.0 - smoothstep(0.75 * _3541, _3541, length(world - fa_shadows[27].xyz));\n        fade = _3558;\n        if (_3558 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3566 = _3533.x;\n    bool _3567 = _3566 > 2.5;\n    int face = 0;\n    bool _3571 = _3566 > 3.5;\n    bool _3583;\n    if (!_3571)\n    {\n        bool _3576 = !_3567;\n        bool _3582;\n        if (_3576)\n        {\n            _3582 = _3566 > 1.5;\n        }\n        else\n        {\n            _3582 = _3576;\n        }\n        _3583 = _3582;\n    }\n    else\n    {\n        _3583 = _3571;\n    }\n    if (_3583)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3597 = clamp(dot(n, l), 0.0, 1.0);\n    float _3603 = sqrt(1.0 - (_3597 * _3597));\n    int _3608 = int(_3533.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3567)\n    {\n        int param_4 = _3529 + 2;\n        vec4 _3627 = fa_light_texel(param_4);\n        int param_5 = (_3529 + 3) + face;\n        vec4 _3634 = fa_light_texel(param_5);\n        if (_3634.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3645 = world - lpos;\n        vec3 axis;\n        if (_3571)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3645;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3603;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3529 + 4;\n            vec3 _3675 = fa_light_texel(param_12).xyz;\n            int param_13 = _3529 + 5;\n            vec3 _3681 = fa_light_texel(param_13).xyz;\n            int param_14 = _3529 + 6;\n            vec3 _3687 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3645, _3675), dot(_3645, _3681), dot(_3645, _3687));\n            vec3 _3707 = vec3(dot(n, _3675), dot(n, _3681), dot(n, _3687));\n            axis = _3707;\n            dq = _3707 * _3603;\n        }\n        planes = _3627.xy;\n        bool _3717 = q.z < _3627.x;\n        bool _3726;\n        if (!_3717)\n        {\n            _3726 = q.z > planes.y;\n        }\n        else\n        {\n            _3726 = _3717;\n        }\n        bool _3739;\n        if (!_3726)\n        {\n            _3739 = abs(q.x) > (_3627.w * q.z);\n        }\n        else\n        {\n            _3739 = _3726;\n        }\n        bool _3752;\n        if (!_3739)\n        {\n            _3752 = abs(q.y) > (_3627.w * q.z);\n        }\n        else\n        {\n            _3752 = _3739;\n        }\n        if (_3752)\n        {\n            return 1.0;\n        }\n        float _3759 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3538.xy, min(sqrt(1.0 - (_3759 * _3759)) / max(abs(dot(n, _3645)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3634.xy, _3627.w, 0.0);\n        int _3832 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3627.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3538.z)), int(_3634.z + 0.5), 5);\n        own = _3832;\n        bool _3837 = (_3608 == 2) && (_3832 < 5);\n        wide = _3837;\n        tries = _3837 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3846 = (_3529 + 2) + (face * 6);\n        int param_15 = _3846;\n        int param_16 = _3846 + 1;\n        int param_17 = _3846 + 3;\n        vec4 _3860 = fa_light_texel(param_17);\n        int param_18 = _3846 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3846 + 5;\n        vec4 _3869 = fa_light_texel(param_19);\n        float _3881 = _3869.x * max(dot(_3860, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3898 = clamp(dot(n, _3860.xyz), -1.0, 1.0);\n        float _3917 = min(sqrt(1.0 - (_3898 * _3898)) / max(abs(dot(n, world - lpos)) / max(dot(_3860, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3920 = _3538.y;\n        float _3922;\n        if (_3920 > 0.0)\n        {\n            _3922 = _3920;\n        }\n        else\n        {\n            _3922 = 1.5 * _3881;\n        }\n        vec4 _3942 = vec4(world + (n * (_3922 * _3603)), 1.0);\n        float _3946 = dot(_3860, _3942);\n        if (_3946 < _3869.y)\n        {\n            return 1.0;\n        }\n        vec2 _3963 = vec2(dot(fa_light_texel(param_15), _3942), dot(fa_light_texel(param_16), _3942)) / vec2(_3946);\n        uv = _3963;\n        bool _3968 = _3963.x < rect.x;\n        bool _3977;\n        if (!_3968)\n        {\n            _3977 = uv.x > rect.z;\n        }\n        else\n        {\n            _3977 = _3968;\n        }\n        bool _3986;\n        if (!_3977)\n        {\n            _3986 = uv.y < rect.y;\n        }\n        else\n        {\n            _3986 = _3977;\n        }\n        bool _3995;\n        if (!_3986)\n        {\n            _3995 = uv.y > rect.w;\n        }\n        else\n        {\n            _3995 = _3986;\n        }\n        if (_3995)\n        {\n            return 1.0;\n        }\n        float _4001 = _3538.x;\n        float _4003;\n        if (_4001 > 0.0)\n        {\n            _4003 = _4001;\n        }\n        else\n        {\n            _4003 = 1.5 * _3881;\n        }\n        z = vec4(_3946 - (_4003 * (1.0 + (0.5 * _3917))), _3881, (_3881 * min(_3917, 3.0)) * 0.5, 0.0);\n        planes = _3869.yz;\n    }\n    float s = -1.0;\n    int _4043;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4075;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3567)\n        {\n            if (wide)\n            {\n                _4043 = min((own + 2), 5);\n            }\n            else\n            {\n                _4043 = own;\n            }\n            int param_20 = _4043;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4064 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4064;\n            if (_4064 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4075 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4075 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3608;\n        float param_37 = _3533.w;\n        float param_38 = _4075;\n        float _4118 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4118 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4118;\n        if (_3567)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4138;\n    if (s < 0.0)\n    {\n        _4138 = 1.0;\n    }\n    else\n    {\n        _4138 = mix(1.0, s, fade);\n    }\n    return _4138;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5077 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5083;\n    if (_5077)\n    {\n        _5083 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5083 = _5077;\n    }\n    bool _5089;\n    if (_5083)\n    {\n        _5089 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5089 = _5083;\n    }\n    if (_5089)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5101 = fa_light_texel(param);\n        float _5102 = _5101.z;\n        if (_5102 > 0.5)\n        {\n            traced = true;\n            float _5115 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5120 = fa_rt_slope;\n            float _5121 = ((0.00200000009499490261077880859375 * _5115) + 0.00999999977648258209228515625) + _5120;\n            vec4 _5127 = vec4(world, 1.0);\n            float _5132 = dot(fa_mesh_fs_params[28], _5127);\n            if (_5132 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5149 = vec2(dot(fa_mesh_fs_params[26], _5127), dot(fa_mesh_fs_params[27], _5127)) / vec2(_5132);\n                float _5154 = (_5149.x * 0.5) + 0.5;\n                float _5158;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5158 = (_5149.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5158 = 0.5 - (_5149.y * 0.5);\n                }\n                bool _5174 = _5154 >= 0.0;\n                bool _5180;\n                if (_5174)\n                {\n                    _5180 = _5154 < 1.0;\n                }\n                else\n                {\n                    _5180 = _5174;\n                }\n                bool _5186;\n                if (_5180)\n                {\n                    _5186 = _5158 >= 0.0;\n                }\n                else\n                {\n                    _5186 = _5180;\n                }\n                bool _5192;\n                if (_5186)\n                {\n                    _5192 = _5158 < 1.0;\n                }\n                else\n                {\n                    _5192 = _5186;\n                }\n                if (_5192)\n                {\n                    ivec2 _5199 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5210 = clamp(ivec2(vec2(_5154, _5158) * fa_mesh_fs_params[24].zw), ivec2(0), _5199 - ivec2(1));\n                    bool _5213 = _5102 < 1.5;\n                    float _5214;\n                    if (_5213)\n                    {\n                        _5214 = 1.0;\n                    }\n                    else\n                    {\n                        _5214 = (_5102 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5228 = texelFetch(fa_screen_tex_fa_shadow_smp, _5210, 0);\n                    bool _5231 = _5228.w > 0.5;\n                    bool _5241;\n                    if (_5231)\n                    {\n                        _5241 = abs(_5115 - _5228.x) <= _5121;\n                    }\n                    else\n                    {\n                        _5241 = _5231;\n                    }\n                    if (_5241)\n                    {\n                        best = mod(floor(_5228.z / _5214), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5210;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5210 + ivec2(-1);\n                        ivec2 param_2 = _5199;\n                        float param_3 = _5115;\n                        float param_4 = _5121;\n                        float param_5 = _5214;\n                        float param_6 = best;\n                        float _5266 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5266;\n                        ivec2 param_7 = _5210 + ivec2(0, -1);\n                        ivec2 param_8 = _5199;\n                        float param_9 = _5115;\n                        float param_10 = _5121;\n                        float param_11 = _5214;\n                        float param_12 = _5266;\n                        float _5281 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5281;\n                        ivec2 param_13 = _5210 + ivec2(1, -1);\n                        ivec2 param_14 = _5199;\n                        float param_15 = _5115;\n                        float param_16 = _5121;\n                        float param_17 = _5214;\n                        float param_18 = _5281;\n                        float _5296 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5296;\n                        ivec2 param_19 = _5210 + ivec2(-1, 0);\n                        ivec2 param_20 = _5199;\n                        float param_21 = _5115;\n                        float param_22 = _5121;\n                        float param_23 = _5214;\n                        float param_24 = _5296;\n                        float _5311 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5311;\n                        ivec2 param_25 = _5210 + ivec2(1, 0);\n                        ivec2 param_26 = _5199;\n                        float param_27 = _5115;\n                        float param_28 = _5121;\n                        float param_29 = _5214;\n                        float param_30 = _5311;\n                        float _5326 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5326;\n                        ivec2 param_31 = _5210 + ivec2(-1, 1);\n                        ivec2 param_32 = _5199;\n                        float param_33 = _5115;\n                        float param_34 = _5121;\n                        float param_35 = _5214;\n                        float param_36 = _5326;\n                        float _5341 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5341;\n                        ivec2 param_37 = _5210 + ivec2(0, 1);\n                        ivec2 param_38 = _5199;\n                        float param_39 = _5115;\n                        float param_40 = _5121;\n                        float param_41 = _5214;\n                        float param_42 = _5341;\n                        float _5356 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5356;\n                        ivec2 param_43 = _5210 + ivec2(1);\n                        ivec2 param_44 = _5199;\n                        float param_45 = _5115;\n                        float param_46 = _5121;\n                        float param_47 = _5214;\n                        float param_48 = _5356;\n                        float _5371 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5371;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5390 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5199.x, 0), 0);\n                        float _5394;\n                        if (_5213)\n                        {\n                            _5394 = _5390.y;\n                        }\n                        else\n                        {\n                            float _5402;\n                            if (_5102 < 2.5)\n                            {\n                                _5402 = _5390.z;\n                            }\n                            else\n                            {\n                                _5402 = _5390.w;\n                            }\n                            _5394 = _5402;\n                        }\n                        if (_5394 < 16777214.0)\n                        {\n                            float param_49 = _5394;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5421 = !traced;\n    bool _5428;\n    if (!_5421)\n    {\n        _5428 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5428 = _5421;\n    }\n    if (_5428)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5441 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5441;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2386;\n    if (i == 0)\n    {\n        _2386 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2404;\n        if (i == 1)\n        {\n            _2404 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2412;\n            if (i == 2)\n            {\n                _2412 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2412 = fa_shadows[24].w;\n            }\n            _2404 = _2412;\n        }\n        _2386 = _2404;\n    }\n    return _2386;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2702 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2707 = clamp(dot(n, l), 0.0, 1.0);\n    float _2713 = sqrt(1.0 - (_2707 * _2707));\n    float _2721 = min(_2713 / max(_2707, 0.20000000298023223876953125), 4.0);\n    float _2726;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2726 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2726 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2751 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2726 * _2713)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2751.xy;\n    z = vec4(0.0);\n    float _2759 = _2751.x;\n    bool _2762 = _2759 < rect.x;\n    bool _2771;\n    if (!_2762)\n    {\n        _2771 = _2759 > rect.z;\n    }\n    else\n    {\n        _2771 = _2762;\n    }\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2751.y < rect.y;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2751.y > rect.w;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2796;\n    if (!_2789)\n    {\n        _2796 = _2751.z > 1.0;\n    }\n    else\n    {\n        _2796 = _2789;\n    }\n    if (_2796)\n    {\n        return false;\n    }\n    float _2805;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2805 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2805 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2751.z - ((_2805 * (1.0 + (0.5 * _2721))) / _2702), fa_shadows[ci * 1 + 20].x, _2702, ((fa_shadows[ci * 1 + 20].x * min(_2721, 3.0)) * 0.5) / _2702);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2855 = fa_vsm_texel(param);\n    int _2858 = entry & 3;\n    float _2861;\n    if (_2858 == 0)\n    {\n        _2861 = _2855.x;\n    }\n    else\n    {\n        float _2869;\n        if (_2858 == 1)\n        {\n            _2869 = _2855.y;\n        }\n        else\n        {\n            float _2877;\n            if (_2858 == 2)\n            {\n                _2877 = _2855.z;\n            }\n            else\n            {\n                _2877 = _2855.w;\n            }\n            _2869 = _2877;\n        }\n        _2861 = _2869;\n    }\n    return _2861;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2904 = 0.125 * exp2(float(level));\n    float _2910 = exp2(float(got - level));\n    float _2933 = _2904 * _2910;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2904)) + vec2(0.5))) / vec2(_2910)) * _2933), _2933, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2952 = 0.125 * exp2(float(level));\n    vec2 _2961 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2952));\n    float _2963 = _2961.x;\n    bool _2964 = _2963 < 0.0;\n    bool _2971;\n    if (!_2964)\n    {\n        _2971 = _2961.y < 0.0;\n    }\n    else\n    {\n        _2971 = _2964;\n    }\n    bool _2978;\n    if (!_2971)\n    {\n        _2978 = _2963 >= 64.0;\n    }\n    else\n    {\n        _2978 = _2971;\n    }\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2961.y >= 64.0;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    if (_2985)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3001 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2961)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3001.y * 64) + _3001.x;\n    float _3013 = fa_vsm_entry(param, param_1);\n    if (_3013 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3025 = (int(_3013 + 0.5) >> 14) & 15;\n    if (_3025 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3025;\n        vec2 param_4 = _2961;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3013);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2961 * _2952), _2952, _3013);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3062 = int(found.w + 0.5);\n    int _3070 = (_3062 & 16383) - 1;\n    int _3076 = int(fa_shadows[44].w + 0.5);\n    float _3080 = found.z * 0.0078125;\n    float _3085;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3085 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3085 = found.z * 0.01171875;\n    }\n    float _3098 = _3085 * b.z;\n    int _3124 = _3070 / _3076;\n    vec2 _3135 = vec2(float(_3070 - (_3124 * _3076)), float(_3124)) * 136.0;\n    uv = ((_3135 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3098)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3135 + vec2(0.5)) / fa_shadows[46].xy, (_3135 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3169 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3174;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3174 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3174 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3098)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3174 * (1.0 + (0.5 * b.w))) / _3169), _3080, _3169, ((_3080 * min(b.w, 3.0)) * 0.5) / _3169);\n    fa_vsm_fresh = float(_3062 >> 18);\n    return (_3062 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4158 = int(fa_shadows[25].x + 0.5);\n    if (_4158 < 1)\n    {\n        return 1.0;\n    }\n    bool _4167 = fa_shadows[29].y > 0.5;\n    float _4177 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4180;\n    if (_4167)\n    {\n        _4180 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4158 - 1;\n        _4180 = fa_shadow_split_at(param);\n    }\n    if (_4177 > _4180)\n    {\n        return 1.0;\n    }\n    int _4202 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4167)\n    {\n        int _4219 = int(fa_shadows[45].w + 0.5);\n        float _4234 = log2(max(((fa_shadows[45].x * _4177) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4239 = clamp(int(floor(_4234)), 0, _4219);\n        own = _4239;\n        if (((fa_shadows[25].y > 0.0) && (_4234 > 0.0)) && (_4239 < _4219))\n        {\n            t = clamp((fract(_4234) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4264 = (_4202 == 2) && (own < _4219);\n        wide = _4264;\n        int _4266;\n        if (_4264)\n        {\n            _4266 = min((own + 2), _4219);\n        }\n        else\n        {\n            _4266 = own;\n        }\n        m = _4266;\n        end = _4219 + 1;\n        tries = _4219 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4282 = _4158 > 1;\n        bool _4289;\n        if (_4282)\n        {\n            _4289 = _4177 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4289 = _4282;\n        }\n        if (_4289)\n        {\n            m = 1;\n        }\n        bool _4293 = _4158 > 2;\n        bool _4300;\n        if (_4293)\n        {\n            _4300 = _4177 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4300 = _4293;\n        }\n        if (_4300)\n        {\n            m = 2;\n        }\n        bool _4304 = _4158 > 3;\n        bool _4311;\n        if (_4304)\n        {\n            _4311 = _4177 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4311 = _4304;\n        }\n        if (_4311)\n        {\n            m = 3;\n        }\n        int _4315 = min(_4158, 4);\n        end = _4315;\n        tries = _4315;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4167)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4351 = clamp(dot(n, l), 0.0, 1.0);\n        float _4357 = sqrt(1.0 - (_4351 * _4351));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4357, min(_4357 / max(_4351, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4450;\n    int _4521;\n    float _4549;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4167)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4404 = fa_vsm_page_at(param_1, param_2);\n            float _4406 = _4404.w;\n            bool _4407 = _4406 >= 0.0;\n            has = _4407;\n            none = (_4406 > (-1.5)) && (!_4407);\n            if (_4407)\n            {\n                vec4 param_3 = _4404;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4427 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4427;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4443 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4443;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4450 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4450 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4202;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4450;\n            float _4492 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4492;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4521 = end;\n            }\n            else\n            {\n                _4521 = m + 1;\n            }\n            m = _4521;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4167)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4549 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4549 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4568 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4549, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4177 - (fa_shadow_split_at(param_29) - _4568)) / _4568, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4167)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4167)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4617 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4177 - (fa_shadows[24].x - _4617)) / _4617, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4638;\n        if ((found + 1) < _4158)\n        {\n            _4638 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4638 = 1.0;\n        }\n        s = mix(s, _4638, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4828 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4834;\n    if (_4828)\n    {\n        _4834 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4834 = _4828;\n    }\n    if (_4834)\n    {\n        float _4848 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4856 = vec4(fa_world_pos, 1.0);\n        float _4862 = dot(fa_mesh_fs_params[28], _4856);\n        if (_4862 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4881 = vec2(dot(fa_mesh_fs_params[26], _4856), dot(fa_mesh_fs_params[27], _4856)) / vec2(_4862);\n            float _4886 = (_4881.x * 0.5) + 0.5;\n            float _4890;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4890 = (_4881.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4890 = 0.5 - (_4881.y * 0.5);\n            }\n            bool _4906 = _4886 >= 0.0;\n            bool _4912;\n            if (_4906)\n            {\n                _4912 = _4886 < 1.0;\n            }\n            else\n            {\n                _4912 = _4906;\n            }\n            bool _4918;\n            if (_4912)\n            {\n                _4918 = _4890 >= 0.0;\n            }\n            else\n            {\n                _4918 = _4912;\n            }\n            bool _4924;\n            if (_4918)\n            {\n                _4924 = _4890 < 1.0;\n            }\n            else\n            {\n                _4924 = _4918;\n            }\n            if (_4924)\n            {\n                ivec2 _4940 = clamp(ivec2(vec2(_4886, _4890) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4948 = texelFetch(fa_screen_tex_fa_shadow_smp, _4940, 0);\n                bool _4951 = _4948.w > 0.5;\n                bool _4967;\n                if (_4951)\n                {\n                    _4967 = abs(_4848 - _4948.x) <= (((0.00200000009499490261077880859375 * _4848) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4967 = _4951;\n                }\n                if (_4967)\n                {\n                    rt_hit = true;\n                    rt_vis = _4948.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4987 = texelFetch(fa_screen_tex_fa_shadow_smp, _4940 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4988 = _4987.x;\n                        if (_4988 < 16777214.0)\n                        {\n                            float param = _4988;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5001 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5001)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5014 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5014;\n    }\n    if (rt_hit)\n    {\n        float _5019;\n        if (_5001)\n        {\n            _5019 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5019 = rt_vis;\n        }\n        return _5019;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5803 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5810;\n    if (!_5803)\n    {\n        _5810 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5810 = _5803;\n    }\n    if (_5810)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5823 = fa_light_texel(param);\n    float _5824 = _5823.y;\n    float len = _5824;\n    if (_5824 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5834 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5842;\n    if (_5834)\n    {\n        _5842 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5842 = _5834;\n    }\n    vec4 _5843;\n    if (_5842)\n    {\n        _5843 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5843 = fa_mesh_fs_params[0];\n    }\n    float _5854 = length(world - _5843.xyz);\n    float _5863 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5854);\n    if (_5863 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5869 = len;\n    float _5872 = min(_5869, 0.89999997615814208984375 * dist);\n    len = _5872;\n    float _5878 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5854);\n    float _5883 = _5878 + (0.5 * _5872);\n    vec3 _5889 = world + (gn * _5878);\n    float _5891 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5952;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5906 = (float(k) + _5891) * 0.083333335816860198974609375;\n        vec3 _5914 = _5889 + (l * (_5906 * len));\n        vec4 _5920 = vec4(_5914, 1.0);\n        float _5925 = dot(fa_mesh_fs_params[28], _5920);\n        if (_5925 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5943 = vec2(dot(fa_mesh_fs_params[26], _5920), dot(fa_mesh_fs_params[27], _5920)) / vec2(_5925);\n        float _5947 = _5943.x * 0.5;\n        float _5948 = _5947 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5952 = (_5943.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5952 = 0.5 - (_5943.y * 0.5);\n        }\n        bool _5968 = _5948 < 0.0;\n        bool _5975;\n        if (!_5968)\n        {\n            _5975 = _5948 >= 1.0;\n        }\n        else\n        {\n            _5975 = _5968;\n        }\n        bool _5982;\n        if (!_5975)\n        {\n            _5982 = _5952 < 0.0;\n        }\n        else\n        {\n            _5982 = _5975;\n        }\n        bool _5989;\n        if (!_5982)\n        {\n            _5989 = _5952 >= 1.0;\n        }\n        else\n        {\n            _5989 = _5982;\n        }\n        if (_5989)\n        {\n            break;\n        }\n        vec4 _6013 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5948, _5952) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6013.w < 0.5)\n        {\n            continue;\n        }\n        float _6031 = (dot(fa_mesh_fs_params[29].xyz, _5914) + fa_mesh_fs_params[29].w) - _6013.x;\n        if ((_6031 > _5878) && (_6031 < _5883))\n        {\n            occ = max(occ, (1.0 - (_5906 * _5906)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5948, 0.5 - _5947), min(_5952, 1.0 - _5952))));\n        }\n    }\n    return 1.0 - (occ * _5863);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6201 = fa_baked_keep(param);\n    if (_6201 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6227 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12108 = _6227.color;\n    float _12109 = _6227.attenuation;\n    float _12110 = _6227.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6231 = shadow_always || fa_light_is_area;\n    bool _6238;\n    if (!_6231)\n    {\n        _6238 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6238 = _6231;\n    }\n    bool _6247;\n    if (!_6238)\n    {\n        _6247 = dot(seen, _6227.direction) > 0.0;\n    }\n    else\n    {\n        _6247 = _6238;\n    }\n    bool _6256;\n    if (!_6247)\n    {\n        _6256 = dot(coat, _6227.direction) > 0.0;\n    }\n    else\n    {\n        _6256 = _6247;\n    }\n    bool _6263;\n    if (_6256)\n    {\n        _6263 = _6227.type == 0;\n    }\n    else\n    {\n        _6263 = _6256;\n    }\n    if (_6263 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6227.direction;\n        float _6274 = fa_shadow_factor(param_5, param_6);\n        _12110 = _6274;\n        _12108 = (_12108 * _6274) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6291;\n        if (_6256)\n        {\n            _6291 = _6227.type != 0;\n        }\n        else\n        {\n            _6291 = _6256;\n        }\n        bool _6297;\n        if (_6291)\n        {\n            _6297 = _12109 > 0.0;\n        }\n        else\n        {\n            _6297 = _6291;\n        }\n        if (_6297)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6227.direction;\n            float _6316 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12110 = _6316;\n            _12108 = (_12108 * _6316) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6335;\n    if (_6256)\n    {\n        _6335 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6335 = _6256;\n    }\n    bool _6341;\n    if (_6335)\n    {\n        _6341 = _12109 > 0.0;\n    }\n    else\n    {\n        _6341 = _6335;\n    }\n    if (_6341)\n    {\n        float _6348;\n        if (_6227.type == 0)\n        {\n            _6348 = 1000000000.0;\n        }\n        else\n        {\n            _6348 = _6227._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6227.direction;\n        float param_18 = _6348;\n        float _6366 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12110 *= _6366;\n        _12108 *= _6366;\n    }\n    float _6379 = _12109;\n    float _6380 = _6379 * _6201;\n    _12109 = _6380;\n    vec3 _6384 = _12108;\n    vec3 _6385 = _6384 * _6201;\n    _12108 = _6385;\n    return LightSample(_6227.direction, _6385, _6380, _12110, _6227._distance, _6227.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4682 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4685;\n            if (_4682 == 0)\n            {\n                _4685 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4693;\n                if (_4682 == 1)\n                {\n                    _4693 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4701;\n                    if (_4682 == 2)\n                    {\n                        _4701 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4709;\n                        if (_4682 == 3)\n                        {\n                            _4709 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4719 = bvec3(_4682 == 4);\n                            _4709 = vec3(_4719.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4719.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4719.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4701 = _4709;\n                    }\n                    _4693 = _4701;\n                }\n                _4685 = _4693;\n            }\n            paint = mix(_4685, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4741 = int(fa_shadows[25].x + 0.5);\n    float _4751 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4754 = _4741 > 0;\n    bool _4763;\n    if (_4754)\n    {\n        int param = _4741 - 1;\n        _4763 = _4751 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4763 = _4754;\n    }\n    if (_4763)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4767 = _4741 > 1;\n        bool _4774;\n        if (_4767)\n        {\n            _4774 = _4751 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4774 = _4767;\n        }\n        if (_4774)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4778 = _4741 > 2;\n        bool _4785;\n        if (_4778)\n        {\n            _4785 = _4751 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4785 = _4778;\n        }\n        if (_4785)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4789 = _4741 > 3;\n        bool _4796;\n        if (_4789)\n        {\n            _4796 = _4751 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4796 = _4789;\n        }\n        if (_4796)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10287 = int(fa_pv_info.x + 0.5);\n    vec3 _10291;\n    if (_10287 == 0)\n    {\n        _10291 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10298;\n        if (_10287 == 1)\n        {\n            _10298 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10308 = bvec3(_10287 == 2);\n            _10298 = vec3(_10308.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10308.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10308.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10291 = _10298;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10291 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6850 = ivec2(frag) & ivec2(3);\n    int _6853 = _6850.x;\n    int _6856 = _6850.y;\n    int _6857 = _6856 & 1;\n    int _6870 = _6856 >> 1;\n    return (float((4 * ((2 * ((_6853 & 1) ^ _6857)) + _6857)) + ((2 * ((_6853 >> 1) ^ _6870)) + _6870)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6893 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6893)\n    {\n        vec3 param = c;\n        vec3 _6898 = fa_linear_to_srgb(param);\n        c = _6898;\n    }\n    float _6903 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6908;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6918;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _6918 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _6918 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6918, 0.0);\n        _6908 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6908 = 0.5;\n    }\n    c = floor((c * _6903) + vec3(_6908)) / vec3(_6903);\n    if (_6893)\n    {\n        vec3 param_2 = c;\n        vec3 _6948 = fa_srgb_to_linear(param_2);\n        c = _6948;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11758 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11758 = -_11758;\n    }\n    vec2 param = fa_uv;\n    vec2 _11195 = fa_retro_uv(param);\n    bool _11202 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11210;\n    if (_11202)\n    {\n        _11210 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11210 = _11202;\n    }\n    vec4 _11211;\n    if (_11210)\n    {\n        _11211 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11211 = fa_mesh_fs_params[0];\n    }\n    vec3 _11223 = normalize(_11211.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11758, fa_world_tangent, _11195, fa_vertex_color, _11223, gl_FrontFacing);\n    Surface _11231 = fa_standard_surface(param_2);\n    vec3 _11797 = _11231.albedo;\n    float _11798 = _11231.alpha;\n    vec3 _11799 = _11231.normal;\n    float _11800 = _11231.metallic;\n    float _11801 = _11231.roughness;\n    float _11802 = _11231.occlusion;\n    vec3 _11803 = _11231.emission;\n    float _11804 = _11231.clearcoat;\n    float _11805 = _11231.clearcoat_roughness;\n    vec3 _11806 = _11231.sheen_color;\n    float _11807 = _11231.sheen_roughness;\n    float _11808 = _11231.anisotropy;\n    float _11809 = _11231.anisotropy_rotation;\n    float _11810 = _11231.specular;\n    float _11811 = _11231.ior;\n    vec3 _11812 = _11231.specular_color;\n    float _11813 = _11231.transmission;\n    float _11814 = _11231.thickness;\n    vec3 _11815 = _11231.attenuation_color;\n    float _11816 = _11231.attenuation_distance;\n    float _11817 = _11231.hair;\n    float _11818 = _11231.hair_shift;\n    float _11819 = _11231.hair_secondary_shift;\n    vec3 _11820 = _11231.hair_secondary_color;\n    float _11821 = _11231.hair_wrap;\n    vec2 _11822 = _11231.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11758, fa_world_tangent, _11195, fa_vertex_color, _11223, gl_FrontFacing);\n    Surface param_4 = _11231;\n    surface(param_3, param_4);\n    _11797 = param_4.albedo;\n    _11798 = param_4.alpha;\n    _11799 = param_4.normal;\n    _11800 = param_4.metallic;\n    _11801 = param_4.roughness;\n    _11802 = param_4.occlusion;\n    _11803 = param_4.emission;\n    _11804 = param_4.clearcoat;\n    _11805 = param_4.clearcoat_roughness;\n    _11806 = param_4.sheen_color;\n    _11807 = param_4.sheen_roughness;\n    _11808 = param_4.anisotropy;\n    _11809 = param_4.anisotropy_rotation;\n    _11810 = param_4.specular;\n    _11811 = param_4.ior;\n    _11812 = param_4.specular_color;\n    _11813 = param_4.transmission;\n    _11814 = param_4.thickness;\n    _11815 = param_4.attenuation_color;\n    _11816 = param_4.attenuation_distance;\n    _11817 = param_4.hair;\n    _11818 = param_4.hair_shift;\n    _11819 = param_4.hair_secondary_shift;\n    _11820 = param_4.hair_secondary_color;\n    _11821 = param_4.hair_wrap;\n    _11822 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822);\n        fa_ground_blend(param_5, param_6);\n        _11797 = param_6.albedo;\n        _11798 = param_6.alpha;\n        _11799 = param_6.normal;\n        _11800 = param_6.metallic;\n        _11801 = param_6.roughness;\n        _11802 = param_6.occlusion;\n        _11803 = param_6.emission;\n        _11804 = param_6.clearcoat;\n        _11805 = param_6.clearcoat_roughness;\n        _11806 = param_6.sheen_color;\n        _11807 = param_6.sheen_roughness;\n        _11808 = param_6.anisotropy;\n        _11809 = param_6.anisotropy_rotation;\n        _11810 = param_6.specular;\n        _11811 = param_6.ior;\n        _11812 = param_6.specular_color;\n        _11813 = param_6.transmission;\n        _11814 = param_6.thickness;\n        _11815 = param_6.attenuation_color;\n        _11816 = param_6.attenuation_distance;\n        _11817 = param_6.hair;\n        _11818 = param_6.hair_shift;\n        _11819 = param_6.hair_secondary_shift;\n        _11820 = param_6.hair_secondary_color;\n        _11821 = param_6.hair_wrap;\n        _11822 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11758;\n    vec3 param_9 = _11797;\n    vec3 param_10 = _11799;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11797 = param_9;\n    _11799 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822);\n        vec3 param_12 = _11758;\n        fa_apply_weather(param_11, param_12);\n        _11797 = param_11.albedo;\n        _11798 = param_11.alpha;\n        _11799 = param_11.normal;\n        _11800 = param_11.metallic;\n        _11801 = param_11.roughness;\n        _11802 = param_11.occlusion;\n        _11803 = param_11.emission;\n        _11804 = param_11.clearcoat;\n        _11805 = param_11.clearcoat_roughness;\n        _11806 = param_11.sheen_color;\n        _11807 = param_11.sheen_roughness;\n        _11808 = param_11.anisotropy;\n        _11809 = param_11.anisotropy_rotation;\n        _11810 = param_11.specular;\n        _11811 = param_11.ior;\n        _11812 = param_11.specular_color;\n        _11813 = param_11.transmission;\n        _11814 = param_11.thickness;\n        _11815 = param_11.attenuation_color;\n        _11816 = param_11.attenuation_distance;\n        _11817 = param_11.hair;\n        _11818 = param_11.hair_shift;\n        _11819 = param_11.hair_secondary_shift;\n        _11820 = param_11.hair_secondary_color;\n        _11821 = param_11.hair_wrap;\n        _11822 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11797;\n    }\n    else\n    {\n        vec3 _11294 = _11799;\n        vec3 _11295 = normalize(_11294);\n        bool _11301 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11307;\n        if (_11301)\n        {\n            _11307 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11307 = _11301;\n        }\n        if (_11307)\n        {\n            vec3 param_13 = _11295;\n            vec3 param_14 = _11223;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11799 = _11295;\n        vec3 param_15 = _11295;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _11758, fa_world_tangent, _11195, fa_vertex_color, _11223, gl_FrontFacing);\n        Surface param_17 = Surface(_11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _11330 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11330; ln++)\n        {\n            int param_19 = ln;\n            int _11343 = fa_cl_light(param_19);\n            int param_20 = _11343;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _11343;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _11758;\n            vec3 param_24 = _11758;\n            vec3 param_25 = _11758;\n            bool param_26 = true;\n            LightSample _11364 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _11758, fa_world_tangent, _11195, fa_vertex_color, _11223, gl_FrontFacing);\n            Surface param_28 = Surface(_11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822);\n            LightSample param_29 = _11364;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _11379 = result;\n    vec3 _11380 = _11379 + _11803;\n    result = _11380;\n    vec3 param_30 = _11380;\n    vec3 param_31 = fa_world_pos;\n    vec3 _11386 = fa_shadow_debug(param_30, param_31);\n    result = _11386;\n    vec3 param_32 = _11386;\n    result = fa_pv_debug(param_32);\n    bool _11392 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11399;\n    if (!_11392)\n    {\n        _11399 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11399 = _11392;\n    }\n    if (_11399)\n    {\n        bool _11415;\n        if (_11202)\n        {\n            _11415 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11415 = _11202;\n        }\n        vec4 _11416;\n        if (_11415)\n        {\n            _11416 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11416 = fa_mesh_fs_params[0];\n        }\n        vec3 _11426 = fa_world_pos - _11416.xyz;\n        float _11432 = dot(_11426, fa_mesh_fs_params[9].xyz);\n        bool _11436 = fa_mesh_fs_params[9].w > 0.5;\n        float _11437;\n        if (_11436)\n        {\n            _11437 = _11432;\n        }\n        else\n        {\n            _11437 = length(_11426);\n        }\n        float _11449 = _11437 - fa_mesh_fs_params[8].x;\n        if (_11449 > 0.0)\n        {\n            float _11458 = fa_mesh_fs_params[7].w * _11449;\n            float tau = _11458 * _11458;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11474;\n                if (_11436)\n                {\n                    _11474 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11432);\n                }\n                else\n                {\n                    bool _11494;\n                    if (_11202)\n                    {\n                        _11494 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11494 = _11202;\n                    }\n                    vec4 _11495;\n                    if (_11494)\n                    {\n                        _11495 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11495 = fa_mesh_fs_params[0];\n                    }\n                    _11474 = _11495.y;\n                }\n                float _11514 = mix(_11474, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11437, 0.0, 1.0));\n                float _11518 = fa_world_pos.y - _11514;\n                float _11523 = _11514 - fa_mesh_fs_params[8].z;\n                float _11528 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11531 = _11523 <= 0.0;\n                bool _11532 = !_11531;\n                bool _11538;\n                if (_11532)\n                {\n                    _11538 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11538 = _11531;\n                }\n                float _11539;\n                if (_11538)\n                {\n                    _11539 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11539 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11523, 80.0));\n                }\n                bool _11566;\n                if (_11532)\n                {\n                    _11566 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11566 = _11531;\n                }\n                float _11567;\n                if (_11566)\n                {\n                    _11567 = fa_mesh_fs_params[8].y * _11523;\n                }\n                else\n                {\n                    _11567 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11523, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11592 = _11528 <= 0.0;\n                bool _11599;\n                if (!_11592)\n                {\n                    _11599 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11599 = _11592;\n                }\n                float _11600;\n                if (_11599)\n                {\n                    _11600 = fa_mesh_fs_params[8].y * _11528;\n                }\n                else\n                {\n                    _11600 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11528, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11627;\n                if (abs(_11518) < 0.001000000047497451305389404296875)\n                {\n                    _11627 = _11539;\n                }\n                else\n                {\n                    _11627 = (_11600 - _11567) / _11518;\n                }\n                tau += (_11449 * max(_11627, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11437 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_33 = result;\n        vec3 _11697 = fa_retro_depth(param_33);\n        result = _11697;\n    }\n    fa_frag_color = vec4(result, _11798);\n}\n\n",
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
            "inst_name": "_723",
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
            "inst_name": "_2398",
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
            "inst_name": "_723",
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
            "inst_name": "_2398",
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
            "inst_name": "_723",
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
            "inst_name": "_2398",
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
            "inst_name": "_723",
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
            "inst_name": "_2398",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1959 = base_t;\n    _1959.x = _802.x;\n    _1959.y = _802.y;\n    _1959.z = _802.z;\n    base_t = _1959;\n    vec4 _817 = (_1959 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1891 = i.world_normal;\n    vec2 _1914 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1914 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1968 = _975;\n            _1968.x = _977.x;\n            _1968.y = _977.y;\n            m = _1968;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1968;\n            _1891 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1972 = mrt;\n    _1972.x = _1103.x;\n    _1972.y = _1103.y;\n    _1972.z = _1103.z;\n    mrt = _1972;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1896 = fa_mesh_fs_params[20].x;\n    float _1897 = fa_mesh_fs_params[20].y;\n    float _1900 = fa_mesh_fs_params[20].z;\n    float _1899 = fa_mesh_fs_params[21].w;\n    float _1902 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1896 *= _1243.y;\n            _1897 *= _1243.z;\n            _1899 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1900 *= mrt.x;\n            _1902 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1891, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1379), _1896, _1897, fa_mesh_fs_params[21].xyz, _1899, _1900, fa_mesh_fs_params[20].w, _1902, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1914);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1762 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1762 = -_1762;\n    }\n    vec2 param = fa_uv;\n    vec2 _1547 = fa_retro_uv(param);\n    bool _1555 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    vec4 _1564;\n    if (_1563)\n    {\n        _1564 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1564 = fa_mesh_fs_params[0];\n    }\n    vec3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1592 = normalize(param_3.normal);\n    vec3 _1607 = normalize(vec3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    vec2 e = _1607.xy / vec2((abs(_1607.x) + abs(_1607.y)) + abs(_1619));\n    if (_1619 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
