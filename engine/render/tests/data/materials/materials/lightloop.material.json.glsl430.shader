{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6221[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8113;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8113 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8113 = uv;\n    }\n    return _8113;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1693 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1700;\n    if (!_1693)\n    {\n        _1700 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1700 = _1693;\n    }\n    bool _1708;\n    if (!_1700)\n    {\n        _1708 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1708 = _1700;\n    }\n    bool _1715;\n    if (!_1708)\n    {\n        _1715 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1715 = _1708;\n    }\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    if (_1722)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1732 = vec4(world_pos, 1.0);\n    float _1738 = dot(fa_mesh_fs_params[16], _1732);\n    if (!(_1738 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1760 = vec2(dot(fa_mesh_fs_params[14], _1732), dot(fa_mesh_fs_params[15], _1732)) / vec2(_1738);\n    int _1764 = int(fa_mesh_fs_params[18].x);\n    int _1768 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1768) + clamp(int(floor(((_1760.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1768 - 1)) * _1764)) + clamp(int(floor(((_1760.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1764 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1844 = fa_cluster_texel(param);\n    return ivec2(int(_1844.x), int(_1844.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7252 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7255 = fwidth(_7252);\n    bool _7258 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7265;\n    if (!_7258)\n    {\n        _7265 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7265 = _7258;\n    }\n    if (_7265)\n    {\n        fa_rt_slope = min(1.5 * _7255, 0.100000001490116119384765625 * _7252);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7280 = fa_cluster_lookup(param);\n    fa_cl_slot = _7280.x;\n    fa_cl_local = _7280.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7691;\n    if (info.x < 0.0)\n    {\n        _7691 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7691 = info.x;\n    }\n    int _7702 = int(_7691);\n    int param = _7702 + (level >> 1);\n    vec4 _7709 = fa_vt_texel(param);\n    vec2 _7714;\n    if ((level & 1) == 0)\n    {\n        _7714 = _7709.xy;\n    }\n    else\n    {\n        _7714 = _7709.zw;\n    }\n    vec2 _7732 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7735 = fract(uv);\n    vec2 _7749 = min(floor((_7735 * _7732) * vec2(0.0078125)), ceil(_7732 * vec2(0.0078125)) - vec2(1.0));\n    int _7765 = (int(_7714.x) + (int(_7749.y) * int(_7714.y))) + int(_7749.x);\n    int param_1 = (_7702 + 8) + (_7765 >> 2);\n    vec4 _7773 = fa_vt_texel(param_1);\n    int _7776 = _7765 & 3;\n    float _7780;\n    if (_7776 == 0)\n    {\n        _7780 = _7773.x;\n    }\n    else\n    {\n        float _7788;\n        if (_7776 == 1)\n        {\n            _7788 = _7773.y;\n        }\n        else\n        {\n            float _7796;\n            if (_7776 == 2)\n            {\n                _7796 = _7773.z;\n            }\n            else\n            {\n                _7796 = _7773.w;\n            }\n            _7788 = _7796;\n        }\n        _7780 = _7788;\n    }\n    float _7810 = max(_7780 - 1.0, 0.0);\n    float _7815 = floor(_7810 * 0.000244140625);\n    float _7820 = _7810 - (_7815 * 4096.0);\n    float _7824 = floor(_7820 * 0.015625);\n    vec2 _7840 = max(floor(info.yz * exp2(-_7815)), vec2(1.0));\n    return vec4((((vec2(_7820 - (_7824 * 64.0), _7824) * 136.0) + vec2(4.0)) + clamp((_7735 * _7840) - (min(floor(_7749 * exp2(float(level) - _7815)), ceil(_7840 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7840 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7893 = dx * info.yz;\n    vec2 _7898 = dy * info.yz;\n    float _7902 = dot(_7893, _7893);\n    float _7906 = dot(_7898, _7898);\n    float _7927 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7936 = clamp((0.5 * log2(max(max(min(_7902, _7906), max(_7902, _7906) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7927);\n    float _7939 = floor(_7936);\n    weight = _7936 - _7939;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7939);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7939 + 1.0, _7927));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7966 = dx * tap.zw;\n    vec2 _7971 = dy * tap.zw;\n    float _7979 = max(length(_7966), length(_7971)) * side;\n    float _7983;\n    if (_7979 > 4.0)\n    {\n        _7983 = 4.0 / _7979;\n    }\n    else\n    {\n        _7983 = 1.0;\n    }\n    return vec4(_7966 * _7983, _7971 * _7983);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8025 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8031 = min(_8025, vec2(128.0) - _8025);\n    vec3 _8044 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8052 = bvec3(min(_8031.x, _8031.y) < 2.0);\n    return vec4(vec3(_8052.x ? vec3(0.0).x : _8044.x, _8052.y ? vec3(0.0).y : _8044.y, _8052.z ? vec3(0.0).z : _8044.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8097 = fa_linear_to_srgb(param);\n        c = _8097;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8105 = fa_srgb_to_linear(param_1);\n            c = _8105;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _560;\n    if (i.front_facing)\n    {\n        _560 = i.world_normal;\n    }\n    else\n    {\n        _560 = -i.world_normal;\n    }\n    vec3 _584 = normalize(i.world_tangent.xyz - (_560 * dot(_560, i.world_tangent.xyz)));\n    vec3 _612 = normalize(((_584 * m.x) + ((cross(_560, _584) * i.world_tangent.w) * m.y)) + (_560 * m.z));\n    vec3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8242 = dFdx(i.uv);\n    vec2 _8246 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8242;\n        vec2 param_3 = _8246;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8242;\n        vec2 param_9 = _8246;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8286 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8242;\n        vec2 param_13 = _8246;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8297 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8286.xy, _8286.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8297.xy, _8297.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8356 = fa_tex_fix(param_21, param_22);\n    vec4 _12960 = base_t;\n    _12960.x = _8356.x;\n    _12960.y = _8356.y;\n    _12960.z = _8356.z;\n    base_t = _12960;\n    vec4 _8370 = (_12960 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12651 = i.world_normal;\n    vec2 _12674 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8390 = dFdx(i.uv);\n        vec2 _8394 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8390;\n            vec2 param_26 = _8394;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8390;\n            vec2 param_32 = _8394;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8433 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8390;\n            vec2 param_36 = _8394;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8444 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8433.xy, _8433.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8444.xy, _8444.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8503 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8503 * 2.0) - vec3(1.0);\n        bool _8510 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8517;\n        if (_8510)\n        {\n            _8517 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8517 = _8510;\n        }\n        if (_8517)\n        {\n            _12674 = m.xy;\n        }\n        else\n        {\n            vec3 _8526 = m;\n            vec2 _8528 = _8526.xy * fa_mesh_fs_params[6].x;\n            vec3 _12969 = _8526;\n            _12969.x = _8528.x;\n            _12969.y = _8528.y;\n            m = _12969;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12969;\n            _12651 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8542 = dFdx(i.uv);\n    vec2 _8546 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8542;\n        vec2 param_51 = _8546;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8542;\n        vec2 param_57 = _8546;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8585 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8542;\n        vec2 param_61 = _8546;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8596 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8585.xy, _8585.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8596.xy, _8596.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8654 = fa_tex_fix(param_69, param_70);\n    vec4 _12973 = mrt;\n    _12973.x = _8654.x;\n    _12973.y = _8654.y;\n    _12973.z = _8654.z;\n    mrt = _12973;\n    vec2 _8678 = dFdx(i.uv);\n    vec2 _8682 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8678;\n        vec2 param_74 = _8682;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8678;\n        vec2 param_80 = _8682;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8721 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8678;\n        vec2 param_84 = _8682;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8732 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8721.xy, _8721.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8732.xy, _8732.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8791 = fa_tex_fix(param_92, param_93);\n    vec2 _8803 = dFdx(i.uv);\n    vec2 _8807 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8803;\n        vec2 param_97 = _8807;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8803;\n        vec2 param_103 = _8807;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8846 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8803;\n        vec2 param_107 = _8807;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8857 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8846.xy, _8846.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8857.xy, _8857.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8927 = fa_tex_fix(param_115, param_116);\n    float _12656 = fa_mesh_fs_params[20].x;\n    float _12657 = fa_mesh_fs_params[20].y;\n    float _12660 = fa_mesh_fs_params[20].z;\n    float _12659 = fa_mesh_fs_params[21].w;\n    float _12662 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12656 *= _8791.y;\n            _12657 *= _8791.z;\n            _12659 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12660 *= mrt.x;\n            _12662 *= mrt.w;\n        }\n    }\n    return Surface(_8370.xyz, _8370.w, _12651, clamp(fa_mesh_fs_params[5].x * _8654.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8654.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8791.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8927), _12656, _12657, fa_mesh_fs_params[21].xyz, _12659, _12660, fa_mesh_fs_params[20].w, _12662, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12674);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _11014 = fa_light_texel(param);\n    vec2 _11019;\n    if ((level & 1) == 0)\n    {\n        _11019 = _11014.xy;\n    }\n    else\n    {\n        _11019 = _11014.zw;\n    }\n    vec2 _11037 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _11051 = min(floor((uv * _11037) * vec2(0.0078125)), ceil(_11037 * vec2(0.0078125)) - vec2(1.0));\n    int _11067 = (int(_11019.x) + (int(_11051.y) * int(_11019.y))) + int(_11051.x);\n    int param_1 = (base_levels + 8) + (_11067 >> 2);\n    vec4 _11075 = fa_light_texel(param_1);\n    int _11078 = _11067 & 3;\n    float _11082;\n    if (_11078 == 0)\n    {\n        _11082 = _11075.x;\n    }\n    else\n    {\n        float _11090;\n        if (_11078 == 1)\n        {\n            _11090 = _11075.y;\n        }\n        else\n        {\n            float _11098;\n            if (_11078 == 2)\n            {\n                _11098 = _11075.z;\n            }\n            else\n            {\n                _11098 = _11075.w;\n            }\n            _11090 = _11098;\n        }\n        _11082 = _11090;\n    }\n    float _11112 = max(_11082 - 1.0, 0.0);\n    float _11116 = floor(_11112 * 0.000244140625);\n    float _11121 = _11112 - (_11116 * 4096.0);\n    float _11125 = floor(_11121 * 0.015625);\n    vec2 _11141 = max(floor(g0.yz * exp2(-_11116)), vec2(1.0));\n    return vec4(((vec2(_11121 - (_11125 * 64.0), _11125) * 136.0) + vec2(4.0)) + clamp((uv * _11141) - (min(floor(_11051 * exp2(float(level) - _11116)), ceil(_11141 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _11141);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _11188 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _11188 - 1;\n    vec4 _11193 = fa_light_texel(param);\n    int param_1 = _11188;\n    vec4 _11198 = fa_light_texel(param_1);\n    int param_2 = _11188 + 1;\n    vec4 _11203 = fa_light_texel(param_2);\n    int param_3 = _11188 + 2;\n    vec4 _11208 = fa_light_texel(param_3);\n    int param_4 = _11188 + 3;\n    vec4 _11213 = fa_light_texel(param_4);\n    int param_5 = _11188 + 4;\n    vec4 _11218 = fa_light_texel(param_5);\n    vec4 _11224 = vec4(world, 1.0);\n    float _11231 = dot(_11198, _11224);\n    vec3 _11238 = dFdx(world);\n    vec3 _11241 = dFdy(world);\n    vec2 _11246 = _11213.xy;\n    vec2 _11249 = (vec3(dot(_11193, _11224), _11231, dot(_11203, _11224)).xz * _11246) + vec2(0.5);\n    bool _11253 = any(lessThan(_11249, vec2(0.0)));\n    bool _11260;\n    if (!_11253)\n    {\n        _11260 = any(greaterThan(_11249, vec2(1.0)));\n    }\n    else\n    {\n        _11260 = _11253;\n    }\n    if (_11260)\n    {\n        return;\n    }\n    vec3 _11266 = _11193.xyz;\n    vec3 _11270 = _11203.xyz;\n    vec2 _11278 = _11208.yz;\n    vec2 _11279 = (vec2(dot(_11266, _11238), dot(_11270, _11238)) * _11246) * _11278;\n    vec2 _11295 = (vec2(dot(_11266, _11241), dot(_11270, _11241)) * _11246) * _11278;\n    float _11299 = dot(_11279, _11279);\n    float _11303 = dot(_11295, _11295);\n    vec4 param_6 = _11208;\n    int param_7 = int(_11208.x + 0.5);\n    vec2 param_8 = _11249;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_11299, _11303), max(_11299, _11303) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11213.z - 1.0));\n    vec4 _11336 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _11341 = _11336.xy - vec2(0.5);\n    vec2 _11344 = floor(_11341);\n    ivec2 _11345 = ivec2(_11344);\n    vec2 _11356 = _11341 - _11344;\n    vec4 _11363 = texelFetch(fa_emissive_tex_fa_smp, _11345, 0);\n    vec4 _11371 = texelFetch(fa_emissive_tex_fa_smp, _11345 + ivec2(1, 0), 0);\n    vec4 _11379 = texelFetch(fa_emissive_tex_fa_smp, _11345 + ivec2(0, 1), 0);\n    vec4 _11387 = texelFetch(fa_emissive_tex_fa_smp, _11345 + ivec2(1), 0);\n    ivec2 _11394 = _11345 + ivec2(int(_11208.w + 0.5), 0);\n    vec4 _11396 = texelFetch(fa_emissive_tex_fa_smp, _11394, 0);\n    vec4 _11406 = texelFetch(fa_emissive_tex_fa_smp, _11394 + ivec2(1, 0), 0);\n    vec4 _11416 = texelFetch(fa_emissive_tex_fa_smp, _11394 + ivec2(0, 1), 0);\n    vec4 _11426 = texelFetch(fa_emissive_tex_fa_smp, _11394 + ivec2(1), 0);\n    float _11437 = ((_11363.w * 65280.0) + (_11396.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11446 = ((_11371.w * 65280.0) + (_11406.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11455 = ((_11379.w * 65280.0) + (_11416.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11464 = ((_11387.w * 65280.0) + (_11426.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11471 = _11356.x;\n    float _11479 = _11356.y;\n    float _11482 = _11218.y;\n    float _11497 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_11231 - (_11218.x + (mix(mix(_11437, _11446, _11471), mix(_11455, _11464, _11471), _11479) * _11482))) * _11218.z);\n    if (_11497 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11508 = vec4(_11471);\n    vec4 _11518 = vec4(_11479);\n    vec4 _11519 = mix(mix(_11363, _11371, _11508), mix(_11379, _11387, _11508), _11518);\n    vec4 _11536 = mix(mix(_11396, _11406, _11508), mix(_11416, _11426, _11508), _11518);\n    vec2 _11546 = vec2(1.0) / max(_11246 * _11336.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11584 = (_11536.xy * 2.0) - vec2(1.0);\n    vec3 _11604 = (normalize(vec3(-((mix(_11446 - _11437, _11464 - _11455, _11479) * _11482) / _11546.x), 1.0, -((mix(_11455 - _11437, _11464 - _11446, _11471) * _11482) / _11546.y))) * sqrt(max(1.0 - dot(_11584, _11584), 0.0))) + vec3(_11584.x, 0.0, _11584.y);\n    vec3 _11629;\n    if (_11213.w > 0.5)\n    {\n        vec3 param_10 = _11519.xyz;\n        float param_11 = 1.0;\n        vec3 _11636 = fa_tex_fix(param_10, param_11);\n        _11629 = _11636;\n    }\n    else\n    {\n        _11629 = _11519.xyz;\n    }\n    vec3 _11642 = vec3(_11497);\n    s.albedo = mix(s.albedo, _11629, _11642);\n    s.normal = normalize(mix(s.normal, normalize(((_11266 * _11604.x) + (_11198.xyz * _11604.y)) + (_11270 * _11604.z)), _11642));\n    s.roughness = mix(s.roughness, _11536.z, _11497);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1924 = rect.zw - rect.xy;\n    vec2 _1928 = _1924 * atlas;\n    vec2 _1932 = ddx * _1928;\n    vec2 _1936 = ddy * _1928;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1924), clamp(0.5 * log2(max(max(dot(_1932, _1932), dot(_1936, _1936)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1969 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1976;\n    if (!_1969)\n    {\n        _1976 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1976 = _1969;\n    }\n    if (_1976)\n    {\n        return;\n    }\n    vec3 _1982 = dFdx(world_pos);\n    vec3 _1985 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1989 = fa_cluster_texel(param);\n    int _1993 = int(_1989.w);\n    if (_1993 < 1)\n    {\n        return;\n    }\n    int _2003 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2003;\n    vec4 _2007 = fa_light_texel(param_1);\n    vec2 _2010 = _2007.yz;\n    int _2014 = int(_2007.w);\n    int param_2 = _2003 + 1;\n    vec4 _2019 = fa_light_texel(param_2);\n    float _2020 = _2019.x;\n    int _2026 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2030 = int(_1989.z);\n    vec3 _2295;\n    for (int k = 0; k < _1993; k++)\n    {\n        int _2043 = _2030 + k;\n        int param_3 = _2014 + (_2043 >> 2);\n        int _2060 = (_2003 + 2) + (int(fa_light_texel(param_3)[_2043 & 3]) * 7);\n        int param_4 = _2060 + 6;\n        vec4 _2065 = fa_light_texel(param_4);\n        if (((int(_2065.w + 0.5) >> _2026) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2060;\n        vec4 _2080 = fa_light_texel(param_5);\n        int param_6 = _2060 + 1;\n        vec4 _2085 = fa_light_texel(param_6);\n        int param_7 = _2060 + 2;\n        vec4 _2090 = fa_light_texel(param_7);\n        vec3 _2093 = _2080.xyz;\n        float _2098 = dot(_2093, world_pos) + _2080.w;\n        vec3 _2100 = _2085.xyz;\n        float _2105 = dot(_2100, world_pos) + _2085.w;\n        vec3 _2107 = _2090.xyz;\n        float _2112 = dot(_2107, world_pos) + _2090.w;\n        bool _2117 = abs(_2098) > 0.5;\n        bool _2125;\n        if (!_2117)\n        {\n            _2125 = abs(_2105) > 0.5;\n        }\n        else\n        {\n            _2125 = _2117;\n        }\n        bool _2133;\n        if (!_2125)\n        {\n            _2133 = abs(_2112) > 0.5;\n        }\n        else\n        {\n            _2133 = _2125;\n        }\n        if (_2133)\n        {\n            continue;\n        }\n        float _2148 = clamp(dot(geo_normal, normalize(_2107)) * _2065.z, 0.0, 1.0);\n        if (_2148 <= 0.0)\n        {\n            continue;\n        }\n        float _2168 = (clamp((0.5 - abs(_2112)) * 10.0, 0.0, 1.0) * _2148) * _2065.x;\n        vec2 _2176 = vec2(_2098 + 0.5, 0.5 - _2105);\n        vec2 _2186 = vec2(dot(_2093, _1982), dot(_2100, _1982));\n        vec2 _2196 = vec2(dot(_2093, _1985), dot(_2100, _1985));\n        int param_8 = _2060 + 5;\n        vec4 _2201 = fa_light_texel(param_8);\n        int param_9 = _2060 + 3;\n        vec4 _2206 = fa_light_texel(param_9);\n        int param_10 = _2060 + 4;\n        vec4 _2211 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2201.xyz;\n        bool _2221 = _2206.z > _2206.x;\n        if (_2221)\n        {\n            vec4 param_11 = _2206;\n            vec2 param_12 = _2176;\n            vec2 param_13 = _2010;\n            vec2 param_14 = _2186;\n            vec2 param_15 = _2196;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2020 > 0.5) && (_2020 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2247 = fa_dc_to_linear(param_16);\n                vec4 _12752 = tx;\n                _12752.x = _2247.x;\n                _12752.y = _2247.y;\n                _12752.z = _2247.z;\n                tx = _12752;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2168 * tex_a) * _2201.w, 0.0, 1.0)));\n        if (_2211.z > _2211.x)\n        {\n            vec4 param_17 = _2211;\n            vec2 param_18 = _2176;\n            vec2 param_19 = _2010;\n            vec2 param_20 = _2186;\n            vec2 param_21 = _2196;\n            vec4 _2291 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2020 > 1.5)\n            {\n                vec3 param_22 = _2291.xyz;\n                vec3 _2301 = fa_dc_to_srgb(param_22);\n                _2295 = _2301;\n            }\n            else\n            {\n                _2295 = _2291.xyz;\n            }\n            vec3 _2310 = (_2295 * 2.0) - vec3(1.0);\n            vec2 _2315 = _2310.xy * _2065.y;\n            vec3 _2337 = (normalize(_2093) * _2315.x) + (normalize(_2100) * _2315.y);\n            vec3 _2340 = normalize(normal);\n            normal = normalize(mix(_2340, normalize((_2340 * max(_2310.z, 0.0500000007450580596923828125)) + (_2337 - (_2340 * dot(_2340, _2337)))), vec3(clamp(_2168 * (_2221 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9258 = ix < org.x;\n    bool _9267;\n    if (!_9258)\n    {\n        _9267 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9267 = _9258;\n    }\n    bool _9275;\n    if (!_9267)\n    {\n        _9275 = iz < org.y;\n    }\n    else\n    {\n        _9275 = _9267;\n    }\n    bool _9284;\n    if (!_9275)\n    {\n        _9284 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9284 = _9275;\n    }\n    if (_9284)\n    {\n        return 0.0;\n    }\n    int _9294 = ((ix & 31) * 32) + (iz & 31);\n    int _9299 = base + (_9294 >> 2);\n    vec4 _9310 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9299 & 1023, _9299 >> 10), 0);\n    int _9313 = _9294 & 3;\n    float _9317;\n    if (_9313 == 0)\n    {\n        _9317 = _9310.x;\n    }\n    else\n    {\n        float _9325;\n        if (_9313 == 1)\n        {\n            _9325 = _9310.y;\n        }\n        else\n        {\n            float _9333;\n            if (_9313 == 2)\n            {\n                _9333 = _9310.z;\n            }\n            else\n            {\n                _9333 = _9310.w;\n            }\n            _9325 = _9333;\n        }\n        _9317 = _9325;\n    }\n    return float(y < (_9317 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9363 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9368 = _9363.xz - vec2(0.5);\n    vec2 _9371 = floor(_9368);\n    vec2 _9375 = _9368 - _9371;\n    int _9379 = int(_9371.x);\n    int _9383 = int(_9371.y);\n    int _9387 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9395 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9379;\n    int param_1 = _9383;\n    float _9403 = _9363.y;\n    float param_2 = _9403;\n    int param_3 = _9387;\n    ivec2 param_4 = _9395;\n    int _9411 = _9379 + 1;\n    int param_5 = _9411;\n    int param_6 = _9383;\n    float param_7 = _9403;\n    int param_8 = _9387;\n    ivec2 param_9 = _9395;\n    int _9425 = _9383 + 1;\n    int param_10 = _9379;\n    int param_11 = _9425;\n    float param_12 = _9403;\n    int param_13 = _9387;\n    ivec2 param_14 = _9395;\n    int param_15 = _9411;\n    int param_16 = _9425;\n    float param_17 = _9403;\n    int param_18 = _9387;\n    ivec2 param_19 = _9395;\n    float _9455 = _9375.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9455), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9455), _9375.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9045 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9055 = _9045 + vec3(dot(_9045, _9045.yzx + vec3(33.3300018310546875)));\n    return fract((_9055.x + _9055.y) * _9055.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9069 = floor(p);\n    vec2 _9072 = fract(p);\n    vec2 _9080 = (_9072 * _9072) * (vec2(3.0) - (_9072 * 2.0));\n    vec2 _9085 = mod(_9069, vec2(period));\n    vec2 _9092 = mod(_9069 + vec2(1.0), vec2(period));\n    vec2 param = _9085;\n    vec2 param_1 = vec2(_9092.x, _9085.y);\n    float _9104 = _9080.x;\n    vec2 param_2 = vec2(_9085.x, _9092.y);\n    vec2 param_3 = _9092;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9104), mix(fa_hash21(param_2), fa_hash21(param_3), _9104), _9080.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9147 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9147 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9155 = xz * 3.0;\n    vec2 _9161 = mod(floor(_9155), vec2(3840.0));\n    vec2 param = _9161 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9179 = fract(_9155) - vec2(0.5);\n    vec2 param_1 = _9161 + vec2(3.0);\n    vec2 param_2 = _9161 + vec2(29.0);\n    vec2 _9197 = _9179 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9161 + vec2(17.0);\n    float _9209 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9212 = length(_9197);\n    float _9217 = _9212 - (_9209 * 0.3499999940395355224609375);\n    return (_9197 / vec2(max(_9212, 9.9999997473787516355514526367188e-05))) * ((sin(_9217 * 70.0) * (((1.0 - _9209) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9217)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9179.x), abs(_9179.y))))) * _9147);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9471 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9471;\n    float _9475 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9475;\n    float _9479 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9479;\n    if (((_9471 <= 0.0) && (_9475 <= 0.0)) && (_9479 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9497 = 1.0 - fa_shelter(param);\n    float _9499 = wet;\n    float _9500 = _9499 * _9497;\n    wet = _9500;\n    float _9502 = snow;\n    float _9503 = _9502 * _9497;\n    snow = _9503;\n    float _9505 = pud;\n    float _9506 = _9505 * _9497;\n    pud = _9506;\n    if (((_9500 <= 0.0) && (_9503 <= 0.0)) && (_9506 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9521 = s.normal;\n    float _9525 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9521).y);\n    float _9528 = s.metallic;\n    float _9530 = 1.0 - clamp(_9528, 0.0, 1.0);\n    float _9534 = 1.0 - _9525;\n    float _9535 = wet * _9534;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9535) * _9530));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9535);\n    float _9558 = (0.300000011920928955078125 * _9535) * _9530;\n    if (_9558 > s.clearcoat)\n    {\n        s.clearcoat = _9558;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9571;\n    if (pud > 0.0)\n    {\n        _9571 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9571 = 0.0;\n    }\n    if (_9571 > 0.0)\n    {\n        vec2 _9589 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9589 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9589 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9623 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9571) * _9534;\n        if (_9623 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9623));\n            float _9638 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9638 > 0.0)\n            {\n                vec2 param_5 = _9589;\n                float param_6 = _9638;\n                float param_7 = fa_footprint;\n                vec2 _9650 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9650.x, 0.0, _9650.y) * _9623);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9623));\n            s.metallic *= (1.0 - _9623);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9623);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9623);\n            s.clearcoat = max(s.clearcoat, _9623);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9525 * 0.949999988079071044921875));\n    s.metallic *= _9534;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9525);\n    s.clearcoat *= _9534;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9739 = float(3 << rootLevel);\n    float span = _9739;\n    vec3 _9745 = floor(rel / vec3(_9739));\n    bool _9748 = any(lessThan(_9745, vec3(0.0)));\n    bool _9756;\n    if (!_9748)\n    {\n        _9756 = any(greaterThanEqual(_9745, dims));\n    }\n    else\n    {\n        _9756 = _9748;\n    }\n    if (_9756)\n    {\n        return 0;\n    }\n    int _9776 = int((_9745.x + (dims.x * (_9745.y + (dims.y * _9745.z)))) + 0.5);\n    int param = base + (_9776 / 4);\n    int code = int(fa_light_texel(param)[_9776 & 3]);\n    vec3 org = _9745 * span;\n    int _9794 = rootLevel + 2;\n    for (int k = 0; (k < _9794) && (code > 0); k++)\n    {\n        float _9807 = span;\n        float _9808 = _9807 * 0.5;\n        span = _9808;\n        vec3 _9810 = org;\n        vec3 _9815 = step(_9810 + vec3(_9808), rel);\n        org = _9810 + (_9815 * _9808);\n        int _9833 = int(((_9815.x + (2.0 * _9815.y)) + (4.0 * _9815.z)) + 0.5);\n        int param_1 = (base + code) + (_9833 / 4);\n        code = int(fa_light_texel(param_1)[_9833 & 3]);\n    }\n    int _9850;\n    if (code < 0)\n    {\n        _9850 = -code;\n    }\n    else\n    {\n        _9850 = 0;\n    }\n    return _9850;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5505 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5508 = _5505.x;\n    float _5510 = _5505.z;\n    vec2 e = vec2(_5508, _5510);\n    if (_5505.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5510)) * ((_5508 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5508)) * ((_5510 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9865 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9873 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9881 = fa_light_texel(param_2);\n    float _9885 = max(_9865.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9893 = (fa_world_pos - _9865.xyz) / vec3(_9885);\n    int _9900 = region + int(_9881.x + 0.5);\n    int param_3 = _9900;\n    vec3 param_4 = _9893;\n    vec3 param_5 = _9873.xyz;\n    int param_6 = int(_9873.w + 0.5);\n    int _9914 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9914 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9928 = _9893 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9932 = _9900 + _9914;\n    int param_7 = _9932;\n    vec4 _9934 = fa_light_texel(param_7);\n    bool _9938 = _9934.x < 0.0;\n    int _9941;\n    if (_9938)\n    {\n        _9941 = min(int(_9934.y + 0.5), 8);\n    }\n    else\n    {\n        _9941 = 1;\n    }\n    float _9957 = 0.3257350027561187744140625 * n.y;\n    float _9961 = 0.3257350027561187744140625 * n.z;\n    float _9965 = 0.3257350027561187744140625 * n.x;\n    float _9973 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9980 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9990 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9997 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10011 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10021 = 8 + int(_9881.w);\n    int _10033;\n    float _10190;\n    float _10203;\n    float _10217;\n    for (int i = 0; i < _9941; i++)\n    {\n        if (_9938)\n        {\n            int param_8 = (_9932 + 1) + (i / 4);\n            _10033 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10033 = _9914;\n        }\n        vec4 brick = _9934;\n        if (_9938)\n        {\n            int param_9 = _9900 + _10033;\n            brick = fa_light_texel(param_9);\n        }\n        int _10066 = int(brick.x + 0.5);\n        int _10069 = _10066 & 15;\n        float _10073 = float(1 << _10069);\n        bool _10076 = !_9938;\n        bool _10082;\n        if (_10076)\n        {\n            _10082 = (_10066 & 16) != 0;\n        }\n        else\n        {\n            _10082 = _10076;\n        }\n        bool _10086 = (_10066 & 32) != 0;\n        vec3 spot = _9893;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9938)\n        {\n            vec3 _10095 = spot;\n            vec3 _10104 = clamp(_10095, brick.yzw, brick.yzw + vec3(3.0 * _10073));\n            float _10111 = 1.0 - (length(_10095 - _10104) / _10073);\n            within = _10111;\n            spot = _10104;\n            if (!(_10111 > 0.0))\n            {\n                continue;\n            }\n            float _10121 = 1.0 - within;\n            pull = within / max(_10121 * _10121, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9885 * _10073;\n            info.x = float(_10069);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10148 = (spot - brick.yzw) / vec3(_10073);\n        vec3 _10151 = floor(_10148);\n        vec3 _10153 = clamp(_10151, vec3(0.0), vec3(2.0));\n        vec3 _10158 = clamp(_10148 - _10153, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10021; k++)\n        {\n            float _10176 = float(k & 1);\n            float _10180 = float((k >> 1) & 1);\n            float _10184 = float((k >> 2) & 1);\n            if (_10176 > 0.5)\n            {\n                _10190 = _10158.x;\n            }\n            else\n            {\n                _10190 = 1.0 - _10158.x;\n            }\n            if (_10180 > 0.5)\n            {\n                _10203 = _10158.y;\n            }\n            else\n            {\n                _10203 = 1.0 - _10158.y;\n            }\n            if (_10184 > 0.5)\n            {\n                _10217 = _10158.z;\n            }\n            else\n            {\n                _10217 = 1.0 - _10158.z;\n            }\n            float w = (_10190 * _10203) * _10217;\n            vec3 _10231 = _10153 + vec3(_10176, _10180, _10184);\n            int _10244 = int(((_10231.x + (4.0 * _10231.y)) + (16.0 * _10231.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9900 + _10033) + 1) + (_10244 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10264 = int(blocks[_10244 & 3]);\n            if (_10264 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10264 < 0))\n            {\n                continue;\n            }\n            vec2 _10292 = vec2(float(_10264 % 102) * 10.0, 1024.0 + (float(_10264 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10086)\n            {\n                vec2 param_11 = _10292 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10318 = ((_9928 - (brick.yzw + (_10231 * _10073))) * _9885) - moved;\n            float _10321 = length(_10318);\n            if (_10321 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10330 = _10318 / vec3(_10321);\n                float _10337 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10330, n)) * 0.5);\n                w *= (_10337 * _10337);\n                if (!_10082)\n                {\n                    vec3 param_12 = _10330;\n                    vec2 param_13 = (_10292 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10358 = fa_gi_fetch(param_13);\n                    float _10365 = min(_10321 / _9881.y, 1.0);\n                    float _10368 = _10358.x;\n                    if (_10365 > _10368)\n                    {\n                        float _10381 = max(_10358.y - (_10368 * _10368), 0.0);\n                        float _10386 = _10365 - _10368;\n                        float _10395 = _10381 / max(_10381 + (_10386 * _10386), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10395 * _10395) * _10395);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10292 + vec2(0.5, 10.5);\n            vec4 _10416 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10292 + vec2(1.5, 10.5);\n            vec4 _10422 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10292 + vec2(2.5, 10.5);\n            vec4 _10428 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10292 + vec2(3.5, 10.5);\n            vec4 _10434 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10292 + vec2(4.5, 10.5);\n            vec4 _10440 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10292 + vec2(5.5, 10.5);\n            vec4 _10446 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10292 + vec2(6.5, 10.5);\n            here += ((((((((((_10416.xyz * 0.2820948064327239990234375) + (vec3(_10416.w, _10422.xy) * _9957)) + (vec3(_10422.zw, _10428.x) * _9961)) + (_10428.yzw * _9965)) + (_10434.xyz * _9973)) + (vec3(_10434.w, _10440.xy) * _9980)) + (vec3(_10440.zw, _10446.x) * _9990)) + (_10446.yzw * _9997)) + (fa_gi_fetch(param_20).xyz * _10011)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10538 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10538 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10538 / total));\n        weights += _10538;\n        if (_10076 || (_10538 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10151, vec3(1.0)), 2.0);\n        }\n        if (_9938 && (_10538 > strongest))\n        {\n            strongest = _10538;\n            spacing = _9885 * _10073;\n            info.x = float(_10069);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9881.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10612 = !moving;\n    bool _10619;\n    if (_10612)\n    {\n        _10619 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10619 = _10612;\n    }\n    if (_10619)\n    {\n        return;\n    }\n    vec4 _10624 = slot;\n    float _10626 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10624;\n    spacing = _10626;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10635 = left * layer.w;\n    bool _10638 = !(left > 0.001000000047497451305389404296875);\n    bool _10645;\n    if (!_10638)\n    {\n        _10645 = !(_10635 > 0.0);\n    }\n    else\n    {\n        _10645 = _10638;\n    }\n    if (_10645)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10635);\n    left -= _10635;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10663 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10668 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10668) && (i < 8); i++)\n    {\n        int param = _10663;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10710 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10710;\n        if (!(_10710.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10668 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7182;\n    if (fa_lm.z > 0.5)\n    {\n        _7182 = 0.0;\n    }\n    else\n    {\n        _7182 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7198 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7182 >= 1.0) && (!_7198))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7213 = fa_light_texel(param_1);\n    bool _7228;\n    if (_7198)\n    {\n        _7228 = (int(_7213.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7228 = _7198;\n    }\n    if (_7228)\n    {\n        return 0.0;\n    }\n    bool _7233 = _7182 < 1.0;\n    bool _7239;\n    if (_7233)\n    {\n        _7239 = _7213.w > 0.5;\n    }\n    else\n    {\n        _7239 = _7233;\n    }\n    return _7239 ? _7182 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _922 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _935 = (c - (ru * hx)) - p;\n        vec3 _941 = ru * (2.0 * hx);\n        float _947 = max(dot(_941, _941), 9.9999999392252902907785028219223e-09);\n        float _951 = dot(_935, _941);\n        float t = clamp((-_951) / _947, 0.0, 1.0);\n        if (_922)\n        {\n            float _966 = dot(r, _941);\n            float _972 = _947 - (_966 * _966);\n            if (abs(_972) > (9.9999997473787516355514526367188e-06 * _947))\n            {\n                t = clamp(((dot(r, _935) * _966) - _951) / _972, 0.0, 1.0);\n            }\n        }\n        return (p + _935) + (_941 * t);\n    }\n    vec3 q = p;\n    float _1004 = dot(r, axis);\n    bool _1012;\n    if (_922)\n    {\n        _1012 = abs(_1004) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1012 = _922;\n    }\n    if (_1012)\n    {\n        float _1022 = dot(c - p, axis) / _1004;\n        if (_1022 > 0.0)\n        {\n            q = p + (r * _1022);\n        }\n    }\n    vec3 _1035 = q - c;\n    vec2 xy = vec2(dot(_1035, ru), dot(_1035, uu));\n    if (shape > 0.5)\n    {\n        float _1050 = length(xy);\n        if (_1050 > hx)\n        {\n            xy *= (hx / _1050);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _841 = dot(d, right);\n    float _845 = dot(d, up);\n    float _856;\n    if (((_841 * _841) + (_845 * _845)) > 1.0000000133514319600180897396058e-10)\n    {\n        _856 = atan(_845, _841) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _856 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_856 - floor(_856)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _627 = abs(d);\n    float _629 = _627.x;\n    float _631 = _627.y;\n    bool _632 = _629 >= _631;\n    bool _640;\n    if (_632)\n    {\n        _640 = _629 >= _627.z;\n    }\n    else\n    {\n        _640 = _632;\n    }\n    int _641;\n    if (_640)\n    {\n        _641 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _654;\n        if (_631 >= _627.z)\n        {\n            _654 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _654 = (d.z > 0.0) ? 4 : 5;\n        }\n        _641 = _654;\n    }\n    return _641;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1088 = fa_light_base(param);\n    bool _1092 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1088;\n    vec4 _1096 = fa_light_texel(param_1);\n    int param_2 = _1088 + 1;\n    vec4 _1101 = fa_light_texel(param_2);\n    float _1104 = _1101.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1114 = _1092 && (_1104 > 2.5);\n    fa_light_is_area = _1114;\n    bool _1116 = _1104 < 0.5;\n    vec3 l;\n    if (_1116)\n    {\n        l = normalize(_1096.xyz);\n        if (_1092)\n        {\n            int param_3 = _1088 + 6;\n            vec4 _1130 = fa_light_texel(param_3);\n            if (_1130.z > 0.5)\n            {\n                int param_4 = _1088 + 4;\n                vec4 _1140 = fa_light_texel(param_4);\n                int param_5 = _1088 + 5;\n                vec4 _1145 = fa_light_texel(param_5);\n                vec2 param_6 = _1130.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1140.xyz) * _1140.w, (-dot(world_pos, _1145.xyz)) * _1145.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1175 = _1096.xyz;\n        vec3 _1177 = _1175 - world_pos;\n        vec3 to_light = _1177;\n        float _1180 = length(_1177);\n        float reach = _1180;\n        bool front = true;\n        if (_1114)\n        {\n            int param_8 = _1088 + 7;\n            reach = max(_1180 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1088 + 4;\n            vec4 _1204 = fa_light_texel(param_9);\n            int param_10 = _1088 + 5;\n            vec4 _1209 = fa_light_texel(param_10);\n            int param_11 = _1088 + 6;\n            vec4 _1214 = fa_light_texel(param_11);\n            float _1215 = _1214.w;\n            int param_12 = _1088 + 2;\n            vec3 _1222 = normalize(fa_light_texel(param_12).xyz);\n            bool _1224 = _1215 > 1.5;\n            bool _1232;\n            if (!_1224)\n            {\n                _1232 = dot(_1222, to_light) < 0.0;\n            }\n            else\n            {\n                _1232 = _1224;\n            }\n            front = _1232;\n            vec3 r = vec3(0.0);\n            bool _1238 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1249;\n            if (_1238)\n            {\n                _1249 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1249 = _1238;\n            }\n            vec4 _1250;\n            if (_1249)\n            {\n                _1250 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1250 = fa_mesh_fs_params[0];\n            }\n            vec3 _1263 = _1250.xyz - world_pos;\n            bool _1267 = dot(n, n) > 0.5;\n            bool _1275;\n            if (_1267)\n            {\n                _1275 = dot(_1263, _1263) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1275 = _1267;\n            }\n            if (_1275)\n            {\n                r = reflect(-normalize(_1263), normalize(n));\n            }\n            vec3 param_13 = _1175;\n            vec3 param_14 = _1222;\n            vec3 param_15 = _1204.xyz;\n            vec3 param_16 = _1209.xyz;\n            float param_17 = _1204.w;\n            float param_18 = _1209.w;\n            float param_19 = _1215;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1311 = length(to_light);\n        dist = _1311;\n        l = to_light / vec3(max(_1311, 9.9999997473787516355514526367188e-05));\n        float _1325 = reach / max(_1096.w, 0.001000000047497451305389404296875);\n        float _1331 = clamp(1.0 - (_1325 * _1325), 0.0, 1.0);\n        float _1333;\n        if (front)\n        {\n            _1333 = _1331 * _1331;\n        }\n        else\n        {\n            _1333 = 0.0;\n        }\n        atten = _1333;\n        bool _1344 = _1104 < 2.5;\n        if ((_1104 > 1.5) && _1344)\n        {\n            int param_22 = _1088 + 2;\n            vec4 _1352 = fa_light_texel(param_22);\n            float _1362 = _1352.w;\n            int param_23 = _1088 + 3;\n            vec4 _1367 = fa_light_texel(param_23);\n            float _1368 = _1367.x;\n            float cos_inner = _1368;\n            if (_1368 > 1.5)\n            {\n                cos_inner = mix(_1362, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1362, cos_inner, dot(-l, normalize(_1352.xyz)));\n        }\n        if (_1092 && (_1104 < 1.5))\n        {\n            int param_24 = _1088 + 6;\n            vec4 _1392 = fa_light_texel(param_24);\n            if (_1392.z > 0.5)\n            {\n                vec3 _1400 = -to_light;\n                int param_25 = _1088 + 4;\n                int param_26 = _1088 + 5;\n                vec3 _1414 = fa_light_texel(param_25).xyz;\n                vec3 _1418 = fa_light_texel(param_26).xyz;\n                vec3 _1427 = vec3(dot(_1400, _1414), dot(_1400, _1418), dot(_1400, cross(_1414, _1418)));\n                vec3 param_27 = _1427;\n                int _1431 = fa_cube_face(param_27);\n                int param_28 = _1431;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1458 = vec2(dot(_1427, cross(param_29, param_30)), dot(_1427, param_30)) / vec2(max(dot(_1427, param_29), 9.9999997473787516355514526367188e-05));\n                int _1462 = _1431 / 3;\n                vec2 param_31 = _1392.xy + (vec2(float(_1431 - (_1462 * 3)), float(_1462)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1458.x), 0.5 - (0.5 * _1458.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1088 + 7;\n            vec4 _1492 = fa_light_texel(param_33);\n            if (_1492.z > 0.5)\n            {\n                int param_34 = _1088 + 2;\n                int param_35 = _1088 + 4;\n                int param_36 = _1088 + 5;\n                vec2 param_37 = _1492.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1092 && _1344)\n            {\n                int param_42 = _1088 + 6;\n                vec4 _1539 = fa_light_texel(param_42);\n                int param_43 = _1088 + 7;\n                vec4 _1544 = fa_light_texel(param_43);\n                bool _1547 = _1539.z > 0.5;\n                bool _1554;\n                if (!_1547)\n                {\n                    _1554 = _1544.z > 0.5;\n                }\n                else\n                {\n                    _1554 = _1547;\n                }\n                if (_1554)\n                {\n                    int param_44 = _1088 + 2;\n                    vec4 _1561 = fa_light_texel(param_44);\n                    vec3 _1565 = normalize(_1561.xyz);\n                    int param_45 = _1088 + 4;\n                    vec4 _1570 = fa_light_texel(param_45);\n                    int param_46 = _1088 + 5;\n                    vec4 _1575 = fa_light_texel(param_46);\n                    if (_1547)\n                    {\n                        vec3 _1583 = -to_light;\n                        float _1590 = _1561.w;\n                        float _1606 = 0.5 / max(dot(_1583, _1565) * (sqrt(max(1.0 - (_1590 * _1590), 0.0)) / max(_1590, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1539.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1583, _1570.xyz) * _1606), 0.5 - (dot(_1583, _1575.xyz) * _1606));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1544.z > 0.5)\n                    {\n                        vec2 param_49 = _1544.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1565;\n                        vec3 param_52 = _1570.xyz;\n                        vec3 param_53 = _1575.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12422 = _1101.xyz * atten;\n    if (_1092)\n    {\n        _12422 *= fa_light_tint;\n    }\n    int _1675;\n    if (_1116)\n    {\n        _1675 = 0;\n    }\n    else\n    {\n        _1675 = ((_1104 > 1.5) && (_1104 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12422, atten, 1.0, dist, _1675);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7534 = n < 0;\n    bool _7541;\n    if (!_7534)\n    {\n        _7541 = n >= fa_light_count();\n    }\n    else\n    {\n        _7541 = _7534;\n    }\n    if (_7541)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7549 = fa_cl_light(param);\n    int param_1 = _7549;\n    float _7553 = fa_baked_keep(param_1);\n    if (_7553 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7549;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7569 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7569.direction, _7569.color * _7553, _7569.attenuation * _7553, _7569.shadow, _7569._distance, _7569.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5070 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5077 = texelFetch(fa_screen_tex_fa_shadow_smp, _5070, 0);\n    bool _5080 = _5077.w > 0.5;\n    bool _5090;\n    if (_5080)\n    {\n        _5090 = abs(d - _5077.x) <= tol;\n    }\n    else\n    {\n        _5090 = _5080;\n    }\n    if (_5090)\n    {\n        best = min(best, mod(floor(_5077.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5070;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3266 = int(face.y + 0.5);\n    int _3277 = 32 >> _3266;\n    int _3280 = 32 >> ((want < _3266) ? _3266 : want);\n    int n = _3280;\n    vec2 _3292 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3304 = ivec2(clamp(floor(_3292 * float(_3280)), vec2(0.0), vec2(float(_3280 - 1))));\n    ivec2 page = _3304;\n    int _3322 = (((((_3277 * _3277) - (_3280 * _3280)) * 4) / 3) + (_3304.y * _3280)) + _3304.x;\n    int param = int(face.x + 0.5) + (_3322 >> 2);\n    vec4 _3332 = fa_light_texel(param);\n    int _3335 = _3322 & 3;\n    float _3339;\n    if (_3335 == 0)\n    {\n        _3339 = _3332.x;\n    }\n    else\n    {\n        float _3347;\n        if (_3335 == 1)\n        {\n            _3347 = _3332.y;\n        }\n        else\n        {\n            float _3355;\n            if (_3335 == 2)\n            {\n                _3355 = _3332.z;\n            }\n            else\n            {\n                _3355 = _3332.w;\n            }\n            _3347 = _3355;\n        }\n        _3339 = _3347;\n    }\n    if (_3339 < 0.5)\n    {\n        return -1;\n    }\n    int _3374 = int(_3339 + 0.5);\n    int _3378 = (_3374 >> 14) & 15;\n    int _3380 = 32 >> _3378;\n    n = _3380;\n    float _3383 = float(_3380);\n    page = ivec2(clamp(floor(_3292 * _3383), vec2(0.0), vec2(float(_3380 - 1))));\n    int _3395 = (_3374 & 16383) - 1;\n    int _3400 = int(fa_shadows[44].w + 0.5);\n    float _3411 = ((2.0 * face.z) * q.z) / (_3383 * 128.0);\n    float _3416;\n    if (biases.y > 0.0)\n    {\n        _3416 = biases.y;\n    }\n    else\n    {\n        _3416 = 1.5 * _3411;\n    }\n    vec3 _3430 = q + (dq * _3416);\n    float _3438 = _3430.z;\n    int _3458 = _3395 / _3400;\n    vec2 _3468 = vec2(float(_3395 - (_3458 * _3400)), float(_3458)) * 136.0;\n    uv = ((_3468 + vec2(4.0)) + clamp(((((_3430.xy / vec2((2.0 * face.z) * max(_3438, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3468 + vec2(0.5)) / fa_shadows[46].xy, (_3468 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3498;\n    if (biases.x > 0.0)\n    {\n        _3498 = biases.x;\n    }\n    else\n    {\n        _3498 = 1.5 * _3411;\n    }\n    z = vec4(_3438 - (_3498 * (1.0 + (0.5 * biases.z))), _3411, (_3411 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3374 >> 18);\n    return _3378;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2478 = fa_shadow_depth(param, param_1);\n    float _2482;\n    if (conv.x < 0.5)\n    {\n        _2482 = _2478;\n    }\n    else\n    {\n        _2482 = (conv.y * conv.z) / (conv.z - (_2478 * (conv.z - conv.y)));\n    }\n    return _2482;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2380;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2380 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2380 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2380, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2528 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2534 = vec2(cos(_2528), sin(_2528));\n    vec2 dir = _2534;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2543;\n        if (k < 0.0)\n        {\n            _2543 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2543 = k;\n        }\n        float _2566 = clamp((_2543 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2584 = sqrt((float(i) + 0.5) * 0.0625) * _2566;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2584));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2598 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2598 < (zr - (_2584 * plane)))\n            {\n                sum += _2598;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2626 = sum / cnt;\n        float _2636;\n        if (k < 0.0)\n        {\n            _2636 = (-k) / max(_2626, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2636 = k;\n        }\n        fa_shadow_want = ((max(zr - _2626, 0.0) * unit) * _2636) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2534;\n    }\n    float lit = 0.0;\n    int _2670 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2670; i_1++)\n    {\n        float _2689 = sqrt((float(i_1) + 0.5) / float(_2670)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2689));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2689 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2670);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3532 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3539;\n    if (!_3532)\n    {\n        _3539 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3539 = _3532;\n    }\n    if (_3539)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3552 = fa_light_texel(param);\n    float _3553 = _3552.x;\n    if (_3553 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3562 = int(_3553 + 0.5);\n    int param_1 = _3562;\n    vec4 _3566 = fa_light_texel(param_1);\n    int param_2 = _3562 + 1;\n    vec4 _3571 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3574 = _3566.y;\n    if (_3574 > 0.0)\n    {\n        float _3591 = 1.0 - smoothstep(0.75 * _3574, _3574, length(world - fa_shadows[27].xyz));\n        fade = _3591;\n        if (_3591 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3599 = _3566.x;\n    bool _3600 = _3599 > 2.5;\n    int face = 0;\n    bool _3604 = _3599 > 3.5;\n    bool _3616;\n    if (!_3604)\n    {\n        bool _3609 = !_3600;\n        bool _3615;\n        if (_3609)\n        {\n            _3615 = _3599 > 1.5;\n        }\n        else\n        {\n            _3615 = _3609;\n        }\n        _3616 = _3615;\n    }\n    else\n    {\n        _3616 = _3604;\n    }\n    if (_3616)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3630 = clamp(dot(n, l), 0.0, 1.0);\n    float _3636 = sqrt(1.0 - (_3630 * _3630));\n    int _3641 = int(_3566.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3600)\n    {\n        int param_4 = _3562 + 2;\n        vec4 _3660 = fa_light_texel(param_4);\n        int param_5 = (_3562 + 3) + face;\n        vec4 _3667 = fa_light_texel(param_5);\n        if (_3667.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3678 = world - lpos;\n        vec3 axis;\n        if (_3604)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3678;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3636;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3562 + 4;\n            vec3 _3708 = fa_light_texel(param_12).xyz;\n            int param_13 = _3562 + 5;\n            vec3 _3714 = fa_light_texel(param_13).xyz;\n            int param_14 = _3562 + 6;\n            vec3 _3720 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3678, _3708), dot(_3678, _3714), dot(_3678, _3720));\n            vec3 _3740 = vec3(dot(n, _3708), dot(n, _3714), dot(n, _3720));\n            axis = _3740;\n            dq = _3740 * _3636;\n        }\n        planes = _3660.xy;\n        bool _3750 = q.z < _3660.x;\n        bool _3759;\n        if (!_3750)\n        {\n            _3759 = q.z > planes.y;\n        }\n        else\n        {\n            _3759 = _3750;\n        }\n        bool _3772;\n        if (!_3759)\n        {\n            _3772 = abs(q.x) > (_3660.w * q.z);\n        }\n        else\n        {\n            _3772 = _3759;\n        }\n        bool _3785;\n        if (!_3772)\n        {\n            _3785 = abs(q.y) > (_3660.w * q.z);\n        }\n        else\n        {\n            _3785 = _3772;\n        }\n        if (_3785)\n        {\n            return 1.0;\n        }\n        float _3792 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3571.xy, min(sqrt(1.0 - (_3792 * _3792)) / max(abs(dot(n, _3678)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3667.xy, _3660.w, 0.0);\n        int _3865 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3660.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3571.z)), int(_3667.z + 0.5), 5);\n        own = _3865;\n        bool _3870 = (_3641 == 2) && (_3865 < 5);\n        wide = _3870;\n        tries = _3870 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3879 = (_3562 + 2) + (face * 6);\n        int param_15 = _3879;\n        int param_16 = _3879 + 1;\n        int param_17 = _3879 + 3;\n        vec4 _3893 = fa_light_texel(param_17);\n        int param_18 = _3879 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3879 + 5;\n        vec4 _3902 = fa_light_texel(param_19);\n        float _3914 = _3902.x * max(dot(_3893, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3931 = clamp(dot(n, _3893.xyz), -1.0, 1.0);\n        float _3950 = min(sqrt(1.0 - (_3931 * _3931)) / max(abs(dot(n, world - lpos)) / max(dot(_3893, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3953 = _3571.y;\n        float _3955;\n        if (_3953 > 0.0)\n        {\n            _3955 = _3953;\n        }\n        else\n        {\n            _3955 = 1.5 * _3914;\n        }\n        vec4 _3975 = vec4(world + (n * (_3955 * _3636)), 1.0);\n        float _3979 = dot(_3893, _3975);\n        if (_3979 < _3902.y)\n        {\n            return 1.0;\n        }\n        vec2 _3996 = vec2(dot(fa_light_texel(param_15), _3975), dot(fa_light_texel(param_16), _3975)) / vec2(_3979);\n        uv = _3996;\n        bool _4001 = _3996.x < rect.x;\n        bool _4010;\n        if (!_4001)\n        {\n            _4010 = uv.x > rect.z;\n        }\n        else\n        {\n            _4010 = _4001;\n        }\n        bool _4019;\n        if (!_4010)\n        {\n            _4019 = uv.y < rect.y;\n        }\n        else\n        {\n            _4019 = _4010;\n        }\n        bool _4028;\n        if (!_4019)\n        {\n            _4028 = uv.y > rect.w;\n        }\n        else\n        {\n            _4028 = _4019;\n        }\n        if (_4028)\n        {\n            return 1.0;\n        }\n        float _4034 = _3571.x;\n        float _4036;\n        if (_4034 > 0.0)\n        {\n            _4036 = _4034;\n        }\n        else\n        {\n            _4036 = 1.5 * _3914;\n        }\n        z = vec4(_3979 - (_4036 * (1.0 + (0.5 * _3950))), _3914, (_3914 * min(_3950, 3.0)) * 0.5, 0.0);\n        planes = _3902.yz;\n    }\n    float s = -1.0;\n    int _4076;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4108;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3600)\n        {\n            if (wide)\n            {\n                _4076 = min((own + 2), 5);\n            }\n            else\n            {\n                _4076 = own;\n            }\n            int param_20 = _4076;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4097 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4097;\n            if (_4097 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4108 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4108 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3641;\n        float param_37 = _3566.w;\n        float param_38 = _4108;\n        float _4151 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4151 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4151;\n        if (_3600)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4171;\n    if (s < 0.0)\n    {\n        _4171 = 1.0;\n    }\n    else\n    {\n        _4171 = mix(1.0, s, fade);\n    }\n    return _4171;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5110 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5116;\n    if (_5110)\n    {\n        _5116 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5116 = _5110;\n    }\n    bool _5122;\n    if (_5116)\n    {\n        _5122 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5122 = _5116;\n    }\n    if (_5122)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5134 = fa_light_texel(param);\n        float _5135 = _5134.z;\n        if (_5135 > 0.5)\n        {\n            traced = true;\n            float _5148 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5153 = fa_rt_slope;\n            float _5154 = ((0.00200000009499490261077880859375 * _5148) + 0.00999999977648258209228515625) + _5153;\n            vec4 _5160 = vec4(world, 1.0);\n            float _5165 = dot(fa_mesh_fs_params[28], _5160);\n            if (_5165 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5182 = vec2(dot(fa_mesh_fs_params[26], _5160), dot(fa_mesh_fs_params[27], _5160)) / vec2(_5165);\n                float _5187 = (_5182.x * 0.5) + 0.5;\n                float _5191;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5191 = (_5182.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5191 = 0.5 - (_5182.y * 0.5);\n                }\n                bool _5207 = _5187 >= 0.0;\n                bool _5213;\n                if (_5207)\n                {\n                    _5213 = _5187 < 1.0;\n                }\n                else\n                {\n                    _5213 = _5207;\n                }\n                bool _5219;\n                if (_5213)\n                {\n                    _5219 = _5191 >= 0.0;\n                }\n                else\n                {\n                    _5219 = _5213;\n                }\n                bool _5225;\n                if (_5219)\n                {\n                    _5225 = _5191 < 1.0;\n                }\n                else\n                {\n                    _5225 = _5219;\n                }\n                if (_5225)\n                {\n                    ivec2 _5232 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5243 = clamp(ivec2(vec2(_5187, _5191) * fa_mesh_fs_params[24].zw), ivec2(0), _5232 - ivec2(1));\n                    bool _5246 = _5135 < 1.5;\n                    float _5247;\n                    if (_5246)\n                    {\n                        _5247 = 1.0;\n                    }\n                    else\n                    {\n                        _5247 = (_5135 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5261 = texelFetch(fa_screen_tex_fa_shadow_smp, _5243, 0);\n                    bool _5264 = _5261.w > 0.5;\n                    bool _5274;\n                    if (_5264)\n                    {\n                        _5274 = abs(_5148 - _5261.x) <= _5154;\n                    }\n                    else\n                    {\n                        _5274 = _5264;\n                    }\n                    if (_5274)\n                    {\n                        best = mod(floor(_5261.z / _5247), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5243;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5243 + ivec2(-1);\n                        ivec2 param_2 = _5232;\n                        float param_3 = _5148;\n                        float param_4 = _5154;\n                        float param_5 = _5247;\n                        float param_6 = best;\n                        float _5299 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5299;\n                        ivec2 param_7 = _5243 + ivec2(0, -1);\n                        ivec2 param_8 = _5232;\n                        float param_9 = _5148;\n                        float param_10 = _5154;\n                        float param_11 = _5247;\n                        float param_12 = _5299;\n                        float _5314 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5314;\n                        ivec2 param_13 = _5243 + ivec2(1, -1);\n                        ivec2 param_14 = _5232;\n                        float param_15 = _5148;\n                        float param_16 = _5154;\n                        float param_17 = _5247;\n                        float param_18 = _5314;\n                        float _5329 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5329;\n                        ivec2 param_19 = _5243 + ivec2(-1, 0);\n                        ivec2 param_20 = _5232;\n                        float param_21 = _5148;\n                        float param_22 = _5154;\n                        float param_23 = _5247;\n                        float param_24 = _5329;\n                        float _5344 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5344;\n                        ivec2 param_25 = _5243 + ivec2(1, 0);\n                        ivec2 param_26 = _5232;\n                        float param_27 = _5148;\n                        float param_28 = _5154;\n                        float param_29 = _5247;\n                        float param_30 = _5344;\n                        float _5359 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5359;\n                        ivec2 param_31 = _5243 + ivec2(-1, 1);\n                        ivec2 param_32 = _5232;\n                        float param_33 = _5148;\n                        float param_34 = _5154;\n                        float param_35 = _5247;\n                        float param_36 = _5359;\n                        float _5374 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5374;\n                        ivec2 param_37 = _5243 + ivec2(0, 1);\n                        ivec2 param_38 = _5232;\n                        float param_39 = _5148;\n                        float param_40 = _5154;\n                        float param_41 = _5247;\n                        float param_42 = _5374;\n                        float _5389 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5389;\n                        ivec2 param_43 = _5243 + ivec2(1);\n                        ivec2 param_44 = _5232;\n                        float param_45 = _5148;\n                        float param_46 = _5154;\n                        float param_47 = _5247;\n                        float param_48 = _5389;\n                        float _5404 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5404;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5423 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5232.x, 0), 0);\n                        float _5427;\n                        if (_5246)\n                        {\n                            _5427 = _5423.y;\n                        }\n                        else\n                        {\n                            float _5435;\n                            if (_5135 < 2.5)\n                            {\n                                _5435 = _5423.z;\n                            }\n                            else\n                            {\n                                _5435 = _5423.w;\n                            }\n                            _5427 = _5435;\n                        }\n                        if (_5427 < 16777214.0)\n                        {\n                            float param_49 = _5427;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5454 = !traced;\n    bool _5461;\n    if (!_5454)\n    {\n        _5461 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5461 = _5454;\n    }\n    if (_5461)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5474 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5474;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2419;\n    if (i == 0)\n    {\n        _2419 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2437;\n        if (i == 1)\n        {\n            _2437 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2445;\n            if (i == 2)\n            {\n                _2445 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2445 = fa_shadows[24].w;\n            }\n            _2437 = _2445;\n        }\n        _2419 = _2437;\n    }\n    return _2419;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2735 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2740 = clamp(dot(n, l), 0.0, 1.0);\n    float _2746 = sqrt(1.0 - (_2740 * _2740));\n    float _2754 = min(_2746 / max(_2740, 0.20000000298023223876953125), 4.0);\n    float _2759;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2759 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2759 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2784 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2759 * _2746)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2784.xy;\n    z = vec4(0.0);\n    float _2792 = _2784.x;\n    bool _2795 = _2792 < rect.x;\n    bool _2804;\n    if (!_2795)\n    {\n        _2804 = _2792 > rect.z;\n    }\n    else\n    {\n        _2804 = _2795;\n    }\n    bool _2813;\n    if (!_2804)\n    {\n        _2813 = _2784.y < rect.y;\n    }\n    else\n    {\n        _2813 = _2804;\n    }\n    bool _2822;\n    if (!_2813)\n    {\n        _2822 = _2784.y > rect.w;\n    }\n    else\n    {\n        _2822 = _2813;\n    }\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2784.z > 1.0;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return false;\n    }\n    float _2838;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2838 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2838 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2784.z - ((_2838 * (1.0 + (0.5 * _2754))) / _2735), fa_shadows[ci * 1 + 20].x, _2735, ((fa_shadows[ci * 1 + 20].x * min(_2754, 3.0)) * 0.5) / _2735);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2888 = fa_vsm_texel(param);\n    int _2891 = entry & 3;\n    float _2894;\n    if (_2891 == 0)\n    {\n        _2894 = _2888.x;\n    }\n    else\n    {\n        float _2902;\n        if (_2891 == 1)\n        {\n            _2902 = _2888.y;\n        }\n        else\n        {\n            float _2910;\n            if (_2891 == 2)\n            {\n                _2910 = _2888.z;\n            }\n            else\n            {\n                _2910 = _2888.w;\n            }\n            _2902 = _2910;\n        }\n        _2894 = _2902;\n    }\n    return _2894;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2937 = 0.125 * exp2(float(level));\n    float _2943 = exp2(float(got - level));\n    float _2966 = _2937 * _2943;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2937)) + vec2(0.5))) / vec2(_2943)) * _2966), _2966, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2985 = 0.125 * exp2(float(level));\n    vec2 _2994 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2985));\n    float _2996 = _2994.x;\n    bool _2997 = _2996 < 0.0;\n    bool _3004;\n    if (!_2997)\n    {\n        _3004 = _2994.y < 0.0;\n    }\n    else\n    {\n        _3004 = _2997;\n    }\n    bool _3011;\n    if (!_3004)\n    {\n        _3011 = _2996 >= 64.0;\n    }\n    else\n    {\n        _3011 = _3004;\n    }\n    bool _3018;\n    if (!_3011)\n    {\n        _3018 = _2994.y >= 64.0;\n    }\n    else\n    {\n        _3018 = _3011;\n    }\n    if (_3018)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3034 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2994)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3034.y * 64) + _3034.x;\n    float _3046 = fa_vsm_entry(param, param_1);\n    if (_3046 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3058 = (int(_3046 + 0.5) >> 14) & 15;\n    if (_3058 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3058;\n        vec2 param_4 = _2994;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3046);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2994 * _2985), _2985, _3046);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3095 = int(found.w + 0.5);\n    int _3103 = (_3095 & 16383) - 1;\n    int _3109 = int(fa_shadows[44].w + 0.5);\n    float _3113 = found.z * 0.0078125;\n    float _3118;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3118 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3118 = found.z * 0.01171875;\n    }\n    float _3131 = _3118 * b.z;\n    int _3157 = _3103 / _3109;\n    vec2 _3168 = vec2(float(_3103 - (_3157 * _3109)), float(_3157)) * 136.0;\n    uv = ((_3168 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3131)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3168 + vec2(0.5)) / fa_shadows[46].xy, (_3168 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3202 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3207;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3207 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3207 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3131)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3207 * (1.0 + (0.5 * b.w))) / _3202), _3113, _3202, ((_3113 * min(b.w, 3.0)) * 0.5) / _3202);\n    fa_vsm_fresh = float(_3095 >> 18);\n    return (_3095 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4191 = int(fa_shadows[25].x + 0.5);\n    if (_4191 < 1)\n    {\n        return 1.0;\n    }\n    bool _4200 = fa_shadows[29].y > 0.5;\n    float _4210 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4213;\n    if (_4200)\n    {\n        _4213 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4191 - 1;\n        _4213 = fa_shadow_split_at(param);\n    }\n    if (_4210 > _4213)\n    {\n        return 1.0;\n    }\n    int _4235 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4200)\n    {\n        int _4252 = int(fa_shadows[45].w + 0.5);\n        float _4267 = log2(max(((fa_shadows[45].x * _4210) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4272 = clamp(int(floor(_4267)), 0, _4252);\n        own = _4272;\n        if (((fa_shadows[25].y > 0.0) && (_4267 > 0.0)) && (_4272 < _4252))\n        {\n            t = clamp((fract(_4267) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4297 = (_4235 == 2) && (own < _4252);\n        wide = _4297;\n        int _4299;\n        if (_4297)\n        {\n            _4299 = min((own + 2), _4252);\n        }\n        else\n        {\n            _4299 = own;\n        }\n        m = _4299;\n        end = _4252 + 1;\n        tries = _4252 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4315 = _4191 > 1;\n        bool _4322;\n        if (_4315)\n        {\n            _4322 = _4210 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4322 = _4315;\n        }\n        if (_4322)\n        {\n            m = 1;\n        }\n        bool _4326 = _4191 > 2;\n        bool _4333;\n        if (_4326)\n        {\n            _4333 = _4210 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4333 = _4326;\n        }\n        if (_4333)\n        {\n            m = 2;\n        }\n        bool _4337 = _4191 > 3;\n        bool _4344;\n        if (_4337)\n        {\n            _4344 = _4210 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4344 = _4337;\n        }\n        if (_4344)\n        {\n            m = 3;\n        }\n        int _4348 = min(_4191, 4);\n        end = _4348;\n        tries = _4348;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4200)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4384 = clamp(dot(n, l), 0.0, 1.0);\n        float _4390 = sqrt(1.0 - (_4384 * _4384));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4390, min(_4390 / max(_4384, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4483;\n    int _4554;\n    float _4582;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4200)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4437 = fa_vsm_page_at(param_1, param_2);\n            float _4439 = _4437.w;\n            bool _4440 = _4439 >= 0.0;\n            has = _4440;\n            none = (_4439 > (-1.5)) && (!_4440);\n            if (_4440)\n            {\n                vec4 param_3 = _4437;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4460 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4460;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4476 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4476;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4483 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4483 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4235;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4483;\n            float _4525 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4525;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4554 = end;\n            }\n            else\n            {\n                _4554 = m + 1;\n            }\n            m = _4554;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4200)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4582 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4582 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4601 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4582, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4210 - (fa_shadow_split_at(param_29) - _4601)) / _4601, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4200)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4200)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4650 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4210 - (fa_shadows[24].x - _4650)) / _4650, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4671;\n        if ((found + 1) < _4191)\n        {\n            _4671 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4671 = 1.0;\n        }\n        s = mix(s, _4671, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4861 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4867;\n    if (_4861)\n    {\n        _4867 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4867 = _4861;\n    }\n    if (_4867)\n    {\n        float _4881 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4889 = vec4(fa_world_pos, 1.0);\n        float _4895 = dot(fa_mesh_fs_params[28], _4889);\n        if (_4895 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4914 = vec2(dot(fa_mesh_fs_params[26], _4889), dot(fa_mesh_fs_params[27], _4889)) / vec2(_4895);\n            float _4919 = (_4914.x * 0.5) + 0.5;\n            float _4923;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4923 = (_4914.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4923 = 0.5 - (_4914.y * 0.5);\n            }\n            bool _4939 = _4919 >= 0.0;\n            bool _4945;\n            if (_4939)\n            {\n                _4945 = _4919 < 1.0;\n            }\n            else\n            {\n                _4945 = _4939;\n            }\n            bool _4951;\n            if (_4945)\n            {\n                _4951 = _4923 >= 0.0;\n            }\n            else\n            {\n                _4951 = _4945;\n            }\n            bool _4957;\n            if (_4951)\n            {\n                _4957 = _4923 < 1.0;\n            }\n            else\n            {\n                _4957 = _4951;\n            }\n            if (_4957)\n            {\n                ivec2 _4973 = clamp(ivec2(vec2(_4919, _4923) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4981 = texelFetch(fa_screen_tex_fa_shadow_smp, _4973, 0);\n                bool _4984 = _4981.w > 0.5;\n                bool _5000;\n                if (_4984)\n                {\n                    _5000 = abs(_4881 - _4981.x) <= (((0.00200000009499490261077880859375 * _4881) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5000 = _4984;\n                }\n                if (_5000)\n                {\n                    rt_hit = true;\n                    rt_vis = _4981.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5020 = texelFetch(fa_screen_tex_fa_shadow_smp, _4973 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5021 = _5020.x;\n                        if (_5021 < 16777214.0)\n                        {\n                            float param = _5021;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5034 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5034)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5047 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5047;\n    }\n    if (rt_hit)\n    {\n        float _5052;\n        if (_5034)\n        {\n            _5052 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5052 = rt_vis;\n        }\n        return _5052;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6909 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6916;\n    if (!_6909)\n    {\n        _6916 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6916 = _6909;\n    }\n    if (_6916)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6929 = fa_light_texel(param);\n    float _6930 = _6929.y;\n    float len = _6930;\n    if (_6930 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6940 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6948;\n    if (_6940)\n    {\n        _6948 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6948 = _6940;\n    }\n    vec4 _6949;\n    if (_6948)\n    {\n        _6949 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6949 = fa_mesh_fs_params[0];\n    }\n    float _6960 = length(world - _6949.xyz);\n    float _6969 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6960);\n    if (_6969 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6975 = len;\n    float _6978 = min(_6975, 0.89999997615814208984375 * dist);\n    len = _6978;\n    float _6983 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6960);\n    float _6988 = _6983 + (0.5 * _6978);\n    vec3 _6994 = world + (gn * _6983);\n    float _6996 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7057;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7011 = (float(k) + _6996) * 0.083333335816860198974609375;\n        vec3 _7019 = _6994 + (l * (_7011 * len));\n        vec4 _7025 = vec4(_7019, 1.0);\n        float _7030 = dot(fa_mesh_fs_params[28], _7025);\n        if (_7030 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7048 = vec2(dot(fa_mesh_fs_params[26], _7025), dot(fa_mesh_fs_params[27], _7025)) / vec2(_7030);\n        float _7052 = _7048.x * 0.5;\n        float _7053 = _7052 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7057 = (_7048.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7057 = 0.5 - (_7048.y * 0.5);\n        }\n        bool _7073 = _7053 < 0.0;\n        bool _7080;\n        if (!_7073)\n        {\n            _7080 = _7053 >= 1.0;\n        }\n        else\n        {\n            _7080 = _7073;\n        }\n        bool _7087;\n        if (!_7080)\n        {\n            _7087 = _7057 < 0.0;\n        }\n        else\n        {\n            _7087 = _7080;\n        }\n        bool _7094;\n        if (!_7087)\n        {\n            _7094 = _7057 >= 1.0;\n        }\n        else\n        {\n            _7094 = _7087;\n        }\n        if (_7094)\n        {\n            break;\n        }\n        vec4 _7118 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7053, _7057) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7118.w < 0.5)\n        {\n            continue;\n        }\n        float _7136 = (dot(fa_mesh_fs_params[29].xyz, _7019) + fa_mesh_fs_params[29].w) - _7118.x;\n        if ((_7136 > _6983) && (_7136 < _6988))\n        {\n            occ = max(occ, (1.0 - (_7011 * _7011)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7053, 0.5 - _7052), min(_7057, 1.0 - _7057))));\n        }\n    }\n    return 1.0 - (occ * _6969);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7306 = fa_baked_keep(param);\n    if (_7306 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7332 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12603 = _7332.color;\n    float _12604 = _7332.attenuation;\n    float _12605 = _7332.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7336 = shadow_always || fa_light_is_area;\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    bool _7352;\n    if (!_7343)\n    {\n        _7352 = dot(seen, _7332.direction) > 0.0;\n    }\n    else\n    {\n        _7352 = _7343;\n    }\n    bool _7361;\n    if (!_7352)\n    {\n        _7361 = dot(coat, _7332.direction) > 0.0;\n    }\n    else\n    {\n        _7361 = _7352;\n    }\n    bool _7368;\n    if (_7361)\n    {\n        _7368 = _7332.type == 0;\n    }\n    else\n    {\n        _7368 = _7361;\n    }\n    if (_7368 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7332.direction;\n        float _7379 = fa_shadow_factor(param_5, param_6);\n        _12605 = _7379;\n        _12603 = (_12603 * _7379) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7396;\n        if (_7361)\n        {\n            _7396 = _7332.type != 0;\n        }\n        else\n        {\n            _7396 = _7361;\n        }\n        bool _7402;\n        if (_7396)\n        {\n            _7402 = _12604 > 0.0;\n        }\n        else\n        {\n            _7402 = _7396;\n        }\n        if (_7402)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7332.direction;\n            float _7421 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12605 = _7421;\n            _12603 = (_12603 * _7421) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7440;\n    if (_7361)\n    {\n        _7440 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7440 = _7361;\n    }\n    bool _7446;\n    if (_7440)\n    {\n        _7446 = _12604 > 0.0;\n    }\n    else\n    {\n        _7446 = _7440;\n    }\n    if (_7446)\n    {\n        float _7453;\n        if (_7332.type == 0)\n        {\n            _7453 = 1000000000.0;\n        }\n        else\n        {\n            _7453 = _7332._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7332.direction;\n        float param_18 = _7453;\n        float _7471 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12605 *= _7471;\n        _12603 *= _7471;\n    }\n    float _7484 = _12604;\n    float _7485 = _7484 * _7306;\n    _12604 = _7485;\n    vec3 _7489 = _12603;\n    vec3 _7490 = _7489 * _7306;\n    _12603 = _7490;\n    return LightSample(_7332.direction, _7490, _7485, _12605, _7332._distance, _7332.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7501 = n < 0;\n    bool _7508;\n    if (!_7501)\n    {\n        _7508 = n >= fa_light_count();\n    }\n    else\n    {\n        _7508 = _7501;\n    }\n    if (_7508)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7530 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7530;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6146 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6154 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6157 = int(_6146);\n    int _6160 = int(_6154);\n    float _6170 = _6154 - float(_6160);\n    int _6225 = (_6157 * 9) + _6160;\n    int _6245 = ((_6157 + 1) * 9) + _6160;\n    return mix(mix(_6221[_6225], _6221[_6225 + 1], _6170), mix(_6221[_6245], _6221[_6245 + 1], _6170), _6146 - float(_6157));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12434 = false;\n    float _12435 = 1.0;\n    float _12436 = 1.0;\n    float _12437 = 1.0;\n    float _12438 = 0.0;\n    float _12439 = 0.0;\n    float _12440 = 0.0;\n    float _12441 = 0.0;\n    float _12443 = 1.0;\n    bool _12444 = false;\n    vec3 _12445 = vec3(0.0);\n    float _12446 = 1.0;\n    float _12447 = 1.0;\n    float _12448 = 1.0;\n    float _12449 = 0.0;\n    float _12450 = 0.0;\n    vec3 _12451 = vec3(1.0, 0.0, 0.0);\n    vec3 _12452 = vec3(0.0, 0.0, 1.0);\n    float _12453 = 1.0;\n    float _12454 = 1.0;\n    bool _12455 = false;\n    float _12456 = 0.0;\n    vec3 _12457 = vec3(1.0, 0.0, 0.0);\n    float _12458 = 0.0;\n    float _12459 = 0.0;\n    vec3 _12460 = vec3(1.0);\n    float _12461 = 0.0;\n    float _6304 = clamp(s.specular, 0.0, 1.0);\n    float _6308 = clamp(s.ior, 1.0, 3.0);\n    bool _6313 = (_6304 != 1.0) || (_6308 != 1.5);\n    bool _6321;\n    if (!_6313)\n    {\n        _6321 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6321 = _6313;\n    }\n    if (_6321)\n    {\n        float _6329 = (_6308 - 1.0) / (_6308 + 1.0);\n        f0 = mix(min(vec3(_6329 * _6329) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6304, s.albedo, vec3(metallic));\n        _12435 = mix(_6304, 1.0, metallic);\n        _12434 = true;\n    }\n    float _6356 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6356 > 0.0)\n    {\n        float _6364 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12438 = _6356;\n        _12439 = _6364;\n        float _6371 = _6364 * _6364;\n        _12440 = _6371;\n        _12441 = _6371 * _6371;\n        float _6383 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12443 = _6383;\n        _12436 = 1.0 - (_6356 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6383, 0.0, 1.0), 5.0))));\n        _12434 = true;\n    }\n    vec3 _6402 = max(s.sheen_color, vec3(0.0));\n    float _6411 = max(_6402.x, max(_6402.y, _6402.z));\n    if (_6411 > 0.0)\n    {\n        float _6419 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12444 = true;\n        _12445 = _6402;\n        _12446 = _6419;\n        _12447 = _6419 * _6419;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6419;\n        float _6436 = fa_sheen_albedo(param, param_1);\n        _12449 = _6436;\n        _12448 = 1.0 - min(_6411 * _6436, 1.0);\n        _12434 = true;\n    }\n    _12437 = _12436 * _12448;\n    float _6455 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6455 != 0.0)\n    {\n        vec3 _6470 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6470;\n        if (dot(_6470, _6470) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6482 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6482.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6482.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6482.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6486 = t;\n        vec3 _6487 = normalize(_6486);\n        t = _6487;\n        vec3 _6512 = normalize((_6487 * cos(s.anisotropy_rotation)) + ((cross(n, _6487) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12451 = _6512;\n        _12452 = cross(n, _6512);\n        float _6522 = roughness * roughness;\n        float _6528 = mix(_6522, 1.0, _6455 * _6455);\n        bool _6530 = _6455 > 0.0;\n        _12453 = _6530 ? _6528 : _6522;\n        _12454 = _6530 ? _6522 : _6528;\n        _12450 = _6455;\n        _12434 = true;\n    }\n    float _6547 = clamp(s.hair, 0.0, 1.0);\n    if (_6547 > 0.0)\n    {\n        vec3 _6562 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6562;\n        if (dot(_6562, _6562) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6573 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6573.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6573.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6573.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6577 = t_1;\n        vec3 _6578 = normalize(_6577);\n        t_1 = _6578;\n        vec3 _6587 = cross(n, _6578) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12457 = normalize((t_1 * s.hair_flow.x) + (_6587 * s.hair_flow.y));\n        }\n        else\n        {\n            _12457 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6587 * sin(s.anisotropy_rotation)));\n        }\n        _12455 = true;\n        _12456 = _6547;\n        _12458 = clamp(s.hair_shift, -1.0, 1.0);\n        _12459 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12460 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12461 = clamp(s.hair_wrap, 0.0, 1.0) * _6547;\n        _12434 = true;\n    }\n    return FaLayers(_12434, _12435, _12436, _12437, _12438, _12439, _12440, _12441, i.world_normal, _12443, _12444, _12445, _12446, _12447, _12448, _12449, _12450, _12451, _12452, _12453, _12454, _12455, _12456, _12457, _12458, _12459, _12460, _12461);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6110 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6113 = _6110.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6113 * _6113, exp2((-9.27999973297119140625) * ndv)) * _6113) + _6110.y)) + _6110.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5691 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5698 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5705 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5711 = dot(bx.xyz, d);\n    float _5715 = dot(by.xyz, d);\n    float _5719 = dot(bz.xyz, d);\n    float _5725;\n    if (_5711 > 9.9999999747524270787835121154785e-07)\n    {\n        _5725 = (1.0 - _5691) / _5711;\n    }\n    else\n    {\n        float _5739;\n        if (_5711 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5739 = ((-1.0) - _5691) / _5711;\n        }\n        else\n        {\n            _5739 = 1000000015047466219876688855040.0;\n        }\n        _5725 = _5739;\n    }\n    float tx = _5725;\n    float _5756;\n    if (_5715 > 9.9999999747524270787835121154785e-07)\n    {\n        _5756 = (1.0 - _5698) / _5715;\n    }\n    else\n    {\n        float _5769;\n        if (_5715 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5769 = ((-1.0) - _5698) / _5715;\n        }\n        else\n        {\n            _5769 = 1000000015047466219876688855040.0;\n        }\n        _5756 = _5769;\n    }\n    float ty = _5756;\n    float _5785;\n    if (_5719 > 9.9999999747524270787835121154785e-07)\n    {\n        _5785 = (1.0 - _5705) / _5719;\n    }\n    else\n    {\n        float _5798;\n        if (_5719 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5798 = ((-1.0) - _5705) / _5719;\n        }\n        else\n        {\n            _5798 = 1000000015047466219876688855040.0;\n        }\n        _5785 = _5798;\n    }\n    float _5810 = tx;\n    float _5813 = (_5810 > 0.0) ? _5810 : 1000000015047466219876688855040.0;\n    tx = _5813;\n    float _5814 = ty;\n    float _5817 = (_5814 > 0.0) ? _5814 : 1000000015047466219876688855040.0;\n    ty = _5817;\n    float _5827 = min(_5813, min(_5817, (_5785 > 0.0) ? _5785 : 1000000015047466219876688855040.0));\n    if (_5827 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5843 = (fa_world_pos + (d * _5827)) - posw.xyz;\n    vec3 _5848;\n    if (dot(_5843, _5843) > 1.0000000133514319600180897396058e-10)\n    {\n        _5848 = normalize(_5843);\n    }\n    else\n    {\n        _5848 = d;\n    }\n    return _5848;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5557;\n    if (lv == 0)\n    {\n        _5557 = 0.0;\n    }\n    else\n    {\n        _5557 = res + 2.0;\n    }\n    float _5567;\n    if (lv == 0)\n    {\n        _5567 = 0.0;\n    }\n    else\n    {\n        _5567 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5557, _5567)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5613;\n    if (res > 64.5)\n    {\n        _5613 = 5.0;\n    }\n    else\n    {\n        _5613 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5628 = clamp(rough, 0.0, 1.0) * (_5613 - 1.0);\n    int _5635 = int(min(floor(_5628), _5613 - 2.0));\n    float _5640 = _5628 - float(_5635);\n    vec3 param = d;\n    vec2 _5644 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5635;\n    vec2 param_4 = _5644;\n    vec3 _5654 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5640 < 0.00200000009499490261077880859375)\n    {\n        return _5654;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5635 + 1;\n    vec2 param_8 = _5644;\n    return mix(_5654, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5640));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5874 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5878 = _5874 > 0.0005000000237487256526947021484375;\n    bool _5884;\n    if (_5878)\n    {\n        _5884 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5884 = _5878;\n    }\n    if (_5884)\n    {\n        float _5890 = rough * rough;\n        float _5919 = 0.60000002384185791015625 * _5890;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5890)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5919, 0.0500000007450580596923828125 + _5919, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5890 * 0.60000002384185791015625)) * _5874;\n    }\n    vec4 _5984;\n    vec4 _6005;\n    vec4 _6019;\n    vec4 _6033;\n    vec4 _6047;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5874;\n        bool _5974;\n        if (_5878)\n        {\n            _5974 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5974 = _5878;\n        }\n        bool run = _5974;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5984 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5984 = fa_mesh_fs_params[47];\n            }\n            origin = _5984.xy;\n            res = _5984.z;\n            wgt = _5984.w;\n            run = _5984.w > 0.0;\n            if (t == 1)\n            {\n                _6005 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6005 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6019 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6019 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6033 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6033 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6047 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6047 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6005;\n                vec4 param_2 = _6019;\n                vec4 param_3 = _6033;\n                vec4 param_4 = _6047;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6666 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6666, _6666) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6666), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6694;\n            if (L.aniso >= 0.0)\n            {\n                _6694 = L.b;\n            }\n            else\n            {\n                _6694 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6694, v), _6694), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6725 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6725.x) + (vec3(L.f90) * _6725.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6795 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6795.x) + _6795.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6856 = clamp(s.metallic, 0.0, 1.0);\n    float _6860 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6871 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6871;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6856;\n    float param_5 = _6860;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6856));\n    FaLayers _6888 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6888;\n    vec3 param_8 = _6871;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6860;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7599 = fa_light_unshadowed(param, param_1);\n        float _7607 = dot(_7599.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7607 > bestPower)\n        {\n            bestPower = _7607;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7636 = fa_light(param_2, param_3);\n        float _7644;\n        if (dot(s.normal, _7636.direction) > 0.5)\n        {\n            _7644 = 1.0;\n        }\n        else\n        {\n            _7644 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7636.color) * _7644);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4715 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4718;\n            if (_4715 == 0)\n            {\n                _4718 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4726;\n                if (_4715 == 1)\n                {\n                    _4726 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4734;\n                    if (_4715 == 2)\n                    {\n                        _4734 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4742;\n                        if (_4715 == 3)\n                        {\n                            _4742 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4752 = bvec3(_4715 == 4);\n                            _4742 = vec3(_4752.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4752.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4752.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4734 = _4742;\n                    }\n                    _4726 = _4734;\n                }\n                _4718 = _4726;\n            }\n            paint = mix(_4718, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4774 = int(fa_shadows[25].x + 0.5);\n    float _4784 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4787 = _4774 > 0;\n    bool _4796;\n    if (_4787)\n    {\n        int param = _4774 - 1;\n        _4796 = _4784 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4796 = _4787;\n    }\n    if (_4796)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4800 = _4774 > 1;\n        bool _4807;\n        if (_4800)\n        {\n            _4807 = _4784 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4807 = _4800;\n        }\n        if (_4807)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4811 = _4774 > 2;\n        bool _4818;\n        if (_4811)\n        {\n            _4818 = _4784 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4818 = _4811;\n        }\n        if (_4818)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4822 = _4774 > 3;\n        bool _4829;\n        if (_4822)\n        {\n            _4829 = _4784 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4829 = _4822;\n        }\n        if (_4829)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10959 = int(fa_pv_info.x + 0.5);\n    vec3 _10963;\n    if (_10959 == 0)\n    {\n        _10963 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10970;\n        if (_10959 == 1)\n        {\n            _10970 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10980 = bvec3(_10959 == 2);\n            _10970 = vec3(_10980.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10980.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10980.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10963 = _10970;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10963 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8129 = ivec2(frag) & ivec2(3);\n    int _8132 = _8129.x;\n    int _8135 = _8129.y;\n    int _8136 = _8135 & 1;\n    int _8149 = _8135 >> 1;\n    return (float((4 * ((2 * ((_8132 & 1) ^ _8136)) + _8136)) + ((2 * ((_8132 >> 1) ^ _8149)) + _8149)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8172 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8172)\n    {\n        vec3 param = c;\n        vec3 _8177 = fa_linear_to_srgb(param);\n        c = _8177;\n    }\n    float _8182 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8187;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8197;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8197 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8197 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8197, 0.0);\n        _8187 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8187 = 0.5;\n    }\n    c = floor((c * _8182) + vec3(_8187)) / vec3(_8182);\n    if (_8172)\n    {\n        vec3 param_2 = c;\n        vec3 _8227 = fa_srgb_to_linear(param_2);\n        c = _8227;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12152 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12152 = -_12152;\n    }\n    vec2 param = fa_uv;\n    vec2 _11689 = fa_retro_uv(param);\n    bool _11696 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11704;\n    if (_11696)\n    {\n        _11704 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11704 = _11696;\n    }\n    vec4 _11705;\n    if (_11704)\n    {\n        _11705 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11705 = fa_mesh_fs_params[0];\n    }\n    vec3 _11717 = normalize(_11705.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing);\n    Surface _11725 = fa_standard_surface(param_2);\n    vec3 _12183 = _11725.albedo;\n    float _12184 = _11725.alpha;\n    vec3 _12185 = _11725.normal;\n    float _12186 = _11725.metallic;\n    float _12187 = _11725.roughness;\n    float _12188 = _11725.occlusion;\n    vec3 _12189 = _11725.emission;\n    float _12190 = _11725.clearcoat;\n    float _12191 = _11725.clearcoat_roughness;\n    vec3 _12192 = _11725.sheen_color;\n    float _12193 = _11725.sheen_roughness;\n    float _12194 = _11725.anisotropy;\n    float _12195 = _11725.anisotropy_rotation;\n    float _12196 = _11725.specular;\n    float _12197 = _11725.ior;\n    vec3 _12198 = _11725.specular_color;\n    float _12199 = _11725.transmission;\n    float _12200 = _11725.thickness;\n    vec3 _12201 = _11725.attenuation_color;\n    float _12202 = _11725.attenuation_distance;\n    float _12203 = _11725.hair;\n    float _12204 = _11725.hair_shift;\n    float _12205 = _11725.hair_secondary_shift;\n    vec3 _12206 = _11725.hair_secondary_color;\n    float _12207 = _11725.hair_wrap;\n    vec2 _12208 = _11725.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing);\n    Surface param_4 = _11725;\n    surface(param_3, param_4);\n    _12183 = param_4.albedo;\n    _12184 = param_4.alpha;\n    _12185 = param_4.normal;\n    _12186 = param_4.metallic;\n    _12187 = param_4.roughness;\n    _12188 = param_4.occlusion;\n    _12189 = param_4.emission;\n    _12190 = param_4.clearcoat;\n    _12191 = param_4.clearcoat_roughness;\n    _12192 = param_4.sheen_color;\n    _12193 = param_4.sheen_roughness;\n    _12194 = param_4.anisotropy;\n    _12195 = param_4.anisotropy_rotation;\n    _12196 = param_4.specular;\n    _12197 = param_4.ior;\n    _12198 = param_4.specular_color;\n    _12199 = param_4.transmission;\n    _12200 = param_4.thickness;\n    _12201 = param_4.attenuation_color;\n    _12202 = param_4.attenuation_distance;\n    _12203 = param_4.hair;\n    _12204 = param_4.hair_shift;\n    _12205 = param_4.hair_secondary_shift;\n    _12206 = param_4.hair_secondary_color;\n    _12207 = param_4.hair_wrap;\n    _12208 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_12183, _12184, _12185, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208);\n        fa_ground_blend(param_5, param_6);\n        _12183 = param_6.albedo;\n        _12184 = param_6.alpha;\n        _12185 = param_6.normal;\n        _12186 = param_6.metallic;\n        _12187 = param_6.roughness;\n        _12188 = param_6.occlusion;\n        _12189 = param_6.emission;\n        _12190 = param_6.clearcoat;\n        _12191 = param_6.clearcoat_roughness;\n        _12192 = param_6.sheen_color;\n        _12193 = param_6.sheen_roughness;\n        _12194 = param_6.anisotropy;\n        _12195 = param_6.anisotropy_rotation;\n        _12196 = param_6.specular;\n        _12197 = param_6.ior;\n        _12198 = param_6.specular_color;\n        _12199 = param_6.transmission;\n        _12200 = param_6.thickness;\n        _12201 = param_6.attenuation_color;\n        _12202 = param_6.attenuation_distance;\n        _12203 = param_6.hair;\n        _12204 = param_6.hair_shift;\n        _12205 = param_6.hair_secondary_shift;\n        _12206 = param_6.hair_secondary_color;\n        _12207 = param_6.hair_wrap;\n        _12208 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _12152;\n    vec3 param_9 = _12183;\n    vec3 param_10 = _12185;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12183 = param_9;\n    _12185 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_12183, _12184, _12185, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208);\n        vec3 param_12 = _12152;\n        fa_apply_weather(param_11, param_12);\n        _12183 = param_11.albedo;\n        _12184 = param_11.alpha;\n        _12185 = param_11.normal;\n        _12186 = param_11.metallic;\n        _12187 = param_11.roughness;\n        _12188 = param_11.occlusion;\n        _12189 = param_11.emission;\n        _12190 = param_11.clearcoat;\n        _12191 = param_11.clearcoat_roughness;\n        _12192 = param_11.sheen_color;\n        _12193 = param_11.sheen_roughness;\n        _12194 = param_11.anisotropy;\n        _12195 = param_11.anisotropy_rotation;\n        _12196 = param_11.specular;\n        _12197 = param_11.ior;\n        _12198 = param_11.specular_color;\n        _12199 = param_11.transmission;\n        _12200 = param_11.thickness;\n        _12201 = param_11.attenuation_color;\n        _12202 = param_11.attenuation_distance;\n        _12203 = param_11.hair;\n        _12204 = param_11.hair_shift;\n        _12205 = param_11.hair_secondary_shift;\n        _12206 = param_11.hair_secondary_color;\n        _12207 = param_11.hair_wrap;\n        _12208 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12183;\n    }\n    else\n    {\n        vec3 _11788 = _12185;\n        vec3 _11789 = normalize(_11788);\n        bool _11795 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11801;\n        if (_11795)\n        {\n            _11801 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11801 = _11795;\n        }\n        if (_11801)\n        {\n            vec3 param_13 = _11789;\n            vec3 param_14 = _11717;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12185 = _11789;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing);\n        Surface param_16 = Surface(_12183, _12184, _11789, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208);\n        vec3 _11816 = lighting(param_15, param_16);\n        result = _11816;\n    }\n    vec3 _11820 = result;\n    vec3 _11821 = _11820 + _12189;\n    result = _11821;\n    vec3 param_17 = _11821;\n    vec3 param_18 = fa_world_pos;\n    vec3 _11827 = fa_shadow_debug(param_17, param_18);\n    result = _11827;\n    vec3 param_19 = _11827;\n    result = fa_pv_debug(param_19);\n    bool _11833 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11840;\n    if (!_11833)\n    {\n        _11840 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11840 = _11833;\n    }\n    if (_11840)\n    {\n        bool _11856;\n        if (_11696)\n        {\n            _11856 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11856 = _11696;\n        }\n        vec4 _11857;\n        if (_11856)\n        {\n            _11857 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11857 = fa_mesh_fs_params[0];\n        }\n        vec3 _11867 = fa_world_pos - _11857.xyz;\n        float _11873 = dot(_11867, fa_mesh_fs_params[9].xyz);\n        bool _11877 = fa_mesh_fs_params[9].w > 0.5;\n        float _11878;\n        if (_11877)\n        {\n            _11878 = _11873;\n        }\n        else\n        {\n            _11878 = length(_11867);\n        }\n        float _11890 = _11878 - fa_mesh_fs_params[8].x;\n        if (_11890 > 0.0)\n        {\n            float _11899 = fa_mesh_fs_params[7].w * _11890;\n            float tau = _11899 * _11899;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11915;\n                if (_11877)\n                {\n                    _11915 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11873);\n                }\n                else\n                {\n                    bool _11935;\n                    if (_11696)\n                    {\n                        _11935 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11935 = _11696;\n                    }\n                    vec4 _11936;\n                    if (_11935)\n                    {\n                        _11936 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11936 = fa_mesh_fs_params[0];\n                    }\n                    _11915 = _11936.y;\n                }\n                float _11955 = mix(_11915, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11878, 0.0, 1.0));\n                float _11959 = fa_world_pos.y - _11955;\n                float _11964 = _11955 - fa_mesh_fs_params[8].z;\n                float _11969 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11972 = _11964 <= 0.0;\n                bool _11973 = !_11972;\n                bool _11979;\n                if (_11973)\n                {\n                    _11979 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11979 = _11972;\n                }\n                float _11980;\n                if (_11979)\n                {\n                    _11980 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11980 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11964, 80.0));\n                }\n                bool _12007;\n                if (_11973)\n                {\n                    _12007 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12007 = _11972;\n                }\n                float _12008;\n                if (_12007)\n                {\n                    _12008 = fa_mesh_fs_params[8].y * _11964;\n                }\n                else\n                {\n                    _12008 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11964, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12033 = _11969 <= 0.0;\n                bool _12040;\n                if (!_12033)\n                {\n                    _12040 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12040 = _12033;\n                }\n                float _12041;\n                if (_12040)\n                {\n                    _12041 = fa_mesh_fs_params[8].y * _11969;\n                }\n                else\n                {\n                    _12041 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11969, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12068;\n                if (abs(_11959) < 0.001000000047497451305389404296875)\n                {\n                    _12068 = _11980;\n                }\n                else\n                {\n                    _12068 = (_12041 - _12008) / _11959;\n                }\n                tau += (_11890 * max(_12068, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11878 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _12138 = fa_retro_depth(param_20);\n        result = _12138;\n    }\n    fa_frag_color = vec4(result, _12184);\n}\n\n",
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
            "inst_name": "_755",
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
            "inst_name": "_2431",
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
            "inst_name": "_7650",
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
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _757 = _595.world_pos;\n    fa_world_pos = _757;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_757, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_755",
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
            "inst_name": "_2431",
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
            "inst_name": "_7650",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_755",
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
            "inst_name": "_2431",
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
            "inst_name": "_7650",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1029 = _854.world_pos;\n    fa_world_pos = _1029;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1029, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_755",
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
            "inst_name": "_2431",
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
            "inst_name": "_7650",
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1962 = base_t;\n    _1962.x = _802.x;\n    _1962.y = _802.y;\n    _1962.z = _802.z;\n    base_t = _1962;\n    vec4 _817 = (_1962 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1894 = i.world_normal;\n    vec2 _1917 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1917 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1971 = _975;\n            _1971.x = _977.x;\n            _1971.y = _977.y;\n            m = _1971;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1971;\n            _1894 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1975 = mrt;\n    _1975.x = _1103.x;\n    _1975.y = _1103.y;\n    _1975.z = _1103.z;\n    mrt = _1975;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1899 = fa_mesh_fs_params[20].x;\n    float _1900 = fa_mesh_fs_params[20].y;\n    float _1903 = fa_mesh_fs_params[20].z;\n    float _1902 = fa_mesh_fs_params[21].w;\n    float _1905 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1899 *= _1243.y;\n            _1900 *= _1243.z;\n            _1902 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1903 *= mrt.x;\n            _1905 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1894, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1379), _1899, _1900, fa_mesh_fs_params[21].xyz, _1902, _1903, fa_mesh_fs_params[20].w, _1905, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1917);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1765 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1765 = -_1765;\n    }\n    vec2 param = fa_uv;\n    vec2 _1547 = fa_retro_uv(param);\n    bool _1555 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    vec4 _1564;\n    if (_1563)\n    {\n        _1564 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1564 = fa_mesh_fs_params[0];\n    }\n    vec3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1592 = normalize(param_3.normal);\n    vec3 _1607 = normalize(vec3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    vec2 e = _1607.xy / vec2((abs(_1607.x) + abs(_1607.y)) + abs(_1619));\n    if (_1619 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1118 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1118, 1.0);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1118 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1620 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1620, 1.0);\n    fa_world_pos = _1620;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1620 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
