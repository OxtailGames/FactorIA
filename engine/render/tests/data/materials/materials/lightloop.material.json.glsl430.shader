{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6066[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7948;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7948 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7948 = uv;\n    }\n    return _7948;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1625 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1632;\n    if (!_1625)\n    {\n        _1632 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1632 = _1625;\n    }\n    bool _1640;\n    if (!_1632)\n    {\n        _1640 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1640 = _1632;\n    }\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1664 = vec4(world_pos, 1.0);\n    float _1670 = dot(fa_mesh_fs_params[16], _1664);\n    if (!(_1670 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1692 = vec2(dot(fa_mesh_fs_params[14], _1664), dot(fa_mesh_fs_params[15], _1664)) / vec2(_1670);\n    int _1696 = int(fa_mesh_fs_params[18].x);\n    int _1700 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1700) + clamp(int(floor(((_1692.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1700 - 1)) * _1696)) + clamp(int(floor(((_1692.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1696 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1776 = fa_cluster_texel(param);\n    return ivec2(int(_1776.x), int(_1776.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7094 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7097 = fwidth(_7094);\n    bool _7100 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7107;\n    if (!_7100)\n    {\n        _7107 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7107 = _7100;\n    }\n    if (_7107)\n    {\n        fa_rt_slope = min(1.5 * _7097, 0.100000001490116119384765625 * _7094);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7122 = fa_cluster_lookup(param);\n    fa_cl_slot = _7122.x;\n    fa_cl_local = _7122.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7526;\n    if (info.x < 0.0)\n    {\n        _7526 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7526 = info.x;\n    }\n    int _7537 = int(_7526);\n    int param = _7537 + (level >> 1);\n    vec4 _7544 = fa_vt_texel(param);\n    vec2 _7549;\n    if ((level & 1) == 0)\n    {\n        _7549 = _7544.xy;\n    }\n    else\n    {\n        _7549 = _7544.zw;\n    }\n    vec2 _7567 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7570 = fract(uv);\n    vec2 _7584 = min(floor((_7570 * _7567) * vec2(0.0078125)), ceil(_7567 * vec2(0.0078125)) - vec2(1.0));\n    int _7600 = (int(_7549.x) + (int(_7584.y) * int(_7549.y))) + int(_7584.x);\n    int param_1 = (_7537 + 8) + (_7600 >> 2);\n    vec4 _7608 = fa_vt_texel(param_1);\n    int _7611 = _7600 & 3;\n    float _7615;\n    if (_7611 == 0)\n    {\n        _7615 = _7608.x;\n    }\n    else\n    {\n        float _7623;\n        if (_7611 == 1)\n        {\n            _7623 = _7608.y;\n        }\n        else\n        {\n            float _7631;\n            if (_7611 == 2)\n            {\n                _7631 = _7608.z;\n            }\n            else\n            {\n                _7631 = _7608.w;\n            }\n            _7623 = _7631;\n        }\n        _7615 = _7623;\n    }\n    float _7645 = max(_7615 - 1.0, 0.0);\n    float _7650 = floor(_7645 * 0.000244140625);\n    float _7655 = _7645 - (_7650 * 4096.0);\n    float _7659 = floor(_7655 * 0.015625);\n    vec2 _7675 = max(floor(info.yz * exp2(-_7650)), vec2(1.0));\n    return vec4((((vec2(_7655 - (_7659 * 64.0), _7659) * 136.0) + vec2(4.0)) + clamp((_7570 * _7675) - (min(floor(_7584 * exp2(float(level) - _7650)), ceil(_7675 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7675 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7728 = dx * info.yz;\n    vec2 _7733 = dy * info.yz;\n    float _7737 = dot(_7728, _7728);\n    float _7741 = dot(_7733, _7733);\n    float _7762 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7771 = clamp((0.5 * log2(max(max(min(_7737, _7741), max(_7737, _7741) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7762);\n    float _7774 = floor(_7771);\n    weight = _7771 - _7774;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7774);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7774 + 1.0, _7762));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7801 = dx * tap.zw;\n    vec2 _7806 = dy * tap.zw;\n    float _7814 = max(length(_7801), length(_7806)) * side;\n    float _7818;\n    if (_7814 > 4.0)\n    {\n        _7818 = 4.0 / _7814;\n    }\n    else\n    {\n        _7818 = 1.0;\n    }\n    return vec4(_7801 * _7818, _7806 * _7818);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _7860 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _7866 = min(_7860, vec2(128.0) - _7860);\n    vec3 _7879 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7887 = bvec3(min(_7866.x, _7866.y) < 2.0);\n    return vec4(vec3(_7887.x ? vec3(0.0).x : _7879.x, _7887.y ? vec3(0.0).y : _7879.y, _7887.z ? vec3(0.0).z : _7879.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7932 = fa_linear_to_srgb(param);\n        c = _7932;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7940 = fa_srgb_to_linear(param_1);\n            c = _7940;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _487;\n    if (i.front_facing)\n    {\n        _487 = i.world_normal;\n    }\n    else\n    {\n        _487 = -i.world_normal;\n    }\n    vec3 _511 = normalize(i.world_tangent.xyz - (_487 * dot(_487, i.world_tangent.xyz)));\n    vec3 _539 = normalize(((_511 * m.x) + ((cross(_487, _511) * i.world_tangent.w) * m.y)) + (_487 * m.z));\n    vec3 _542;\n    if (i.front_facing)\n    {\n        _542 = _539;\n    }\n    else\n    {\n        _542 = -_539;\n    }\n    return _542;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8077 = dFdx(i.uv);\n    vec2 _8081 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8077;\n        vec2 param_3 = _8081;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8077;\n        vec2 param_9 = _8081;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _8121 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8077;\n        vec2 param_13 = _8081;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _8132 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8121.xy, _8121.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8132.xy, _8132.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8191 = fa_tex_fix(param_21, param_22);\n    vec4 _10768 = base_t;\n    _10768.x = _8191.x;\n    _10768.y = _8191.y;\n    _10768.z = _8191.z;\n    base_t = _10768;\n    vec4 _8205 = (_10768 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10463 = i.world_normal;\n    vec2 _10486 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8225 = dFdx(i.uv);\n        vec2 _8229 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8225;\n            vec2 param_26 = _8229;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8225;\n            vec2 param_32 = _8229;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _8268 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8225;\n            vec2 param_36 = _8229;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _8279 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8268.xy, _8268.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8279.xy, _8279.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8338 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8338 * 2.0) - vec3(1.0);\n        bool _8345 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8352;\n        if (_8345)\n        {\n            _8352 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        if (_8352)\n        {\n            _10486 = m.xy;\n        }\n        else\n        {\n            vec3 _8361 = m;\n            vec2 _8363 = _8361.xy * fa_mesh_fs_params[6].x;\n            vec3 _10777 = _8361;\n            _10777.x = _8363.x;\n            _10777.y = _8363.y;\n            m = _10777;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _10777;\n            _10463 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8377 = dFdx(i.uv);\n    vec2 _8381 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8377;\n        vec2 param_51 = _8381;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8377;\n        vec2 param_57 = _8381;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _8420 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8377;\n        vec2 param_61 = _8381;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _8431 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8420.xy, _8420.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8431.xy, _8431.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8489 = fa_tex_fix(param_69, param_70);\n    vec4 _10781 = mrt;\n    _10781.x = _8489.x;\n    _10781.y = _8489.y;\n    _10781.z = _8489.z;\n    mrt = _10781;\n    vec2 _8513 = dFdx(i.uv);\n    vec2 _8517 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8513;\n        vec2 param_74 = _8517;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8513;\n        vec2 param_80 = _8517;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _8556 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8513;\n        vec2 param_84 = _8517;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _8567 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8556.xy, _8556.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8567.xy, _8567.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8626 = fa_tex_fix(param_92, param_93);\n    vec2 _8638 = dFdx(i.uv);\n    vec2 _8642 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8638;\n        vec2 param_97 = _8642;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8638;\n        vec2 param_103 = _8642;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _8681 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8638;\n        vec2 param_107 = _8642;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _8692 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8681.xy, _8681.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8692.xy, _8692.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8756 = fa_tex_fix(param_115, param_116);\n    float _10468 = fa_mesh_fs_params[20].x;\n    float _10469 = fa_mesh_fs_params[20].y;\n    float _10472 = fa_mesh_fs_params[20].z;\n    float _10471 = fa_mesh_fs_params[21].w;\n    float _10474 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10468 *= _8626.y;\n            _10469 *= _8626.z;\n            _10471 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10472 *= mrt.x;\n            _10474 *= mrt.w;\n        }\n    }\n    return Surface(_8205.xyz, _8205.w, _10463, clamp(fa_mesh_fs_params[5].x * _8489.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8489.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8626.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8756), _10468, _10469, fa_mesh_fs_params[21].xyz, _10471, _10472, fa_mesh_fs_params[20].w, _10474, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10486);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1856 = rect.zw - rect.xy;\n    vec2 _1860 = _1856 * atlas;\n    vec2 _1864 = ddx * _1860;\n    vec2 _1868 = ddy * _1860;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1856), clamp(0.5 * log2(max(max(dot(_1864, _1864), dot(_1868, _1868)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1901 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1908;\n    if (!_1901)\n    {\n        _1908 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1908 = _1901;\n    }\n    if (_1908)\n    {\n        return;\n    }\n    vec3 _1914 = dFdx(world_pos);\n    vec3 _1917 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1921 = fa_cluster_texel(param);\n    int _1925 = int(_1921.w);\n    if (_1925 < 1)\n    {\n        return;\n    }\n    int _1935 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1935;\n    vec4 _1939 = fa_light_texel(param_1);\n    vec2 _1942 = _1939.yz;\n    int _1946 = int(_1939.w);\n    int param_2 = _1935 + 1;\n    vec4 _1951 = fa_light_texel(param_2);\n    float _1952 = _1951.x;\n    int _1958 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1962 = int(_1921.z);\n    vec3 _2227;\n    for (int k = 0; k < _1925; k++)\n    {\n        int _1975 = _1962 + k;\n        int param_3 = _1946 + (_1975 >> 2);\n        int _1992 = (_1935 + 2) + (int(fa_light_texel(param_3)[_1975 & 3]) * 7);\n        int param_4 = _1992 + 6;\n        vec4 _1997 = fa_light_texel(param_4);\n        if (((int(_1997.w + 0.5) >> _1958) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1992;\n        vec4 _2012 = fa_light_texel(param_5);\n        int param_6 = _1992 + 1;\n        vec4 _2017 = fa_light_texel(param_6);\n        int param_7 = _1992 + 2;\n        vec4 _2022 = fa_light_texel(param_7);\n        vec3 _2025 = _2012.xyz;\n        float _2030 = dot(_2025, world_pos) + _2012.w;\n        vec3 _2032 = _2017.xyz;\n        float _2037 = dot(_2032, world_pos) + _2017.w;\n        vec3 _2039 = _2022.xyz;\n        float _2044 = dot(_2039, world_pos) + _2022.w;\n        bool _2049 = abs(_2030) > 0.5;\n        bool _2057;\n        if (!_2049)\n        {\n            _2057 = abs(_2037) > 0.5;\n        }\n        else\n        {\n            _2057 = _2049;\n        }\n        bool _2065;\n        if (!_2057)\n        {\n            _2065 = abs(_2044) > 0.5;\n        }\n        else\n        {\n            _2065 = _2057;\n        }\n        if (_2065)\n        {\n            continue;\n        }\n        float _2080 = clamp(dot(geo_normal, normalize(_2039)) * _1997.z, 0.0, 1.0);\n        if (_2080 <= 0.0)\n        {\n            continue;\n        }\n        float _2100 = (clamp((0.5 - abs(_2044)) * 10.0, 0.0, 1.0) * _2080) * _1997.x;\n        vec2 _2108 = vec2(_2030 + 0.5, 0.5 - _2037);\n        vec2 _2118 = vec2(dot(_2025, _1914), dot(_2032, _1914));\n        vec2 _2128 = vec2(dot(_2025, _1917), dot(_2032, _1917));\n        int param_8 = _1992 + 5;\n        vec4 _2133 = fa_light_texel(param_8);\n        int param_9 = _1992 + 3;\n        vec4 _2138 = fa_light_texel(param_9);\n        int param_10 = _1992 + 4;\n        vec4 _2143 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2133.xyz;\n        bool _2153 = _2138.z > _2138.x;\n        if (_2153)\n        {\n            vec4 param_11 = _2138;\n            vec2 param_12 = _2108;\n            vec2 param_13 = _1942;\n            vec2 param_14 = _2118;\n            vec2 param_15 = _2128;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1952 > 0.5) && (_1952 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2179 = fa_dc_to_linear(param_16);\n                vec4 _10564 = tx;\n                _10564.x = _2179.x;\n                _10564.y = _2179.y;\n                _10564.z = _2179.z;\n                tx = _10564;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2100 * tex_a) * _2133.w, 0.0, 1.0)));\n        if (_2143.z > _2143.x)\n        {\n            vec4 param_17 = _2143;\n            vec2 param_18 = _2108;\n            vec2 param_19 = _1942;\n            vec2 param_20 = _2118;\n            vec2 param_21 = _2128;\n            vec4 _2223 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1952 > 1.5)\n            {\n                vec3 param_22 = _2223.xyz;\n                vec3 _2233 = fa_dc_to_srgb(param_22);\n                _2227 = _2233;\n            }\n            else\n            {\n                _2227 = _2223.xyz;\n            }\n            vec3 _2242 = (_2227 * 2.0) - vec3(1.0);\n            vec2 _2247 = _2242.xy * _1997.y;\n            vec3 _2269 = (normalize(_2025) * _2247.x) + (normalize(_2032) * _2247.y);\n            vec3 _2272 = normalize(normal);\n            normal = normalize(mix(_2272, normalize((_2272 * max(_2242.z, 0.0500000007450580596923828125)) + (_2269 - (_2272 * dot(_2272, _2269)))), vec3(clamp(_2100 * (_2153 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9087 = ix < org.x;\n    bool _9096;\n    if (!_9087)\n    {\n        _9096 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9096 = _9087;\n    }\n    bool _9104;\n    if (!_9096)\n    {\n        _9104 = iz < org.y;\n    }\n    else\n    {\n        _9104 = _9096;\n    }\n    bool _9113;\n    if (!_9104)\n    {\n        _9113 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9113 = _9104;\n    }\n    if (_9113)\n    {\n        return 0.0;\n    }\n    int _9123 = ((ix & 31) * 32) + (iz & 31);\n    int _9128 = base + (_9123 >> 2);\n    vec4 _9139 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9128 & 1023, _9128 >> 10), 0);\n    int _9142 = _9123 & 3;\n    float _9146;\n    if (_9142 == 0)\n    {\n        _9146 = _9139.x;\n    }\n    else\n    {\n        float _9154;\n        if (_9142 == 1)\n        {\n            _9154 = _9139.y;\n        }\n        else\n        {\n            float _9162;\n            if (_9142 == 2)\n            {\n                _9162 = _9139.z;\n            }\n            else\n            {\n                _9162 = _9139.w;\n            }\n            _9154 = _9162;\n        }\n        _9146 = _9154;\n    }\n    return float(y < (_9146 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9192 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9197 = _9192.xz - vec2(0.5);\n    vec2 _9200 = floor(_9197);\n    vec2 _9204 = _9197 - _9200;\n    int _9208 = int(_9200.x);\n    int _9212 = int(_9200.y);\n    int _9216 = int(fa_mesh_fs_params[67].x);\n    ivec2 _9224 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _9208;\n    int param_1 = _9212;\n    float _9232 = _9192.y;\n    float param_2 = _9232;\n    int param_3 = _9216;\n    ivec2 param_4 = _9224;\n    int _9240 = _9208 + 1;\n    int param_5 = _9240;\n    int param_6 = _9212;\n    float param_7 = _9232;\n    int param_8 = _9216;\n    ivec2 param_9 = _9224;\n    int _9254 = _9212 + 1;\n    int param_10 = _9208;\n    int param_11 = _9254;\n    float param_12 = _9232;\n    int param_13 = _9216;\n    ivec2 param_14 = _9224;\n    int param_15 = _9240;\n    int param_16 = _9254;\n    float param_17 = _9232;\n    int param_18 = _9216;\n    ivec2 param_19 = _9224;\n    float _9284 = _9204.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9284), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9284), _9204.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8874 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8884 = _8874 + vec3(dot(_8874, _8874.yzx + vec3(33.3300018310546875)));\n    return fract((_8884.x + _8884.y) * _8884.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8898 = floor(p);\n    vec2 _8901 = fract(p);\n    vec2 _8909 = (_8901 * _8901) * (vec2(3.0) - (_8901 * 2.0));\n    vec2 _8914 = mod(_8898, vec2(period));\n    vec2 _8921 = mod(_8898 + vec2(1.0), vec2(period));\n    vec2 param = _8914;\n    vec2 param_1 = vec2(_8921.x, _8914.y);\n    float _8933 = _8909.x;\n    vec2 param_2 = vec2(_8914.x, _8921.y);\n    vec2 param_3 = _8921;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8933), mix(fa_hash21(param_2), fa_hash21(param_3), _8933), _8909.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8976 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8976 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8984 = xz * 3.0;\n    vec2 _8990 = mod(floor(_8984), vec2(3840.0));\n    vec2 param = _8990 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9008 = fract(_8984) - vec2(0.5);\n    vec2 param_1 = _8990 + vec2(3.0);\n    vec2 param_2 = _8990 + vec2(29.0);\n    vec2 _9026 = _9008 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8990 + vec2(17.0);\n    float _9038 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9041 = length(_9026);\n    float _9046 = _9041 - (_9038 * 0.3499999940395355224609375);\n    return (_9026 / vec2(max(_9041, 9.9999997473787516355514526367188e-05))) * ((sin(_9046 * 70.0) * (((1.0 - _9038) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9046)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9008.x), abs(_9008.y))))) * _8976);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9300 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9300;\n    float _9304 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9304;\n    float _9308 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9308;\n    if (((_9300 <= 0.0) && (_9304 <= 0.0)) && (_9308 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9326 = 1.0 - fa_shelter(param);\n    float _9328 = wet;\n    float _9329 = _9328 * _9326;\n    wet = _9329;\n    float _9331 = snow;\n    float _9332 = _9331 * _9326;\n    snow = _9332;\n    float _9334 = pud;\n    float _9335 = _9334 * _9326;\n    pud = _9335;\n    if (((_9329 <= 0.0) && (_9332 <= 0.0)) && (_9335 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9350 = s.normal;\n    float _9354 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9350).y);\n    float _9357 = s.metallic;\n    float _9359 = 1.0 - clamp(_9357, 0.0, 1.0);\n    float _9363 = 1.0 - _9354;\n    float _9364 = wet * _9363;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9364) * _9359));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9364);\n    float _9387 = (0.300000011920928955078125 * _9364) * _9359;\n    if (_9387 > s.clearcoat)\n    {\n        s.clearcoat = _9387;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9400;\n    if (pud > 0.0)\n    {\n        _9400 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9400 = 0.0;\n    }\n    if (_9400 > 0.0)\n    {\n        vec2 _9418 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9418 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9418 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9452 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9400) * _9363;\n        if (_9452 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9452));\n            float _9467 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9467 > 0.0)\n            {\n                vec2 param_5 = _9418;\n                float param_6 = _9467;\n                float param_7 = fa_footprint;\n                vec2 _9479 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9479.x, 0.0, _9479.y) * _9452);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9452));\n            s.metallic *= (1.0 - _9452);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9452);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9452);\n            s.clearcoat = max(s.clearcoat, _9452);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9354 * 0.949999988079071044921875));\n    s.metallic *= _9363;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9354);\n    s.clearcoat *= _9363;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7027;\n    if (fa_lm.z > 0.5)\n    {\n        _7027 = 0.0;\n    }\n    else\n    {\n        _7027 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7040 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7027 >= 1.0) && (!_7040))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7055 = fa_light_texel(param_1);\n    bool _7070;\n    if (_7040)\n    {\n        _7070 = (int(_7055.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7070 = _7040;\n    }\n    if (_7070)\n    {\n        return 0.0;\n    }\n    bool _7075 = _7027 < 1.0;\n    bool _7081;\n    if (_7075)\n    {\n        _7081 = _7055.w > 0.5;\n    }\n    else\n    {\n        _7081 = _7075;\n    }\n    return _7081 ? _7027 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _851 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _864 = (c - (ru * hx)) - p;\n        vec3 _870 = ru * (2.0 * hx);\n        float _876 = max(dot(_870, _870), 9.9999999392252902907785028219223e-09);\n        float _880 = dot(_864, _870);\n        float t = clamp((-_880) / _876, 0.0, 1.0);\n        if (_851)\n        {\n            float _895 = dot(r, _870);\n            float _901 = _876 - (_895 * _895);\n            if (abs(_901) > (9.9999997473787516355514526367188e-06 * _876))\n            {\n                t = clamp(((dot(r, _864) * _895) - _880) / _901, 0.0, 1.0);\n            }\n        }\n        return (p + _864) + (_870 * t);\n    }\n    vec3 q = p;\n    float _933 = dot(r, axis);\n    bool _941;\n    if (_851)\n    {\n        _941 = abs(_933) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _941 = _851;\n    }\n    if (_941)\n    {\n        float _951 = dot(c - p, axis) / _933;\n        if (_951 > 0.0)\n        {\n            q = p + (r * _951);\n        }\n    }\n    vec3 _964 = q - c;\n    vec2 xy = vec2(dot(_964, ru), dot(_964, uu));\n    if (shape > 0.5)\n    {\n        float _979 = length(xy);\n        if (_979 > hx)\n        {\n            xy *= (hx / _979);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _770 = dot(d, right);\n    float _774 = dot(d, up);\n    float _785;\n    if (((_770 * _770) + (_774 * _774)) > 1.0000000133514319600180897396058e-10)\n    {\n        _785 = atan(_774, _770) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _785 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_785 - floor(_785)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _554 = abs(d);\n    float _556 = _554.x;\n    float _558 = _554.y;\n    bool _559 = _556 >= _558;\n    bool _567;\n    if (_559)\n    {\n        _567 = _556 >= _554.z;\n    }\n    else\n    {\n        _567 = _559;\n    }\n    int _568;\n    if (_567)\n    {\n        _568 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _582;\n        if (_558 >= _554.z)\n        {\n            _582 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _582 = (d.z > 0.0) ? 4 : 5;\n        }\n        _568 = _582;\n    }\n    return _568;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1017 = fa_light_base(param);\n    bool _1021 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1017;\n    vec4 _1025 = fa_light_texel(param_1);\n    int param_2 = _1017 + 1;\n    vec4 _1030 = fa_light_texel(param_2);\n    float _1033 = _1030.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1045 = _1021 && (_1033 > 2.5);\n    fa_light_is_area = _1045;\n    bool _1047 = _1033 < 0.5;\n    vec3 l;\n    if (_1047)\n    {\n        l = normalize(_1025.xyz);\n        if (_1021)\n        {\n            int param_3 = _1017 + 6;\n            vec4 _1061 = fa_light_texel(param_3);\n            if (_1061.z > 0.5)\n            {\n                int param_4 = _1017 + 4;\n                vec4 _1071 = fa_light_texel(param_4);\n                int param_5 = _1017 + 5;\n                vec4 _1076 = fa_light_texel(param_5);\n                vec2 param_6 = _1061.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1071.xyz) * _1071.w, (-dot(world_pos, _1076.xyz)) * _1076.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1106 = _1025.xyz;\n        vec3 _1108 = _1106 - world_pos;\n        vec3 to_light = _1108;\n        float _1111 = length(_1108);\n        float reach = _1111;\n        bool front = true;\n        if (_1045)\n        {\n            int param_8 = _1017 + 7;\n            reach = max(_1111 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1017 + 4;\n            vec4 _1135 = fa_light_texel(param_9);\n            int param_10 = _1017 + 5;\n            vec4 _1140 = fa_light_texel(param_10);\n            int param_11 = _1017 + 6;\n            vec4 _1145 = fa_light_texel(param_11);\n            float _1146 = _1145.w;\n            int param_12 = _1017 + 2;\n            vec3 _1153 = normalize(fa_light_texel(param_12).xyz);\n            bool _1155 = _1146 > 1.5;\n            bool _1163;\n            if (!_1155)\n            {\n                _1163 = dot(_1153, to_light) < 0.0;\n            }\n            else\n            {\n                _1163 = _1155;\n            }\n            front = _1163;\n            vec3 r = vec3(0.0);\n            bool _1170 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1181;\n            if (_1170)\n            {\n                _1181 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1181 = _1170;\n            }\n            vec4 _1182;\n            if (_1181)\n            {\n                _1182 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1182 = fa_mesh_fs_params[0];\n            }\n            vec3 _1195 = _1182.xyz - world_pos;\n            bool _1199 = dot(n, n) > 0.5;\n            bool _1207;\n            if (_1199)\n            {\n                _1207 = dot(_1195, _1195) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            if (_1207)\n            {\n                r = reflect(-normalize(_1195), normalize(n));\n            }\n            vec3 param_13 = _1106;\n            vec3 param_14 = _1153;\n            vec3 param_15 = _1135.xyz;\n            vec3 param_16 = _1140.xyz;\n            float param_17 = _1135.w;\n            float param_18 = _1140.w;\n            float param_19 = _1146;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1243 = length(to_light);\n        dist = _1243;\n        l = to_light / vec3(max(_1243, 9.9999997473787516355514526367188e-05));\n        float _1257 = reach / max(_1025.w, 0.001000000047497451305389404296875);\n        float _1263 = clamp(1.0 - (_1257 * _1257), 0.0, 1.0);\n        float _1265;\n        if (front)\n        {\n            _1265 = _1263 * _1263;\n        }\n        else\n        {\n            _1265 = 0.0;\n        }\n        atten = _1265;\n        bool _1276 = _1033 < 2.5;\n        if ((_1033 > 1.5) && _1276)\n        {\n            int param_22 = _1017 + 2;\n            vec4 _1284 = fa_light_texel(param_22);\n            float _1294 = _1284.w;\n            int param_23 = _1017 + 3;\n            vec4 _1299 = fa_light_texel(param_23);\n            float _1300 = _1299.x;\n            float cos_inner = _1300;\n            if (_1300 > 1.5)\n            {\n                cos_inner = mix(_1294, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1294, cos_inner, dot(-l, normalize(_1284.xyz)));\n        }\n        if (_1021 && (_1033 < 1.5))\n        {\n            int param_24 = _1017 + 6;\n            vec4 _1324 = fa_light_texel(param_24);\n            if (_1324.z > 0.5)\n            {\n                vec3 _1332 = -to_light;\n                int param_25 = _1017 + 4;\n                int param_26 = _1017 + 5;\n                vec3 _1346 = fa_light_texel(param_25).xyz;\n                vec3 _1350 = fa_light_texel(param_26).xyz;\n                vec3 _1359 = vec3(dot(_1332, _1346), dot(_1332, _1350), dot(_1332, cross(_1346, _1350)));\n                vec3 param_27 = _1359;\n                int _1363 = fa_cube_face(param_27);\n                int param_28 = _1363;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1390 = vec2(dot(_1359, cross(param_29, param_30)), dot(_1359, param_30)) / vec2(max(dot(_1359, param_29), 9.9999997473787516355514526367188e-05));\n                int _1394 = _1363 / 3;\n                vec2 param_31 = _1324.xy + (vec2(float(_1363 - (_1394 * 3)), float(_1394)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1390.x), 0.5 - (0.5 * _1390.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1017 + 7;\n            vec4 _1424 = fa_light_texel(param_33);\n            if (_1424.z > 0.5)\n            {\n                int param_34 = _1017 + 2;\n                int param_35 = _1017 + 4;\n                int param_36 = _1017 + 5;\n                vec2 param_37 = _1424.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1021 && _1276)\n            {\n                int param_42 = _1017 + 6;\n                vec4 _1471 = fa_light_texel(param_42);\n                int param_43 = _1017 + 7;\n                vec4 _1476 = fa_light_texel(param_43);\n                bool _1479 = _1471.z > 0.5;\n                bool _1486;\n                if (!_1479)\n                {\n                    _1486 = _1476.z > 0.5;\n                }\n                else\n                {\n                    _1486 = _1479;\n                }\n                if (_1486)\n                {\n                    int param_44 = _1017 + 2;\n                    vec4 _1493 = fa_light_texel(param_44);\n                    vec3 _1497 = normalize(_1493.xyz);\n                    int param_45 = _1017 + 4;\n                    vec4 _1502 = fa_light_texel(param_45);\n                    int param_46 = _1017 + 5;\n                    vec4 _1507 = fa_light_texel(param_46);\n                    if (_1479)\n                    {\n                        vec3 _1515 = -to_light;\n                        float _1522 = _1493.w;\n                        float _1538 = 0.5 / max(dot(_1515, _1497) * (sqrt(max(1.0 - (_1522 * _1522), 0.0)) / max(_1522, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1471.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1515, _1502.xyz) * _1538), 0.5 - (dot(_1515, _1507.xyz) * _1538));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1476.z > 0.5)\n                    {\n                        vec2 param_49 = _1476.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1497;\n                        vec3 param_52 = _1502.xyz;\n                        vec3 param_53 = _1507.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10234 = _1030.xyz * atten;\n    if (_1021)\n    {\n        _10234 *= fa_light_tint;\n    }\n    int _1607;\n    if (_1047)\n    {\n        _1607 = 0;\n    }\n    else\n    {\n        _1607 = ((_1033 > 1.5) && (_1033 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10234, atten, 1.0, dist, _1607);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7369 = n < 0;\n    bool _7376;\n    if (!_7369)\n    {\n        _7376 = n >= fa_light_count();\n    }\n    else\n    {\n        _7376 = _7369;\n    }\n    if (_7376)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7384 = fa_cl_light(param);\n    int param_1 = _7384;\n    float _7388 = fa_baked_keep(param_1);\n    if (_7388 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7384;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7404 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7404.direction, _7404.color * _7388, _7404.attenuation * _7388, _7404.shadow, _7404._distance, _7404.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4968 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4971 = _4968.w > 0.5;\n    bool _4981;\n    if (_4971)\n    {\n        _4981 = abs(d - _4968.x) <= tol;\n    }\n    else\n    {\n        _4981 = _4971;\n    }\n    if (_4981)\n    {\n        best = min(best, mod(floor(_4968.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3198 = int(face.y + 0.5);\n    int _3209 = 32 >> _3198;\n    int _3212 = 32 >> ((want < _3198) ? _3198 : want);\n    int n = _3212;\n    vec2 _3224 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3236 = ivec2(clamp(floor(_3224 * float(_3212)), vec2(0.0), vec2(float(_3212 - 1))));\n    ivec2 page = _3236;\n    int _3254 = (((((_3209 * _3209) - (_3212 * _3212)) * 4) / 3) + (_3236.y * _3212)) + _3236.x;\n    int param = int(face.x + 0.5) + (_3254 >> 2);\n    vec4 _3264 = fa_light_texel(param);\n    int _3267 = _3254 & 3;\n    float _3271;\n    if (_3267 == 0)\n    {\n        _3271 = _3264.x;\n    }\n    else\n    {\n        float _3279;\n        if (_3267 == 1)\n        {\n            _3279 = _3264.y;\n        }\n        else\n        {\n            float _3287;\n            if (_3267 == 2)\n            {\n                _3287 = _3264.z;\n            }\n            else\n            {\n                _3287 = _3264.w;\n            }\n            _3279 = _3287;\n        }\n        _3271 = _3279;\n    }\n    if (_3271 < 0.5)\n    {\n        return -1;\n    }\n    int _3306 = int(_3271 + 0.5);\n    int _3310 = (_3306 >> 14) & 15;\n    int _3312 = 32 >> _3310;\n    n = _3312;\n    float _3315 = float(_3312);\n    page = ivec2(clamp(floor(_3224 * _3315), vec2(0.0), vec2(float(_3312 - 1))));\n    int _3327 = (_3306 & 16383) - 1;\n    int _3332 = int(fa_shadows[44].w + 0.5);\n    float _3343 = ((2.0 * face.z) * q.z) / (_3315 * 128.0);\n    float _3348;\n    if (biases.y > 0.0)\n    {\n        _3348 = biases.y;\n    }\n    else\n    {\n        _3348 = 1.5 * _3343;\n    }\n    vec3 _3362 = q + (dq * _3348);\n    float _3370 = _3362.z;\n    int _3390 = _3327 / _3332;\n    vec2 _3400 = vec2(float(_3327 - (_3390 * _3332)), float(_3390)) * 136.0;\n    uv = ((_3400 + vec2(4.0)) + clamp(((((_3362.xy / vec2((2.0 * face.z) * max(_3370, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3400 + vec2(0.5)) / fa_shadows[46].xy, (_3400 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3430;\n    if (biases.x > 0.0)\n    {\n        _3430 = biases.x;\n    }\n    else\n    {\n        _3430 = 1.5 * _3343;\n    }\n    z = vec4(_3370 - (_3430 * (1.0 + (0.5 * biases.z))), _3343, (_3343 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3306 >> 18);\n    return _3310;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2410 = fa_shadow_depth(param, param_1);\n    float _2414;\n    if (conv.x < 0.5)\n    {\n        _2414 = _2410;\n    }\n    else\n    {\n        _2414 = (conv.y * conv.z) / (conv.z - (_2410 * (conv.z - conv.y)));\n    }\n    return _2414;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2312;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2312 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2312 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2312, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2460 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2466 = vec2(cos(_2460), sin(_2460));\n    vec2 dir = _2466;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2475;\n        if (k < 0.0)\n        {\n            _2475 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2475 = k;\n        }\n        float _2498 = clamp((_2475 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2516 = sqrt((float(i) + 0.5) * 0.0625) * _2498;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2516));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2530 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2530 < (zr - (_2516 * plane)))\n            {\n                sum += _2530;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2558 = sum / cnt;\n        float _2568;\n        if (k < 0.0)\n        {\n            _2568 = (-k) / max(_2558, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2568 = k;\n        }\n        fa_shadow_want = ((max(zr - _2558, 0.0) * unit) * _2568) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2466;\n    }\n    float lit = 0.0;\n    int _2602 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2602; i_1++)\n    {\n        float _2621 = sqrt((float(i_1) + 0.5) / float(_2602)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2621));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2621 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2602);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3464 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3471;\n    if (!_3464)\n    {\n        _3471 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3471 = _3464;\n    }\n    if (_3471)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3484 = fa_light_texel(param);\n    float _3485 = _3484.x;\n    if (_3485 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3494 = int(_3485 + 0.5);\n    int param_1 = _3494;\n    vec4 _3498 = fa_light_texel(param_1);\n    int param_2 = _3494 + 1;\n    vec4 _3503 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3506 = _3498.y;\n    if (_3506 > 0.0)\n    {\n        float _3523 = 1.0 - smoothstep(0.75 * _3506, _3506, length(world - fa_shadows[27].xyz));\n        fade = _3523;\n        if (_3523 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3531 = _3498.x;\n    bool _3532 = _3531 > 2.5;\n    int face = 0;\n    bool _3536 = _3531 > 3.5;\n    bool _3548;\n    if (!_3536)\n    {\n        bool _3541 = !_3532;\n        bool _3547;\n        if (_3541)\n        {\n            _3547 = _3531 > 1.5;\n        }\n        else\n        {\n            _3547 = _3541;\n        }\n        _3548 = _3547;\n    }\n    else\n    {\n        _3548 = _3536;\n    }\n    if (_3548)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3562 = clamp(dot(n, l), 0.0, 1.0);\n    float _3568 = sqrt(1.0 - (_3562 * _3562));\n    int _3573 = int(_3498.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3532)\n    {\n        int param_4 = _3494 + 2;\n        vec4 _3592 = fa_light_texel(param_4);\n        int param_5 = (_3494 + 3) + face;\n        vec4 _3599 = fa_light_texel(param_5);\n        if (_3599.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3610 = world - lpos;\n        vec3 axis;\n        if (_3536)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3610;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3568;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3494 + 4;\n            vec3 _3640 = fa_light_texel(param_12).xyz;\n            int param_13 = _3494 + 5;\n            vec3 _3646 = fa_light_texel(param_13).xyz;\n            int param_14 = _3494 + 6;\n            vec3 _3652 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3610, _3640), dot(_3610, _3646), dot(_3610, _3652));\n            vec3 _3672 = vec3(dot(n, _3640), dot(n, _3646), dot(n, _3652));\n            axis = _3672;\n            dq = _3672 * _3568;\n        }\n        planes = _3592.xy;\n        bool _3682 = q.z < _3592.x;\n        bool _3691;\n        if (!_3682)\n        {\n            _3691 = q.z > planes.y;\n        }\n        else\n        {\n            _3691 = _3682;\n        }\n        bool _3704;\n        if (!_3691)\n        {\n            _3704 = abs(q.x) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3704 = _3691;\n        }\n        bool _3717;\n        if (!_3704)\n        {\n            _3717 = abs(q.y) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3717 = _3704;\n        }\n        if (_3717)\n        {\n            return 1.0;\n        }\n        float _3724 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3503.xy, min(sqrt(1.0 - (_3724 * _3724)) / max(abs(dot(n, _3610)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3599.xy, _3592.w, 0.0);\n        int _3797 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3592.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3503.z)), int(_3599.z + 0.5), 5);\n        own = _3797;\n        bool _3802 = (_3573 == 2) && (_3797 < 5);\n        wide = _3802;\n        tries = _3802 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3811 = (_3494 + 2) + (face * 6);\n        int param_15 = _3811;\n        int param_16 = _3811 + 1;\n        int param_17 = _3811 + 3;\n        vec4 _3825 = fa_light_texel(param_17);\n        int param_18 = _3811 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3811 + 5;\n        vec4 _3834 = fa_light_texel(param_19);\n        float _3846 = _3834.x * max(dot(_3825, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3863 = clamp(dot(n, _3825.xyz), -1.0, 1.0);\n        float _3882 = min(sqrt(1.0 - (_3863 * _3863)) / max(abs(dot(n, world - lpos)) / max(dot(_3825, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3885 = _3503.y;\n        float _3887;\n        if (_3885 > 0.0)\n        {\n            _3887 = _3885;\n        }\n        else\n        {\n            _3887 = 1.5 * _3846;\n        }\n        vec4 _3907 = vec4(world + (n * (_3887 * _3568)), 1.0);\n        float _3911 = dot(_3825, _3907);\n        if (_3911 < _3834.y)\n        {\n            return 1.0;\n        }\n        vec2 _3928 = vec2(dot(fa_light_texel(param_15), _3907), dot(fa_light_texel(param_16), _3907)) / vec2(_3911);\n        uv = _3928;\n        bool _3933 = _3928.x < rect.x;\n        bool _3942;\n        if (!_3933)\n        {\n            _3942 = uv.x > rect.z;\n        }\n        else\n        {\n            _3942 = _3933;\n        }\n        bool _3951;\n        if (!_3942)\n        {\n            _3951 = uv.y < rect.y;\n        }\n        else\n        {\n            _3951 = _3942;\n        }\n        bool _3960;\n        if (!_3951)\n        {\n            _3960 = uv.y > rect.w;\n        }\n        else\n        {\n            _3960 = _3951;\n        }\n        if (_3960)\n        {\n            return 1.0;\n        }\n        float _3966 = _3503.x;\n        float _3968;\n        if (_3966 > 0.0)\n        {\n            _3968 = _3966;\n        }\n        else\n        {\n            _3968 = 1.5 * _3846;\n        }\n        z = vec4(_3911 - (_3968 * (1.0 + (0.5 * _3882))), _3846, (_3846 * min(_3882, 3.0)) * 0.5, 0.0);\n        planes = _3834.yz;\n    }\n    float s = -1.0;\n    int _4008;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4040;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3532)\n        {\n            if (wide)\n            {\n                _4008 = min((own + 2), 5);\n            }\n            else\n            {\n                _4008 = own;\n            }\n            int param_20 = _4008;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4029 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4029;\n            if (_4029 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4040 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4040 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3573;\n        float param_37 = _3498.w;\n        float param_38 = _4040;\n        float _4083 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4083 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4083;\n        if (_3532)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4103;\n    if (s < 0.0)\n    {\n        _4103 = 1.0;\n    }\n    else\n    {\n        _4103 = mix(1.0, s, fade);\n    }\n    return _4103;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5001 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5007;\n    if (_5001)\n    {\n        _5007 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5007 = _5001;\n    }\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5025 = fa_light_texel(param);\n        float _5026 = _5025.z;\n        if (_5026 > 0.5)\n        {\n            traced = true;\n            float _5039 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5045 = ((0.00200000009499490261077880859375 * _5039) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5051 = vec4(world, 1.0);\n            float _5056 = dot(fa_mesh_fs_params[28], _5051);\n            if (_5056 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5073 = vec2(dot(fa_mesh_fs_params[26], _5051), dot(fa_mesh_fs_params[27], _5051)) / vec2(_5056);\n                float _5078 = (_5073.x * 0.5) + 0.5;\n                float _5082;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5082 = (_5073.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5082 = 0.5 - (_5073.y * 0.5);\n                }\n                bool _5098 = _5078 >= 0.0;\n                bool _5104;\n                if (_5098)\n                {\n                    _5104 = _5078 < 1.0;\n                }\n                else\n                {\n                    _5104 = _5098;\n                }\n                bool _5110;\n                if (_5104)\n                {\n                    _5110 = _5082 >= 0.0;\n                }\n                else\n                {\n                    _5110 = _5104;\n                }\n                bool _5116;\n                if (_5110)\n                {\n                    _5116 = _5082 < 1.0;\n                }\n                else\n                {\n                    _5116 = _5110;\n                }\n                if (_5116)\n                {\n                    ivec2 _5123 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5134 = clamp(ivec2(vec2(_5078, _5082) * fa_mesh_fs_params[24].zw), ivec2(0), _5123 - ivec2(1));\n                    float _5138;\n                    if (_5026 < 1.5)\n                    {\n                        _5138 = 1.0;\n                    }\n                    else\n                    {\n                        _5138 = (_5026 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5153 = texelFetch(fa_screen_tex_fa_shadow_smp, _5134, 0);\n                    bool _5156 = _5153.w > 0.5;\n                    bool _5166;\n                    if (_5156)\n                    {\n                        _5166 = abs(_5039 - _5153.x) <= _5045;\n                    }\n                    else\n                    {\n                        _5166 = _5156;\n                    }\n                    if (_5166)\n                    {\n                        best = mod(floor(_5153.z / _5138), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5134 + ivec2(-1);\n                        ivec2 param_2 = _5123;\n                        float param_3 = _5039;\n                        float param_4 = _5045;\n                        float param_5 = _5138;\n                        float param_6 = best;\n                        float _5191 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5191;\n                        ivec2 param_7 = _5134 + ivec2(0, -1);\n                        ivec2 param_8 = _5123;\n                        float param_9 = _5039;\n                        float param_10 = _5045;\n                        float param_11 = _5138;\n                        float param_12 = _5191;\n                        float _5206 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5206;\n                        ivec2 param_13 = _5134 + ivec2(1, -1);\n                        ivec2 param_14 = _5123;\n                        float param_15 = _5039;\n                        float param_16 = _5045;\n                        float param_17 = _5138;\n                        float param_18 = _5206;\n                        float _5221 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5221;\n                        ivec2 param_19 = _5134 + ivec2(-1, 0);\n                        ivec2 param_20 = _5123;\n                        float param_21 = _5039;\n                        float param_22 = _5045;\n                        float param_23 = _5138;\n                        float param_24 = _5221;\n                        float _5236 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5236;\n                        ivec2 param_25 = _5134 + ivec2(1, 0);\n                        ivec2 param_26 = _5123;\n                        float param_27 = _5039;\n                        float param_28 = _5045;\n                        float param_29 = _5138;\n                        float param_30 = _5236;\n                        float _5251 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5251;\n                        ivec2 param_31 = _5134 + ivec2(-1, 1);\n                        ivec2 param_32 = _5123;\n                        float param_33 = _5039;\n                        float param_34 = _5045;\n                        float param_35 = _5138;\n                        float param_36 = _5251;\n                        float _5266 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5266;\n                        ivec2 param_37 = _5134 + ivec2(0, 1);\n                        ivec2 param_38 = _5123;\n                        float param_39 = _5039;\n                        float param_40 = _5045;\n                        float param_41 = _5138;\n                        float param_42 = _5266;\n                        float _5281 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5281;\n                        ivec2 param_43 = _5134 + ivec2(1);\n                        ivec2 param_44 = _5123;\n                        float param_45 = _5039;\n                        float param_46 = _5045;\n                        float param_47 = _5138;\n                        float param_48 = _5281;\n                        float _5296 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5296;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5299 = !traced;\n    bool _5306;\n    if (!_5299)\n    {\n        _5306 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5306 = _5299;\n    }\n    if (_5306)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5319 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5319;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2351;\n    if (i == 0)\n    {\n        _2351 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2369;\n        if (i == 1)\n        {\n            _2369 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2377;\n            if (i == 2)\n            {\n                _2377 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2377 = fa_shadows[24].w;\n            }\n            _2369 = _2377;\n        }\n        _2351 = _2369;\n    }\n    return _2351;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2667 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2672 = clamp(dot(n, l), 0.0, 1.0);\n    float _2678 = sqrt(1.0 - (_2672 * _2672));\n    float _2686 = min(_2678 / max(_2672, 0.20000000298023223876953125), 4.0);\n    float _2691;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2691 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2691 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2716 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2691 * _2678)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2716.xy;\n    z = vec4(0.0);\n    float _2724 = _2716.x;\n    bool _2727 = _2724 < rect.x;\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2724 > rect.z;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2716.y < rect.y;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2754;\n    if (!_2745)\n    {\n        _2754 = _2716.y > rect.w;\n    }\n    else\n    {\n        _2754 = _2745;\n    }\n    bool _2761;\n    if (!_2754)\n    {\n        _2761 = _2716.z > 1.0;\n    }\n    else\n    {\n        _2761 = _2754;\n    }\n    if (_2761)\n    {\n        return false;\n    }\n    float _2770;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2770 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2770 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2716.z - ((_2770 * (1.0 + (0.5 * _2686))) / _2667), fa_shadows[ci * 1 + 20].x, _2667, ((fa_shadows[ci * 1 + 20].x * min(_2686, 3.0)) * 0.5) / _2667);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2820 = fa_vsm_texel(param);\n    int _2823 = entry & 3;\n    float _2826;\n    if (_2823 == 0)\n    {\n        _2826 = _2820.x;\n    }\n    else\n    {\n        float _2834;\n        if (_2823 == 1)\n        {\n            _2834 = _2820.y;\n        }\n        else\n        {\n            float _2842;\n            if (_2823 == 2)\n            {\n                _2842 = _2820.z;\n            }\n            else\n            {\n                _2842 = _2820.w;\n            }\n            _2834 = _2842;\n        }\n        _2826 = _2834;\n    }\n    return _2826;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2869 = 0.125 * exp2(float(level));\n    float _2875 = exp2(float(got - level));\n    float _2898 = _2869 * _2875;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2869)) + vec2(0.5))) / vec2(_2875)) * _2898), _2898, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2917 = 0.125 * exp2(float(level));\n    vec2 _2926 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2917));\n    float _2928 = _2926.x;\n    bool _2929 = _2928 < 0.0;\n    bool _2936;\n    if (!_2929)\n    {\n        _2936 = _2926.y < 0.0;\n    }\n    else\n    {\n        _2936 = _2929;\n    }\n    bool _2943;\n    if (!_2936)\n    {\n        _2943 = _2928 >= 64.0;\n    }\n    else\n    {\n        _2943 = _2936;\n    }\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = _2926.y >= 64.0;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2966 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2926)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2966.y * 64) + _2966.x;\n    float _2978 = fa_vsm_entry(param, param_1);\n    if (_2978 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2990 = (int(_2978 + 0.5) >> 14) & 15;\n    if (_2990 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2990;\n        vec2 param_4 = _2926;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2978);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2926 * _2917), _2917, _2978);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3027 = int(found.w + 0.5);\n    int _3035 = (_3027 & 16383) - 1;\n    int _3041 = int(fa_shadows[44].w + 0.5);\n    float _3045 = found.z * 0.0078125;\n    float _3050;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3050 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3050 = found.z * 0.01171875;\n    }\n    float _3063 = _3050 * b.z;\n    int _3089 = _3035 / _3041;\n    vec2 _3100 = vec2(float(_3035 - (_3089 * _3041)), float(_3089)) * 136.0;\n    uv = ((_3100 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3063)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3100 + vec2(0.5)) / fa_shadows[46].xy, (_3100 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3134 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3139;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3139 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3139 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3063)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3139 * (1.0 + (0.5 * b.w))) / _3134), _3045, _3134, ((_3045 * min(b.w, 3.0)) * 0.5) / _3134);\n    fa_vsm_fresh = float(_3027 >> 18);\n    return (_3027 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4123 = int(fa_shadows[25].x + 0.5);\n    if (_4123 < 1)\n    {\n        return 1.0;\n    }\n    bool _4132 = fa_shadows[29].y > 0.5;\n    float _4142 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4145;\n    if (_4132)\n    {\n        _4145 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4123 - 1;\n        _4145 = fa_shadow_split_at(param);\n    }\n    if (_4142 > _4145)\n    {\n        return 1.0;\n    }\n    int _4167 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4132)\n    {\n        int _4184 = int(fa_shadows[45].w + 0.5);\n        float _4199 = log2(max(((fa_shadows[45].x * _4142) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4204 = clamp(int(floor(_4199)), 0, _4184);\n        own = _4204;\n        if (((fa_shadows[25].y > 0.0) && (_4199 > 0.0)) && (_4204 < _4184))\n        {\n            t = clamp((fract(_4199) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4229 = (_4167 == 2) && (own < _4184);\n        wide = _4229;\n        int _4231;\n        if (_4229)\n        {\n            _4231 = min((own + 2), _4184);\n        }\n        else\n        {\n            _4231 = own;\n        }\n        m = _4231;\n        end = _4184 + 1;\n        tries = _4184 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4247 = _4123 > 1;\n        bool _4254;\n        if (_4247)\n        {\n            _4254 = _4142 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4254 = _4247;\n        }\n        if (_4254)\n        {\n            m = 1;\n        }\n        bool _4258 = _4123 > 2;\n        bool _4265;\n        if (_4258)\n        {\n            _4265 = _4142 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4265 = _4258;\n        }\n        if (_4265)\n        {\n            m = 2;\n        }\n        bool _4269 = _4123 > 3;\n        bool _4276;\n        if (_4269)\n        {\n            _4276 = _4142 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4276 = _4269;\n        }\n        if (_4276)\n        {\n            m = 3;\n        }\n        int _4280 = min(_4123, 4);\n        end = _4280;\n        tries = _4280;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4132)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4316 = clamp(dot(n, l), 0.0, 1.0);\n        float _4322 = sqrt(1.0 - (_4316 * _4316));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4322, min(_4322 / max(_4316, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4415;\n    int _4486;\n    float _4514;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4132)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4369 = fa_vsm_page_at(param_1, param_2);\n            float _4371 = _4369.w;\n            bool _4372 = _4371 >= 0.0;\n            has = _4372;\n            none = (_4371 > (-1.5)) && (!_4372);\n            if (_4372)\n            {\n                vec4 param_3 = _4369;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4392 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4392;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4408 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4408;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4415 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4415 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4167;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4415;\n            float _4457 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4457;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4486 = end;\n            }\n            else\n            {\n                _4486 = m + 1;\n            }\n            m = _4486;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4132)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4514 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4514 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4533 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4514, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4142 - (fa_shadow_split_at(param_29) - _4533)) / _4533, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4132)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4132)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4582 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4142 - (fa_shadows[24].x - _4582)) / _4582, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4603;\n        if ((found + 1) < _4123)\n        {\n            _4603 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4603 = 1.0;\n        }\n        s = mix(s, _4603, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4775 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4781;\n    if (_4775)\n    {\n        _4781 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4781 = _4775;\n    }\n    if (_4781)\n    {\n        float _4795 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4803 = vec4(fa_world_pos, 1.0);\n        float _4809 = dot(fa_mesh_fs_params[28], _4803);\n        if (_4809 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4828 = vec2(dot(fa_mesh_fs_params[26], _4803), dot(fa_mesh_fs_params[27], _4803)) / vec2(_4809);\n            float _4833 = (_4828.x * 0.5) + 0.5;\n            float _4837;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4837 = (_4828.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4837 = 0.5 - (_4828.y * 0.5);\n            }\n            bool _4853 = _4833 >= 0.0;\n            bool _4859;\n            if (_4853)\n            {\n                _4859 = _4833 < 1.0;\n            }\n            else\n            {\n                _4859 = _4853;\n            }\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4837 >= 0.0;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            bool _4871;\n            if (_4865)\n            {\n                _4871 = _4837 < 1.0;\n            }\n            else\n            {\n                _4871 = _4865;\n            }\n            if (_4871)\n            {\n                vec4 _4896 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4833, _4837) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4899 = _4896.w > 0.5;\n                bool _4915;\n                if (_4899)\n                {\n                    _4915 = abs(_4795 - _4896.x) <= (((0.00200000009499490261077880859375 * _4795) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4915 = _4899;\n                }\n                if (_4915)\n                {\n                    rt_hit = true;\n                    rt_vis = _4896.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4922 = !rt_hit;\n    bool _4929;\n    if (!_4922)\n    {\n        _4929 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4929 = _4922;\n    }\n    if (_4929)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4938 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4938;\n    }\n    if (rt_hit)\n    {\n        float _4945;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4945 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4945 = rt_vis;\n        }\n        return _4945;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6754 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6761;\n    if (!_6754)\n    {\n        _6761 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6761 = _6754;\n    }\n    if (_6761)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6774 = fa_light_texel(param);\n    float _6775 = _6774.y;\n    float len = _6775;\n    if (_6775 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6785 = fa_mesh_fs_params[70].x > 0.0;\n    bool _6793;\n    if (_6785)\n    {\n        _6793 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _6793 = _6785;\n    }\n    vec4 _6794;\n    if (_6793)\n    {\n        _6794 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _6794 = fa_mesh_fs_params[0];\n    }\n    float _6805 = length(world - _6794.xyz);\n    float _6814 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6805);\n    if (_6814 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6820 = len;\n    float _6823 = min(_6820, 0.89999997615814208984375 * dist);\n    len = _6823;\n    float _6828 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6805);\n    float _6833 = _6828 + (0.5 * _6823);\n    vec3 _6839 = world + (gn * _6828);\n    float _6841 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6902;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6856 = (float(k) + _6841) * 0.083333335816860198974609375;\n        vec3 _6864 = _6839 + (l * (_6856 * len));\n        vec4 _6870 = vec4(_6864, 1.0);\n        float _6875 = dot(fa_mesh_fs_params[28], _6870);\n        if (_6875 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6893 = vec2(dot(fa_mesh_fs_params[26], _6870), dot(fa_mesh_fs_params[27], _6870)) / vec2(_6875);\n        float _6897 = _6893.x * 0.5;\n        float _6898 = _6897 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6902 = (_6893.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6902 = 0.5 - (_6893.y * 0.5);\n        }\n        bool _6918 = _6898 < 0.0;\n        bool _6925;\n        if (!_6918)\n        {\n            _6925 = _6898 >= 1.0;\n        }\n        else\n        {\n            _6925 = _6918;\n        }\n        bool _6932;\n        if (!_6925)\n        {\n            _6932 = _6902 < 0.0;\n        }\n        else\n        {\n            _6932 = _6925;\n        }\n        bool _6939;\n        if (!_6932)\n        {\n            _6939 = _6902 >= 1.0;\n        }\n        else\n        {\n            _6939 = _6932;\n        }\n        if (_6939)\n        {\n            break;\n        }\n        vec4 _6963 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6898, _6902) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6963.w < 0.5)\n        {\n            continue;\n        }\n        float _6981 = (dot(fa_mesh_fs_params[29].xyz, _6864) + fa_mesh_fs_params[29].w) - _6963.x;\n        if ((_6981 > _6828) && (_6981 < _6833))\n        {\n            occ = max(occ, (1.0 - (_6856 * _6856)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6898, 0.5 - _6897), min(_6902, 1.0 - _6902))));\n        }\n    }\n    return 1.0 - (occ * _6814);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7148 = fa_baked_keep(param);\n    if (_7148 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7174 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10415 = _7174.color;\n    float _10416 = _7174.attenuation;\n    float _10417 = _7174.shadow;\n    bool _7178 = shadow_always || fa_light_is_area;\n    bool _7185;\n    if (!_7178)\n    {\n        _7185 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7185 = _7178;\n    }\n    bool _7194;\n    if (!_7185)\n    {\n        _7194 = dot(seen, _7174.direction) > 0.0;\n    }\n    else\n    {\n        _7194 = _7185;\n    }\n    bool _7203;\n    if (!_7194)\n    {\n        _7203 = dot(coat, _7174.direction) > 0.0;\n    }\n    else\n    {\n        _7203 = _7194;\n    }\n    bool _7210;\n    if (_7203)\n    {\n        _7210 = _7174.type == 0;\n    }\n    else\n    {\n        _7210 = _7203;\n    }\n    if (_7210 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7174.direction;\n        float _7221 = fa_shadow_factor(param_5, param_6);\n        _10417 = _7221;\n        _10415 *= _7221;\n    }\n    else\n    {\n        bool _7236;\n        if (_7203)\n        {\n            _7236 = _7174.type != 0;\n        }\n        else\n        {\n            _7236 = _7203;\n        }\n        bool _7242;\n        if (_7236)\n        {\n            _7242 = _10416 > 0.0;\n        }\n        else\n        {\n            _7242 = _7236;\n        }\n        if (_7242)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7174.direction;\n            float _7261 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10417 = _7261;\n            _10415 *= _7261;\n        }\n    }\n    bool _7275;\n    if (_7203)\n    {\n        _7275 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7275 = _7203;\n    }\n    bool _7281;\n    if (_7275)\n    {\n        _7281 = _10416 > 0.0;\n    }\n    else\n    {\n        _7281 = _7275;\n    }\n    if (_7281)\n    {\n        float _7288;\n        if (_7174.type == 0)\n        {\n            _7288 = 1000000000.0;\n        }\n        else\n        {\n            _7288 = _7174._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7174.direction;\n        float param_18 = _7288;\n        float _7306 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10417 *= _7306;\n        _10415 *= _7306;\n    }\n    float _7319 = _10416;\n    float _7320 = _7319 * _7148;\n    _10416 = _7320;\n    vec3 _7324 = _10415;\n    vec3 _7325 = _7324 * _7148;\n    _10415 = _7325;\n    return LightSample(_7174.direction, _7325, _7320, _10417, _7174._distance, _7174.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7336 = n < 0;\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = n >= fa_light_count();\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    if (_7343)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7365 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7365;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5991 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5999 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6002 = int(_5991);\n    int _6005 = int(_5999);\n    float _6015 = _5999 - float(_6005);\n    int _6070 = (_6002 * 9) + _6005;\n    int _6090 = ((_6002 + 1) * 9) + _6005;\n    return mix(mix(_6066[_6070], _6066[_6070 + 1], _6015), mix(_6066[_6090], _6066[_6090 + 1], _6015), _5991 - float(_6002));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10246 = false;\n    float _10247 = 1.0;\n    float _10248 = 1.0;\n    float _10249 = 1.0;\n    float _10250 = 0.0;\n    float _10251 = 0.0;\n    float _10252 = 0.0;\n    float _10253 = 0.0;\n    float _10255 = 1.0;\n    bool _10256 = false;\n    vec3 _10257 = vec3(0.0);\n    float _10258 = 1.0;\n    float _10259 = 1.0;\n    float _10260 = 1.0;\n    float _10261 = 0.0;\n    float _10262 = 0.0;\n    vec3 _10263 = vec3(1.0, 0.0, 0.0);\n    vec3 _10264 = vec3(0.0, 0.0, 1.0);\n    float _10265 = 1.0;\n    float _10266 = 1.0;\n    bool _10267 = false;\n    float _10268 = 0.0;\n    vec3 _10269 = vec3(1.0, 0.0, 0.0);\n    float _10270 = 0.0;\n    float _10271 = 0.0;\n    vec3 _10272 = vec3(1.0);\n    float _10273 = 0.0;\n    float _6149 = clamp(s.specular, 0.0, 1.0);\n    float _6153 = clamp(s.ior, 1.0, 3.0);\n    bool _6158 = (_6149 != 1.0) || (_6153 != 1.5);\n    bool _6166;\n    if (!_6158)\n    {\n        _6166 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6166 = _6158;\n    }\n    if (_6166)\n    {\n        float _6174 = (_6153 - 1.0) / (_6153 + 1.0);\n        f0 = mix(min(vec3(_6174 * _6174) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6149, s.albedo, vec3(metallic));\n        _10247 = mix(_6149, 1.0, metallic);\n        _10246 = true;\n    }\n    float _6201 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6201 > 0.0)\n    {\n        float _6209 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10250 = _6201;\n        _10251 = _6209;\n        float _6216 = _6209 * _6209;\n        _10252 = _6216;\n        _10253 = _6216 * _6216;\n        float _6228 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10255 = _6228;\n        _10248 = 1.0 - (_6201 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6228, 0.0, 1.0), 5.0))));\n        _10246 = true;\n    }\n    vec3 _6247 = max(s.sheen_color, vec3(0.0));\n    float _6256 = max(_6247.x, max(_6247.y, _6247.z));\n    if (_6256 > 0.0)\n    {\n        float _6264 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10256 = true;\n        _10257 = _6247;\n        _10258 = _6264;\n        _10259 = _6264 * _6264;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6264;\n        float _6281 = fa_sheen_albedo(param, param_1);\n        _10261 = _6281;\n        _10260 = 1.0 - min(_6256 * _6281, 1.0);\n        _10246 = true;\n    }\n    _10249 = _10248 * _10260;\n    float _6300 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6300 != 0.0)\n    {\n        vec3 _6315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6315;\n        if (dot(_6315, _6315) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6327 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6327.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6327.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6327.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6331 = t;\n        vec3 _6332 = normalize(_6331);\n        t = _6332;\n        vec3 _6357 = normalize((_6332 * cos(s.anisotropy_rotation)) + ((cross(n, _6332) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10263 = _6357;\n        _10264 = cross(n, _6357);\n        float _6367 = roughness * roughness;\n        float _6373 = mix(_6367, 1.0, _6300 * _6300);\n        bool _6375 = _6300 > 0.0;\n        _10265 = _6375 ? _6373 : _6367;\n        _10266 = _6375 ? _6367 : _6373;\n        _10262 = _6300;\n        _10246 = true;\n    }\n    float _6392 = clamp(s.hair, 0.0, 1.0);\n    if (_6392 > 0.0)\n    {\n        vec3 _6407 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6407;\n        if (dot(_6407, _6407) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6418 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6418.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6418.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6418.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6422 = t_1;\n        vec3 _6423 = normalize(_6422);\n        t_1 = _6423;\n        vec3 _6432 = cross(n, _6423) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10269 = normalize((t_1 * s.hair_flow.x) + (_6432 * s.hair_flow.y));\n        }\n        else\n        {\n            _10269 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6432 * sin(s.anisotropy_rotation)));\n        }\n        _10267 = true;\n        _10268 = _6392;\n        _10270 = clamp(s.hair_shift, -1.0, 1.0);\n        _10271 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10272 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10273 = clamp(s.hair_wrap, 0.0, 1.0) * _6392;\n        _10246 = true;\n    }\n    return FaLayers(_10246, _10247, _10248, _10249, _10250, _10251, _10252, _10253, i.world_normal, _10255, _10256, _10257, _10258, _10259, _10260, _10261, _10262, _10263, _10264, _10265, _10266, _10267, _10268, _10269, _10270, _10271, _10272, _10273);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5955 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5958 = _5955.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5958 * _5958, exp2((-9.27999973297119140625) * ndv)) * _5958) + _5955.y)) + _5955.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5536 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5543 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5550 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5556 = dot(bx.xyz, d);\n    float _5560 = dot(by.xyz, d);\n    float _5564 = dot(bz.xyz, d);\n    float _5570;\n    if (_5556 > 9.9999999747524270787835121154785e-07)\n    {\n        _5570 = (1.0 - _5536) / _5556;\n    }\n    else\n    {\n        float _5584;\n        if (_5556 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5584 = ((-1.0) - _5536) / _5556;\n        }\n        else\n        {\n            _5584 = 1000000015047466219876688855040.0;\n        }\n        _5570 = _5584;\n    }\n    float tx = _5570;\n    float _5601;\n    if (_5560 > 9.9999999747524270787835121154785e-07)\n    {\n        _5601 = (1.0 - _5543) / _5560;\n    }\n    else\n    {\n        float _5614;\n        if (_5560 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5614 = ((-1.0) - _5543) / _5560;\n        }\n        else\n        {\n            _5614 = 1000000015047466219876688855040.0;\n        }\n        _5601 = _5614;\n    }\n    float ty = _5601;\n    float _5630;\n    if (_5564 > 9.9999999747524270787835121154785e-07)\n    {\n        _5630 = (1.0 - _5550) / _5564;\n    }\n    else\n    {\n        float _5643;\n        if (_5564 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5643 = ((-1.0) - _5550) / _5564;\n        }\n        else\n        {\n            _5643 = 1000000015047466219876688855040.0;\n        }\n        _5630 = _5643;\n    }\n    float _5655 = tx;\n    float _5658 = (_5655 > 0.0) ? _5655 : 1000000015047466219876688855040.0;\n    tx = _5658;\n    float _5659 = ty;\n    float _5662 = (_5659 > 0.0) ? _5659 : 1000000015047466219876688855040.0;\n    ty = _5662;\n    float _5672 = min(_5658, min(_5662, (_5630 > 0.0) ? _5630 : 1000000015047466219876688855040.0));\n    if (_5672 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5688 = (fa_world_pos + (d * _5672)) - posw.xyz;\n    vec3 _5693;\n    if (dot(_5688, _5688) > 1.0000000133514319600180897396058e-10)\n    {\n        _5693 = normalize(_5688);\n    }\n    else\n    {\n        _5693 = d;\n    }\n    return _5693;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5350 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5353 = _5350.x;\n    float _5355 = _5350.z;\n    vec2 e = vec2(_5353, _5355);\n    if (_5350.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5355)) * ((_5353 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5353)) * ((_5355 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5402;\n    if (lv == 0)\n    {\n        _5402 = 0.0;\n    }\n    else\n    {\n        _5402 = res + 2.0;\n    }\n    float _5412;\n    if (lv == 0)\n    {\n        _5412 = 0.0;\n    }\n    else\n    {\n        _5412 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5402, _5412)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5458;\n    if (res > 64.5)\n    {\n        _5458 = 5.0;\n    }\n    else\n    {\n        _5458 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5473 = clamp(rough, 0.0, 1.0) * (_5458 - 1.0);\n    int _5480 = int(min(floor(_5473), _5458 - 2.0));\n    float _5485 = _5473 - float(_5480);\n    vec3 param = d;\n    vec2 _5489 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5480;\n    vec2 param_4 = _5489;\n    vec3 _5499 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5485 < 0.00200000009499490261077880859375)\n    {\n        return _5499;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5480 + 1;\n    vec2 param_8 = _5489;\n    return mix(_5499, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5485));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5719 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5723 = _5719 > 0.0005000000237487256526947021484375;\n    bool _5729;\n    if (_5723)\n    {\n        _5729 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5729 = _5723;\n    }\n    if (_5729)\n    {\n        float _5735 = rough * rough;\n        float _5764 = 0.60000002384185791015625 * _5735;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5735)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5764, 0.0500000007450580596923828125 + _5764, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5735 * 0.60000002384185791015625)) * _5719;\n    }\n    vec4 _5829;\n    vec4 _5850;\n    vec4 _5864;\n    vec4 _5878;\n    vec4 _5892;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5719;\n        bool _5819;\n        if (_5723)\n        {\n            _5819 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5819 = _5723;\n        }\n        bool run = _5819;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5829 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5829 = fa_mesh_fs_params[47];\n            }\n            origin = _5829.xy;\n            res = _5829.z;\n            wgt = _5829.w;\n            run = _5829.w > 0.0;\n            if (t == 1)\n            {\n                _5850 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5850 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5864 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5864 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5878 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5878 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5892 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5892 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5850;\n                vec4 param_2 = _5864;\n                vec4 param_3 = _5878;\n                vec4 param_4 = _5892;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6511 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6511, _6511) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6511), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6539;\n            if (L.aniso >= 0.0)\n            {\n                _6539 = L.b;\n            }\n            else\n            {\n                _6539 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6539, v), _6539), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6570 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6570.x) + (vec3(L.f90) * _6570.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6640 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6640.x) + _6640.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6701 = clamp(s.metallic, 0.0, 1.0);\n    float _6705 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6716 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6716;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6701;\n    float param_5 = _6705;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6701));\n    FaLayers _6733 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6733;\n    vec3 param_8 = _6716;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6705;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7434 = fa_light_unshadowed(param, param_1);\n        float _7442 = dot(_7434.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7442 > bestPower)\n        {\n            bestPower = _7442;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7471 = fa_light(param_2, param_3);\n        float _7479;\n        if (dot(s.normal, _7471.direction) > 0.5)\n        {\n            _7479 = 1.0;\n        }\n        else\n        {\n            _7479 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7471.color) * _7479);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4647 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4650;\n            if (_4647 == 0)\n            {\n                _4650 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4658;\n                if (_4647 == 1)\n                {\n                    _4658 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4666;\n                    if (_4647 == 2)\n                    {\n                        _4666 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4674;\n                        if (_4647 == 3)\n                        {\n                            _4674 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4684 = bvec3(_4647 == 4);\n                            _4674 = vec3(_4684.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4684.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4684.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4666 = _4674;\n                    }\n                    _4658 = _4666;\n                }\n                _4650 = _4658;\n            }\n            paint = mix(_4650, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4706 = int(fa_shadows[25].x + 0.5);\n    float _4716 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4719 = _4706 > 0;\n    bool _4728;\n    if (_4719)\n    {\n        int param = _4706 - 1;\n        _4728 = _4716 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4728 = _4719;\n    }\n    if (_4728)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4732 = _4706 > 1;\n        bool _4739;\n        if (_4732)\n        {\n            _4739 = _4716 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4739 = _4732;\n        }\n        if (_4739)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4743 = _4706 > 2;\n        bool _4750;\n        if (_4743)\n        {\n            _4750 = _4716 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4750 = _4743;\n        }\n        if (_4750)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4754 = _4706 > 3;\n        bool _4761;\n        if (_4754)\n        {\n            _4761 = _4716 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4761 = _4754;\n        }\n        if (_4761)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7964 = ivec2(frag) & ivec2(3);\n    int _7967 = _7964.x;\n    int _7970 = _7964.y;\n    int _7971 = _7970 & 1;\n    int _7984 = _7970 >> 1;\n    return (float((4 * ((2 * ((_7967 & 1) ^ _7971)) + _7971)) + ((2 * ((_7967 >> 1) ^ _7984)) + _7984)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8007 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8007)\n    {\n        vec3 param = c;\n        vec3 _8012 = fa_linear_to_srgb(param);\n        c = _8012;\n    }\n    float _8017 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8022;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8032;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _8032 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _8032 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8032, 0.0);\n        _8022 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8022 = 0.5;\n    }\n    c = floor((c * _8017) + vec3(_8022)) / vec3(_8017);\n    if (_8007)\n    {\n        vec3 param_2 = c;\n        vec3 _8062 = fa_srgb_to_linear(param_2);\n        c = _8062;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10017 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10017 = -_10017;\n    }\n    vec2 param = fa_uv;\n    vec2 _9585 = fa_retro_uv(param);\n    bool _9592 = fa_mesh_fs_params[70].x > 0.0;\n    bool _9600;\n    if (_9592)\n    {\n        _9600 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _9600 = _9592;\n    }\n    vec4 _9601;\n    if (_9600)\n    {\n        _9601 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _9601 = fa_mesh_fs_params[0];\n    }\n    vec3 _9613 = normalize(_9601.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing);\n    Surface _9621 = fa_standard_surface(param_2);\n    vec3 _10048 = _9621.albedo;\n    float _10049 = _9621.alpha;\n    vec3 _10050 = _9621.normal;\n    float _10051 = _9621.metallic;\n    float _10052 = _9621.roughness;\n    float _10053 = _9621.occlusion;\n    vec3 _10054 = _9621.emission;\n    float _10055 = _9621.clearcoat;\n    float _10056 = _9621.clearcoat_roughness;\n    vec3 _10057 = _9621.sheen_color;\n    float _10058 = _9621.sheen_roughness;\n    float _10059 = _9621.anisotropy;\n    float _10060 = _9621.anisotropy_rotation;\n    float _10061 = _9621.specular;\n    float _10062 = _9621.ior;\n    vec3 _10063 = _9621.specular_color;\n    float _10064 = _9621.transmission;\n    float _10065 = _9621.thickness;\n    vec3 _10066 = _9621.attenuation_color;\n    float _10067 = _9621.attenuation_distance;\n    float _10068 = _9621.hair;\n    float _10069 = _9621.hair_shift;\n    float _10070 = _9621.hair_secondary_shift;\n    vec3 _10071 = _9621.hair_secondary_color;\n    float _10072 = _9621.hair_wrap;\n    vec2 _10073 = _9621.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing);\n    Surface param_4 = _9621;\n    surface(param_3, param_4);\n    _10048 = param_4.albedo;\n    _10049 = param_4.alpha;\n    _10050 = param_4.normal;\n    _10051 = param_4.metallic;\n    _10052 = param_4.roughness;\n    _10053 = param_4.occlusion;\n    _10054 = param_4.emission;\n    _10055 = param_4.clearcoat;\n    _10056 = param_4.clearcoat_roughness;\n    _10057 = param_4.sheen_color;\n    _10058 = param_4.sheen_roughness;\n    _10059 = param_4.anisotropy;\n    _10060 = param_4.anisotropy_rotation;\n    _10061 = param_4.specular;\n    _10062 = param_4.ior;\n    _10063 = param_4.specular_color;\n    _10064 = param_4.transmission;\n    _10065 = param_4.thickness;\n    _10066 = param_4.attenuation_color;\n    _10067 = param_4.attenuation_distance;\n    _10068 = param_4.hair;\n    _10069 = param_4.hair_shift;\n    _10070 = param_4.hair_secondary_shift;\n    _10071 = param_4.hair_secondary_color;\n    _10072 = param_4.hair_wrap;\n    _10073 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10017;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10048 = param_7;\n    _10050 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073);\n        vec3 param_10 = _10017;\n        fa_apply_weather(param_9, param_10);\n        _10048 = param_9.albedo;\n        _10049 = param_9.alpha;\n        _10050 = param_9.normal;\n        _10051 = param_9.metallic;\n        _10052 = param_9.roughness;\n        _10053 = param_9.occlusion;\n        _10054 = param_9.emission;\n        _10055 = param_9.clearcoat;\n        _10056 = param_9.clearcoat_roughness;\n        _10057 = param_9.sheen_color;\n        _10058 = param_9.sheen_roughness;\n        _10059 = param_9.anisotropy;\n        _10060 = param_9.anisotropy_rotation;\n        _10061 = param_9.specular;\n        _10062 = param_9.ior;\n        _10063 = param_9.specular_color;\n        _10064 = param_9.transmission;\n        _10065 = param_9.thickness;\n        _10066 = param_9.attenuation_color;\n        _10067 = param_9.attenuation_distance;\n        _10068 = param_9.hair;\n        _10069 = param_9.hair_shift;\n        _10070 = param_9.hair_secondary_shift;\n        _10071 = param_9.hair_secondary_color;\n        _10072 = param_9.hair_wrap;\n        _10073 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10048;\n    }\n    else\n    {\n        vec3 _9672 = _10050;\n        vec3 _9673 = normalize(_9672);\n        _10050 = _9673;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing);\n        Surface param_12 = Surface(_10048, _10049, _9673, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073);\n        vec3 _9684 = lighting(param_11, param_12);\n        result = _9684;\n    }\n    vec3 _9688 = result;\n    vec3 _9689 = _9688 + _10054;\n    result = _9689;\n    vec3 param_13 = _9689;\n    vec3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _9698 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9705;\n    if (!_9698)\n    {\n        _9705 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9705 = _9698;\n    }\n    if (_9705)\n    {\n        bool _9721;\n        if (_9592)\n        {\n            _9721 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _9721 = _9592;\n        }\n        vec4 _9722;\n        if (_9721)\n        {\n            _9722 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _9722 = fa_mesh_fs_params[0];\n        }\n        vec3 _9732 = fa_world_pos - _9722.xyz;\n        float _9738 = dot(_9732, fa_mesh_fs_params[9].xyz);\n        bool _9742 = fa_mesh_fs_params[9].w > 0.5;\n        float _9743;\n        if (_9742)\n        {\n            _9743 = _9738;\n        }\n        else\n        {\n            _9743 = length(_9732);\n        }\n        float _9755 = _9743 - fa_mesh_fs_params[8].x;\n        if (_9755 > 0.0)\n        {\n            float _9764 = fa_mesh_fs_params[7].w * _9755;\n            float tau = _9764 * _9764;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9780;\n                if (_9742)\n                {\n                    _9780 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9738);\n                }\n                else\n                {\n                    bool _9800;\n                    if (_9592)\n                    {\n                        _9800 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _9800 = _9592;\n                    }\n                    vec4 _9801;\n                    if (_9800)\n                    {\n                        _9801 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _9801 = fa_mesh_fs_params[0];\n                    }\n                    _9780 = _9801.y;\n                }\n                float _9820 = mix(_9780, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9743, 0.0, 1.0));\n                float _9824 = fa_world_pos.y - _9820;\n                float _9829 = _9820 - fa_mesh_fs_params[8].z;\n                float _9834 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9837 = _9829 <= 0.0;\n                bool _9838 = !_9837;\n                bool _9844;\n                if (_9838)\n                {\n                    _9844 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9844 = _9837;\n                }\n                float _9845;\n                if (_9844)\n                {\n                    _9845 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9845 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9829, 80.0));\n                }\n                bool _9872;\n                if (_9838)\n                {\n                    _9872 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9872 = _9837;\n                }\n                float _9873;\n                if (_9872)\n                {\n                    _9873 = fa_mesh_fs_params[8].y * _9829;\n                }\n                else\n                {\n                    _9873 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9829, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9898 = _9834 <= 0.0;\n                bool _9905;\n                if (!_9898)\n                {\n                    _9905 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9905 = _9898;\n                }\n                float _9906;\n                if (_9905)\n                {\n                    _9906 = fa_mesh_fs_params[8].y * _9834;\n                }\n                else\n                {\n                    _9906 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9834, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9933;\n                if (abs(_9824) < 0.001000000047497451305389404296875)\n                {\n                    _9933 = _9845;\n                }\n                else\n                {\n                    _9933 = (_9906 - _9873) / _9824;\n                }\n                tau += (_9755 * max(_9933, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9743 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_15 = result;\n        vec3 _10003 = fa_retro_depth(param_15);\n        result = _10003;\n    }\n    fa_frag_color = vec4(result, _10049);\n}\n\n",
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
            "inst_name": "_683",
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
            "inst_name": "_2363",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
            "inst_name": "_683",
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
            "inst_name": "_2363",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_683",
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
            "inst_name": "_2363",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
            "inst_name": "_683",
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
            "inst_name": "_2363",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
