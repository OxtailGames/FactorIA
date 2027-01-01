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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6826;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6826 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6826 = uv;\n    }\n    return _6826;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1655 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    bool _1670;\n    if (!_1662)\n    {\n        _1670 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1670 = _1662;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    bool _1684;\n    if (!_1677)\n    {\n        _1684 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    if (_1684)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1694 = vec4(world_pos, 1.0);\n    float _1700 = dot(fa_mesh_fs_params[16], _1694);\n    if (!(_1700 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1722 = vec2(dot(fa_mesh_fs_params[14], _1694), dot(fa_mesh_fs_params[15], _1694)) / vec2(_1700);\n    int _1726 = int(fa_mesh_fs_params[18].x);\n    int _1730 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1730) + clamp(int(floor(((_1722.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1730 - 1)) * _1726)) + clamp(int(floor(((_1722.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1726 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1806 = fa_cluster_texel(param);\n    return ivec2(int(_1806.x), int(_1806.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6142 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6145 = fwidth(_6142);\n    bool _6148 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6155;\n    if (!_6148)\n    {\n        _6155 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6155 = _6148;\n    }\n    if (_6155)\n    {\n        fa_rt_slope = min(1.5 * _6145, 0.100000001490116119384765625 * _6142);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6170 = fa_cluster_lookup(param);\n    fa_cl_slot = _6170.x;\n    fa_cl_local = _6170.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6403;\n    if (info.x < 0.0)\n    {\n        _6403 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6403 = info.x;\n    }\n    int _6414 = int(_6403);\n    int param = _6414 + (level >> 1);\n    vec4 _6421 = fa_vt_texel(param);\n    vec2 _6426;\n    if ((level & 1) == 0)\n    {\n        _6426 = _6421.xy;\n    }\n    else\n    {\n        _6426 = _6421.zw;\n    }\n    vec2 _6444 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6447 = fract(uv);\n    vec2 _6461 = min(floor((_6447 * _6444) * vec2(0.0078125)), ceil(_6444 * vec2(0.0078125)) - vec2(1.0));\n    int _6477 = (int(_6426.x) + (int(_6461.y) * int(_6426.y))) + int(_6461.x);\n    int param_1 = (_6414 + 8) + (_6477 >> 2);\n    vec4 _6485 = fa_vt_texel(param_1);\n    int _6488 = _6477 & 3;\n    float _6492;\n    if (_6488 == 0)\n    {\n        _6492 = _6485.x;\n    }\n    else\n    {\n        float _6500;\n        if (_6488 == 1)\n        {\n            _6500 = _6485.y;\n        }\n        else\n        {\n            float _6508;\n            if (_6488 == 2)\n            {\n                _6508 = _6485.z;\n            }\n            else\n            {\n                _6508 = _6485.w;\n            }\n            _6500 = _6508;\n        }\n        _6492 = _6500;\n    }\n    float _6522 = max(_6492 - 1.0, 0.0);\n    float _6527 = floor(_6522 * 0.000244140625);\n    float _6532 = _6522 - (_6527 * 4096.0);\n    float _6536 = floor(_6532 * 0.015625);\n    vec2 _6552 = max(floor(info.yz * exp2(-_6527)), vec2(1.0));\n    return vec4((((vec2(_6532 - (_6536 * 64.0), _6536) * 136.0) + vec2(4.0)) + clamp((_6447 * _6552) - (min(floor(_6461 * exp2(float(level) - _6527)), ceil(_6552 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6552 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6605 = dx * info.yz;\n    vec2 _6610 = dy * info.yz;\n    float _6614 = dot(_6605, _6605);\n    float _6618 = dot(_6610, _6610);\n    float _6639 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6648 = clamp((0.5 * log2(max(max(min(_6614, _6618), max(_6614, _6618) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6639);\n    float _6651 = floor(_6648);\n    weight = _6648 - _6651;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6651);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6651 + 1.0, _6639));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6678 = dx * tap.zw;\n    vec2 _6683 = dy * tap.zw;\n    float _6691 = max(length(_6678), length(_6683)) * side;\n    float _6695;\n    if (_6691 > 4.0)\n    {\n        _6695 = 4.0 / _6691;\n    }\n    else\n    {\n        _6695 = 1.0;\n    }\n    return vec4(_6678 * _6695, _6683 * _6695);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6737 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6743 = min(_6737, vec2(128.0) - _6737);\n    vec3 _6757 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6765 = bvec3(min(_6743.x, _6743.y) < 2.0);\n    return vec4(vec3(_6765.x ? vec3(0.0).x : _6757.x, _6765.y ? vec3(0.0).y : _6757.y, _6765.z ? vec3(0.0).z : _6757.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6810 = fa_linear_to_srgb(param);\n        c = _6810;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6818 = fa_srgb_to_linear(param_1);\n            c = _6818;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _525;\n    if (i.front_facing)\n    {\n        _525 = i.world_normal;\n    }\n    else\n    {\n        _525 = -i.world_normal;\n    }\n    vec3 _549 = normalize(i.world_tangent.xyz - (_525 * dot(_525, i.world_tangent.xyz)));\n    vec3 _576 = normalize(((_549 * m.x) + ((cross(_525, _549) * i.world_tangent.w) * m.y)) + (_525 * m.z));\n    vec3 _579;\n    if (i.front_facing)\n    {\n        _579 = _576;\n    }\n    else\n    {\n        _579 = -_576;\n    }\n    return _579;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6955 = dFdx(i.uv);\n    vec2 _6959 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6955;\n        vec2 param_3 = _6959;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6955;\n        vec2 param_9 = _6959;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _6999 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6955;\n        vec2 param_13 = _6959;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7010 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _6999.xy, _6999.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7010.xy, _7010.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7069 = fa_tex_fix(param_21, param_22);\n    vec4 _12365 = base_t;\n    _12365.x = _7069.x;\n    _12365.y = _7069.y;\n    _12365.z = _7069.z;\n    base_t = _12365;\n    vec4 _7083 = (_12365 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12090 = i.world_normal;\n    vec2 _12113 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7103 = dFdx(i.uv);\n        vec2 _7107 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7103;\n            vec2 param_26 = _7107;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7103;\n            vec2 param_32 = _7107;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7146 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7103;\n            vec2 param_36 = _7107;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7157 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7146.xy, _7146.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7157.xy, _7157.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7216 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7216 * 2.0) - vec3(1.0);\n        bool _7223 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7230;\n        if (_7223)\n        {\n            _7230 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7230 = _7223;\n        }\n        if (_7230)\n        {\n            _12113 = m.xy;\n        }\n        else\n        {\n            vec3 _7239 = m;\n            vec2 _7241 = _7239.xy * fa_mesh_fs_params[6].x;\n            vec3 _12374 = _7239;\n            _12374.x = _7241.x;\n            _12374.y = _7241.y;\n            m = _12374;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12374;\n            _12090 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7255 = dFdx(i.uv);\n    vec2 _7259 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7255;\n        vec2 param_51 = _7259;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7255;\n        vec2 param_57 = _7259;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7298 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7255;\n        vec2 param_61 = _7259;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7309 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7298.xy, _7298.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7309.xy, _7309.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7367 = fa_tex_fix(param_69, param_70);\n    vec4 _12378 = mrt;\n    _12378.x = _7367.x;\n    _12378.y = _7367.y;\n    _12378.z = _7367.z;\n    mrt = _12378;\n    vec2 _7391 = dFdx(i.uv);\n    vec2 _7395 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7391;\n        vec2 param_74 = _7395;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7391;\n        vec2 param_80 = _7395;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7434 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7391;\n        vec2 param_84 = _7395;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7445 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7434.xy, _7434.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7445.xy, _7445.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7504 = fa_tex_fix(param_92, param_93);\n    vec2 _7516 = dFdx(i.uv);\n    vec2 _7520 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7516;\n        vec2 param_97 = _7520;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7516;\n        vec2 param_103 = _7520;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7559 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7516;\n        vec2 param_107 = _7520;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7570 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7559.xy, _7559.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7570.xy, _7570.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7640 = fa_tex_fix(param_115, param_116);\n    float _12095 = fa_mesh_fs_params[20].x;\n    float _12096 = fa_mesh_fs_params[20].y;\n    float _12099 = fa_mesh_fs_params[20].z;\n    float _12098 = fa_mesh_fs_params[21].w;\n    float _12101 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12095 *= _7504.y;\n            _12096 *= _7504.z;\n            _12098 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12099 *= mrt.x;\n            _12101 *= mrt.w;\n        }\n    }\n    return Surface(_7083.xyz, _7083.w, _12090, clamp(fa_mesh_fs_params[5].x * _7367.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7367.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7504.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7640), _12095, _12096, fa_mesh_fs_params[21].xyz, _12098, _12099, fa_mesh_fs_params[20].w, _12101, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12113);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10512 = fa_light_texel(param);\n    vec2 _10517;\n    if ((level & 1) == 0)\n    {\n        _10517 = _10512.xy;\n    }\n    else\n    {\n        _10517 = _10512.zw;\n    }\n    vec2 _10535 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10549 = min(floor((uv * _10535) * vec2(0.0078125)), ceil(_10535 * vec2(0.0078125)) - vec2(1.0));\n    int _10565 = (int(_10517.x) + (int(_10549.y) * int(_10517.y))) + int(_10549.x);\n    int param_1 = (base_levels + 8) + (_10565 >> 2);\n    vec4 _10573 = fa_light_texel(param_1);\n    int _10576 = _10565 & 3;\n    float _10580;\n    if (_10576 == 0)\n    {\n        _10580 = _10573.x;\n    }\n    else\n    {\n        float _10588;\n        if (_10576 == 1)\n        {\n            _10588 = _10573.y;\n        }\n        else\n        {\n            float _10596;\n            if (_10576 == 2)\n            {\n                _10596 = _10573.z;\n            }\n            else\n            {\n                _10596 = _10573.w;\n            }\n            _10588 = _10596;\n        }\n        _10580 = _10588;\n    }\n    float _10610 = max(_10580 - 1.0, 0.0);\n    float _10614 = floor(_10610 * 0.000244140625);\n    float _10619 = _10610 - (_10614 * 4096.0);\n    float _10623 = floor(_10619 * 0.015625);\n    vec2 _10639 = max(floor(g0.yz * exp2(-_10614)), vec2(1.0));\n    return vec4(((vec2(_10619 - (_10623 * 64.0), _10623) * 136.0) + vec2(4.0)) + clamp((uv * _10639) - (min(floor(_10549 * exp2(float(level) - _10614)), ceil(_10639 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10639);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10686 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10686 - 1;\n    vec4 _10691 = fa_light_texel(param);\n    int param_1 = _10686;\n    vec4 _10696 = fa_light_texel(param_1);\n    int param_2 = _10686 + 1;\n    vec4 _10701 = fa_light_texel(param_2);\n    int param_3 = _10686 + 2;\n    vec4 _10706 = fa_light_texel(param_3);\n    int param_4 = _10686 + 3;\n    vec4 _10711 = fa_light_texel(param_4);\n    int param_5 = _10686 + 4;\n    vec4 _10716 = fa_light_texel(param_5);\n    vec4 _10722 = vec4(world, 1.0);\n    float _10729 = dot(_10696, _10722);\n    vec3 _10736 = dFdx(world);\n    vec3 _10739 = dFdy(world);\n    vec2 _10744 = _10711.xy;\n    vec2 _10747 = (vec3(dot(_10691, _10722), _10729, dot(_10701, _10722)).xz * _10744) + vec2(0.5);\n    bool _10751 = any(lessThan(_10747, vec2(0.0)));\n    bool _10758;\n    if (!_10751)\n    {\n        _10758 = any(greaterThan(_10747, vec2(1.0)));\n    }\n    else\n    {\n        _10758 = _10751;\n    }\n    if (_10758)\n    {\n        return;\n    }\n    vec3 _10764 = _10691.xyz;\n    vec3 _10768 = _10701.xyz;\n    vec2 _10776 = _10706.yz;\n    vec2 _10777 = (vec2(dot(_10764, _10736), dot(_10768, _10736)) * _10744) * _10776;\n    vec2 _10793 = (vec2(dot(_10764, _10739), dot(_10768, _10739)) * _10744) * _10776;\n    float _10797 = dot(_10777, _10777);\n    float _10801 = dot(_10793, _10793);\n    vec4 param_6 = _10706;\n    int param_7 = int(_10706.x + 0.5);\n    vec2 param_8 = _10747;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10797, _10801), max(_10797, _10801) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10711.z - 1.0));\n    vec4 _10834 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10839 = _10834.xy - vec2(0.5);\n    vec2 _10842 = floor(_10839);\n    ivec2 _10843 = ivec2(_10842);\n    vec2 _10854 = _10839 - _10842;\n    vec4 _10861 = texelFetch(fa_emissive_tex_fa_smp, _10843, 0);\n    vec4 _10869 = texelFetch(fa_emissive_tex_fa_smp, _10843 + ivec2(1, 0), 0);\n    vec4 _10877 = texelFetch(fa_emissive_tex_fa_smp, _10843 + ivec2(0, 1), 0);\n    vec4 _10885 = texelFetch(fa_emissive_tex_fa_smp, _10843 + ivec2(1), 0);\n    ivec2 _10892 = _10843 + ivec2(int(_10706.w + 0.5), 0);\n    vec4 _10894 = texelFetch(fa_emissive_tex_fa_smp, _10892, 0);\n    vec4 _10904 = texelFetch(fa_emissive_tex_fa_smp, _10892 + ivec2(1, 0), 0);\n    vec4 _10914 = texelFetch(fa_emissive_tex_fa_smp, _10892 + ivec2(0, 1), 0);\n    vec4 _10924 = texelFetch(fa_emissive_tex_fa_smp, _10892 + ivec2(1), 0);\n    float _10935 = ((_10861.w * 65280.0) + (_10894.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10944 = ((_10869.w * 65280.0) + (_10904.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10953 = ((_10877.w * 65280.0) + (_10914.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10962 = ((_10885.w * 65280.0) + (_10924.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10969 = _10854.x;\n    float _10977 = _10854.y;\n    float _10980 = _10716.y;\n    float _10995 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10729 - (_10716.x + (mix(mix(_10935, _10944, _10969), mix(_10953, _10962, _10969), _10977) * _10980))) * _10716.z);\n    if (_10995 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11006 = vec4(_10969);\n    vec4 _11016 = vec4(_10977);\n    vec4 _11017 = mix(mix(_10861, _10869, _11006), mix(_10877, _10885, _11006), _11016);\n    vec4 _11034 = mix(mix(_10894, _10904, _11006), mix(_10914, _10924, _11006), _11016);\n    vec2 _11044 = vec2(1.0) / max(_10744 * _10834.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11082 = (_11034.xy * 2.0) - vec2(1.0);\n    vec3 _11102 = (normalize(vec3(-((mix(_10944 - _10935, _10962 - _10953, _10977) * _10980) / _11044.x), 1.0, -((mix(_10953 - _10935, _10962 - _10944, _10969) * _10980) / _11044.y))) * sqrt(max(1.0 - dot(_11082, _11082), 0.0))) + vec3(_11082.x, 0.0, _11082.y);\n    vec3 _11127;\n    if (_10711.w > 0.5)\n    {\n        vec3 param_10 = _11017.xyz;\n        float param_11 = 1.0;\n        vec3 _11134 = fa_tex_fix(param_10, param_11);\n        _11127 = _11134;\n    }\n    else\n    {\n        _11127 = _11017.xyz;\n    }\n    vec3 _11140 = vec3(_10995);\n    s.albedo = mix(s.albedo, _11127, _11140);\n    s.normal = normalize(mix(s.normal, normalize(((_10764 * _11102.x) + (_10696.xyz * _11102.y)) + (_10768 * _11102.z)), _11140));\n    s.roughness = mix(s.roughness, _11034.z, _10995);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1886 = rect.zw - rect.xy;\n    vec2 _1890 = _1886 * atlas;\n    vec2 _1894 = ddx * _1890;\n    vec2 _1898 = ddy * _1890;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1886), clamp(0.5 * log2(max(max(dot(_1894, _1894), dot(_1898, _1898)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1931 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    if (_1938)\n    {\n        return;\n    }\n    vec3 _1944 = dFdx(world_pos);\n    vec3 _1947 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1951 = fa_cluster_texel(param);\n    int _1955 = int(_1951.w);\n    if (_1955 < 1)\n    {\n        return;\n    }\n    int _1965 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1965;\n    vec4 _1969 = fa_light_texel(param_1);\n    vec2 _1972 = _1969.yz;\n    int _1976 = int(_1969.w);\n    int param_2 = _1965 + 1;\n    vec4 _1981 = fa_light_texel(param_2);\n    float _1982 = _1981.x;\n    int _1988 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1992 = int(_1951.z);\n    vec3 _2257;\n    for (int k = 0; k < _1955; k++)\n    {\n        int _2005 = _1992 + k;\n        int param_3 = _1976 + (_2005 >> 2);\n        int _2022 = (_1965 + 2) + (int(fa_light_texel(param_3)[_2005 & 3]) * 7);\n        int param_4 = _2022 + 6;\n        vec4 _2027 = fa_light_texel(param_4);\n        if (((int(_2027.w + 0.5) >> _1988) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2022;\n        vec4 _2042 = fa_light_texel(param_5);\n        int param_6 = _2022 + 1;\n        vec4 _2047 = fa_light_texel(param_6);\n        int param_7 = _2022 + 2;\n        vec4 _2052 = fa_light_texel(param_7);\n        vec3 _2055 = _2042.xyz;\n        float _2060 = dot(_2055, world_pos) + _2042.w;\n        vec3 _2062 = _2047.xyz;\n        float _2067 = dot(_2062, world_pos) + _2047.w;\n        vec3 _2069 = _2052.xyz;\n        float _2074 = dot(_2069, world_pos) + _2052.w;\n        bool _2079 = abs(_2060) > 0.5;\n        bool _2087;\n        if (!_2079)\n        {\n            _2087 = abs(_2067) > 0.5;\n        }\n        else\n        {\n            _2087 = _2079;\n        }\n        bool _2095;\n        if (!_2087)\n        {\n            _2095 = abs(_2074) > 0.5;\n        }\n        else\n        {\n            _2095 = _2087;\n        }\n        if (_2095)\n        {\n            continue;\n        }\n        float _2110 = clamp(dot(geo_normal, normalize(_2069)) * _2027.z, 0.0, 1.0);\n        if (_2110 <= 0.0)\n        {\n            continue;\n        }\n        float _2130 = (clamp((0.5 - abs(_2074)) * 10.0, 0.0, 1.0) * _2110) * _2027.x;\n        vec2 _2138 = vec2(_2060 + 0.5, 0.5 - _2067);\n        vec2 _2148 = vec2(dot(_2055, _1944), dot(_2062, _1944));\n        vec2 _2158 = vec2(dot(_2055, _1947), dot(_2062, _1947));\n        int param_8 = _2022 + 5;\n        vec4 _2163 = fa_light_texel(param_8);\n        int param_9 = _2022 + 3;\n        vec4 _2168 = fa_light_texel(param_9);\n        int param_10 = _2022 + 4;\n        vec4 _2173 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2163.xyz;\n        bool _2183 = _2168.z > _2168.x;\n        if (_2183)\n        {\n            vec4 param_11 = _2168;\n            vec2 param_12 = _2138;\n            vec2 param_13 = _1972;\n            vec2 param_14 = _2148;\n            vec2 param_15 = _2158;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1982 > 0.5) && (_1982 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2209 = fa_dc_to_linear(param_16);\n                vec4 _12191 = tx;\n                _12191.x = _2209.x;\n                _12191.y = _2209.y;\n                _12191.z = _2209.z;\n                tx = _12191;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2130 * tex_a) * _2163.w, 0.0, 1.0)));\n        if (_2173.z > _2173.x)\n        {\n            vec4 param_17 = _2173;\n            vec2 param_18 = _2138;\n            vec2 param_19 = _1972;\n            vec2 param_20 = _2148;\n            vec2 param_21 = _2158;\n            vec4 _2253 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1982 > 1.5)\n            {\n                vec3 param_22 = _2253.xyz;\n                vec3 _2263 = fa_dc_to_srgb(param_22);\n                _2257 = _2263;\n            }\n            else\n            {\n                _2257 = _2253.xyz;\n            }\n            vec3 _2272 = (_2257 * 2.0) - vec3(1.0);\n            vec2 _2277 = _2272.xy * _2027.y;\n            vec3 _2299 = (normalize(_2055) * _2277.x) + (normalize(_2062) * _2277.y);\n            vec3 _2302 = normalize(normal);\n            normal = normalize(mix(_2302, normalize((_2302 * max(_2272.z, 0.0500000007450580596923828125)) + (_2299 - (_2302 * dot(_2302, _2299)))), vec3(clamp(_2130 * (_2183 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7975 = ix < org.x;\n    bool _7984;\n    if (!_7975)\n    {\n        _7984 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7984 = _7975;\n    }\n    bool _7992;\n    if (!_7984)\n    {\n        _7992 = iz < org.y;\n    }\n    else\n    {\n        _7992 = _7984;\n    }\n    bool _8001;\n    if (!_7992)\n    {\n        _8001 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8001 = _7992;\n    }\n    if (_8001)\n    {\n        return 0.0;\n    }\n    int _8011 = ((ix & 31) * 32) + (iz & 31);\n    int _8016 = base + (_8011 >> 2);\n    vec4 _8027 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8016 & 1023, _8016 >> 10), 0);\n    int _8030 = _8011 & 3;\n    float _8034;\n    if (_8030 == 0)\n    {\n        _8034 = _8027.x;\n    }\n    else\n    {\n        float _8042;\n        if (_8030 == 1)\n        {\n            _8042 = _8027.y;\n        }\n        else\n        {\n            float _8050;\n            if (_8030 == 2)\n            {\n                _8050 = _8027.z;\n            }\n            else\n            {\n                _8050 = _8027.w;\n            }\n            _8042 = _8050;\n        }\n        _8034 = _8042;\n    }\n    return float(y < (_8034 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8080 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8085 = _8080.xz - vec2(0.5);\n    vec2 _8088 = floor(_8085);\n    vec2 _8092 = _8085 - _8088;\n    int _8096 = int(_8088.x);\n    int _8100 = int(_8088.y);\n    int _8104 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8112 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8096;\n    int param_1 = _8100;\n    float _8120 = _8080.y;\n    float param_2 = _8120;\n    int param_3 = _8104;\n    ivec2 param_4 = _8112;\n    int _8128 = _8096 + 1;\n    int param_5 = _8128;\n    int param_6 = _8100;\n    float param_7 = _8120;\n    int param_8 = _8104;\n    ivec2 param_9 = _8112;\n    int _8142 = _8100 + 1;\n    int param_10 = _8096;\n    int param_11 = _8142;\n    float param_12 = _8120;\n    int param_13 = _8104;\n    ivec2 param_14 = _8112;\n    int param_15 = _8128;\n    int param_16 = _8142;\n    float param_17 = _8120;\n    int param_18 = _8104;\n    ivec2 param_19 = _8112;\n    float _8172 = _8092.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8172), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8172), _8092.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7762 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7772 = _7762 + vec3(dot(_7762, _7762.yzx + vec3(33.3300018310546875)));\n    return fract((_7772.x + _7772.y) * _7772.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7786 = floor(p);\n    vec2 _7789 = fract(p);\n    vec2 _7797 = (_7789 * _7789) * (vec2(3.0) - (_7789 * 2.0));\n    vec2 _7802 = mod(_7786, vec2(period));\n    vec2 _7809 = mod(_7786 + vec2(1.0), vec2(period));\n    vec2 param = _7802;\n    vec2 param_1 = vec2(_7809.x, _7802.y);\n    float _7821 = _7797.x;\n    vec2 param_2 = vec2(_7802.x, _7809.y);\n    vec2 param_3 = _7809;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7821), mix(fa_hash21(param_2), fa_hash21(param_3), _7821), _7797.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7864 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7864 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7872 = xz * 3.0;\n    vec2 _7878 = mod(floor(_7872), vec2(3840.0));\n    vec2 param = _7878 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7896 = fract(_7872) - vec2(0.5);\n    vec2 param_1 = _7878 + vec2(3.0);\n    vec2 param_2 = _7878 + vec2(29.0);\n    vec2 _7914 = _7896 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7878 + vec2(17.0);\n    float _7926 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7929 = length(_7914);\n    float _7934 = _7929 - (_7926 * 0.3499999940395355224609375);\n    return (_7914 / vec2(max(_7929, 9.9999997473787516355514526367188e-05))) * ((sin(_7934 * 70.0) * (((1.0 - _7926) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7934)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7896.x), abs(_7896.y))))) * _7864);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8188 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8188;\n    float _8192 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8192;\n    float _8196 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8196;\n    if (((_8188 <= 0.0) && (_8192 <= 0.0)) && (_8196 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8214 = 1.0 - fa_shelter(param);\n    float _8216 = wet;\n    float _8217 = _8216 * _8214;\n    wet = _8217;\n    float _8219 = snow;\n    float _8220 = _8219 * _8214;\n    snow = _8220;\n    float _8222 = pud;\n    float _8223 = _8222 * _8214;\n    pud = _8223;\n    if (((_8217 <= 0.0) && (_8220 <= 0.0)) && (_8223 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8238 = s.normal;\n    float _8242 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8238).y);\n    float _8245 = s.metallic;\n    float _8247 = 1.0 - clamp(_8245, 0.0, 1.0);\n    float _8251 = 1.0 - _8242;\n    float _8252 = wet * _8251;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8252) * _8247));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8252);\n    float _8275 = (0.300000011920928955078125 * _8252) * _8247;\n    if (_8275 > s.clearcoat)\n    {\n        s.clearcoat = _8275;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8288;\n    if (pud > 0.0)\n    {\n        _8288 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8288 = 0.0;\n    }\n    if (_8288 > 0.0)\n    {\n        vec2 _8306 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8306 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8306 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8340 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8288) * _8251;\n        if (_8340 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8340));\n            float _8355 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8355 > 0.0)\n            {\n                vec2 param_5 = _8306;\n                float param_6 = _8355;\n                float param_7 = fa_footprint;\n                vec2 _8367 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8367.x, 0.0, _8367.y) * _8340);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8340));\n            s.metallic *= (1.0 - _8340);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8340);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8340);\n            s.clearcoat = max(s.clearcoat, _8340);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8242 * 0.949999988079071044921875));\n    s.metallic *= _8251;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8242);\n    s.clearcoat *= _8251;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9075 = float(3 << rootLevel);\n    float span = _9075;\n    vec3 _9081 = floor(rel / vec3(_9075));\n    bool _9084 = any(lessThan(_9081, vec3(0.0)));\n    bool _9092;\n    if (!_9084)\n    {\n        _9092 = any(greaterThanEqual(_9081, dims));\n    }\n    else\n    {\n        _9092 = _9084;\n    }\n    if (_9092)\n    {\n        return 0;\n    }\n    int _9112 = int((_9081.x + (dims.x * (_9081.y + (dims.y * _9081.z)))) + 0.5);\n    int param = base + (_9112 / 4);\n    int code = int(fa_light_texel(param)[_9112 & 3]);\n    vec3 org = _9081 * span;\n    int _9130 = rootLevel + 2;\n    for (int k = 0; (k < _9130) && (code > 0); k++)\n    {\n        float _9143 = span;\n        float _9144 = _9143 * 0.5;\n        span = _9144;\n        vec3 _9146 = org;\n        vec3 _9151 = step(_9146 + vec3(_9144), rel);\n        org = _9146 + (_9151 * _9144);\n        int _9169 = int(((_9151.x + (2.0 * _9151.y)) + (4.0 * _9151.z)) + 0.5);\n        int param_1 = (base + code) + (_9169 / 4);\n        code = int(fa_light_texel(param_1)[_9169 & 3]);\n    }\n    int _9186;\n    if (code < 0)\n    {\n        _9186 = -code;\n    }\n    else\n    {\n        _9186 = 0;\n    }\n    return _9186;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5562 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5565 = _5562.x;\n    float _5567 = _5562.z;\n    vec2 e = vec2(_5565, _5567);\n    if (_5562.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5567)) * ((_5565 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5565)) * ((_5567 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9201 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9209 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9217 = fa_light_texel(param_2);\n    float _9221 = max(_9201.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9229 = (fa_world_pos - _9201.xyz) / vec3(_9221);\n    int _9236 = region + int(_9217.x + 0.5);\n    int param_3 = _9236;\n    vec3 param_4 = _9229;\n    vec3 param_5 = _9209.xyz;\n    int param_6 = int(_9209.w + 0.5);\n    int _9250 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9250 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9264 = _9229 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9268 = _9236 + _9250;\n    int param_7 = _9268;\n    vec4 _9270 = fa_light_texel(param_7);\n    bool _9274 = _9270.x < 0.0;\n    int _9277;\n    if (_9274)\n    {\n        _9277 = min(int(_9270.y + 0.5), 8);\n    }\n    else\n    {\n        _9277 = 1;\n    }\n    float _9291 = 0.3257350027561187744140625 * n.y;\n    float _9295 = 0.3257350027561187744140625 * n.z;\n    float _9299 = 0.3257350027561187744140625 * n.x;\n    float _9306 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9313 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9322 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9329 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9342 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9352 = 8 + int(_9217.w);\n    int _9364;\n    float _9520;\n    float _9533;\n    float _9547;\n    for (int i = 0; i < _9277; i++)\n    {\n        if (_9274)\n        {\n            int param_8 = (_9268 + 1) + (i / 4);\n            _9364 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9364 = _9250;\n        }\n        vec4 brick = _9270;\n        if (_9274)\n        {\n            int param_9 = _9236 + _9364;\n            brick = fa_light_texel(param_9);\n        }\n        int _9397 = int(brick.x + 0.5);\n        int _9400 = _9397 & 15;\n        float _9404 = float(1 << _9400);\n        bool _9407 = !_9274;\n        bool _9413;\n        if (_9407)\n        {\n            _9413 = (_9397 & 16) != 0;\n        }\n        else\n        {\n            _9413 = _9407;\n        }\n        bool _9417 = (_9397 & 32) != 0;\n        vec3 spot = _9229;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9274)\n        {\n            vec3 _9426 = spot;\n            vec3 _9435 = clamp(_9426, brick.yzw, brick.yzw + vec3(3.0 * _9404));\n            float _9442 = 1.0 - (length(_9426 - _9435) / _9404);\n            within = _9442;\n            spot = _9435;\n            if (!(_9442 > 0.0))\n            {\n                continue;\n            }\n            float _9452 = 1.0 - within;\n            pull = within / max(_9452 * _9452, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9221 * _9404;\n            info.x = float(_9400);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9479 = (spot - brick.yzw) / vec3(_9404);\n        vec3 _9482 = floor(_9479);\n        vec3 _9483 = clamp(_9482, vec3(0.0), vec3(2.0));\n        vec3 _9488 = clamp(_9479 - _9483, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9352; k++)\n        {\n            float _9506 = float(k & 1);\n            float _9510 = float((k >> 1) & 1);\n            float _9514 = float((k >> 2) & 1);\n            if (_9506 > 0.5)\n            {\n                _9520 = _9488.x;\n            }\n            else\n            {\n                _9520 = 1.0 - _9488.x;\n            }\n            if (_9510 > 0.5)\n            {\n                _9533 = _9488.y;\n            }\n            else\n            {\n                _9533 = 1.0 - _9488.y;\n            }\n            if (_9514 > 0.5)\n            {\n                _9547 = _9488.z;\n            }\n            else\n            {\n                _9547 = 1.0 - _9488.z;\n            }\n            float w = (_9520 * _9533) * _9547;\n            vec3 _9561 = _9483 + vec3(_9506, _9510, _9514);\n            int _9574 = int(((_9561.x + (4.0 * _9561.y)) + (16.0 * _9561.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9236 + _9364) + 1) + (_9574 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9594 = int(blocks[_9574 & 3]);\n            if (_9594 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9594 < 0))\n            {\n                continue;\n            }\n            vec2 _9621 = vec2(float(_9594 % 102) * 10.0, 1024.0 + (float(_9594 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9417)\n            {\n                vec2 param_11 = _9621 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9644 = ((_9264 - (brick.yzw + (_9561 * _9404))) * _9221) - moved;\n            float _9647 = length(_9644);\n            if (_9647 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9656 = _9644 / vec3(_9647);\n                float _9663 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9656, n)) * 0.5);\n                w *= (_9663 * _9663);\n                if (!_9413)\n                {\n                    vec3 param_12 = _9656;\n                    vec2 param_13 = (_9621 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9684 = fa_gi_fetch(param_13);\n                    float _9691 = min(_9647 / _9217.y, 1.0);\n                    float _9694 = _9684.x;\n                    if (_9691 > _9694)\n                    {\n                        float _9707 = max(_9684.y - (_9694 * _9694), 0.0);\n                        float _9712 = _9691 - _9694;\n                        float _9721 = _9707 / max(_9707 + (_9712 * _9712), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9721 * _9721) * _9721);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9621 + vec2(0.5, 10.5);\n            vec4 _9741 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9621 + vec2(1.5, 10.5);\n            vec4 _9746 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9621 + vec2(2.5, 10.5);\n            vec4 _9751 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9621 + vec2(3.5, 10.5);\n            vec4 _9756 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9621 + vec2(4.5, 10.5);\n            vec4 _9761 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9621 + vec2(5.5, 10.5);\n            vec4 _9766 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9621 + vec2(6.5, 10.5);\n            here += ((((((((((_9741.xyz * 0.2820948064327239990234375) + (vec3(_9741.w, _9746.xy) * _9291)) + (vec3(_9746.zw, _9751.x) * _9295)) + (_9751.yzw * _9299)) + (_9756.xyz * _9306)) + (vec3(_9756.w, _9761.xy) * _9313)) + (vec3(_9761.zw, _9766.x) * _9322)) + (_9766.yzw * _9329)) + (fa_gi_fetch(param_20).xyz * _9342)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9857 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9857 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9857 / total));\n        weights += _9857;\n        if (_9407 || (_9857 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9482, vec3(1.0)), 2.0);\n        }\n        if (_9274 && (_9857 > strongest))\n        {\n            strongest = _9857;\n            spacing = _9221 * _9404;\n            info.x = float(_9400);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9217.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9931 = !moving;\n    bool _9938;\n    if (_9931)\n    {\n        _9938 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9938 = _9931;\n    }\n    if (_9938)\n    {\n        return;\n    }\n    vec4 _9943 = slot;\n    float _9945 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9943;\n    spacing = _9945;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9954 = left * layer.w;\n    bool _9957 = !(left > 0.001000000047497451305389404296875);\n    bool _9964;\n    if (!_9957)\n    {\n        _9964 = !(_9954 > 0.0);\n    }\n    else\n    {\n        _9964 = _9957;\n    }\n    if (_9964)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9954);\n    left -= _9954;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9982 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9987 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9987) && (i < 8); i++)\n    {\n        int param = _9982;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10030 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10030;\n        if (!(_10030.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9987 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5542 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5542;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5658 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5663 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5658 > 0.0005000000237487256526947021484375)\n    {\n        if (_5663)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5658;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5658;\n        }\n    }\n    bool _5714 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5714)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5745 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5745)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5663 || _5714) || _5745)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8456 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8461 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8466 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8471 = fa_light_texel(param_3);\n    bool _8474 = _8471.z < 0.5;\n    bool _8482;\n    if (!_8474)\n    {\n        _8482 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8482 = _8474;\n    }\n    if (_8482)\n    {\n        return vec3(0.0);\n    }\n    float _8489 = max(_8456.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8492 = _8461.xyz;\n    vec3 _8496 = _8456.xyz;\n    vec3 _8500 = (fa_world_pos - _8496) / vec3(_8489);\n    vec3 _8509 = min(_8500 + vec3(0.5), (_8492 - vec3(0.5)) - _8500);\n    float _8518 = min(_8509.x, min(_8509.y, _8509.z));\n    if (!(_8518 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8533 = _8492 - vec3(1.0);\n    vec3 _8534 = clamp(_8500, vec3(0.0), _8533);\n    vec3 _8542 = min(floor(_8534), max(_8492 - vec3(2.0), vec3(0.0)));\n    vec3 _8546 = _8534 - _8542;\n    vec3 _8558 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8489));\n    int _8563 = int(_8466.y + 0.5);\n    float _8568 = 0.3257350027561187744140625 * n.y;\n    float _8572 = 0.3257350027561187744140625 * n.z;\n    float _8576 = 0.3257350027561187744140625 * n.x;\n    float _8583 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8590 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8599 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8606 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8619 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8626 = 8 + int(_8471.w);\n    float _8653;\n    float _8666;\n    float _8680;\n    for (int k = 0; k < _8626; k++)\n    {\n        float _8639 = float(k & 1);\n        float _8643 = float((k >> 1) & 1);\n        float _8647 = float((k >> 2) & 1);\n        if (_8639 > 0.5)\n        {\n            _8653 = _8546.x;\n        }\n        else\n        {\n            _8653 = 1.0 - _8546.x;\n        }\n        if (_8643 > 0.5)\n        {\n            _8666 = _8546.y;\n        }\n        else\n        {\n            _8666 = 1.0 - _8546.y;\n        }\n        if (_8647 > 0.5)\n        {\n            _8680 = _8546.z;\n        }\n        else\n        {\n            _8680 = 1.0 - _8546.z;\n        }\n        float _8690 = (_8653 * _8666) * _8680;\n        if (!(_8690 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8703 = min(_8542 + vec3(_8639, _8643, _8647), _8533);\n        int _8723 = int(((_8466.x + _8703.x) + (_8461.x * (_8703.y + (_8461.y * _8703.z)))) + 0.5);\n        vec2 _8737 = vec2(float(_8723 % _8563) * 10.0, 1024.0 + (float(_8723 / _8563) * 11.0));\n        vec2 param_4 = _8737 + vec2(9.5, 10.5);\n        vec4 _8745 = fa_gi_fetch(param_4);\n        bool _8748 = _8745.y < 0.5;\n        bool _8757;\n        if (!_8748)\n        {\n            _8757 = _8745.x > _8471.y;\n        }\n        else\n        {\n            _8757 = _8748;\n        }\n        if (_8757)\n        {\n            continue;\n        }\n        vec3 _8769 = _8558 - (_8496 + (_8703 * _8489));\n        float _8772 = length(_8769);\n        vec3 _8778 = _8769 / vec3(max(_8772, 9.9999997473787516355514526367188e-05));\n        float _8788 = max(9.9999997473787516355514526367188e-05, (dot(-_8778, n) + 1.0) * 0.5);\n        float w = _8690 * (_8788 * _8788);\n        vec3 param_5 = _8778;\n        vec2 param_6 = (_8737 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8808 = fa_gi_fetch(param_6);\n        float _8815 = _8772 / max(_8466.z, 9.9999997473787516355514526367188e-05);\n        float _8818 = _8808.x;\n        if (_8815 > _8818)\n        {\n            float _8831 = max(_8808.y - (_8818 * _8818), 0.0);\n            float _8836 = _8815 - _8818;\n            float _8845 = _8831 / max(_8831 + (_8836 * _8836), 9.9999999600419720025001879548654e-13);\n            w *= ((_8845 * _8845) * _8845);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8737 + vec2(0.5, 10.5);\n        vec2 param_8 = _8737 + vec2(1.5, 10.5);\n        vec2 param_9 = _8737 + vec2(2.5, 10.5);\n        vec2 param_10 = _8737 + vec2(3.5, 10.5);\n        vec2 param_11 = _8737 + vec2(4.5, 10.5);\n        vec2 param_12 = _8737 + vec2(5.5, 10.5);\n        vec2 param_13 = _8737 + vec2(6.5, 10.5);\n        vec2 param_14 = _8737 + vec2(7.5, 10.5);\n        vec2 param_15 = _8737 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8568)) + (fa_gi_fetch(param_9).xyz * _8572)) + (fa_gi_fetch(param_10).xyz * _8576)) + (fa_gi_fetch(param_11).xyz * _8583)) + (fa_gi_fetch(param_12).xyz * _8590)) + (fa_gi_fetch(param_13).xyz * _8599)) + (fa_gi_fetch(param_14).xyz * _8606)) + (fa_gi_fetch(param_15).xyz * _8619)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8518 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8972;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8972 = _8471.x;\n    }\n    else\n    {\n        _8972 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8466.w * _8972);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _8992 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9000;\n    if (_8992)\n    {\n        _9000 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9000 = _8992;\n    }\n    vec4 _9001;\n    if (_9000)\n    {\n        _9001 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9001 = fa_mesh_fs_params[0];\n    }\n    vec3 _9013 = normalize(_9001.xyz - fa_world_pos);\n    int _9018 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9023 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9023) && (k < 8); k++)\n    {\n        int param = _9018 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9013;\n        vec3 _9048 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9053 = param_3 * left;\n        acc += (_9048 * _9053);\n        left -= _9053;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10331 = 1.0 - fa_pv_cover;\n    float left = _10331;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10331 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10346 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10346;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10387 = vec4(fa_world_pos, 1.0);\n        vec2 _10406 = vec2(dot(fa_mesh_fs_params[26], _10387), dot(fa_mesh_fs_params[27], _10387)) / vec2(max(dot(fa_mesh_fs_params[28], _10387), 9.9999997473787516355514526367188e-05));\n        float _10415;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10415 = (_10406.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10415 = 0.5 - (_10406.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10406.x * 0.5) + 0.5, _10415) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6072;\n    if (fa_lm.z > 0.5)\n    {\n        _6072 = 0.0;\n    }\n    else\n    {\n        _6072 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6088 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6072 >= 1.0) && (!_6088))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6103 = fa_light_texel(param_1);\n    bool _6118;\n    if (_6088)\n    {\n        _6118 = (int(_6103.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6118 = _6088;\n    }\n    if (_6118)\n    {\n        return 0.0;\n    }\n    bool _6123 = _6072 < 1.0;\n    bool _6129;\n    if (_6123)\n    {\n        _6129 = _6103.w > 0.5;\n    }\n    else\n    {\n        _6129 = _6123;\n    }\n    return _6129 ? _6072 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _885 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _898 = (c - (ru * hx)) - p;\n        vec3 _904 = ru * (2.0 * hx);\n        float _910 = max(dot(_904, _904), 9.9999999392252902907785028219223e-09);\n        float _914 = dot(_898, _904);\n        float t = clamp((-_914) / _910, 0.0, 1.0);\n        if (_885)\n        {\n            float _929 = dot(r, _904);\n            float _935 = _910 - (_929 * _929);\n            if (abs(_935) > (9.9999997473787516355514526367188e-06 * _910))\n            {\n                t = clamp(((dot(r, _898) * _929) - _914) / _935, 0.0, 1.0);\n            }\n        }\n        return (p + _898) + (_904 * t);\n    }\n    vec3 q = p;\n    float _967 = dot(r, axis);\n    bool _975;\n    if (_885)\n    {\n        _975 = abs(_967) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _975 = _885;\n    }\n    if (_975)\n    {\n        float _985 = dot(c - p, axis) / _967;\n        if (_985 > 0.0)\n        {\n            q = p + (r * _985);\n        }\n    }\n    vec3 _998 = q - c;\n    vec2 xy = vec2(dot(_998, ru), dot(_998, uu));\n    if (shape > 0.5)\n    {\n        float _1013 = length(xy);\n        if (_1013 > hx)\n        {\n            xy *= (hx / _1013);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _591 = abs(d);\n    float _593 = _591.x;\n    float _595 = _591.y;\n    bool _596 = _593 >= _595;\n    bool _604;\n    if (_596)\n    {\n        _604 = _593 >= _591.z;\n    }\n    else\n    {\n        _604 = _596;\n    }\n    int _605;\n    if (_604)\n    {\n        _605 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _618;\n        if (_595 >= _591.z)\n        {\n            _618 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _618 = (d.z > 0.0) ? 4 : 5;\n        }\n        _605 = _618;\n    }\n    return _605;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _804 = dot(d, right);\n    float _808 = dot(d, up);\n    float _819;\n    if (((_804 * _804) + (_808 * _808)) > 1.0000000133514319600180897396058e-10)\n    {\n        _819 = atan(_808, _804) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _819 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_819 - floor(_819)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1051 = fa_light_base(param);\n    bool _1055 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1051;\n    vec4 _1059 = fa_light_texel(param_1);\n    int param_2 = _1051 + 1;\n    vec4 _1064 = fa_light_texel(param_2);\n    float _1067 = _1064.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1077 = _1055 && (_1067 > 2.5);\n    fa_light_is_area = _1077;\n    bool _1079 = _1067 < 0.5;\n    vec3 l;\n    if (_1079)\n    {\n        l = normalize(_1059.xyz);\n        if (_1055)\n        {\n            int param_3 = _1051 + 6;\n            vec4 _1093 = fa_light_texel(param_3);\n            if (_1093.z > 0.5)\n            {\n                int param_4 = _1051 + 4;\n                vec4 _1103 = fa_light_texel(param_4);\n                int param_5 = _1051 + 5;\n                vec4 _1108 = fa_light_texel(param_5);\n                vec2 param_6 = _1093.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1103.xyz) * _1103.w, (-dot(world_pos, _1108.xyz)) * _1108.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1138 = _1059.xyz;\n        vec3 _1140 = _1138 - world_pos;\n        vec3 to_light = _1140;\n        float _1143 = length(_1140);\n        float reach = _1143;\n        bool front = true;\n        if (_1077)\n        {\n            int param_8 = _1051 + 7;\n            reach = max(_1143 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1051 + 4;\n            vec4 _1167 = fa_light_texel(param_9);\n            int param_10 = _1051 + 5;\n            vec4 _1172 = fa_light_texel(param_10);\n            int param_11 = _1051 + 6;\n            vec4 _1177 = fa_light_texel(param_11);\n            float _1178 = _1177.w;\n            int param_12 = _1051 + 2;\n            vec3 _1185 = normalize(fa_light_texel(param_12).xyz);\n            bool _1187 = _1178 > 1.5;\n            bool _1195;\n            if (!_1187)\n            {\n                _1195 = dot(_1185, to_light) < 0.0;\n            }\n            else\n            {\n                _1195 = _1187;\n            }\n            front = _1195;\n            vec3 r = vec3(0.0);\n            bool _1201 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1212;\n            if (_1201)\n            {\n                _1212 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1212 = _1201;\n            }\n            vec4 _1213;\n            if (_1212)\n            {\n                _1213 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1213 = fa_mesh_fs_params[0];\n            }\n            vec3 _1226 = _1213.xyz - world_pos;\n            bool _1230 = dot(n, n) > 0.5;\n            bool _1238;\n            if (_1230)\n            {\n                _1238 = dot(_1226, _1226) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            if (_1238)\n            {\n                r = reflect(-normalize(_1226), normalize(n));\n            }\n            vec3 param_13 = _1138;\n            vec3 param_14 = _1185;\n            vec3 param_15 = _1167.xyz;\n            vec3 param_16 = _1172.xyz;\n            float param_17 = _1167.w;\n            float param_18 = _1172.w;\n            float param_19 = _1178;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1274 = length(to_light);\n        dist = _1274;\n        l = to_light / vec3(max(_1274, 9.9999997473787516355514526367188e-05));\n        float _1288 = reach / max(_1059.w, 0.001000000047497451305389404296875);\n        float _1294 = clamp(1.0 - (_1288 * _1288), 0.0, 1.0);\n        float _1296;\n        if (front)\n        {\n            _1296 = _1294 * _1294;\n        }\n        else\n        {\n            _1296 = 0.0;\n        }\n        atten = _1296;\n        bool _1307 = _1067 < 2.5;\n        if ((_1067 > 1.5) && _1307)\n        {\n            int param_22 = _1051 + 2;\n            vec4 _1315 = fa_light_texel(param_22);\n            float _1325 = _1315.w;\n            int param_23 = _1051 + 3;\n            vec4 _1330 = fa_light_texel(param_23);\n            float _1331 = _1330.x;\n            float cos_inner = _1331;\n            if (_1331 > 1.5)\n            {\n                cos_inner = mix(_1325, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1325, cos_inner, dot(-l, normalize(_1315.xyz)));\n        }\n        if (_1055 && (_1067 < 1.5))\n        {\n            int param_24 = _1051 + 6;\n            vec4 _1355 = fa_light_texel(param_24);\n            if (_1355.z > 0.5)\n            {\n                vec3 _1363 = -to_light;\n                int param_25 = _1051 + 4;\n                int param_26 = _1051 + 5;\n                vec3 _1377 = fa_light_texel(param_25).xyz;\n                vec3 _1381 = fa_light_texel(param_26).xyz;\n                vec3 _1390 = vec3(dot(_1363, _1377), dot(_1363, _1381), dot(_1363, cross(_1377, _1381)));\n                vec3 param_27 = _1390;\n                int _1394 = fa_cube_face(param_27);\n                int param_28 = _1394;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1421 = vec2(dot(_1390, cross(param_29, param_30)), dot(_1390, param_30)) / vec2(max(dot(_1390, param_29), 9.9999997473787516355514526367188e-05));\n                int _1425 = _1394 / 3;\n                vec2 param_31 = _1355.xy + (vec2(float(_1394 - (_1425 * 3)), float(_1425)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1421.x), 0.5 - (0.5 * _1421.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1051 + 7;\n            vec4 _1455 = fa_light_texel(param_33);\n            if (_1455.z > 0.5)\n            {\n                int param_34 = _1051 + 2;\n                int param_35 = _1051 + 4;\n                int param_36 = _1051 + 5;\n                vec2 param_37 = _1455.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1055 && _1307)\n            {\n                int param_42 = _1051 + 6;\n                vec4 _1502 = fa_light_texel(param_42);\n                int param_43 = _1051 + 7;\n                vec4 _1507 = fa_light_texel(param_43);\n                bool _1510 = _1502.z > 0.5;\n                bool _1517;\n                if (!_1510)\n                {\n                    _1517 = _1507.z > 0.5;\n                }\n                else\n                {\n                    _1517 = _1510;\n                }\n                if (_1517)\n                {\n                    int param_44 = _1051 + 2;\n                    vec4 _1524 = fa_light_texel(param_44);\n                    vec3 _1528 = normalize(_1524.xyz);\n                    int param_45 = _1051 + 4;\n                    vec4 _1533 = fa_light_texel(param_45);\n                    int param_46 = _1051 + 5;\n                    vec4 _1538 = fa_light_texel(param_46);\n                    if (_1510)\n                    {\n                        vec3 _1546 = -to_light;\n                        float _1553 = _1524.w;\n                        float _1569 = 0.5 / max(dot(_1546, _1528) * (sqrt(max(1.0 - (_1553 * _1553), 0.0)) / max(_1553, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1502.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1546, _1533.xyz) * _1569), 0.5 - (dot(_1546, _1538.xyz) * _1569));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1507.z > 0.5)\n                    {\n                        vec2 param_49 = _1507.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1528;\n                        vec3 param_52 = _1533.xyz;\n                        vec3 param_53 = _1538.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12044 = _1064.xyz * atten;\n    if (_1055)\n    {\n        _12044 *= fa_light_tint;\n    }\n    int _1637;\n    if (_1079)\n    {\n        _1637 = 0;\n    }\n    else\n    {\n        _1637 = ((_1067 > 1.5) && (_1067 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12044, atten, 1.0, dist, _1637);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2381;\n    if (i == 0)\n    {\n        _2381 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2399;\n        if (i == 1)\n        {\n            _2399 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2407;\n            if (i == 2)\n            {\n                _2407 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2407 = fa_shadows[24].w;\n            }\n            _2399 = _2407;\n        }\n        _2381 = _2399;\n    }\n    return _2381;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2850 = fa_vsm_texel(param);\n    int _2853 = entry & 3;\n    float _2856;\n    if (_2853 == 0)\n    {\n        _2856 = _2850.x;\n    }\n    else\n    {\n        float _2864;\n        if (_2853 == 1)\n        {\n            _2864 = _2850.y;\n        }\n        else\n        {\n            float _2872;\n            if (_2853 == 2)\n            {\n                _2872 = _2850.z;\n            }\n            else\n            {\n                _2872 = _2850.w;\n            }\n            _2864 = _2872;\n        }\n        _2856 = _2864;\n    }\n    return _2856;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2899 = 0.125 * exp2(float(level));\n    float _2905 = exp2(float(got - level));\n    float _2928 = _2899 * _2905;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2899)) + vec2(0.5))) / vec2(_2905)) * _2928), _2928, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2947 = 0.125 * exp2(float(level));\n    vec2 _2956 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2947));\n    float _2958 = _2956.x;\n    bool _2959 = _2958 < 0.0;\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2956.y < 0.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2958 >= 64.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2956.y >= 64.0;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2996 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2956)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2996.y * 64) + _2996.x;\n    float _3008 = fa_vsm_entry(param, param_1);\n    if (_3008 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3020 = (int(_3008 + 0.5) >> 14) & 15;\n    if (_3020 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3020;\n        vec2 param_4 = _2956;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3008);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2956 * _2947), _2947, _3008);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3057 = int(found.w + 0.5);\n    int _3065 = (_3057 & 16383) - 1;\n    int _3071 = int(fa_shadows[44].w + 0.5);\n    float _3075 = found.z * 0.0078125;\n    float _3080;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3080 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3080 = found.z * 0.01171875;\n    }\n    float _3093 = _3080 * b.z;\n    int _3119 = _3065 / _3071;\n    vec2 _3130 = vec2(float(_3065 - (_3119 * _3071)), float(_3119)) * 136.0;\n    uv = ((_3130 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3093)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3130 + vec2(0.5)) / fa_shadows[46].xy, (_3130 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3164 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3169;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3169 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3169 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3093)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3169 * (1.0 + (0.5 * b.w))) / _3164), _3075, _3164, ((_3075 * min(b.w, 3.0)) * 0.5) / _3164);\n    fa_vsm_fresh = float(_3057 >> 18);\n    return (_3057 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2697 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2702 = clamp(dot(n, l), 0.0, 1.0);\n    float _2708 = sqrt(1.0 - (_2702 * _2702));\n    float _2716 = min(_2708 / max(_2702, 0.20000000298023223876953125), 4.0);\n    float _2721;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2721 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2721 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2746 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2721 * _2708)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2746.xy;\n    z = vec4(0.0);\n    float _2754 = _2746.x;\n    bool _2757 = _2754 < rect.x;\n    bool _2766;\n    if (!_2757)\n    {\n        _2766 = _2754 > rect.z;\n    }\n    else\n    {\n        _2766 = _2757;\n    }\n    bool _2775;\n    if (!_2766)\n    {\n        _2775 = _2746.y < rect.y;\n    }\n    else\n    {\n        _2775 = _2766;\n    }\n    bool _2784;\n    if (!_2775)\n    {\n        _2784 = _2746.y > rect.w;\n    }\n    else\n    {\n        _2784 = _2775;\n    }\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2746.z > 1.0;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return false;\n    }\n    float _2800;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2800 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2800 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2746.z - ((_2800 * (1.0 + (0.5 * _2716))) / _2697), fa_shadows[ci * 1 + 20].x, _2697, ((fa_shadows[ci * 1 + 20].x * min(_2716, 3.0)) * 0.5) / _2697);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2440 = fa_shadow_depth(param, param_1);\n    float _2444;\n    if (conv.x < 0.5)\n    {\n        _2444 = _2440;\n    }\n    else\n    {\n        _2444 = (conv.y * conv.z) / (conv.z - (_2440 * (conv.z - conv.y)));\n    }\n    return _2444;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2342;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2342 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2342 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2342, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2490 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2496 = vec2(cos(_2490), sin(_2490));\n    vec2 dir = _2496;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2505;\n        if (k < 0.0)\n        {\n            _2505 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2505 = k;\n        }\n        float _2528 = clamp((_2505 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2546 = sqrt((float(i) + 0.5) * 0.0625) * _2528;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2546));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2560 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2560 < (zr - (_2546 * plane)))\n            {\n                sum += _2560;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2588 = sum / cnt;\n        float _2598;\n        if (k < 0.0)\n        {\n            _2598 = (-k) / max(_2588, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2598 = k;\n        }\n        fa_shadow_want = ((max(zr - _2588, 0.0) * unit) * _2598) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2496;\n    }\n    float lit = 0.0;\n    int _2632 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2632; i_1++)\n    {\n        float _2651 = sqrt((float(i_1) + 0.5) / float(_2632)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2651));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2651 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2632);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4153 = int(fa_shadows[25].x + 0.5);\n    if (_4153 < 1)\n    {\n        return 1.0;\n    }\n    bool _4162 = fa_shadows[29].y > 0.5;\n    float _4172 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4175;\n    if (_4162)\n    {\n        _4175 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4153 - 1;\n        _4175 = fa_shadow_split_at(param);\n    }\n    if (_4172 > _4175)\n    {\n        return 1.0;\n    }\n    int _4197 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4162)\n    {\n        int _4214 = int(fa_shadows[45].w + 0.5);\n        float _4229 = log2(max(((fa_shadows[45].x * _4172) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4234 = clamp(int(floor(_4229)), 0, _4214);\n        own = _4234;\n        if (((fa_shadows[25].y > 0.0) && (_4229 > 0.0)) && (_4234 < _4214))\n        {\n            t = clamp((fract(_4229) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4259 = (_4197 == 2) && (own < _4214);\n        wide = _4259;\n        int _4261;\n        if (_4259)\n        {\n            _4261 = min((own + 2), _4214);\n        }\n        else\n        {\n            _4261 = own;\n        }\n        m = _4261;\n        end = _4214 + 1;\n        tries = _4214 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4277 = _4153 > 1;\n        bool _4284;\n        if (_4277)\n        {\n            _4284 = _4172 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4284 = _4277;\n        }\n        if (_4284)\n        {\n            m = 1;\n        }\n        bool _4288 = _4153 > 2;\n        bool _4295;\n        if (_4288)\n        {\n            _4295 = _4172 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4295 = _4288;\n        }\n        if (_4295)\n        {\n            m = 2;\n        }\n        bool _4299 = _4153 > 3;\n        bool _4306;\n        if (_4299)\n        {\n            _4306 = _4172 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4306 = _4299;\n        }\n        if (_4306)\n        {\n            m = 3;\n        }\n        int _4310 = min(_4153, 4);\n        end = _4310;\n        tries = _4310;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4162)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4346 = clamp(dot(n, l), 0.0, 1.0);\n        float _4352 = sqrt(1.0 - (_4346 * _4346));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4352, min(_4352 / max(_4346, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4445;\n    int _4516;\n    float _4544;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4162)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4399 = fa_vsm_page_at(param_1, param_2);\n            float _4401 = _4399.w;\n            bool _4402 = _4401 >= 0.0;\n            has = _4402;\n            none = (_4401 > (-1.5)) && (!_4402);\n            if (_4402)\n            {\n                vec4 param_3 = _4399;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4422 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4422;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4438 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4438;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4445 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4445 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4197;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4445;\n            float _4487 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4487;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4516 = end;\n            }\n            else\n            {\n                _4516 = m + 1;\n            }\n            m = _4516;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4162)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4544 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4544 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4563 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4544, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4172 - (fa_shadow_split_at(param_29) - _4563)) / _4563, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4162)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4162)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4612 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4172 - (fa_shadows[24].x - _4612)) / _4612, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4633;\n        if ((found + 1) < _4153)\n        {\n            _4633 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4633 = 1.0;\n        }\n        s = mix(s, _4633, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4823 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4829;\n    if (_4823)\n    {\n        _4829 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4829 = _4823;\n    }\n    if (_4829)\n    {\n        float _4843 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4851 = vec4(fa_world_pos, 1.0);\n        float _4857 = dot(fa_mesh_fs_params[28], _4851);\n        if (_4857 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4876 = vec2(dot(fa_mesh_fs_params[26], _4851), dot(fa_mesh_fs_params[27], _4851)) / vec2(_4857);\n            float _4881 = (_4876.x * 0.5) + 0.5;\n            float _4885;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4885 = (_4876.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4885 = 0.5 - (_4876.y * 0.5);\n            }\n            bool _4901 = _4881 >= 0.0;\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4881 < 1.0;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4885 >= 0.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4885 < 1.0;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            if (_4919)\n            {\n                ivec2 _4935 = clamp(ivec2(vec2(_4881, _4885) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4943 = texelFetch(fa_screen_tex_fa_shadow_smp, _4935, 0);\n                bool _4946 = _4943.w > 0.5;\n                bool _4962;\n                if (_4946)\n                {\n                    _4962 = abs(_4843 - _4943.x) <= (((0.00200000009499490261077880859375 * _4843) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4962 = _4946;\n                }\n                if (_4962)\n                {\n                    rt_hit = true;\n                    rt_vis = _4943.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4982 = texelFetch(fa_screen_tex_fa_shadow_smp, _4935 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4983 = _4982.x;\n                        if (_4983 < 16777214.0)\n                        {\n                            float param = _4983;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4996 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4996)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5009 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5009;\n    }\n    if (rt_hit)\n    {\n        float _5014;\n        if (_4996)\n        {\n            _5014 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5014 = rt_vis;\n        }\n        return _5014;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5032 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5039 = texelFetch(fa_screen_tex_fa_shadow_smp, _5032, 0);\n    bool _5042 = _5039.w > 0.5;\n    bool _5052;\n    if (_5042)\n    {\n        _5052 = abs(d - _5039.x) <= tol;\n    }\n    else\n    {\n        _5052 = _5042;\n    }\n    if (_5052)\n    {\n        best = min(best, mod(floor(_5039.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5032;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3228 = int(face.y + 0.5);\n    int _3239 = 32 >> _3228;\n    int _3242 = 32 >> ((want < _3228) ? _3228 : want);\n    int n = _3242;\n    vec2 _3254 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3266 = ivec2(clamp(floor(_3254 * float(_3242)), vec2(0.0), vec2(float(_3242 - 1))));\n    ivec2 page = _3266;\n    int _3284 = (((((_3239 * _3239) - (_3242 * _3242)) * 4) / 3) + (_3266.y * _3242)) + _3266.x;\n    int param = int(face.x + 0.5) + (_3284 >> 2);\n    vec4 _3294 = fa_light_texel(param);\n    int _3297 = _3284 & 3;\n    float _3301;\n    if (_3297 == 0)\n    {\n        _3301 = _3294.x;\n    }\n    else\n    {\n        float _3309;\n        if (_3297 == 1)\n        {\n            _3309 = _3294.y;\n        }\n        else\n        {\n            float _3317;\n            if (_3297 == 2)\n            {\n                _3317 = _3294.z;\n            }\n            else\n            {\n                _3317 = _3294.w;\n            }\n            _3309 = _3317;\n        }\n        _3301 = _3309;\n    }\n    if (_3301 < 0.5)\n    {\n        return -1;\n    }\n    int _3336 = int(_3301 + 0.5);\n    int _3340 = (_3336 >> 14) & 15;\n    int _3342 = 32 >> _3340;\n    n = _3342;\n    float _3345 = float(_3342);\n    page = ivec2(clamp(floor(_3254 * _3345), vec2(0.0), vec2(float(_3342 - 1))));\n    int _3357 = (_3336 & 16383) - 1;\n    int _3362 = int(fa_shadows[44].w + 0.5);\n    float _3373 = ((2.0 * face.z) * q.z) / (_3345 * 128.0);\n    float _3378;\n    if (biases.y > 0.0)\n    {\n        _3378 = biases.y;\n    }\n    else\n    {\n        _3378 = 1.5 * _3373;\n    }\n    vec3 _3392 = q + (dq * _3378);\n    float _3400 = _3392.z;\n    int _3420 = _3357 / _3362;\n    vec2 _3430 = vec2(float(_3357 - (_3420 * _3362)), float(_3420)) * 136.0;\n    uv = ((_3430 + vec2(4.0)) + clamp(((((_3392.xy / vec2((2.0 * face.z) * max(_3400, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3430 + vec2(0.5)) / fa_shadows[46].xy, (_3430 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3460;\n    if (biases.x > 0.0)\n    {\n        _3460 = biases.x;\n    }\n    else\n    {\n        _3460 = 1.5 * _3373;\n    }\n    z = vec4(_3400 - (_3460 * (1.0 + (0.5 * biases.z))), _3373, (_3373 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3336 >> 18);\n    return _3340;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3494 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3501;\n    if (!_3494)\n    {\n        _3501 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3501 = _3494;\n    }\n    if (_3501)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3514 = fa_light_texel(param);\n    float _3515 = _3514.x;\n    if (_3515 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3524 = int(_3515 + 0.5);\n    int param_1 = _3524;\n    vec4 _3528 = fa_light_texel(param_1);\n    int param_2 = _3524 + 1;\n    vec4 _3533 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3536 = _3528.y;\n    if (_3536 > 0.0)\n    {\n        float _3553 = 1.0 - smoothstep(0.75 * _3536, _3536, length(world - fa_shadows[27].xyz));\n        fade = _3553;\n        if (_3553 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3561 = _3528.x;\n    bool _3562 = _3561 > 2.5;\n    int face = 0;\n    bool _3566 = _3561 > 3.5;\n    bool _3578;\n    if (!_3566)\n    {\n        bool _3571 = !_3562;\n        bool _3577;\n        if (_3571)\n        {\n            _3577 = _3561 > 1.5;\n        }\n        else\n        {\n            _3577 = _3571;\n        }\n        _3578 = _3577;\n    }\n    else\n    {\n        _3578 = _3566;\n    }\n    if (_3578)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3592 = clamp(dot(n, l), 0.0, 1.0);\n    float _3598 = sqrt(1.0 - (_3592 * _3592));\n    int _3603 = int(_3528.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3562)\n    {\n        int param_4 = _3524 + 2;\n        vec4 _3622 = fa_light_texel(param_4);\n        int param_5 = (_3524 + 3) + face;\n        vec4 _3629 = fa_light_texel(param_5);\n        if (_3629.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3640 = world - lpos;\n        vec3 axis;\n        if (_3566)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3640;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3598;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3524 + 4;\n            vec3 _3670 = fa_light_texel(param_12).xyz;\n            int param_13 = _3524 + 5;\n            vec3 _3676 = fa_light_texel(param_13).xyz;\n            int param_14 = _3524 + 6;\n            vec3 _3682 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3640, _3670), dot(_3640, _3676), dot(_3640, _3682));\n            vec3 _3702 = vec3(dot(n, _3670), dot(n, _3676), dot(n, _3682));\n            axis = _3702;\n            dq = _3702 * _3598;\n        }\n        planes = _3622.xy;\n        bool _3712 = q.z < _3622.x;\n        bool _3721;\n        if (!_3712)\n        {\n            _3721 = q.z > planes.y;\n        }\n        else\n        {\n            _3721 = _3712;\n        }\n        bool _3734;\n        if (!_3721)\n        {\n            _3734 = abs(q.x) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3734 = _3721;\n        }\n        bool _3747;\n        if (!_3734)\n        {\n            _3747 = abs(q.y) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3747 = _3734;\n        }\n        if (_3747)\n        {\n            return 1.0;\n        }\n        float _3754 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3533.xy, min(sqrt(1.0 - (_3754 * _3754)) / max(abs(dot(n, _3640)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3629.xy, _3622.w, 0.0);\n        int _3827 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3622.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3533.z)), int(_3629.z + 0.5), 5);\n        own = _3827;\n        bool _3832 = (_3603 == 2) && (_3827 < 5);\n        wide = _3832;\n        tries = _3832 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3841 = (_3524 + 2) + (face * 6);\n        int param_15 = _3841;\n        int param_16 = _3841 + 1;\n        int param_17 = _3841 + 3;\n        vec4 _3855 = fa_light_texel(param_17);\n        int param_18 = _3841 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3841 + 5;\n        vec4 _3864 = fa_light_texel(param_19);\n        float _3876 = _3864.x * max(dot(_3855, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3893 = clamp(dot(n, _3855.xyz), -1.0, 1.0);\n        float _3912 = min(sqrt(1.0 - (_3893 * _3893)) / max(abs(dot(n, world - lpos)) / max(dot(_3855, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3915 = _3533.y;\n        float _3917;\n        if (_3915 > 0.0)\n        {\n            _3917 = _3915;\n        }\n        else\n        {\n            _3917 = 1.5 * _3876;\n        }\n        vec4 _3937 = vec4(world + (n * (_3917 * _3598)), 1.0);\n        float _3941 = dot(_3855, _3937);\n        if (_3941 < _3864.y)\n        {\n            return 1.0;\n        }\n        vec2 _3958 = vec2(dot(fa_light_texel(param_15), _3937), dot(fa_light_texel(param_16), _3937)) / vec2(_3941);\n        uv = _3958;\n        bool _3963 = _3958.x < rect.x;\n        bool _3972;\n        if (!_3963)\n        {\n            _3972 = uv.x > rect.z;\n        }\n        else\n        {\n            _3972 = _3963;\n        }\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = uv.y < rect.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3990;\n        if (!_3981)\n        {\n            _3990 = uv.y > rect.w;\n        }\n        else\n        {\n            _3990 = _3981;\n        }\n        if (_3990)\n        {\n            return 1.0;\n        }\n        float _3996 = _3533.x;\n        float _3998;\n        if (_3996 > 0.0)\n        {\n            _3998 = _3996;\n        }\n        else\n        {\n            _3998 = 1.5 * _3876;\n        }\n        z = vec4(_3941 - (_3998 * (1.0 + (0.5 * _3912))), _3876, (_3876 * min(_3912, 3.0)) * 0.5, 0.0);\n        planes = _3864.yz;\n    }\n    float s = -1.0;\n    int _4038;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4070;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3562)\n        {\n            if (wide)\n            {\n                _4038 = min((own + 2), 5);\n            }\n            else\n            {\n                _4038 = own;\n            }\n            int param_20 = _4038;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4059 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4059;\n            if (_4059 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4070 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4070 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3603;\n        float param_37 = _3528.w;\n        float param_38 = _4070;\n        float _4113 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4113 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4113;\n        if (_3562)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4133;\n    if (s < 0.0)\n    {\n        _4133 = 1.0;\n    }\n    else\n    {\n        _4133 = mix(1.0, s, fade);\n    }\n    return _4133;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5072 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5078;\n    if (_5072)\n    {\n        _5078 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5078 = _5072;\n    }\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    if (_5084)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5096 = fa_light_texel(param);\n        float _5097 = _5096.z;\n        if (_5097 > 0.5)\n        {\n            traced = true;\n            float _5110 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5115 = fa_rt_slope;\n            float _5116 = ((0.00200000009499490261077880859375 * _5110) + 0.00999999977648258209228515625) + _5115;\n            vec4 _5122 = vec4(world, 1.0);\n            float _5127 = dot(fa_mesh_fs_params[28], _5122);\n            if (_5127 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5144 = vec2(dot(fa_mesh_fs_params[26], _5122), dot(fa_mesh_fs_params[27], _5122)) / vec2(_5127);\n                float _5149 = (_5144.x * 0.5) + 0.5;\n                float _5153;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5153 = (_5144.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5153 = 0.5 - (_5144.y * 0.5);\n                }\n                bool _5169 = _5149 >= 0.0;\n                bool _5175;\n                if (_5169)\n                {\n                    _5175 = _5149 < 1.0;\n                }\n                else\n                {\n                    _5175 = _5169;\n                }\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5153 >= 0.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5153 < 1.0;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                if (_5187)\n                {\n                    ivec2 _5194 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5205 = clamp(ivec2(vec2(_5149, _5153) * fa_mesh_fs_params[24].zw), ivec2(0), _5194 - ivec2(1));\n                    bool _5208 = _5097 < 1.5;\n                    float _5209;\n                    if (_5208)\n                    {\n                        _5209 = 1.0;\n                    }\n                    else\n                    {\n                        _5209 = (_5097 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5223 = texelFetch(fa_screen_tex_fa_shadow_smp, _5205, 0);\n                    bool _5226 = _5223.w > 0.5;\n                    bool _5236;\n                    if (_5226)\n                    {\n                        _5236 = abs(_5110 - _5223.x) <= _5116;\n                    }\n                    else\n                    {\n                        _5236 = _5226;\n                    }\n                    if (_5236)\n                    {\n                        best = mod(floor(_5223.z / _5209), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5205;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5205 + ivec2(-1);\n                        ivec2 param_2 = _5194;\n                        float param_3 = _5110;\n                        float param_4 = _5116;\n                        float param_5 = _5209;\n                        float param_6 = best;\n                        float _5261 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5261;\n                        ivec2 param_7 = _5205 + ivec2(0, -1);\n                        ivec2 param_8 = _5194;\n                        float param_9 = _5110;\n                        float param_10 = _5116;\n                        float param_11 = _5209;\n                        float param_12 = _5261;\n                        float _5276 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5276;\n                        ivec2 param_13 = _5205 + ivec2(1, -1);\n                        ivec2 param_14 = _5194;\n                        float param_15 = _5110;\n                        float param_16 = _5116;\n                        float param_17 = _5209;\n                        float param_18 = _5276;\n                        float _5291 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5291;\n                        ivec2 param_19 = _5205 + ivec2(-1, 0);\n                        ivec2 param_20 = _5194;\n                        float param_21 = _5110;\n                        float param_22 = _5116;\n                        float param_23 = _5209;\n                        float param_24 = _5291;\n                        float _5306 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5306;\n                        ivec2 param_25 = _5205 + ivec2(1, 0);\n                        ivec2 param_26 = _5194;\n                        float param_27 = _5110;\n                        float param_28 = _5116;\n                        float param_29 = _5209;\n                        float param_30 = _5306;\n                        float _5321 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5321;\n                        ivec2 param_31 = _5205 + ivec2(-1, 1);\n                        ivec2 param_32 = _5194;\n                        float param_33 = _5110;\n                        float param_34 = _5116;\n                        float param_35 = _5209;\n                        float param_36 = _5321;\n                        float _5336 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5336;\n                        ivec2 param_37 = _5205 + ivec2(0, 1);\n                        ivec2 param_38 = _5194;\n                        float param_39 = _5110;\n                        float param_40 = _5116;\n                        float param_41 = _5209;\n                        float param_42 = _5336;\n                        float _5351 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5351;\n                        ivec2 param_43 = _5205 + ivec2(1);\n                        ivec2 param_44 = _5194;\n                        float param_45 = _5110;\n                        float param_46 = _5116;\n                        float param_47 = _5209;\n                        float param_48 = _5351;\n                        float _5366 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5366;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5385 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5194.x, 0), 0);\n                        float _5389;\n                        if (_5208)\n                        {\n                            _5389 = _5385.y;\n                        }\n                        else\n                        {\n                            float _5397;\n                            if (_5097 < 2.5)\n                            {\n                                _5397 = _5385.z;\n                            }\n                            else\n                            {\n                                _5397 = _5385.w;\n                            }\n                            _5389 = _5397;\n                        }\n                        if (_5389 < 16777214.0)\n                        {\n                            float param_49 = _5389;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5416 = !traced;\n    bool _5423;\n    if (!_5416)\n    {\n        _5423 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5423 = _5416;\n    }\n    if (_5423)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5436 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5436;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5798 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5805;\n    if (!_5798)\n    {\n        _5805 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5805 = _5798;\n    }\n    if (_5805)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5818 = fa_light_texel(param);\n    float _5819 = _5818.y;\n    float len = _5819;\n    if (_5819 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5829 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5837;\n    if (_5829)\n    {\n        _5837 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5837 = _5829;\n    }\n    vec4 _5838;\n    if (_5837)\n    {\n        _5838 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5838 = fa_mesh_fs_params[0];\n    }\n    float _5849 = length(world - _5838.xyz);\n    float _5858 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5849);\n    if (_5858 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5864 = len;\n    float _5867 = min(_5864, 0.89999997615814208984375 * dist);\n    len = _5867;\n    float _5873 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5849);\n    float _5878 = _5873 + (0.5 * _5867);\n    vec3 _5884 = world + (gn * _5873);\n    float _5886 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5947;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5901 = (float(k) + _5886) * 0.083333335816860198974609375;\n        vec3 _5909 = _5884 + (l * (_5901 * len));\n        vec4 _5915 = vec4(_5909, 1.0);\n        float _5920 = dot(fa_mesh_fs_params[28], _5915);\n        if (_5920 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5938 = vec2(dot(fa_mesh_fs_params[26], _5915), dot(fa_mesh_fs_params[27], _5915)) / vec2(_5920);\n        float _5942 = _5938.x * 0.5;\n        float _5943 = _5942 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5947 = (_5938.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5947 = 0.5 - (_5938.y * 0.5);\n        }\n        bool _5963 = _5943 < 0.0;\n        bool _5970;\n        if (!_5963)\n        {\n            _5970 = _5943 >= 1.0;\n        }\n        else\n        {\n            _5970 = _5963;\n        }\n        bool _5977;\n        if (!_5970)\n        {\n            _5977 = _5947 < 0.0;\n        }\n        else\n        {\n            _5977 = _5970;\n        }\n        bool _5984;\n        if (!_5977)\n        {\n            _5984 = _5947 >= 1.0;\n        }\n        else\n        {\n            _5984 = _5977;\n        }\n        if (_5984)\n        {\n            break;\n        }\n        vec4 _6008 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5943, _5947) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6008.w < 0.5)\n        {\n            continue;\n        }\n        float _6026 = (dot(fa_mesh_fs_params[29].xyz, _5909) + fa_mesh_fs_params[29].w) - _6008.x;\n        if ((_6026 > _5873) && (_6026 < _5878))\n        {\n            occ = max(occ, (1.0 - (_5901 * _5901)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5943, 0.5 - _5942), min(_5947, 1.0 - _5947))));\n        }\n    }\n    return 1.0 - (occ * _5858);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6196 = fa_baked_keep(param);\n    if (_6196 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6222 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12070 = _6222.color;\n    float _12071 = _6222.attenuation;\n    float _12072 = _6222.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6226 = shadow_always || fa_light_is_area;\n    bool _6233;\n    if (!_6226)\n    {\n        _6233 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6233 = _6226;\n    }\n    bool _6242;\n    if (!_6233)\n    {\n        _6242 = dot(seen, _6222.direction) > 0.0;\n    }\n    else\n    {\n        _6242 = _6233;\n    }\n    bool _6251;\n    if (!_6242)\n    {\n        _6251 = dot(coat, _6222.direction) > 0.0;\n    }\n    else\n    {\n        _6251 = _6242;\n    }\n    bool _6258;\n    if (_6251)\n    {\n        _6258 = _6222.type == 0;\n    }\n    else\n    {\n        _6258 = _6251;\n    }\n    if (_6258 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6222.direction;\n        float _6269 = fa_shadow_factor(param_5, param_6);\n        _12072 = _6269;\n        _12070 = (_12070 * _6269) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6286;\n        if (_6251)\n        {\n            _6286 = _6222.type != 0;\n        }\n        else\n        {\n            _6286 = _6251;\n        }\n        bool _6292;\n        if (_6286)\n        {\n            _6292 = _12071 > 0.0;\n        }\n        else\n        {\n            _6292 = _6286;\n        }\n        if (_6292)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6222.direction;\n            float _6311 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12072 = _6311;\n            _12070 = (_12070 * _6311) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6330;\n    if (_6251)\n    {\n        _6330 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6330 = _6251;\n    }\n    bool _6336;\n    if (_6330)\n    {\n        _6336 = _12071 > 0.0;\n    }\n    else\n    {\n        _6336 = _6330;\n    }\n    if (_6336)\n    {\n        float _6343;\n        if (_6222.type == 0)\n        {\n            _6343 = 1000000000.0;\n        }\n        else\n        {\n            _6343 = _6222._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6222.direction;\n        float param_18 = _6343;\n        float _6361 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12072 *= _6361;\n        _12070 *= _6361;\n    }\n    float _6374 = _12071;\n    float _6375 = _6374 * _6196;\n    _12071 = _6375;\n    vec3 _6379 = _12070;\n    vec3 _6380 = _6379 * _6196;\n    _12070 = _6380;\n    return LightSample(_6222.direction, _6380, _6375, _12072, _6222._distance, _6222.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4677 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4680;\n            if (_4677 == 0)\n            {\n                _4680 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4688;\n                if (_4677 == 1)\n                {\n                    _4688 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4696;\n                    if (_4677 == 2)\n                    {\n                        _4696 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4704;\n                        if (_4677 == 3)\n                        {\n                            _4704 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4714 = bvec3(_4677 == 4);\n                            _4704 = vec3(_4714.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4714.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4714.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4696 = _4704;\n                    }\n                    _4688 = _4696;\n                }\n                _4680 = _4688;\n            }\n            paint = mix(_4680, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4736 = int(fa_shadows[25].x + 0.5);\n    float _4746 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4749 = _4736 > 0;\n    bool _4758;\n    if (_4749)\n    {\n        int param = _4736 - 1;\n        _4758 = _4746 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4758 = _4749;\n    }\n    if (_4758)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4762 = _4736 > 1;\n        bool _4769;\n        if (_4762)\n        {\n            _4769 = _4746 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4769 = _4762;\n        }\n        if (_4769)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4773 = _4736 > 2;\n        bool _4780;\n        if (_4773)\n        {\n            _4780 = _4746 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4780 = _4773;\n        }\n        if (_4780)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4784 = _4736 > 3;\n        bool _4791;\n        if (_4784)\n        {\n            _4791 = _4746 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4791 = _4784;\n        }\n        if (_4791)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10279 = int(fa_pv_info.x + 0.5);\n    vec3 _10283;\n    if (_10279 == 0)\n    {\n        _10283 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10290;\n        if (_10279 == 1)\n        {\n            _10290 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10300 = bvec3(_10279 == 2);\n            _10290 = vec3(_10300.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10300.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10300.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10283 = _10290;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10283 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6842 = ivec2(frag) & ivec2(3);\n    int _6845 = _6842.x;\n    int _6848 = _6842.y;\n    int _6849 = _6848 & 1;\n    int _6862 = _6848 >> 1;\n    return (float((4 * ((2 * ((_6845 & 1) ^ _6849)) + _6849)) + ((2 * ((_6845 >> 1) ^ _6862)) + _6862)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6885 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6885)\n    {\n        vec3 param = c;\n        vec3 _6890 = fa_linear_to_srgb(param);\n        c = _6890;\n    }\n    float _6895 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6900;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6910;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _6910 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _6910 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6910, 0.0);\n        _6900 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6900 = 0.5;\n    }\n    c = floor((c * _6895) + vec3(_6900)) / vec3(_6895);\n    if (_6885)\n    {\n        vec3 param_2 = c;\n        vec3 _6940 = fa_srgb_to_linear(param_2);\n        c = _6940;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11755 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11755 = -_11755;\n    }\n    vec2 param = fa_uv;\n    vec2 _11187 = fa_retro_uv(param);\n    bool _11194 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11202;\n    if (_11194)\n    {\n        _11202 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11202 = _11194;\n    }\n    vec4 _11203;\n    if (_11202)\n    {\n        _11203 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11203 = fa_mesh_fs_params[0];\n    }\n    vec3 _11215 = normalize(_11203.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11755, fa_world_tangent, _11187, fa_vertex_color, _11215, gl_FrontFacing);\n    Surface _11223 = fa_standard_surface(param_2);\n    vec3 _11786 = _11223.albedo;\n    float _11787 = _11223.alpha;\n    vec3 _11788 = _11223.normal;\n    float _11789 = _11223.metallic;\n    float _11790 = _11223.roughness;\n    float _11791 = _11223.occlusion;\n    vec3 _11792 = _11223.emission;\n    float _11793 = _11223.clearcoat;\n    float _11794 = _11223.clearcoat_roughness;\n    vec3 _11795 = _11223.sheen_color;\n    float _11796 = _11223.sheen_roughness;\n    float _11797 = _11223.anisotropy;\n    float _11798 = _11223.anisotropy_rotation;\n    float _11799 = _11223.specular;\n    float _11800 = _11223.ior;\n    vec3 _11801 = _11223.specular_color;\n    float _11802 = _11223.transmission;\n    float _11803 = _11223.thickness;\n    vec3 _11804 = _11223.attenuation_color;\n    float _11805 = _11223.attenuation_distance;\n    float _11806 = _11223.hair;\n    float _11807 = _11223.hair_shift;\n    float _11808 = _11223.hair_secondary_shift;\n    vec3 _11809 = _11223.hair_secondary_color;\n    float _11810 = _11223.hair_wrap;\n    vec2 _11811 = _11223.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11755, fa_world_tangent, _11187, fa_vertex_color, _11215, gl_FrontFacing);\n    Surface param_4 = _11223;\n    surface(param_3, param_4);\n    _11786 = param_4.albedo;\n    _11787 = param_4.alpha;\n    _11788 = param_4.normal;\n    _11789 = param_4.metallic;\n    _11790 = param_4.roughness;\n    _11791 = param_4.occlusion;\n    _11792 = param_4.emission;\n    _11793 = param_4.clearcoat;\n    _11794 = param_4.clearcoat_roughness;\n    _11795 = param_4.sheen_color;\n    _11796 = param_4.sheen_roughness;\n    _11797 = param_4.anisotropy;\n    _11798 = param_4.anisotropy_rotation;\n    _11799 = param_4.specular;\n    _11800 = param_4.ior;\n    _11801 = param_4.specular_color;\n    _11802 = param_4.transmission;\n    _11803 = param_4.thickness;\n    _11804 = param_4.attenuation_color;\n    _11805 = param_4.attenuation_distance;\n    _11806 = param_4.hair;\n    _11807 = param_4.hair_shift;\n    _11808 = param_4.hair_secondary_shift;\n    _11809 = param_4.hair_secondary_color;\n    _11810 = param_4.hair_wrap;\n    _11811 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11786, _11787, _11788, _11789, _11790, _11791, _11792, _11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811);\n        fa_ground_blend(param_5, param_6);\n        _11786 = param_6.albedo;\n        _11787 = param_6.alpha;\n        _11788 = param_6.normal;\n        _11789 = param_6.metallic;\n        _11790 = param_6.roughness;\n        _11791 = param_6.occlusion;\n        _11792 = param_6.emission;\n        _11793 = param_6.clearcoat;\n        _11794 = param_6.clearcoat_roughness;\n        _11795 = param_6.sheen_color;\n        _11796 = param_6.sheen_roughness;\n        _11797 = param_6.anisotropy;\n        _11798 = param_6.anisotropy_rotation;\n        _11799 = param_6.specular;\n        _11800 = param_6.ior;\n        _11801 = param_6.specular_color;\n        _11802 = param_6.transmission;\n        _11803 = param_6.thickness;\n        _11804 = param_6.attenuation_color;\n        _11805 = param_6.attenuation_distance;\n        _11806 = param_6.hair;\n        _11807 = param_6.hair_shift;\n        _11808 = param_6.hair_secondary_shift;\n        _11809 = param_6.hair_secondary_color;\n        _11810 = param_6.hair_wrap;\n        _11811 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11755;\n    vec3 param_9 = _11786;\n    vec3 param_10 = _11788;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11786 = param_9;\n    _11788 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11786, _11787, _11788, _11789, _11790, _11791, _11792, _11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811);\n        vec3 param_12 = _11755;\n        fa_apply_weather(param_11, param_12);\n        _11786 = param_11.albedo;\n        _11787 = param_11.alpha;\n        _11788 = param_11.normal;\n        _11789 = param_11.metallic;\n        _11790 = param_11.roughness;\n        _11791 = param_11.occlusion;\n        _11792 = param_11.emission;\n        _11793 = param_11.clearcoat;\n        _11794 = param_11.clearcoat_roughness;\n        _11795 = param_11.sheen_color;\n        _11796 = param_11.sheen_roughness;\n        _11797 = param_11.anisotropy;\n        _11798 = param_11.anisotropy_rotation;\n        _11799 = param_11.specular;\n        _11800 = param_11.ior;\n        _11801 = param_11.specular_color;\n        _11802 = param_11.transmission;\n        _11803 = param_11.thickness;\n        _11804 = param_11.attenuation_color;\n        _11805 = param_11.attenuation_distance;\n        _11806 = param_11.hair;\n        _11807 = param_11.hair_shift;\n        _11808 = param_11.hair_secondary_shift;\n        _11809 = param_11.hair_secondary_color;\n        _11810 = param_11.hair_wrap;\n        _11811 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11786;\n    }\n    else\n    {\n        vec3 _11286 = _11788;\n        vec3 _11287 = normalize(_11286);\n        bool _11293 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11299;\n        if (_11293)\n        {\n            _11299 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11299 = _11293;\n        }\n        if (_11299)\n        {\n            vec3 param_13 = _11287;\n            vec3 param_14 = _11215;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11788 = _11287;\n        vec3 param_15 = _11287;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _11786) * _11791;\n        int _11322 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11322; ln++)\n        {\n            int param_16 = ln;\n            int _11335 = fa_cl_light(param_16);\n            int param_17 = _11335;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _11335;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _11755;\n            vec3 param_21 = _11755;\n            vec3 param_22 = _11755;\n            bool param_23 = true;\n            LightSample _11356 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput param_24 = SurfaceInput(fa_world_pos, _11755, fa_world_tangent, _11187, fa_vertex_color, _11215, gl_FrontFacing);\n            Surface param_25 = Surface(_11786, _11787, _11788, _11789, _11790, _11791, _11792, _11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811);\n            LightSample param_26 = _11356;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    vec3 _11371 = result;\n    vec3 _11372 = _11371 + _11792;\n    result = _11372;\n    vec3 param_27 = _11372;\n    vec3 param_28 = fa_world_pos;\n    vec3 _11378 = fa_shadow_debug(param_27, param_28);\n    result = _11378;\n    vec3 param_29 = _11378;\n    result = fa_pv_debug(param_29);\n    bool _11384 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11391;\n    if (!_11384)\n    {\n        _11391 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11391 = _11384;\n    }\n    if (_11391)\n    {\n        bool _11407;\n        if (_11194)\n        {\n            _11407 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11407 = _11194;\n        }\n        vec4 _11408;\n        if (_11407)\n        {\n            _11408 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11408 = fa_mesh_fs_params[0];\n        }\n        vec3 _11418 = fa_world_pos - _11408.xyz;\n        float _11424 = dot(_11418, fa_mesh_fs_params[9].xyz);\n        bool _11428 = fa_mesh_fs_params[9].w > 0.5;\n        float _11429;\n        if (_11428)\n        {\n            _11429 = _11424;\n        }\n        else\n        {\n            _11429 = length(_11418);\n        }\n        float _11441 = _11429 - fa_mesh_fs_params[8].x;\n        if (_11441 > 0.0)\n        {\n            float _11450 = fa_mesh_fs_params[7].w * _11441;\n            float tau = _11450 * _11450;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11466;\n                if (_11428)\n                {\n                    _11466 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11424);\n                }\n                else\n                {\n                    bool _11486;\n                    if (_11194)\n                    {\n                        _11486 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11486 = _11194;\n                    }\n                    vec4 _11487;\n                    if (_11486)\n                    {\n                        _11487 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11487 = fa_mesh_fs_params[0];\n                    }\n                    _11466 = _11487.y;\n                }\n                float _11506 = mix(_11466, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11429, 0.0, 1.0));\n                float _11510 = fa_world_pos.y - _11506;\n                float _11515 = _11506 - fa_mesh_fs_params[8].z;\n                float _11520 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11523 = _11515 <= 0.0;\n                bool _11524 = !_11523;\n                bool _11530;\n                if (_11524)\n                {\n                    _11530 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11530 = _11523;\n                }\n                float _11531;\n                if (_11530)\n                {\n                    _11531 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11531 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11515, 80.0));\n                }\n                bool _11558;\n                if (_11524)\n                {\n                    _11558 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11558 = _11523;\n                }\n                float _11559;\n                if (_11558)\n                {\n                    _11559 = fa_mesh_fs_params[8].y * _11515;\n                }\n                else\n                {\n                    _11559 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11515, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11584 = _11520 <= 0.0;\n                bool _11591;\n                if (!_11584)\n                {\n                    _11591 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11591 = _11584;\n                }\n                float _11592;\n                if (_11591)\n                {\n                    _11592 = fa_mesh_fs_params[8].y * _11520;\n                }\n                else\n                {\n                    _11592 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11520, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11619;\n                if (abs(_11510) < 0.001000000047497451305389404296875)\n                {\n                    _11619 = _11531;\n                }\n                else\n                {\n                    _11619 = (_11592 - _11559) / _11510;\n                }\n                tau += (_11441 * max(_11619, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11429 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11667 = fa_tr_blend;\n    float _11671 = max(_11667, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11671;\n    if (_11671 > 0.0)\n    {\n        float _11677 = 1.0 - fa_tr_blend;\n        result /= vec3(_11677);\n        _11787 *= _11677;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_30 = result;\n        vec3 _11694 = fa_retro_depth(param_30);\n        result = _11694;\n    }\n    fa_frag_color = vec4(result, _11787);\n}\n\n",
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
            "inst_name": "_718",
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
            "inst_name": "_2393",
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
            "inst_name": "_718",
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
            "inst_name": "_2393",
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
            "inst_name": "_718",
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
            "inst_name": "_2393",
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
            "inst_name": "_718",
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
            "inst_name": "_2393",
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
