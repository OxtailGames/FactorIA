{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6687;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6687 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6687 = uv;\n    }\n    return _6687;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1587 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1594;\n    if (!_1587)\n    {\n        _1594 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1594 = _1587;\n    }\n    bool _1602;\n    if (!_1594)\n    {\n        _1602 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1602 = _1594;\n    }\n    bool _1609;\n    if (!_1602)\n    {\n        _1609 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1609 = _1602;\n    }\n    bool _1616;\n    if (!_1609)\n    {\n        _1616 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1616 = _1609;\n    }\n    if (_1616)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1626 = vec4(world_pos, 1.0);\n    float _1632 = dot(fa_mesh_fs_params[16], _1626);\n    if (!(_1632 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1654 = vec2(dot(fa_mesh_fs_params[14], _1626), dot(fa_mesh_fs_params[15], _1626)) / vec2(_1632);\n    int _1658 = int(fa_mesh_fs_params[18].x);\n    int _1662 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1662) + clamp(int(floor(((_1654.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1662 - 1)) * _1658)) + clamp(int(floor(((_1654.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1658 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1738 = fa_cluster_texel(param);\n    return ivec2(int(_1738.x), int(_1738.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5984 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5987 = fwidth(_5984);\n    bool _5990 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5997;\n    if (!_5990)\n    {\n        _5997 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5997 = _5990;\n    }\n    if (_5997)\n    {\n        fa_rt_slope = min(1.5 * _5987, 0.100000001490116119384765625 * _5984);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6012 = fa_cluster_lookup(param);\n    fa_cl_slot = _6012.x;\n    fa_cl_local = _6012.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6264;\n    if (info.x < 0.0)\n    {\n        _6264 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6264 = info.x;\n    }\n    int _6275 = int(_6264);\n    int param = _6275 + (level >> 1);\n    vec4 _6282 = fa_vt_texel(param);\n    vec2 _6287;\n    if ((level & 1) == 0)\n    {\n        _6287 = _6282.xy;\n    }\n    else\n    {\n        _6287 = _6282.zw;\n    }\n    vec2 _6305 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6308 = fract(uv);\n    vec2 _6322 = min(floor((_6308 * _6305) * vec2(0.0078125)), ceil(_6305 * vec2(0.0078125)) - vec2(1.0));\n    int _6338 = (int(_6287.x) + (int(_6322.y) * int(_6287.y))) + int(_6322.x);\n    int param_1 = (_6275 + 8) + (_6338 >> 2);\n    vec4 _6346 = fa_vt_texel(param_1);\n    int _6349 = _6338 & 3;\n    float _6353;\n    if (_6349 == 0)\n    {\n        _6353 = _6346.x;\n    }\n    else\n    {\n        float _6361;\n        if (_6349 == 1)\n        {\n            _6361 = _6346.y;\n        }\n        else\n        {\n            float _6369;\n            if (_6349 == 2)\n            {\n                _6369 = _6346.z;\n            }\n            else\n            {\n                _6369 = _6346.w;\n            }\n            _6361 = _6369;\n        }\n        _6353 = _6361;\n    }\n    float _6383 = max(_6353 - 1.0, 0.0);\n    float _6388 = floor(_6383 * 0.000244140625);\n    float _6393 = _6383 - (_6388 * 4096.0);\n    float _6397 = floor(_6393 * 0.015625);\n    vec2 _6413 = max(floor(info.yz * exp2(-_6388)), vec2(1.0));\n    return vec4((((vec2(_6393 - (_6397 * 64.0), _6397) * 136.0) + vec2(4.0)) + clamp((_6308 * _6413) - (min(floor(_6322 * exp2(float(level) - _6388)), ceil(_6413 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6413 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6466 = dx * info.yz;\n    vec2 _6471 = dy * info.yz;\n    float _6475 = dot(_6466, _6466);\n    float _6479 = dot(_6471, _6471);\n    float _6500 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6509 = clamp((0.5 * log2(max(max(min(_6475, _6479), max(_6475, _6479) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6500);\n    float _6512 = floor(_6509);\n    weight = _6509 - _6512;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6512);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6512 + 1.0, _6500));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6539 = dx * tap.zw;\n    vec2 _6544 = dy * tap.zw;\n    float _6552 = max(length(_6539), length(_6544)) * side;\n    float _6556;\n    if (_6552 > 4.0)\n    {\n        _6556 = 4.0 / _6552;\n    }\n    else\n    {\n        _6556 = 1.0;\n    }\n    return vec4(_6539 * _6556, _6544 * _6556);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6598 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6604 = min(_6598, vec2(128.0) - _6598);\n    vec3 _6618 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6626 = bvec3(min(_6604.x, _6604.y) < 2.0);\n    return vec4(vec3(_6626.x ? vec3(0.0).x : _6618.x, _6626.y ? vec3(0.0).y : _6618.y, _6626.z ? vec3(0.0).z : _6618.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6671 = fa_linear_to_srgb(param);\n        c = _6671;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6679 = fa_srgb_to_linear(param_1);\n            c = _6679;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _452;\n    if (i.front_facing)\n    {\n        _452 = i.world_normal;\n    }\n    else\n    {\n        _452 = -i.world_normal;\n    }\n    vec3 _476 = normalize(i.world_tangent.xyz - (_452 * dot(_452, i.world_tangent.xyz)));\n    vec3 _503 = normalize(((_476 * m.x) + ((cross(_452, _476) * i.world_tangent.w) * m.y)) + (_452 * m.z));\n    vec3 _506;\n    if (i.front_facing)\n    {\n        _506 = _503;\n    }\n    else\n    {\n        _506 = -_503;\n    }\n    return _506;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6816 = dFdx(i.uv);\n    vec2 _6820 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6816;\n        vec2 param_3 = _6820;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6816;\n        vec2 param_9 = _6820;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _6860 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6816;\n        vec2 param_13 = _6820;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _6871 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _6860.xy, _6860.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _6871.xy, _6871.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _6930 = fa_tex_fix(param_21, param_22);\n    vec4 _10198 = base_t;\n    _10198.x = _6930.x;\n    _10198.y = _6930.y;\n    _10198.z = _6930.z;\n    base_t = _10198;\n    vec4 _6944 = (_10198 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9927 = i.world_normal;\n    vec2 _9950 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _6964 = dFdx(i.uv);\n        vec2 _6968 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _6964;\n            vec2 param_26 = _6968;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _6964;\n            vec2 param_32 = _6968;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _7007 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _6964;\n            vec2 param_36 = _6968;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _7018 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7007.xy, _7007.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7018.xy, _7018.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7077 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7077 * 2.0) - vec3(1.0);\n        bool _7084 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7091;\n        if (_7084)\n        {\n            _7091 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7091 = _7084;\n        }\n        if (_7091)\n        {\n            _9950 = m.xy;\n        }\n        else\n        {\n            vec3 _7100 = m;\n            vec2 _7102 = _7100.xy * fa_mesh_fs_params[6].x;\n            vec3 _10207 = _7100;\n            _10207.x = _7102.x;\n            _10207.y = _7102.y;\n            m = _10207;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _10207;\n            _9927 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7116 = dFdx(i.uv);\n    vec2 _7120 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7116;\n        vec2 param_51 = _7120;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7116;\n        vec2 param_57 = _7120;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _7159 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7116;\n        vec2 param_61 = _7120;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _7170 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7159.xy, _7159.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7170.xy, _7170.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7228 = fa_tex_fix(param_69, param_70);\n    vec4 _10211 = mrt;\n    _10211.x = _7228.x;\n    _10211.y = _7228.y;\n    _10211.z = _7228.z;\n    mrt = _10211;\n    vec2 _7252 = dFdx(i.uv);\n    vec2 _7256 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7252;\n        vec2 param_74 = _7256;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7252;\n        vec2 param_80 = _7256;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _7295 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7252;\n        vec2 param_84 = _7256;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _7306 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7295.xy, _7295.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7306.xy, _7306.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7365 = fa_tex_fix(param_92, param_93);\n    vec2 _7377 = dFdx(i.uv);\n    vec2 _7381 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7377;\n        vec2 param_97 = _7381;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7377;\n        vec2 param_103 = _7381;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _7420 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7377;\n        vec2 param_107 = _7381;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _7431 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7420.xy, _7420.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7431.xy, _7431.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7495 = fa_tex_fix(param_115, param_116);\n    float _9932 = fa_mesh_fs_params[20].x;\n    float _9933 = fa_mesh_fs_params[20].y;\n    float _9936 = fa_mesh_fs_params[20].z;\n    float _9935 = fa_mesh_fs_params[21].w;\n    float _9938 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9932 *= _7365.y;\n            _9933 *= _7365.z;\n            _9935 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9936 *= mrt.x;\n            _9938 *= mrt.w;\n        }\n    }\n    return Surface(_6944.xyz, _6944.w, _9927, clamp(fa_mesh_fs_params[5].x * _7228.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7228.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7365.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7495), _9932, _9933, fa_mesh_fs_params[21].xyz, _9935, _9936, fa_mesh_fs_params[20].w, _9938, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _9950);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1818 = rect.zw - rect.xy;\n    vec2 _1822 = _1818 * atlas;\n    vec2 _1826 = ddx * _1822;\n    vec2 _1830 = ddy * _1822;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1818), clamp(0.5 * log2(max(max(dot(_1826, _1826), dot(_1830, _1830)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1863 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1870;\n    if (!_1863)\n    {\n        _1870 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1870 = _1863;\n    }\n    if (_1870)\n    {\n        return;\n    }\n    vec3 _1876 = dFdx(world_pos);\n    vec3 _1879 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1883 = fa_cluster_texel(param);\n    int _1887 = int(_1883.w);\n    if (_1887 < 1)\n    {\n        return;\n    }\n    int _1897 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1897;\n    vec4 _1901 = fa_light_texel(param_1);\n    vec2 _1904 = _1901.yz;\n    int _1908 = int(_1901.w);\n    int param_2 = _1897 + 1;\n    vec4 _1913 = fa_light_texel(param_2);\n    float _1914 = _1913.x;\n    int _1920 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1924 = int(_1883.z);\n    vec3 _2189;\n    for (int k = 0; k < _1887; k++)\n    {\n        int _1937 = _1924 + k;\n        int param_3 = _1908 + (_1937 >> 2);\n        int _1954 = (_1897 + 2) + (int(fa_light_texel(param_3)[_1937 & 3]) * 7);\n        int param_4 = _1954 + 6;\n        vec4 _1959 = fa_light_texel(param_4);\n        if (((int(_1959.w + 0.5) >> _1920) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1954;\n        vec4 _1974 = fa_light_texel(param_5);\n        int param_6 = _1954 + 1;\n        vec4 _1979 = fa_light_texel(param_6);\n        int param_7 = _1954 + 2;\n        vec4 _1984 = fa_light_texel(param_7);\n        vec3 _1987 = _1974.xyz;\n        float _1992 = dot(_1987, world_pos) + _1974.w;\n        vec3 _1994 = _1979.xyz;\n        float _1999 = dot(_1994, world_pos) + _1979.w;\n        vec3 _2001 = _1984.xyz;\n        float _2006 = dot(_2001, world_pos) + _1984.w;\n        bool _2011 = abs(_1992) > 0.5;\n        bool _2019;\n        if (!_2011)\n        {\n            _2019 = abs(_1999) > 0.5;\n        }\n        else\n        {\n            _2019 = _2011;\n        }\n        bool _2027;\n        if (!_2019)\n        {\n            _2027 = abs(_2006) > 0.5;\n        }\n        else\n        {\n            _2027 = _2019;\n        }\n        if (_2027)\n        {\n            continue;\n        }\n        float _2042 = clamp(dot(geo_normal, normalize(_2001)) * _1959.z, 0.0, 1.0);\n        if (_2042 <= 0.0)\n        {\n            continue;\n        }\n        float _2062 = (clamp((0.5 - abs(_2006)) * 10.0, 0.0, 1.0) * _2042) * _1959.x;\n        vec2 _2070 = vec2(_1992 + 0.5, 0.5 - _1999);\n        vec2 _2080 = vec2(dot(_1987, _1876), dot(_1994, _1876));\n        vec2 _2090 = vec2(dot(_1987, _1879), dot(_1994, _1879));\n        int param_8 = _1954 + 5;\n        vec4 _2095 = fa_light_texel(param_8);\n        int param_9 = _1954 + 3;\n        vec4 _2100 = fa_light_texel(param_9);\n        int param_10 = _1954 + 4;\n        vec4 _2105 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2095.xyz;\n        bool _2115 = _2100.z > _2100.x;\n        if (_2115)\n        {\n            vec4 param_11 = _2100;\n            vec2 param_12 = _2070;\n            vec2 param_13 = _1904;\n            vec2 param_14 = _2080;\n            vec2 param_15 = _2090;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1914 > 0.5) && (_1914 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2141 = fa_dc_to_linear(param_16);\n                vec4 _10028 = tx;\n                _10028.x = _2141.x;\n                _10028.y = _2141.y;\n                _10028.z = _2141.z;\n                tx = _10028;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2062 * tex_a) * _2095.w, 0.0, 1.0)));\n        if (_2105.z > _2105.x)\n        {\n            vec4 param_17 = _2105;\n            vec2 param_18 = _2070;\n            vec2 param_19 = _1904;\n            vec2 param_20 = _2080;\n            vec2 param_21 = _2090;\n            vec4 _2185 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1914 > 1.5)\n            {\n                vec3 param_22 = _2185.xyz;\n                vec3 _2195 = fa_dc_to_srgb(param_22);\n                _2189 = _2195;\n            }\n            else\n            {\n                _2189 = _2185.xyz;\n            }\n            vec3 _2204 = (_2189 * 2.0) - vec3(1.0);\n            vec2 _2209 = _2204.xy * _1959.y;\n            vec3 _2231 = (normalize(_1987) * _2209.x) + (normalize(_1994) * _2209.y);\n            vec3 _2234 = normalize(normal);\n            normal = normalize(mix(_2234, normalize((_2234 * max(_2204.z, 0.0500000007450580596923828125)) + (_2231 - (_2234 * dot(_2234, _2231)))), vec3(clamp(_2062 * (_2115 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7830 = ix < org.x;\n    bool _7839;\n    if (!_7830)\n    {\n        _7839 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7839 = _7830;\n    }\n    bool _7847;\n    if (!_7839)\n    {\n        _7847 = iz < org.y;\n    }\n    else\n    {\n        _7847 = _7839;\n    }\n    bool _7856;\n    if (!_7847)\n    {\n        _7856 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7856 = _7847;\n    }\n    if (_7856)\n    {\n        return 0.0;\n    }\n    int _7866 = ((ix & 31) * 32) + (iz & 31);\n    int _7871 = base + (_7866 >> 2);\n    vec4 _7882 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7871 & 1023, _7871 >> 10), 0);\n    int _7885 = _7866 & 3;\n    float _7889;\n    if (_7885 == 0)\n    {\n        _7889 = _7882.x;\n    }\n    else\n    {\n        float _7897;\n        if (_7885 == 1)\n        {\n            _7897 = _7882.y;\n        }\n        else\n        {\n            float _7905;\n            if (_7885 == 2)\n            {\n                _7905 = _7882.z;\n            }\n            else\n            {\n                _7905 = _7882.w;\n            }\n            _7897 = _7905;\n        }\n        _7889 = _7897;\n    }\n    return float(y < (_7889 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7935 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7940 = _7935.xz - vec2(0.5);\n    vec2 _7943 = floor(_7940);\n    vec2 _7947 = _7940 - _7943;\n    int _7951 = int(_7943.x);\n    int _7955 = int(_7943.y);\n    int _7959 = int(fa_mesh_fs_params[67].x);\n    ivec2 _7967 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _7951;\n    int param_1 = _7955;\n    float _7975 = _7935.y;\n    float param_2 = _7975;\n    int param_3 = _7959;\n    ivec2 param_4 = _7967;\n    int _7983 = _7951 + 1;\n    int param_5 = _7983;\n    int param_6 = _7955;\n    float param_7 = _7975;\n    int param_8 = _7959;\n    ivec2 param_9 = _7967;\n    int _7997 = _7955 + 1;\n    int param_10 = _7951;\n    int param_11 = _7997;\n    float param_12 = _7975;\n    int param_13 = _7959;\n    ivec2 param_14 = _7967;\n    int param_15 = _7983;\n    int param_16 = _7997;\n    float param_17 = _7975;\n    int param_18 = _7959;\n    ivec2 param_19 = _7967;\n    float _8027 = _7947.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8027), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8027), _7947.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7617 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7627 = _7617 + vec3(dot(_7617, _7617.yzx + vec3(33.3300018310546875)));\n    return fract((_7627.x + _7627.y) * _7627.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7641 = floor(p);\n    vec2 _7644 = fract(p);\n    vec2 _7652 = (_7644 * _7644) * (vec2(3.0) - (_7644 * 2.0));\n    vec2 _7657 = mod(_7641, vec2(period));\n    vec2 _7664 = mod(_7641 + vec2(1.0), vec2(period));\n    vec2 param = _7657;\n    vec2 param_1 = vec2(_7664.x, _7657.y);\n    float _7676 = _7652.x;\n    vec2 param_2 = vec2(_7657.x, _7664.y);\n    vec2 param_3 = _7664;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7676), mix(fa_hash21(param_2), fa_hash21(param_3), _7676), _7652.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7719 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7719 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7727 = xz * 3.0;\n    vec2 _7733 = mod(floor(_7727), vec2(3840.0));\n    vec2 param = _7733 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7751 = fract(_7727) - vec2(0.5);\n    vec2 param_1 = _7733 + vec2(3.0);\n    vec2 param_2 = _7733 + vec2(29.0);\n    vec2 _7769 = _7751 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7733 + vec2(17.0);\n    float _7781 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7784 = length(_7769);\n    float _7789 = _7784 - (_7781 * 0.3499999940395355224609375);\n    return (_7769 / vec2(max(_7784, 9.9999997473787516355514526367188e-05))) * ((sin(_7789 * 70.0) * (((1.0 - _7781) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7789)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7751.x), abs(_7751.y))))) * _7719);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8043 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8043;\n    float _8047 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8047;\n    float _8051 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8051;\n    if (((_8043 <= 0.0) && (_8047 <= 0.0)) && (_8051 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8069 = 1.0 - fa_shelter(param);\n    float _8071 = wet;\n    float _8072 = _8071 * _8069;\n    wet = _8072;\n    float _8074 = snow;\n    float _8075 = _8074 * _8069;\n    snow = _8075;\n    float _8077 = pud;\n    float _8078 = _8077 * _8069;\n    pud = _8078;\n    if (((_8072 <= 0.0) && (_8075 <= 0.0)) && (_8078 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8093 = s.normal;\n    float _8097 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8093).y);\n    float _8100 = s.metallic;\n    float _8102 = 1.0 - clamp(_8100, 0.0, 1.0);\n    float _8106 = 1.0 - _8097;\n    float _8107 = wet * _8106;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8107) * _8102));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8107);\n    float _8130 = (0.300000011920928955078125 * _8107) * _8102;\n    if (_8130 > s.clearcoat)\n    {\n        s.clearcoat = _8130;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8143;\n    if (pud > 0.0)\n    {\n        _8143 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8143 = 0.0;\n    }\n    if (_8143 > 0.0)\n    {\n        vec2 _8161 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8161 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8161 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8195 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8143) * _8106;\n        if (_8195 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8195));\n            float _8210 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8210 > 0.0)\n            {\n                vec2 param_5 = _8161;\n                float param_6 = _8210;\n                float param_7 = fa_footprint;\n                vec2 _8222 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8222.x, 0.0, _8222.y) * _8195);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8195));\n            s.metallic *= (1.0 - _8195);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8195);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8195);\n            s.clearcoat = max(s.clearcoat, _8195);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8097 * 0.949999988079071044921875));\n    s.metallic *= _8106;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8097);\n    s.clearcoat *= _8106;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5387 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5387;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5503 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5508 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5503 > 0.0005000000237487256526947021484375)\n    {\n        if (_5508)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5503;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5503;\n        }\n    }\n    bool _5559 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5559)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5590 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5590)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5508 || _5559) || _5590)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5407 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5410 = _5407.x;\n    float _5412 = _5407.z;\n    vec2 e = vec2(_5410, _5412);\n    if (_5407.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5412)) * ((_5410 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5410)) * ((_5412 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8311 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8316 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8321 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8326 = fa_light_texel(param_3);\n    bool _8329 = _8326.z < 0.5;\n    bool _8337;\n    if (!_8329)\n    {\n        _8337 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8337 = _8329;\n    }\n    if (_8337)\n    {\n        return vec3(0.0);\n    }\n    float _8344 = max(_8311.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8347 = _8316.xyz;\n    vec3 _8351 = _8311.xyz;\n    vec3 _8355 = (fa_world_pos - _8351) / vec3(_8344);\n    vec3 _8364 = min(_8355 + vec3(0.5), (_8347 - vec3(0.5)) - _8355);\n    float _8373 = min(_8364.x, min(_8364.y, _8364.z));\n    if (!(_8373 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8388 = _8347 - vec3(1.0);\n    vec3 _8389 = clamp(_8355, vec3(0.0), _8388);\n    vec3 _8397 = min(floor(_8389), max(_8347 - vec3(2.0), vec3(0.0)));\n    vec3 _8401 = _8389 - _8397;\n    vec3 _8413 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8344));\n    int _8418 = int(_8321.y + 0.5);\n    float _8423 = 0.3257350027561187744140625 * n.y;\n    float _8427 = 0.3257350027561187744140625 * n.z;\n    float _8431 = 0.3257350027561187744140625 * n.x;\n    float _8438 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8445 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8454 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8461 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8474 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8481 = 8 + int(_8326.w);\n    float _8508;\n    float _8521;\n    float _8535;\n    for (int k = 0; k < _8481; k++)\n    {\n        float _8494 = float(k & 1);\n        float _8498 = float((k >> 1) & 1);\n        float _8502 = float((k >> 2) & 1);\n        if (_8494 > 0.5)\n        {\n            _8508 = _8401.x;\n        }\n        else\n        {\n            _8508 = 1.0 - _8401.x;\n        }\n        if (_8498 > 0.5)\n        {\n            _8521 = _8401.y;\n        }\n        else\n        {\n            _8521 = 1.0 - _8401.y;\n        }\n        if (_8502 > 0.5)\n        {\n            _8535 = _8401.z;\n        }\n        else\n        {\n            _8535 = 1.0 - _8401.z;\n        }\n        float _8545 = (_8508 * _8521) * _8535;\n        if (!(_8545 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8558 = min(_8397 + vec3(_8494, _8498, _8502), _8388);\n        int _8578 = int(((_8321.x + _8558.x) + (_8316.x * (_8558.y + (_8316.y * _8558.z)))) + 0.5);\n        vec2 _8592 = vec2(float(_8578 % _8418) * 10.0, 1024.0 + (float(_8578 / _8418) * 11.0));\n        vec2 param_4 = _8592 + vec2(9.5, 10.5);\n        vec4 _8600 = fa_gi_fetch(param_4);\n        bool _8603 = _8600.y < 0.5;\n        bool _8612;\n        if (!_8603)\n        {\n            _8612 = _8600.x > _8326.y;\n        }\n        else\n        {\n            _8612 = _8603;\n        }\n        if (_8612)\n        {\n            continue;\n        }\n        vec3 _8624 = _8413 - (_8351 + (_8558 * _8344));\n        float _8627 = length(_8624);\n        vec3 _8633 = _8624 / vec3(max(_8627, 9.9999997473787516355514526367188e-05));\n        float _8643 = max(9.9999997473787516355514526367188e-05, (dot(-_8633, n) + 1.0) * 0.5);\n        float w = _8545 * (_8643 * _8643);\n        vec3 param_5 = _8633;\n        vec2 param_6 = (_8592 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8663 = fa_gi_fetch(param_6);\n        float _8670 = _8627 / max(_8321.z, 9.9999997473787516355514526367188e-05);\n        float _8673 = _8663.x;\n        if (_8670 > _8673)\n        {\n            float _8686 = max(_8663.y - (_8673 * _8673), 0.0);\n            float _8691 = _8670 - _8673;\n            float _8700 = _8686 / max(_8686 + (_8691 * _8691), 9.9999999600419720025001879548654e-13);\n            w *= ((_8700 * _8700) * _8700);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8592 + vec2(0.5, 10.5);\n        vec2 param_8 = _8592 + vec2(1.5, 10.5);\n        vec2 param_9 = _8592 + vec2(2.5, 10.5);\n        vec2 param_10 = _8592 + vec2(3.5, 10.5);\n        vec2 param_11 = _8592 + vec2(4.5, 10.5);\n        vec2 param_12 = _8592 + vec2(5.5, 10.5);\n        vec2 param_13 = _8592 + vec2(6.5, 10.5);\n        vec2 param_14 = _8592 + vec2(7.5, 10.5);\n        vec2 param_15 = _8592 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8423)) + (fa_gi_fetch(param_9).xyz * _8427)) + (fa_gi_fetch(param_10).xyz * _8431)) + (fa_gi_fetch(param_11).xyz * _8438)) + (fa_gi_fetch(param_12).xyz * _8445)) + (fa_gi_fetch(param_13).xyz * _8454)) + (fa_gi_fetch(param_14).xyz * _8461)) + (fa_gi_fetch(param_15).xyz * _8474)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8373 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8827;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8827 = _8326.x;\n    }\n    else\n    {\n        _8827 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8321.w * _8827);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _8848 = fa_mesh_fs_params[70].x > 0.0;\n    bool _8856;\n    if (_8848)\n    {\n        _8856 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _8856 = _8848;\n    }\n    vec4 _8857;\n    if (_8856)\n    {\n        _8857 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _8857 = fa_mesh_fs_params[0];\n    }\n    vec3 _8869 = normalize(_8857.xyz - fa_world_pos);\n    int _8874 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8879 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8879) && (k < 8); k++)\n    {\n        int param = _8874 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8869;\n        vec3 _8904 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8909 = param_3 * left;\n        acc += (_8904 * _8909);\n        left -= _8909;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8938 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8938;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8979 = vec4(fa_world_pos, 1.0);\n        vec2 _8998 = vec2(dot(fa_mesh_fs_params[26], _8979), dot(fa_mesh_fs_params[27], _8979)) / vec2(max(dot(fa_mesh_fs_params[28], _8979), 9.9999997473787516355514526367188e-05));\n        float _9007;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9007 = (_8998.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9007 = 0.5 - (_8998.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8998.x * 0.5) + 0.5, _9007) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5917;\n    if (fa_lm.z > 0.5)\n    {\n        _5917 = 0.0;\n    }\n    else\n    {\n        _5917 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5930 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_5917 >= 1.0) && (!_5930))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _5945 = fa_light_texel(param_1);\n    bool _5960;\n    if (_5930)\n    {\n        _5960 = (int(_5945.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _5960 = _5930;\n    }\n    if (_5960)\n    {\n        return 0.0;\n    }\n    bool _5965 = _5917 < 1.0;\n    bool _5971;\n    if (_5965)\n    {\n        _5971 = _5945.w > 0.5;\n    }\n    else\n    {\n        _5971 = _5965;\n    }\n    return _5971 ? _5917 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _814 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _827 = (c - (ru * hx)) - p;\n        vec3 _833 = ru * (2.0 * hx);\n        float _839 = max(dot(_833, _833), 9.9999999392252902907785028219223e-09);\n        float _843 = dot(_827, _833);\n        float t = clamp((-_843) / _839, 0.0, 1.0);\n        if (_814)\n        {\n            float _858 = dot(r, _833);\n            float _864 = _839 - (_858 * _858);\n            if (abs(_864) > (9.9999997473787516355514526367188e-06 * _839))\n            {\n                t = clamp(((dot(r, _827) * _858) - _843) / _864, 0.0, 1.0);\n            }\n        }\n        return (p + _827) + (_833 * t);\n    }\n    vec3 q = p;\n    float _896 = dot(r, axis);\n    bool _904;\n    if (_814)\n    {\n        _904 = abs(_896) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _904 = _814;\n    }\n    if (_904)\n    {\n        float _914 = dot(c - p, axis) / _896;\n        if (_914 > 0.0)\n        {\n            q = p + (r * _914);\n        }\n    }\n    vec3 _927 = q - c;\n    vec2 xy = vec2(dot(_927, ru), dot(_927, uu));\n    if (shape > 0.5)\n    {\n        float _942 = length(xy);\n        if (_942 > hx)\n        {\n            xy *= (hx / _942);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _733 = dot(d, right);\n    float _737 = dot(d, up);\n    float _748;\n    if (((_733 * _733) + (_737 * _737)) > 1.0000000133514319600180897396058e-10)\n    {\n        _748 = atan(_737, _733) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _748 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_748 - floor(_748)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _518 = abs(d);\n    float _520 = _518.x;\n    float _522 = _518.y;\n    bool _523 = _520 >= _522;\n    bool _531;\n    if (_523)\n    {\n        _531 = _520 >= _518.z;\n    }\n    else\n    {\n        _531 = _523;\n    }\n    int _532;\n    if (_531)\n    {\n        _532 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _546;\n        if (_522 >= _518.z)\n        {\n            _546 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _546 = (d.z > 0.0) ? 4 : 5;\n        }\n        _532 = _546;\n    }\n    return _532;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _980 = fa_light_base(param);\n    bool _984 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _980;\n    vec4 _988 = fa_light_texel(param_1);\n    int param_2 = _980 + 1;\n    vec4 _993 = fa_light_texel(param_2);\n    float _996 = _993.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1008 = _984 && (_996 > 2.5);\n    fa_light_is_area = _1008;\n    bool _1010 = _996 < 0.5;\n    vec3 l;\n    if (_1010)\n    {\n        l = normalize(_988.xyz);\n        if (_984)\n        {\n            int param_3 = _980 + 6;\n            vec4 _1024 = fa_light_texel(param_3);\n            if (_1024.z > 0.5)\n            {\n                int param_4 = _980 + 4;\n                vec4 _1034 = fa_light_texel(param_4);\n                int param_5 = _980 + 5;\n                vec4 _1039 = fa_light_texel(param_5);\n                vec2 param_6 = _1024.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1034.xyz) * _1034.w, (-dot(world_pos, _1039.xyz)) * _1039.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1069 = _988.xyz;\n        vec3 _1071 = _1069 - world_pos;\n        vec3 to_light = _1071;\n        float _1074 = length(_1071);\n        float reach = _1074;\n        bool front = true;\n        if (_1008)\n        {\n            int param_8 = _980 + 7;\n            reach = max(_1074 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _980 + 4;\n            vec4 _1098 = fa_light_texel(param_9);\n            int param_10 = _980 + 5;\n            vec4 _1103 = fa_light_texel(param_10);\n            int param_11 = _980 + 6;\n            vec4 _1108 = fa_light_texel(param_11);\n            float _1109 = _1108.w;\n            int param_12 = _980 + 2;\n            vec3 _1116 = normalize(fa_light_texel(param_12).xyz);\n            bool _1118 = _1109 > 1.5;\n            bool _1126;\n            if (!_1118)\n            {\n                _1126 = dot(_1116, to_light) < 0.0;\n            }\n            else\n            {\n                _1126 = _1118;\n            }\n            front = _1126;\n            vec3 r = vec3(0.0);\n            bool _1133 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1144;\n            if (_1133)\n            {\n                _1144 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1144 = _1133;\n            }\n            vec4 _1145;\n            if (_1144)\n            {\n                _1145 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1145 = fa_mesh_fs_params[0];\n            }\n            vec3 _1158 = _1145.xyz - world_pos;\n            bool _1162 = dot(n, n) > 0.5;\n            bool _1170;\n            if (_1162)\n            {\n                _1170 = dot(_1158, _1158) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1170 = _1162;\n            }\n            if (_1170)\n            {\n                r = reflect(-normalize(_1158), normalize(n));\n            }\n            vec3 param_13 = _1069;\n            vec3 param_14 = _1116;\n            vec3 param_15 = _1098.xyz;\n            vec3 param_16 = _1103.xyz;\n            float param_17 = _1098.w;\n            float param_18 = _1103.w;\n            float param_19 = _1109;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1206 = length(to_light);\n        dist = _1206;\n        l = to_light / vec3(max(_1206, 9.9999997473787516355514526367188e-05));\n        float _1220 = reach / max(_988.w, 0.001000000047497451305389404296875);\n        float _1226 = clamp(1.0 - (_1220 * _1220), 0.0, 1.0);\n        float _1228;\n        if (front)\n        {\n            _1228 = _1226 * _1226;\n        }\n        else\n        {\n            _1228 = 0.0;\n        }\n        atten = _1228;\n        bool _1239 = _996 < 2.5;\n        if ((_996 > 1.5) && _1239)\n        {\n            int param_22 = _980 + 2;\n            vec4 _1247 = fa_light_texel(param_22);\n            float _1257 = _1247.w;\n            int param_23 = _980 + 3;\n            vec4 _1262 = fa_light_texel(param_23);\n            float _1263 = _1262.x;\n            float cos_inner = _1263;\n            if (_1263 > 1.5)\n            {\n                cos_inner = mix(_1257, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1257, cos_inner, dot(-l, normalize(_1247.xyz)));\n        }\n        if (_984 && (_996 < 1.5))\n        {\n            int param_24 = _980 + 6;\n            vec4 _1287 = fa_light_texel(param_24);\n            if (_1287.z > 0.5)\n            {\n                vec3 _1295 = -to_light;\n                int param_25 = _980 + 4;\n                int param_26 = _980 + 5;\n                vec3 _1309 = fa_light_texel(param_25).xyz;\n                vec3 _1313 = fa_light_texel(param_26).xyz;\n                vec3 _1322 = vec3(dot(_1295, _1309), dot(_1295, _1313), dot(_1295, cross(_1309, _1313)));\n                vec3 param_27 = _1322;\n                int _1326 = fa_cube_face(param_27);\n                int param_28 = _1326;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1353 = vec2(dot(_1322, cross(param_29, param_30)), dot(_1322, param_30)) / vec2(max(dot(_1322, param_29), 9.9999997473787516355514526367188e-05));\n                int _1357 = _1326 / 3;\n                vec2 param_31 = _1287.xy + (vec2(float(_1326 - (_1357 * 3)), float(_1357)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1353.x), 0.5 - (0.5 * _1353.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _980 + 7;\n            vec4 _1387 = fa_light_texel(param_33);\n            if (_1387.z > 0.5)\n            {\n                int param_34 = _980 + 2;\n                int param_35 = _980 + 4;\n                int param_36 = _980 + 5;\n                vec2 param_37 = _1387.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_984 && _1239)\n            {\n                int param_42 = _980 + 6;\n                vec4 _1434 = fa_light_texel(param_42);\n                int param_43 = _980 + 7;\n                vec4 _1439 = fa_light_texel(param_43);\n                bool _1442 = _1434.z > 0.5;\n                bool _1449;\n                if (!_1442)\n                {\n                    _1449 = _1439.z > 0.5;\n                }\n                else\n                {\n                    _1449 = _1442;\n                }\n                if (_1449)\n                {\n                    int param_44 = _980 + 2;\n                    vec4 _1456 = fa_light_texel(param_44);\n                    vec3 _1460 = normalize(_1456.xyz);\n                    int param_45 = _980 + 4;\n                    vec4 _1465 = fa_light_texel(param_45);\n                    int param_46 = _980 + 5;\n                    vec4 _1470 = fa_light_texel(param_46);\n                    if (_1442)\n                    {\n                        vec3 _1478 = -to_light;\n                        float _1485 = _1456.w;\n                        float _1501 = 0.5 / max(dot(_1478, _1460) * (sqrt(max(1.0 - (_1485 * _1485), 0.0)) / max(_1485, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1434.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1478, _1465.xyz) * _1501), 0.5 - (dot(_1478, _1470.xyz) * _1501));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1439.z > 0.5)\n                    {\n                        vec2 param_49 = _1439.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1460;\n                        vec3 param_52 = _1465.xyz;\n                        vec3 param_53 = _1470.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9881 = _993.xyz * atten;\n    if (_984)\n    {\n        _9881 *= fa_light_tint;\n    }\n    int _1569;\n    if (_1010)\n    {\n        _1569 = 0;\n    }\n    else\n    {\n        _1569 = ((_996 > 1.5) && (_996 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9881, atten, 1.0, dist, _1569);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4930 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4933 = _4930.w > 0.5;\n    bool _4943;\n    if (_4933)\n    {\n        _4943 = abs(d - _4930.x) <= tol;\n    }\n    else\n    {\n        _4943 = _4933;\n    }\n    if (_4943)\n    {\n        best = min(best, mod(floor(_4930.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3160 = int(face.y + 0.5);\n    int _3171 = 32 >> _3160;\n    int _3174 = 32 >> ((want < _3160) ? _3160 : want);\n    int n = _3174;\n    vec2 _3186 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3198 = ivec2(clamp(floor(_3186 * float(_3174)), vec2(0.0), vec2(float(_3174 - 1))));\n    ivec2 page = _3198;\n    int _3216 = (((((_3171 * _3171) - (_3174 * _3174)) * 4) / 3) + (_3198.y * _3174)) + _3198.x;\n    int param = int(face.x + 0.5) + (_3216 >> 2);\n    vec4 _3226 = fa_light_texel(param);\n    int _3229 = _3216 & 3;\n    float _3233;\n    if (_3229 == 0)\n    {\n        _3233 = _3226.x;\n    }\n    else\n    {\n        float _3241;\n        if (_3229 == 1)\n        {\n            _3241 = _3226.y;\n        }\n        else\n        {\n            float _3249;\n            if (_3229 == 2)\n            {\n                _3249 = _3226.z;\n            }\n            else\n            {\n                _3249 = _3226.w;\n            }\n            _3241 = _3249;\n        }\n        _3233 = _3241;\n    }\n    if (_3233 < 0.5)\n    {\n        return -1;\n    }\n    int _3268 = int(_3233 + 0.5);\n    int _3272 = (_3268 >> 14) & 15;\n    int _3274 = 32 >> _3272;\n    n = _3274;\n    float _3277 = float(_3274);\n    page = ivec2(clamp(floor(_3186 * _3277), vec2(0.0), vec2(float(_3274 - 1))));\n    int _3289 = (_3268 & 16383) - 1;\n    int _3294 = int(fa_shadows[44].w + 0.5);\n    float _3305 = ((2.0 * face.z) * q.z) / (_3277 * 128.0);\n    float _3310;\n    if (biases.y > 0.0)\n    {\n        _3310 = biases.y;\n    }\n    else\n    {\n        _3310 = 1.5 * _3305;\n    }\n    vec3 _3324 = q + (dq * _3310);\n    float _3332 = _3324.z;\n    int _3352 = _3289 / _3294;\n    vec2 _3362 = vec2(float(_3289 - (_3352 * _3294)), float(_3352)) * 136.0;\n    uv = ((_3362 + vec2(4.0)) + clamp(((((_3324.xy / vec2((2.0 * face.z) * max(_3332, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3362 + vec2(0.5)) / fa_shadows[46].xy, (_3362 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3392;\n    if (biases.x > 0.0)\n    {\n        _3392 = biases.x;\n    }\n    else\n    {\n        _3392 = 1.5 * _3305;\n    }\n    z = vec4(_3332 - (_3392 * (1.0 + (0.5 * biases.z))), _3305, (_3305 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3268 >> 18);\n    return _3272;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2372 = fa_shadow_depth(param, param_1);\n    float _2376;\n    if (conv.x < 0.5)\n    {\n        _2376 = _2372;\n    }\n    else\n    {\n        _2376 = (conv.y * conv.z) / (conv.z - (_2372 * (conv.z - conv.y)));\n    }\n    return _2376;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2274;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2274 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2274 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2274, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2422 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2428 = vec2(cos(_2422), sin(_2422));\n    vec2 dir = _2428;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2437;\n        if (k < 0.0)\n        {\n            _2437 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2437 = k;\n        }\n        float _2460 = clamp((_2437 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2478 = sqrt((float(i) + 0.5) * 0.0625) * _2460;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2478));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2492 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2492 < (zr - (_2478 * plane)))\n            {\n                sum += _2492;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2520 = sum / cnt;\n        float _2530;\n        if (k < 0.0)\n        {\n            _2530 = (-k) / max(_2520, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2530 = k;\n        }\n        fa_shadow_want = ((max(zr - _2520, 0.0) * unit) * _2530) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2428;\n    }\n    float lit = 0.0;\n    int _2564 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2564; i_1++)\n    {\n        float _2583 = sqrt((float(i_1) + 0.5) / float(_2564)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2583));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2583 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2564);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3426 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3433;\n    if (!_3426)\n    {\n        _3433 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3433 = _3426;\n    }\n    if (_3433)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3446 = fa_light_texel(param);\n    float _3447 = _3446.x;\n    if (_3447 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3456 = int(_3447 + 0.5);\n    int param_1 = _3456;\n    vec4 _3460 = fa_light_texel(param_1);\n    int param_2 = _3456 + 1;\n    vec4 _3465 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3468 = _3460.y;\n    if (_3468 > 0.0)\n    {\n        float _3485 = 1.0 - smoothstep(0.75 * _3468, _3468, length(world - fa_shadows[27].xyz));\n        fade = _3485;\n        if (_3485 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3493 = _3460.x;\n    bool _3494 = _3493 > 2.5;\n    int face = 0;\n    bool _3498 = _3493 > 3.5;\n    bool _3510;\n    if (!_3498)\n    {\n        bool _3503 = !_3494;\n        bool _3509;\n        if (_3503)\n        {\n            _3509 = _3493 > 1.5;\n        }\n        else\n        {\n            _3509 = _3503;\n        }\n        _3510 = _3509;\n    }\n    else\n    {\n        _3510 = _3498;\n    }\n    if (_3510)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3524 = clamp(dot(n, l), 0.0, 1.0);\n    float _3530 = sqrt(1.0 - (_3524 * _3524));\n    int _3535 = int(_3460.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3494)\n    {\n        int param_4 = _3456 + 2;\n        vec4 _3554 = fa_light_texel(param_4);\n        int param_5 = (_3456 + 3) + face;\n        vec4 _3561 = fa_light_texel(param_5);\n        if (_3561.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3572 = world - lpos;\n        vec3 axis;\n        if (_3498)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3572;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3530;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3456 + 4;\n            vec3 _3602 = fa_light_texel(param_12).xyz;\n            int param_13 = _3456 + 5;\n            vec3 _3608 = fa_light_texel(param_13).xyz;\n            int param_14 = _3456 + 6;\n            vec3 _3614 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3572, _3602), dot(_3572, _3608), dot(_3572, _3614));\n            vec3 _3634 = vec3(dot(n, _3602), dot(n, _3608), dot(n, _3614));\n            axis = _3634;\n            dq = _3634 * _3530;\n        }\n        planes = _3554.xy;\n        bool _3644 = q.z < _3554.x;\n        bool _3653;\n        if (!_3644)\n        {\n            _3653 = q.z > planes.y;\n        }\n        else\n        {\n            _3653 = _3644;\n        }\n        bool _3666;\n        if (!_3653)\n        {\n            _3666 = abs(q.x) > (_3554.w * q.z);\n        }\n        else\n        {\n            _3666 = _3653;\n        }\n        bool _3679;\n        if (!_3666)\n        {\n            _3679 = abs(q.y) > (_3554.w * q.z);\n        }\n        else\n        {\n            _3679 = _3666;\n        }\n        if (_3679)\n        {\n            return 1.0;\n        }\n        float _3686 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3465.xy, min(sqrt(1.0 - (_3686 * _3686)) / max(abs(dot(n, _3572)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3561.xy, _3554.w, 0.0);\n        int _3759 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3554.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3465.z)), int(_3561.z + 0.5), 5);\n        own = _3759;\n        bool _3764 = (_3535 == 2) && (_3759 < 5);\n        wide = _3764;\n        tries = _3764 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3773 = (_3456 + 2) + (face * 6);\n        int param_15 = _3773;\n        int param_16 = _3773 + 1;\n        int param_17 = _3773 + 3;\n        vec4 _3787 = fa_light_texel(param_17);\n        int param_18 = _3773 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3773 + 5;\n        vec4 _3796 = fa_light_texel(param_19);\n        float _3808 = _3796.x * max(dot(_3787, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3825 = clamp(dot(n, _3787.xyz), -1.0, 1.0);\n        float _3844 = min(sqrt(1.0 - (_3825 * _3825)) / max(abs(dot(n, world - lpos)) / max(dot(_3787, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3847 = _3465.y;\n        float _3849;\n        if (_3847 > 0.0)\n        {\n            _3849 = _3847;\n        }\n        else\n        {\n            _3849 = 1.5 * _3808;\n        }\n        vec4 _3869 = vec4(world + (n * (_3849 * _3530)), 1.0);\n        float _3873 = dot(_3787, _3869);\n        if (_3873 < _3796.y)\n        {\n            return 1.0;\n        }\n        vec2 _3890 = vec2(dot(fa_light_texel(param_15), _3869), dot(fa_light_texel(param_16), _3869)) / vec2(_3873);\n        uv = _3890;\n        bool _3895 = _3890.x < rect.x;\n        bool _3904;\n        if (!_3895)\n        {\n            _3904 = uv.x > rect.z;\n        }\n        else\n        {\n            _3904 = _3895;\n        }\n        bool _3913;\n        if (!_3904)\n        {\n            _3913 = uv.y < rect.y;\n        }\n        else\n        {\n            _3913 = _3904;\n        }\n        bool _3922;\n        if (!_3913)\n        {\n            _3922 = uv.y > rect.w;\n        }\n        else\n        {\n            _3922 = _3913;\n        }\n        if (_3922)\n        {\n            return 1.0;\n        }\n        float _3928 = _3465.x;\n        float _3930;\n        if (_3928 > 0.0)\n        {\n            _3930 = _3928;\n        }\n        else\n        {\n            _3930 = 1.5 * _3808;\n        }\n        z = vec4(_3873 - (_3930 * (1.0 + (0.5 * _3844))), _3808, (_3808 * min(_3844, 3.0)) * 0.5, 0.0);\n        planes = _3796.yz;\n    }\n    float s = -1.0;\n    int _3970;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4002;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3494)\n        {\n            if (wide)\n            {\n                _3970 = min((own + 2), 5);\n            }\n            else\n            {\n                _3970 = own;\n            }\n            int param_20 = _3970;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _3991 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3991;\n            if (_3991 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4002 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4002 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3535;\n        float param_37 = _3460.w;\n        float param_38 = _4002;\n        float _4045 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4045 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4045;\n        if (_3494)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4065;\n    if (s < 0.0)\n    {\n        _4065 = 1.0;\n    }\n    else\n    {\n        _4065 = mix(1.0, s, fade);\n    }\n    return _4065;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4963 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4969;\n    if (_4963)\n    {\n        _4969 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4969 = _4963;\n    }\n    bool _4975;\n    if (_4969)\n    {\n        _4975 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4975 = _4969;\n    }\n    if (_4975)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4987 = fa_light_texel(param);\n        float _4988 = _4987.z;\n        if (_4988 > 0.5)\n        {\n            traced = true;\n            float _5001 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5007 = ((0.00200000009499490261077880859375 * _5001) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5013 = vec4(world, 1.0);\n            float _5018 = dot(fa_mesh_fs_params[28], _5013);\n            if (_5018 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5035 = vec2(dot(fa_mesh_fs_params[26], _5013), dot(fa_mesh_fs_params[27], _5013)) / vec2(_5018);\n                float _5040 = (_5035.x * 0.5) + 0.5;\n                float _5044;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5044 = (_5035.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5044 = 0.5 - (_5035.y * 0.5);\n                }\n                bool _5060 = _5040 >= 0.0;\n                bool _5066;\n                if (_5060)\n                {\n                    _5066 = _5040 < 1.0;\n                }\n                else\n                {\n                    _5066 = _5060;\n                }\n                bool _5072;\n                if (_5066)\n                {\n                    _5072 = _5044 >= 0.0;\n                }\n                else\n                {\n                    _5072 = _5066;\n                }\n                bool _5078;\n                if (_5072)\n                {\n                    _5078 = _5044 < 1.0;\n                }\n                else\n                {\n                    _5078 = _5072;\n                }\n                if (_5078)\n                {\n                    ivec2 _5085 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5096 = clamp(ivec2(vec2(_5040, _5044) * fa_mesh_fs_params[24].zw), ivec2(0), _5085 - ivec2(1));\n                    float _5100;\n                    if (_4988 < 1.5)\n                    {\n                        _5100 = 1.0;\n                    }\n                    else\n                    {\n                        _5100 = (_4988 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5115 = texelFetch(fa_screen_tex_fa_shadow_smp, _5096, 0);\n                    bool _5118 = _5115.w > 0.5;\n                    bool _5128;\n                    if (_5118)\n                    {\n                        _5128 = abs(_5001 - _5115.x) <= _5007;\n                    }\n                    else\n                    {\n                        _5128 = _5118;\n                    }\n                    if (_5128)\n                    {\n                        best = mod(floor(_5115.z / _5100), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5096 + ivec2(-1);\n                        ivec2 param_2 = _5085;\n                        float param_3 = _5001;\n                        float param_4 = _5007;\n                        float param_5 = _5100;\n                        float param_6 = best;\n                        float _5153 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5153;\n                        ivec2 param_7 = _5096 + ivec2(0, -1);\n                        ivec2 param_8 = _5085;\n                        float param_9 = _5001;\n                        float param_10 = _5007;\n                        float param_11 = _5100;\n                        float param_12 = _5153;\n                        float _5168 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5168;\n                        ivec2 param_13 = _5096 + ivec2(1, -1);\n                        ivec2 param_14 = _5085;\n                        float param_15 = _5001;\n                        float param_16 = _5007;\n                        float param_17 = _5100;\n                        float param_18 = _5168;\n                        float _5183 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5183;\n                        ivec2 param_19 = _5096 + ivec2(-1, 0);\n                        ivec2 param_20 = _5085;\n                        float param_21 = _5001;\n                        float param_22 = _5007;\n                        float param_23 = _5100;\n                        float param_24 = _5183;\n                        float _5198 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5198;\n                        ivec2 param_25 = _5096 + ivec2(1, 0);\n                        ivec2 param_26 = _5085;\n                        float param_27 = _5001;\n                        float param_28 = _5007;\n                        float param_29 = _5100;\n                        float param_30 = _5198;\n                        float _5213 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5213;\n                        ivec2 param_31 = _5096 + ivec2(-1, 1);\n                        ivec2 param_32 = _5085;\n                        float param_33 = _5001;\n                        float param_34 = _5007;\n                        float param_35 = _5100;\n                        float param_36 = _5213;\n                        float _5228 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5228;\n                        ivec2 param_37 = _5096 + ivec2(0, 1);\n                        ivec2 param_38 = _5085;\n                        float param_39 = _5001;\n                        float param_40 = _5007;\n                        float param_41 = _5100;\n                        float param_42 = _5228;\n                        float _5243 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5243;\n                        ivec2 param_43 = _5096 + ivec2(1);\n                        ivec2 param_44 = _5085;\n                        float param_45 = _5001;\n                        float param_46 = _5007;\n                        float param_47 = _5100;\n                        float param_48 = _5243;\n                        float _5258 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5258;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5261 = !traced;\n    bool _5268;\n    if (!_5261)\n    {\n        _5268 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5268 = _5261;\n    }\n    if (_5268)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5281 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5281;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2313;\n    if (i == 0)\n    {\n        _2313 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2331;\n        if (i == 1)\n        {\n            _2331 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2339;\n            if (i == 2)\n            {\n                _2339 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2339 = fa_shadows[24].w;\n            }\n            _2331 = _2339;\n        }\n        _2313 = _2331;\n    }\n    return _2313;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2629 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2634 = clamp(dot(n, l), 0.0, 1.0);\n    float _2640 = sqrt(1.0 - (_2634 * _2634));\n    float _2648 = min(_2640 / max(_2634, 0.20000000298023223876953125), 4.0);\n    float _2653;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2653 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2653 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2678 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2653 * _2640)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2678.xy;\n    z = vec4(0.0);\n    float _2686 = _2678.x;\n    bool _2689 = _2686 < rect.x;\n    bool _2698;\n    if (!_2689)\n    {\n        _2698 = _2686 > rect.z;\n    }\n    else\n    {\n        _2698 = _2689;\n    }\n    bool _2707;\n    if (!_2698)\n    {\n        _2707 = _2678.y < rect.y;\n    }\n    else\n    {\n        _2707 = _2698;\n    }\n    bool _2716;\n    if (!_2707)\n    {\n        _2716 = _2678.y > rect.w;\n    }\n    else\n    {\n        _2716 = _2707;\n    }\n    bool _2723;\n    if (!_2716)\n    {\n        _2723 = _2678.z > 1.0;\n    }\n    else\n    {\n        _2723 = _2716;\n    }\n    if (_2723)\n    {\n        return false;\n    }\n    float _2732;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2732 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2732 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2678.z - ((_2732 * (1.0 + (0.5 * _2648))) / _2629), fa_shadows[ci * 1 + 20].x, _2629, ((fa_shadows[ci * 1 + 20].x * min(_2648, 3.0)) * 0.5) / _2629);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2782 = fa_vsm_texel(param);\n    int _2785 = entry & 3;\n    float _2788;\n    if (_2785 == 0)\n    {\n        _2788 = _2782.x;\n    }\n    else\n    {\n        float _2796;\n        if (_2785 == 1)\n        {\n            _2796 = _2782.y;\n        }\n        else\n        {\n            float _2804;\n            if (_2785 == 2)\n            {\n                _2804 = _2782.z;\n            }\n            else\n            {\n                _2804 = _2782.w;\n            }\n            _2796 = _2804;\n        }\n        _2788 = _2796;\n    }\n    return _2788;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2831 = 0.125 * exp2(float(level));\n    float _2837 = exp2(float(got - level));\n    float _2860 = _2831 * _2837;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2831)) + vec2(0.5))) / vec2(_2837)) * _2860), _2860, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2879 = 0.125 * exp2(float(level));\n    vec2 _2888 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2879));\n    float _2890 = _2888.x;\n    bool _2891 = _2890 < 0.0;\n    bool _2898;\n    if (!_2891)\n    {\n        _2898 = _2888.y < 0.0;\n    }\n    else\n    {\n        _2898 = _2891;\n    }\n    bool _2905;\n    if (!_2898)\n    {\n        _2905 = _2890 >= 64.0;\n    }\n    else\n    {\n        _2905 = _2898;\n    }\n    bool _2912;\n    if (!_2905)\n    {\n        _2912 = _2888.y >= 64.0;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2928 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2888)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2928.y * 64) + _2928.x;\n    float _2940 = fa_vsm_entry(param, param_1);\n    if (_2940 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2952 = (int(_2940 + 0.5) >> 14) & 15;\n    if (_2952 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2952;\n        vec2 param_4 = _2888;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2940);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2888 * _2879), _2879, _2940);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2989 = int(found.w + 0.5);\n    int _2997 = (_2989 & 16383) - 1;\n    int _3003 = int(fa_shadows[44].w + 0.5);\n    float _3007 = found.z * 0.0078125;\n    float _3012;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3012 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3012 = found.z * 0.01171875;\n    }\n    float _3025 = _3012 * b.z;\n    int _3051 = _2997 / _3003;\n    vec2 _3062 = vec2(float(_2997 - (_3051 * _3003)), float(_3051)) * 136.0;\n    uv = ((_3062 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3025)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3062 + vec2(0.5)) / fa_shadows[46].xy, (_3062 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3096 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3101;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3101 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3101 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3025)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3101 * (1.0 + (0.5 * b.w))) / _3096), _3007, _3096, ((_3007 * min(b.w, 3.0)) * 0.5) / _3096);\n    fa_vsm_fresh = float(_2989 >> 18);\n    return (_2989 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4085 = int(fa_shadows[25].x + 0.5);\n    if (_4085 < 1)\n    {\n        return 1.0;\n    }\n    bool _4094 = fa_shadows[29].y > 0.5;\n    float _4104 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4107;\n    if (_4094)\n    {\n        _4107 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4085 - 1;\n        _4107 = fa_shadow_split_at(param);\n    }\n    if (_4104 > _4107)\n    {\n        return 1.0;\n    }\n    int _4129 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4094)\n    {\n        int _4146 = int(fa_shadows[45].w + 0.5);\n        float _4161 = log2(max(((fa_shadows[45].x * _4104) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4166 = clamp(int(floor(_4161)), 0, _4146);\n        own = _4166;\n        if (((fa_shadows[25].y > 0.0) && (_4161 > 0.0)) && (_4166 < _4146))\n        {\n            t = clamp((fract(_4161) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4191 = (_4129 == 2) && (own < _4146);\n        wide = _4191;\n        int _4193;\n        if (_4191)\n        {\n            _4193 = min((own + 2), _4146);\n        }\n        else\n        {\n            _4193 = own;\n        }\n        m = _4193;\n        end = _4146 + 1;\n        tries = _4146 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4209 = _4085 > 1;\n        bool _4216;\n        if (_4209)\n        {\n            _4216 = _4104 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4216 = _4209;\n        }\n        if (_4216)\n        {\n            m = 1;\n        }\n        bool _4220 = _4085 > 2;\n        bool _4227;\n        if (_4220)\n        {\n            _4227 = _4104 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4227 = _4220;\n        }\n        if (_4227)\n        {\n            m = 2;\n        }\n        bool _4231 = _4085 > 3;\n        bool _4238;\n        if (_4231)\n        {\n            _4238 = _4104 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4238 = _4231;\n        }\n        if (_4238)\n        {\n            m = 3;\n        }\n        int _4242 = min(_4085, 4);\n        end = _4242;\n        tries = _4242;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4094)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4278 = clamp(dot(n, l), 0.0, 1.0);\n        float _4284 = sqrt(1.0 - (_4278 * _4278));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4284, min(_4284 / max(_4278, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4377;\n    int _4448;\n    float _4476;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4094)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4331 = fa_vsm_page_at(param_1, param_2);\n            float _4333 = _4331.w;\n            bool _4334 = _4333 >= 0.0;\n            has = _4334;\n            none = (_4333 > (-1.5)) && (!_4334);\n            if (_4334)\n            {\n                vec4 param_3 = _4331;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4354 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4354;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4370 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4370;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4377 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4377 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4129;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4377;\n            float _4419 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4419;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4448 = end;\n            }\n            else\n            {\n                _4448 = m + 1;\n            }\n            m = _4448;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4094)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4476 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4476 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4495 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4476, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4104 - (fa_shadow_split_at(param_29) - _4495)) / _4495, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4094)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4094)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4544 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4104 - (fa_shadows[24].x - _4544)) / _4544, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4565;\n        if ((found + 1) < _4085)\n        {\n            _4565 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4565 = 1.0;\n        }\n        s = mix(s, _4565, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4737 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4743;\n    if (_4737)\n    {\n        _4743 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4743 = _4737;\n    }\n    if (_4743)\n    {\n        float _4757 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4765 = vec4(fa_world_pos, 1.0);\n        float _4771 = dot(fa_mesh_fs_params[28], _4765);\n        if (_4771 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4790 = vec2(dot(fa_mesh_fs_params[26], _4765), dot(fa_mesh_fs_params[27], _4765)) / vec2(_4771);\n            float _4795 = (_4790.x * 0.5) + 0.5;\n            float _4799;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4799 = (_4790.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4799 = 0.5 - (_4790.y * 0.5);\n            }\n            bool _4815 = _4795 >= 0.0;\n            bool _4821;\n            if (_4815)\n            {\n                _4821 = _4795 < 1.0;\n            }\n            else\n            {\n                _4821 = _4815;\n            }\n            bool _4827;\n            if (_4821)\n            {\n                _4827 = _4799 >= 0.0;\n            }\n            else\n            {\n                _4827 = _4821;\n            }\n            bool _4833;\n            if (_4827)\n            {\n                _4833 = _4799 < 1.0;\n            }\n            else\n            {\n                _4833 = _4827;\n            }\n            if (_4833)\n            {\n                vec4 _4858 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4795, _4799) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4861 = _4858.w > 0.5;\n                bool _4877;\n                if (_4861)\n                {\n                    _4877 = abs(_4757 - _4858.x) <= (((0.00200000009499490261077880859375 * _4757) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4877 = _4861;\n                }\n                if (_4877)\n                {\n                    rt_hit = true;\n                    rt_vis = _4858.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4884 = !rt_hit;\n    bool _4891;\n    if (!_4884)\n    {\n        _4891 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4891 = _4884;\n    }\n    if (_4891)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4900 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4900;\n    }\n    if (rt_hit)\n    {\n        float _4907;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4907 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4907 = rt_vis;\n        }\n        return _4907;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5643 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5650;\n    if (!_5643)\n    {\n        _5650 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5650 = _5643;\n    }\n    if (_5650)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5663 = fa_light_texel(param);\n    float _5664 = _5663.y;\n    float len = _5664;\n    if (_5664 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5674 = fa_mesh_fs_params[70].x > 0.0;\n    bool _5682;\n    if (_5674)\n    {\n        _5682 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _5682 = _5674;\n    }\n    vec4 _5683;\n    if (_5682)\n    {\n        _5683 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _5683 = fa_mesh_fs_params[0];\n    }\n    float _5694 = length(world - _5683.xyz);\n    float _5703 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5694);\n    if (_5703 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5709 = len;\n    float _5712 = min(_5709, 0.89999997615814208984375 * dist);\n    len = _5712;\n    float _5718 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5694);\n    float _5723 = _5718 + (0.5 * _5712);\n    vec3 _5729 = world + (gn * _5718);\n    float _5731 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5792;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5746 = (float(k) + _5731) * 0.083333335816860198974609375;\n        vec3 _5754 = _5729 + (l * (_5746 * len));\n        vec4 _5760 = vec4(_5754, 1.0);\n        float _5765 = dot(fa_mesh_fs_params[28], _5760);\n        if (_5765 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5783 = vec2(dot(fa_mesh_fs_params[26], _5760), dot(fa_mesh_fs_params[27], _5760)) / vec2(_5765);\n        float _5787 = _5783.x * 0.5;\n        float _5788 = _5787 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5792 = (_5783.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5792 = 0.5 - (_5783.y * 0.5);\n        }\n        bool _5808 = _5788 < 0.0;\n        bool _5815;\n        if (!_5808)\n        {\n            _5815 = _5788 >= 1.0;\n        }\n        else\n        {\n            _5815 = _5808;\n        }\n        bool _5822;\n        if (!_5815)\n        {\n            _5822 = _5792 < 0.0;\n        }\n        else\n        {\n            _5822 = _5815;\n        }\n        bool _5829;\n        if (!_5822)\n        {\n            _5829 = _5792 >= 1.0;\n        }\n        else\n        {\n            _5829 = _5822;\n        }\n        if (_5829)\n        {\n            break;\n        }\n        vec4 _5853 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5788, _5792) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5853.w < 0.5)\n        {\n            continue;\n        }\n        float _5871 = (dot(fa_mesh_fs_params[29].xyz, _5754) + fa_mesh_fs_params[29].w) - _5853.x;\n        if ((_5871 > _5718) && (_5871 < _5723))\n        {\n            occ = max(occ, (1.0 - (_5746 * _5746)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5788, 0.5 - _5787), min(_5792, 1.0 - _5792))));\n        }\n    }\n    return 1.0 - (occ * _5703);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6038 = fa_baked_keep(param);\n    if (_6038 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6064 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9907 = _6064.color;\n    float _9908 = _6064.attenuation;\n    float _9909 = _6064.shadow;\n    bool _6068 = shadow_always || fa_light_is_area;\n    bool _6075;\n    if (!_6068)\n    {\n        _6075 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6075 = _6068;\n    }\n    bool _6084;\n    if (!_6075)\n    {\n        _6084 = dot(seen, _6064.direction) > 0.0;\n    }\n    else\n    {\n        _6084 = _6075;\n    }\n    bool _6093;\n    if (!_6084)\n    {\n        _6093 = dot(coat, _6064.direction) > 0.0;\n    }\n    else\n    {\n        _6093 = _6084;\n    }\n    bool _6100;\n    if (_6093)\n    {\n        _6100 = _6064.type == 0;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6064.direction;\n        float _6111 = fa_shadow_factor(param_5, param_6);\n        _9909 = _6111;\n        _9907 *= _6111;\n    }\n    else\n    {\n        bool _6126;\n        if (_6093)\n        {\n            _6126 = _6064.type != 0;\n        }\n        else\n        {\n            _6126 = _6093;\n        }\n        bool _6132;\n        if (_6126)\n        {\n            _6132 = _9908 > 0.0;\n        }\n        else\n        {\n            _6132 = _6126;\n        }\n        if (_6132)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6064.direction;\n            float _6151 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9909 = _6151;\n            _9907 *= _6151;\n        }\n    }\n    bool _6165;\n    if (_6093)\n    {\n        _6165 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6165 = _6093;\n    }\n    bool _6171;\n    if (_6165)\n    {\n        _6171 = _9908 > 0.0;\n    }\n    else\n    {\n        _6171 = _6165;\n    }\n    if (_6171)\n    {\n        float _6178;\n        if (_6064.type == 0)\n        {\n            _6178 = 1000000000.0;\n        }\n        else\n        {\n            _6178 = _6064._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6064.direction;\n        float param_18 = _6178;\n        float _6196 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9909 *= _6196;\n        _9907 *= _6196;\n    }\n    float _6209 = _9908;\n    float _6210 = _6209 * _6038;\n    _9908 = _6210;\n    vec3 _6214 = _9907;\n    vec3 _6215 = _6214 * _6038;\n    _9907 = _6215;\n    return LightSample(_6064.direction, _6215, _6210, _9909, _6064._distance, _6064.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6229;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6229 = 1.0;\n    }\n    else\n    {\n        _6229 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6229;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4609 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4612;\n            if (_4609 == 0)\n            {\n                _4612 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4620;\n                if (_4609 == 1)\n                {\n                    _4620 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4628;\n                    if (_4609 == 2)\n                    {\n                        _4628 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4636;\n                        if (_4609 == 3)\n                        {\n                            _4636 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4646 = bvec3(_4609 == 4);\n                            _4636 = vec3(_4646.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4646.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4646.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4628 = _4636;\n                    }\n                    _4620 = _4628;\n                }\n                _4612 = _4620;\n            }\n            paint = mix(_4612, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4668 = int(fa_shadows[25].x + 0.5);\n    float _4678 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4681 = _4668 > 0;\n    bool _4690;\n    if (_4681)\n    {\n        int param = _4668 - 1;\n        _4690 = _4678 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4690 = _4681;\n    }\n    if (_4690)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4694 = _4668 > 1;\n        bool _4701;\n        if (_4694)\n        {\n            _4701 = _4678 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4701 = _4694;\n        }\n        if (_4701)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4705 = _4668 > 2;\n        bool _4712;\n        if (_4705)\n        {\n            _4712 = _4678 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4712 = _4705;\n        }\n        if (_4712)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4716 = _4668 > 3;\n        bool _4723;\n        if (_4716)\n        {\n            _4723 = _4678 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4723 = _4716;\n        }\n        if (_4723)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6703 = ivec2(frag) & ivec2(3);\n    int _6706 = _6703.x;\n    int _6709 = _6703.y;\n    int _6710 = _6709 & 1;\n    int _6723 = _6709 >> 1;\n    return (float((4 * ((2 * ((_6706 & 1) ^ _6710)) + _6710)) + ((2 * ((_6706 >> 1) ^ _6723)) + _6723)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6746 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6746)\n    {\n        vec3 param = c;\n        vec3 _6751 = fa_linear_to_srgb(param);\n        c = _6751;\n    }\n    float _6756 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6761;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6771;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _6771 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _6771 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6771, 0.0);\n        _6761 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6761 = 0.5;\n    }\n    c = floor((c * _6756) + vec3(_6761)) / vec3(_6756);\n    if (_6746)\n    {\n        vec3 param_2 = c;\n        vec3 _6801 = fa_srgb_to_linear(param_2);\n        c = _6801;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9645 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9645 = -_9645;\n    }\n    vec2 param = fa_uv;\n    vec2 _9113 = fa_retro_uv(param);\n    bool _9120 = fa_mesh_fs_params[70].x > 0.0;\n    bool _9128;\n    if (_9120)\n    {\n        _9128 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _9128 = _9120;\n    }\n    vec4 _9129;\n    if (_9128)\n    {\n        _9129 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _9129 = fa_mesh_fs_params[0];\n    }\n    vec3 _9141 = normalize(_9129.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing);\n    Surface _9149 = fa_standard_surface(param_2);\n    vec3 _9676 = _9149.albedo;\n    float _9677 = _9149.alpha;\n    vec3 _9678 = _9149.normal;\n    float _9679 = _9149.metallic;\n    float _9680 = _9149.roughness;\n    float _9681 = _9149.occlusion;\n    vec3 _9682 = _9149.emission;\n    float _9683 = _9149.clearcoat;\n    float _9684 = _9149.clearcoat_roughness;\n    vec3 _9685 = _9149.sheen_color;\n    float _9686 = _9149.sheen_roughness;\n    float _9687 = _9149.anisotropy;\n    float _9688 = _9149.anisotropy_rotation;\n    float _9689 = _9149.specular;\n    float _9690 = _9149.ior;\n    vec3 _9691 = _9149.specular_color;\n    float _9692 = _9149.transmission;\n    float _9693 = _9149.thickness;\n    vec3 _9694 = _9149.attenuation_color;\n    float _9695 = _9149.attenuation_distance;\n    float _9696 = _9149.hair;\n    float _9697 = _9149.hair_shift;\n    float _9698 = _9149.hair_secondary_shift;\n    vec3 _9699 = _9149.hair_secondary_color;\n    float _9700 = _9149.hair_wrap;\n    vec2 _9701 = _9149.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing);\n    Surface param_4 = _9149;\n    surface(param_3, param_4);\n    _9676 = param_4.albedo;\n    _9677 = param_4.alpha;\n    _9678 = param_4.normal;\n    _9679 = param_4.metallic;\n    _9680 = param_4.roughness;\n    _9681 = param_4.occlusion;\n    _9682 = param_4.emission;\n    _9683 = param_4.clearcoat;\n    _9684 = param_4.clearcoat_roughness;\n    _9685 = param_4.sheen_color;\n    _9686 = param_4.sheen_roughness;\n    _9687 = param_4.anisotropy;\n    _9688 = param_4.anisotropy_rotation;\n    _9689 = param_4.specular;\n    _9690 = param_4.ior;\n    _9691 = param_4.specular_color;\n    _9692 = param_4.transmission;\n    _9693 = param_4.thickness;\n    _9694 = param_4.attenuation_color;\n    _9695 = param_4.attenuation_distance;\n    _9696 = param_4.hair;\n    _9697 = param_4.hair_shift;\n    _9698 = param_4.hair_secondary_shift;\n    _9699 = param_4.hair_secondary_color;\n    _9700 = param_4.hair_wrap;\n    _9701 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9645;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9676 = param_7;\n    _9678 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694, _9695, _9696, _9697, _9698, _9699, _9700, _9701);\n        vec3 param_10 = _9645;\n        fa_apply_weather(param_9, param_10);\n        _9676 = param_9.albedo;\n        _9677 = param_9.alpha;\n        _9678 = param_9.normal;\n        _9679 = param_9.metallic;\n        _9680 = param_9.roughness;\n        _9681 = param_9.occlusion;\n        _9682 = param_9.emission;\n        _9683 = param_9.clearcoat;\n        _9684 = param_9.clearcoat_roughness;\n        _9685 = param_9.sheen_color;\n        _9686 = param_9.sheen_roughness;\n        _9687 = param_9.anisotropy;\n        _9688 = param_9.anisotropy_rotation;\n        _9689 = param_9.specular;\n        _9690 = param_9.ior;\n        _9691 = param_9.specular_color;\n        _9692 = param_9.transmission;\n        _9693 = param_9.thickness;\n        _9694 = param_9.attenuation_color;\n        _9695 = param_9.attenuation_distance;\n        _9696 = param_9.hair;\n        _9697 = param_9.hair_shift;\n        _9698 = param_9.hair_secondary_shift;\n        _9699 = param_9.hair_secondary_color;\n        _9700 = param_9.hair_wrap;\n        _9701 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9676;\n    }\n    else\n    {\n        vec3 _9200 = _9678;\n        vec3 _9201 = normalize(_9200);\n        _9678 = _9201;\n        vec3 param_11 = _9201;\n        vec3 lit = (fa_indirect_diffuse(param_11) * _9676) * _9681;\n        int _9220 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9220; ln++)\n        {\n            int param_12 = ln;\n            int _9233 = fa_cl_light(param_12);\n            int param_13 = _9233;\n            if (fa_baked_keep(param_13) <= 0.0)\n            {\n                continue;\n            }\n            int param_14 = _9233;\n            vec3 param_15 = fa_world_pos;\n            vec3 param_16 = _9645;\n            vec3 param_17 = _9645;\n            vec3 param_18 = _9645;\n            bool param_19 = true;\n            LightSample _9254 = fa_light_shadowed(param_14, param_15, param_16, param_17, param_18, param_19);\n            SurfaceInput param_20 = SurfaceInput(fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing);\n            Surface param_21 = Surface(_9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694, _9695, _9696, _9697, _9698, _9699, _9700, _9701);\n            LightSample param_22 = _9254;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    vec3 _9269 = result;\n    vec3 _9270 = _9269 + _9682;\n    result = _9270;\n    vec3 param_23 = _9270;\n    vec3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _9279 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9286;\n    if (!_9279)\n    {\n        _9286 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9286 = _9279;\n    }\n    if (_9286)\n    {\n        bool _9302;\n        if (_9120)\n        {\n            _9302 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _9302 = _9120;\n        }\n        vec4 _9303;\n        if (_9302)\n        {\n            _9303 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _9303 = fa_mesh_fs_params[0];\n        }\n        vec3 _9313 = fa_world_pos - _9303.xyz;\n        float _9319 = dot(_9313, fa_mesh_fs_params[9].xyz);\n        bool _9323 = fa_mesh_fs_params[9].w > 0.5;\n        float _9324;\n        if (_9323)\n        {\n            _9324 = _9319;\n        }\n        else\n        {\n            _9324 = length(_9313);\n        }\n        float _9336 = _9324 - fa_mesh_fs_params[8].x;\n        if (_9336 > 0.0)\n        {\n            float _9345 = fa_mesh_fs_params[7].w * _9336;\n            float tau = _9345 * _9345;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9361;\n                if (_9323)\n                {\n                    _9361 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9319);\n                }\n                else\n                {\n                    bool _9381;\n                    if (_9120)\n                    {\n                        _9381 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _9381 = _9120;\n                    }\n                    vec4 _9382;\n                    if (_9381)\n                    {\n                        _9382 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _9382 = fa_mesh_fs_params[0];\n                    }\n                    _9361 = _9382.y;\n                }\n                float _9401 = mix(_9361, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9324, 0.0, 1.0));\n                float _9405 = fa_world_pos.y - _9401;\n                float _9410 = _9401 - fa_mesh_fs_params[8].z;\n                float _9415 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9418 = _9410 <= 0.0;\n                bool _9419 = !_9418;\n                bool _9425;\n                if (_9419)\n                {\n                    _9425 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9425 = _9418;\n                }\n                float _9426;\n                if (_9425)\n                {\n                    _9426 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9426 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9410, 80.0));\n                }\n                bool _9453;\n                if (_9419)\n                {\n                    _9453 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9453 = _9418;\n                }\n                float _9454;\n                if (_9453)\n                {\n                    _9454 = fa_mesh_fs_params[8].y * _9410;\n                }\n                else\n                {\n                    _9454 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9410, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9479 = _9415 <= 0.0;\n                bool _9486;\n                if (!_9479)\n                {\n                    _9486 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9486 = _9479;\n                }\n                float _9487;\n                if (_9486)\n                {\n                    _9487 = fa_mesh_fs_params[8].y * _9415;\n                }\n                else\n                {\n                    _9487 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9415, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9514;\n                if (abs(_9405) < 0.001000000047497451305389404296875)\n                {\n                    _9514 = _9426;\n                }\n                else\n                {\n                    _9514 = (_9487 - _9454) / _9405;\n                }\n                tau += (_9336 * max(_9514, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9324 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_25 = result;\n        vec3 _9584 = fa_retro_depth(param_25);\n        result = _9584;\n    }\n    fa_frag_color = vec4(result, _9677);\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2325",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2325",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2325",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1005, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_372",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2325",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _655;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0)\n    {\n        _195 = (-1.0) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    vec4 _214 = fa_vt_texel(param);\n    vec2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    vec2 _238 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _241 = fract(uv);\n    vec2 _256 = min(floor((_241 * _238) * vec2(0.0078125)), ceil(_238 * vec2(0.0078125)) - vec2(1.0));\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    vec4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0, 0.0);\n    float _324 = floor(_319 * 0.000244140625);\n    float _329 = _319 - (_324 * 4096.0);\n    float _334 = floor(_329 * 0.015625);\n    vec2 _350 = max(floor(info.yz * exp2(-_324)), vec2(1.0));\n    return vec4((((vec2(_329 - (_334 * 64.0), _334) * 136.0) + vec2(4.0)) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _350 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _407 = dx * info.yz;\n    vec2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _453 = clamp((0.5 * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _483 = dx * tap.zw;\n    vec2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0)\n    {\n        _500 = 4.0 / _496;\n    }\n    else\n    {\n        _500 = 1.0;\n    }\n    return vec4(_483 * _500, _488 * _500);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _542 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _548 = min(_542, vec2(128.0) - _542);\n    vec3 _563 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _574 = bvec3(min(_548.x, _548.y) < 2.0);\n    return vec4(vec3(_574.x ? vec3(0.0).x : _563.x, _574.y ? vec3(0.0).y : _563.y, _574.z ? vec3(0.0).z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    vec3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    vec3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    vec3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _682 = dFdx(i.uv);\n    vec2 _686 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _682;\n        vec2 param_3 = _686;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _682;\n        vec2 param_9 = _686;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _682;\n        vec2 param_13 = _686;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _728.xy, _728.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _739.xy, _739.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _798 = fa_tex_fix(param_21, param_22);\n    vec4 _1952 = base_t;\n    _1952.x = _798.x;\n    _1952.y = _798.y;\n    _1952.z = _798.z;\n    base_t = _1952;\n    vec4 _813 = (_1952 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1884 = i.world_normal;\n    vec2 _1907 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _835 = dFdx(i.uv);\n        vec2 _839 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _835;\n            vec2 param_26 = _839;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _835;\n            vec2 param_32 = _839;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _835;\n            vec2 param_36 = _839;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _878.xy, _878.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _889.xy, _889.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _948 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_948 * 2.0) - vec3(1.0);\n        bool _955 = fa_mesh_fs_params[57].w > 0.5;\n        bool _962;\n        if (_955)\n        {\n            _962 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1907 = m.xy;\n        }\n        else\n        {\n            vec3 _971 = m;\n            vec2 _973 = _971.xy * fa_mesh_fs_params[6].x;\n            vec3 _1961 = _971;\n            _1961.x = _973.x;\n            _1961.y = _973.y;\n            m = _1961;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1961;\n            _1884 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _987 = dFdx(i.uv);\n    vec2 _991 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _987;\n        vec2 param_51 = _991;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _987;\n        vec2 param_57 = _991;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _987;\n        vec2 param_61 = _991;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1030.xy, _1030.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1041.xy, _1041.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1099 = fa_tex_fix(param_69, param_70);\n    vec4 _1965 = mrt;\n    _1965.x = _1099.x;\n    _1965.y = _1099.y;\n    _1965.z = _1099.z;\n    mrt = _1965;\n    vec2 _1125 = dFdx(i.uv);\n    vec2 _1129 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1125;\n        vec2 param_74 = _1129;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1125;\n        vec2 param_80 = _1129;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1125;\n        vec2 param_84 = _1129;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1168.xy, _1168.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1179.xy, _1179.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1239 = fa_tex_fix(param_92, param_93);\n    vec2 _1251 = dFdx(i.uv);\n    vec2 _1255 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1251;\n        vec2 param_97 = _1255;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1251;\n        vec2 param_103 = _1255;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1251;\n        vec2 param_107 = _1255;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1294.xy, _1294.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1305.xy, _1305.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1889 = fa_mesh_fs_params[20].x;\n    float _1890 = fa_mesh_fs_params[20].y;\n    float _1893 = fa_mesh_fs_params[20].z;\n    float _1892 = fa_mesh_fs_params[21].w;\n    float _1895 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1889 *= _1239.y;\n            _1890 *= _1239.z;\n            _1892 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1893 *= mrt.x;\n            _1895 *= mrt.w;\n        }\n    }\n    return Surface(_813.xyz, _813.w, _1884, clamp(fa_mesh_fs_params[5].x * _1099.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1239.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1369), _1889, _1890, fa_mesh_fs_params[21].xyz, _1892, _1893, fa_mesh_fs_params[20].w, _1895, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1907);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1755 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1755 = -_1755;\n    }\n    vec2 param = fa_uv;\n    vec2 _1537 = fa_retro_uv(param);\n    bool _1545 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    vec4 _1554;\n    if (_1553)\n    {\n        _1554 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1554 = fa_mesh_fs_params[0];\n    }\n    vec3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1755, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1755, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1582 = normalize(param_3.normal);\n    vec3 _1597 = normalize(vec3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    vec2 e = _1597.xy / vec2((abs(_1597.x) + abs(_1597.y)) + abs(_1609));\n    if (_1609 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1091 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1091 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_112",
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
            "inst_name": "_361",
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
            "inst_name": "_797",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1590 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1590 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_136",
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
            "inst_name": "_406",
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
            "inst_name": "_1275",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
