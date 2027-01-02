{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6524[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8244;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8244 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8244 = uv;\n    }\n    return _8244;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1722 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    bool _1737;\n    if (!_1729)\n    {\n        _1737 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1737 = _1729;\n    }\n    bool _1744;\n    if (!_1737)\n    {\n        _1744 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1744 = _1737;\n    }\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1761 = vec4(world_pos, 1.0);\n    float _1767 = dot(fa_mesh_fs_params[16], _1761);\n    if (!(_1767 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1789 = vec2(dot(fa_mesh_fs_params[14], _1761), dot(fa_mesh_fs_params[15], _1761)) / vec2(_1767);\n    int _1793 = int(fa_mesh_fs_params[18].x);\n    int _1797 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1797) + clamp(int(floor(((_1789.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1797 - 1)) * _1793)) + clamp(int(floor(((_1789.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1793 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1873 = fa_cluster_texel(param);\n    return ivec2(int(_1873.x), int(_1873.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7545 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7548 = fwidth(_7545);\n    bool _7551 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7558;\n    if (!_7551)\n    {\n        _7558 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7558 = _7551;\n    }\n    if (_7558)\n    {\n        fa_rt_slope = min(1.5 * _7548, 0.100000001490116119384765625 * _7545);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7573 = fa_cluster_lookup(param);\n    fa_cl_slot = _7573.x;\n    fa_cl_local = _7573.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7813;\n    if (info.x < 0.0)\n    {\n        _7813 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7813 = info.x;\n    }\n    int _7824 = int(_7813);\n    int param = _7824 + (level >> 1);\n    vec4 _7831 = fa_vt_texel(param);\n    vec2 _7836;\n    if ((level & 1) == 0)\n    {\n        _7836 = _7831.xy;\n    }\n    else\n    {\n        _7836 = _7831.zw;\n    }\n    vec2 _7855 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _7858 = fract(uv);\n    vec2 _7872 = min(floor((_7858 * _7855) * vec2(0.0078125)), ceil(_7855 * vec2(0.0078125)) - vec2(1.0));\n    int _7888 = (int(_7836.x) + (int(_7872.y) * int(_7836.y))) + int(_7872.x);\n    int param_1 = (_7824 + 8) + (_7888 >> 2);\n    vec4 _7896 = fa_vt_texel(param_1);\n    int _7899 = _7888 & 3;\n    float _7903;\n    if (_7899 == 0)\n    {\n        _7903 = _7896.x;\n    }\n    else\n    {\n        float _7911;\n        if (_7899 == 1)\n        {\n            _7911 = _7896.y;\n        }\n        else\n        {\n            float _7919;\n            if (_7899 == 2)\n            {\n                _7919 = _7896.z;\n            }\n            else\n            {\n                _7919 = _7896.w;\n            }\n            _7911 = _7919;\n        }\n        _7903 = _7911;\n    }\n    float _7933 = max(_7903 - 1.0, 0.0);\n    float _7938 = floor(_7933 * 0.000244140625);\n    float _7943 = _7933 - (_7938 * 4096.0);\n    float _7947 = floor(_7943 * 0.015625);\n    int _7957 = int(_7938);\n    vec2 _7968 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_7957)), ivec2(1)));\n    return vec4((((vec2(_7943 - (_7947 * 64.0), _7947) * 136.0) + vec2(4.0)) + clamp((_7858 * _7968) - (min(vec2(ivec2(_7872 + vec2(0.5)) >> ivec2(max((_7957 - level), 0))), ceil(_7968 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7968 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _8024 = dx * info.yz;\n    vec2 _8029 = dy * info.yz;\n    float _8033 = dot(_8024, _8024);\n    float _8037 = dot(_8029, _8029);\n    float _8058 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8067 = clamp((0.5 * log2(max(max(min(_8033, _8037), max(_8033, _8037) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _8058);\n    float _8070 = floor(_8067);\n    weight = _8067 - _8070;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_8070);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_8070 + 1.0, _8058));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _8097 = dx * tap.zw;\n    vec2 _8102 = dy * tap.zw;\n    float _8110 = max(length(_8097), length(_8102)) * side;\n    float _8114;\n    if (_8110 > 4.0)\n    {\n        _8114 = 4.0 / _8110;\n    }\n    else\n    {\n        _8114 = 1.0;\n    }\n    return vec4(_8097 * _8114, _8102 * _8114);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8156 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8162 = min(_8156, vec2(128.0) - _8156);\n    vec3 _8175 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8183 = bvec3(min(_8162.x, _8162.y) < 2.0);\n    return vec4(vec3(_8183.x ? vec3(0.0).x : _8175.x, _8183.y ? vec3(0.0).y : _8175.y, _8183.z ? vec3(0.0).z : _8175.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8228 = fa_linear_to_srgb(param);\n        c = _8228;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8236 = fa_srgb_to_linear(param_1);\n            c = _8236;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _592;\n    if (i.front_facing)\n    {\n        _592 = i.world_normal;\n    }\n    else\n    {\n        _592 = -i.world_normal;\n    }\n    vec3 _616 = normalize(i.world_tangent.xyz - (_592 * dot(_592, i.world_tangent.xyz)));\n    vec3 _643 = normalize(((_616 * m.x) + ((cross(_592, _616) * i.world_tangent.w) * m.y)) + (_592 * m.z));\n    vec3 _646;\n    if (i.front_facing)\n    {\n        _646 = _643;\n    }\n    else\n    {\n        _646 = -_643;\n    }\n    return _646;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8373 = dFdx(i.uv);\n    vec2 _8377 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8373;\n        vec2 param_3 = _8377;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8373;\n        vec2 param_9 = _8377;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8417 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8373;\n        vec2 param_13 = _8377;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8428 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8417.xy, _8417.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8428.xy, _8428.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8487 = fa_tex_fix(param_21, param_22);\n    vec4 _13945 = base_t;\n    _13945.x = _8487.x;\n    _13945.y = _8487.y;\n    _13945.z = _8487.z;\n    base_t = _13945;\n    vec4 _8501 = (_13945 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13636 = i.world_normal;\n    vec2 _13659 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8521 = dFdx(i.uv);\n        vec2 _8525 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8521;\n            vec2 param_26 = _8525;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8521;\n            vec2 param_32 = _8525;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8564 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8521;\n            vec2 param_36 = _8525;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8575 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8564.xy, _8564.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8575.xy, _8575.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8634 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8634 * 2.0) - vec3(1.0);\n        bool _8641 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8648;\n        if (_8641)\n        {\n            _8648 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8648 = _8641;\n        }\n        if (_8648)\n        {\n            _13659 = m.xy;\n        }\n        else\n        {\n            vec3 _8657 = m;\n            vec2 _8659 = _8657.xy * fa_mesh_fs_params[6].x;\n            vec3 _13954 = _8657;\n            _13954.x = _8659.x;\n            _13954.y = _8659.y;\n            m = _13954;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _13954;\n            _13636 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8673 = dFdx(i.uv);\n    vec2 _8677 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8673;\n        vec2 param_51 = _8677;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8673;\n        vec2 param_57 = _8677;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8716 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8673;\n        vec2 param_61 = _8677;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8727 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8716.xy, _8716.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8727.xy, _8727.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8785 = fa_tex_fix(param_69, param_70);\n    vec4 _13958 = mrt;\n    _13958.x = _8785.x;\n    _13958.y = _8785.y;\n    _13958.z = _8785.z;\n    mrt = _13958;\n    vec2 _8809 = dFdx(i.uv);\n    vec2 _8813 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8809;\n        vec2 param_74 = _8813;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8809;\n        vec2 param_80 = _8813;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8852 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8809;\n        vec2 param_84 = _8813;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8863 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8852.xy, _8852.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8863.xy, _8863.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8922 = fa_tex_fix(param_92, param_93);\n    vec2 _8934 = dFdx(i.uv);\n    vec2 _8938 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8934;\n        vec2 param_97 = _8938;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8934;\n        vec2 param_103 = _8938;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8977 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8934;\n        vec2 param_107 = _8938;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8988 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8977.xy, _8977.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8988.xy, _8988.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _9058 = fa_tex_fix(param_115, param_116);\n    float _13641 = fa_mesh_fs_params[20].x;\n    float _13642 = fa_mesh_fs_params[20].y;\n    float _13645 = fa_mesh_fs_params[20].z;\n    float _13644 = fa_mesh_fs_params[21].w;\n    float _13647 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13641 *= _8922.y;\n            _13642 *= _8922.z;\n            _13644 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13645 *= mrt.x;\n            _13647 *= mrt.w;\n        }\n    }\n    return Surface(_8501.xyz, _8501.w, _13636, clamp(fa_mesh_fs_params[5].x * _8785.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8785.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8922.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9058), _13641, _13642, fa_mesh_fs_params[21].xyz, _13644, _13645, fa_mesh_fs_params[20].w, _13647, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _13659);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _11920 = fa_light_texel(param);\n    vec2 _11925;\n    if ((level & 1) == 0)\n    {\n        _11925 = _11920.xy;\n    }\n    else\n    {\n        _11925 = _11920.zw;\n    }\n    vec2 _11944 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _11958 = min(floor((uv * _11944) * vec2(0.0078125)), ceil(_11944 * vec2(0.0078125)) - vec2(1.0));\n    int _11974 = (int(_11925.x) + (int(_11958.y) * int(_11925.y))) + int(_11958.x);\n    int param_1 = (base_levels + 8) + (_11974 >> 2);\n    vec4 _11982 = fa_light_texel(param_1);\n    int _11985 = _11974 & 3;\n    float _11989;\n    if (_11985 == 0)\n    {\n        _11989 = _11982.x;\n    }\n    else\n    {\n        float _11997;\n        if (_11985 == 1)\n        {\n            _11997 = _11982.y;\n        }\n        else\n        {\n            float _12005;\n            if (_11985 == 2)\n            {\n                _12005 = _11982.z;\n            }\n            else\n            {\n                _12005 = _11982.w;\n            }\n            _11997 = _12005;\n        }\n        _11989 = _11997;\n    }\n    float _12019 = max(_11989 - 1.0, 0.0);\n    float _12023 = floor(_12019 * 0.000244140625);\n    float _12028 = _12019 - (_12023 * 4096.0);\n    float _12032 = floor(_12028 * 0.015625);\n    int _12042 = int(_12023);\n    vec2 _12053 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(_12042)), ivec2(1)));\n    return vec4(((vec2(_12028 - (_12032 * 64.0), _12032) * 136.0) + vec2(4.0)) + clamp((uv * _12053) - (min(vec2(ivec2(_11958 + vec2(0.5)) >> ivec2(max((_12042 - level), 0))), ceil(_12053 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _12053);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _12103 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _12103 - 1;\n    vec4 _12108 = fa_light_texel(param);\n    int param_1 = _12103;\n    vec4 _12113 = fa_light_texel(param_1);\n    int param_2 = _12103 + 1;\n    vec4 _12118 = fa_light_texel(param_2);\n    int param_3 = _12103 + 2;\n    vec4 _12123 = fa_light_texel(param_3);\n    int param_4 = _12103 + 3;\n    vec4 _12128 = fa_light_texel(param_4);\n    int param_5 = _12103 + 4;\n    vec4 _12133 = fa_light_texel(param_5);\n    vec4 _12139 = vec4(world, 1.0);\n    float _12146 = dot(_12113, _12139);\n    vec3 _12153 = dFdx(world);\n    vec3 _12156 = dFdy(world);\n    vec2 _12161 = _12128.xy;\n    vec2 _12164 = (vec3(dot(_12108, _12139), _12146, dot(_12118, _12139)).xz * _12161) + vec2(0.5);\n    bool _12168 = any(lessThan(_12164, vec2(0.0)));\n    bool _12175;\n    if (!_12168)\n    {\n        _12175 = any(greaterThan(_12164, vec2(1.0)));\n    }\n    else\n    {\n        _12175 = _12168;\n    }\n    if (_12175)\n    {\n        return;\n    }\n    vec3 _12181 = _12108.xyz;\n    vec3 _12185 = _12118.xyz;\n    vec2 _12193 = _12123.yz;\n    vec2 _12194 = (vec2(dot(_12181, _12153), dot(_12185, _12153)) * _12161) * _12193;\n    vec2 _12210 = (vec2(dot(_12181, _12156), dot(_12185, _12156)) * _12161) * _12193;\n    float _12214 = dot(_12194, _12194);\n    float _12218 = dot(_12210, _12210);\n    vec4 param_6 = _12123;\n    int param_7 = int(_12123.x + 0.5);\n    vec2 param_8 = _12164;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_12214, _12218), max(_12214, _12218) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _12128.z - 1.0));\n    vec4 _12251 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _12256 = _12251.xy - vec2(0.5);\n    vec2 _12259 = floor(_12256);\n    ivec2 _12260 = ivec2(_12259);\n    vec2 _12271 = _12256 - _12259;\n    vec4 _12278 = texelFetch(fa_emissive_tex_fa_smp, _12260, 0);\n    vec4 _12286 = texelFetch(fa_emissive_tex_fa_smp, _12260 + ivec2(1, 0), 0);\n    vec4 _12294 = texelFetch(fa_emissive_tex_fa_smp, _12260 + ivec2(0, 1), 0);\n    vec4 _12302 = texelFetch(fa_emissive_tex_fa_smp, _12260 + ivec2(1), 0);\n    ivec2 _12309 = _12260 + ivec2(int(_12123.w + 0.5), 0);\n    vec4 _12311 = texelFetch(fa_emissive_tex_fa_smp, _12309, 0);\n    vec4 _12321 = texelFetch(fa_emissive_tex_fa_smp, _12309 + ivec2(1, 0), 0);\n    vec4 _12331 = texelFetch(fa_emissive_tex_fa_smp, _12309 + ivec2(0, 1), 0);\n    vec4 _12341 = texelFetch(fa_emissive_tex_fa_smp, _12309 + ivec2(1), 0);\n    float _12352 = ((_12278.w * 65280.0) + (_12311.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12361 = ((_12286.w * 65280.0) + (_12321.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12370 = ((_12294.w * 65280.0) + (_12331.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12379 = ((_12302.w * 65280.0) + (_12341.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12386 = _12271.x;\n    float _12394 = _12271.y;\n    float _12397 = _12133.y;\n    float _12412 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_12146 - (_12133.x + (mix(mix(_12352, _12361, _12386), mix(_12370, _12379, _12386), _12394) * _12397))) * _12133.z);\n    if (_12412 <= 0.0)\n    {\n        return;\n    }\n    vec4 _12423 = vec4(_12386);\n    vec4 _12433 = vec4(_12394);\n    vec4 _12434 = mix(mix(_12278, _12286, _12423), mix(_12294, _12302, _12423), _12433);\n    vec4 _12451 = mix(mix(_12311, _12321, _12423), mix(_12331, _12341, _12423), _12433);\n    vec2 _12461 = vec2(1.0) / max(_12161 * _12251.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _12499 = (_12451.xy * 2.0) - vec2(1.0);\n    vec3 _12519 = (normalize(vec3(-((mix(_12361 - _12352, _12379 - _12370, _12394) * _12397) / _12461.x), 1.0, -((mix(_12370 - _12352, _12379 - _12361, _12386) * _12397) / _12461.y))) * sqrt(max(1.0 - dot(_12499, _12499), 0.0))) + vec3(_12499.x, 0.0, _12499.y);\n    vec3 _12544;\n    if (_12128.w > 0.5)\n    {\n        vec3 param_10 = _12434.xyz;\n        float param_11 = 1.0;\n        vec3 _12551 = fa_tex_fix(param_10, param_11);\n        _12544 = _12551;\n    }\n    else\n    {\n        _12544 = _12434.xyz;\n    }\n    vec3 _12557 = vec3(_12412);\n    s.albedo = mix(s.albedo, _12544, _12557);\n    s.normal = normalize(mix(s.normal, normalize(((_12181 * _12519.x) + (_12113.xyz * _12519.y)) + (_12185 * _12519.z)), _12557));\n    s.roughness = mix(s.roughness, _12451.z, _12412);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1953 = rect.zw - rect.xy;\n    vec2 _1957 = _1953 * atlas;\n    vec2 _1961 = ddx * _1957;\n    vec2 _1965 = ddy * _1957;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1953), clamp(0.5 * log2(max(max(dot(_1961, _1961), dot(_1965, _1965)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1998 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2005;\n    if (!_1998)\n    {\n        _2005 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    if (_2005)\n    {\n        return;\n    }\n    vec3 _2011 = dFdx(world_pos);\n    vec3 _2014 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2018 = fa_cluster_texel(param);\n    int _2022 = int(_2018.w);\n    if (_2022 < 1)\n    {\n        return;\n    }\n    int _2032 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2032;\n    vec4 _2036 = fa_light_texel(param_1);\n    vec2 _2039 = _2036.yz;\n    int _2043 = int(_2036.w);\n    int param_2 = _2032 + 1;\n    vec4 _2048 = fa_light_texel(param_2);\n    float _2049 = _2048.x;\n    int _2055 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2059 = int(_2018.z);\n    vec3 _2324;\n    for (int k = 0; k < _2022; k++)\n    {\n        int _2072 = _2059 + k;\n        int param_3 = _2043 + (_2072 >> 2);\n        int _2089 = (_2032 + 2) + (int(fa_light_texel(param_3)[_2072 & 3]) * 7);\n        int param_4 = _2089 + 6;\n        vec4 _2094 = fa_light_texel(param_4);\n        if (((int(_2094.w + 0.5) >> _2055) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2089;\n        vec4 _2109 = fa_light_texel(param_5);\n        int param_6 = _2089 + 1;\n        vec4 _2114 = fa_light_texel(param_6);\n        int param_7 = _2089 + 2;\n        vec4 _2119 = fa_light_texel(param_7);\n        vec3 _2122 = _2109.xyz;\n        float _2127 = dot(_2122, world_pos) + _2109.w;\n        vec3 _2129 = _2114.xyz;\n        float _2134 = dot(_2129, world_pos) + _2114.w;\n        vec3 _2136 = _2119.xyz;\n        float _2141 = dot(_2136, world_pos) + _2119.w;\n        bool _2146 = abs(_2127) > 0.5;\n        bool _2154;\n        if (!_2146)\n        {\n            _2154 = abs(_2134) > 0.5;\n        }\n        else\n        {\n            _2154 = _2146;\n        }\n        bool _2162;\n        if (!_2154)\n        {\n            _2162 = abs(_2141) > 0.5;\n        }\n        else\n        {\n            _2162 = _2154;\n        }\n        if (_2162)\n        {\n            continue;\n        }\n        float _2177 = clamp(dot(geo_normal, normalize(_2136)) * _2094.z, 0.0, 1.0);\n        if (_2177 <= 0.0)\n        {\n            continue;\n        }\n        float _2197 = (clamp((0.5 - abs(_2141)) * 10.0, 0.0, 1.0) * _2177) * _2094.x;\n        vec2 _2205 = vec2(_2127 + 0.5, 0.5 - _2134);\n        vec2 _2215 = vec2(dot(_2122, _2011), dot(_2129, _2011));\n        vec2 _2225 = vec2(dot(_2122, _2014), dot(_2129, _2014));\n        int param_8 = _2089 + 5;\n        vec4 _2230 = fa_light_texel(param_8);\n        int param_9 = _2089 + 3;\n        vec4 _2235 = fa_light_texel(param_9);\n        int param_10 = _2089 + 4;\n        vec4 _2240 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2230.xyz;\n        bool _2250 = _2235.z > _2235.x;\n        if (_2250)\n        {\n            vec4 param_11 = _2235;\n            vec2 param_12 = _2205;\n            vec2 param_13 = _2039;\n            vec2 param_14 = _2215;\n            vec2 param_15 = _2225;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2049 > 0.5) && (_2049 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2276 = fa_dc_to_linear(param_16);\n                vec4 _13737 = tx;\n                _13737.x = _2276.x;\n                _13737.y = _2276.y;\n                _13737.z = _2276.z;\n                tx = _13737;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2197 * tex_a) * _2230.w, 0.0, 1.0)));\n        if (_2240.z > _2240.x)\n        {\n            vec4 param_17 = _2240;\n            vec2 param_18 = _2205;\n            vec2 param_19 = _2039;\n            vec2 param_20 = _2215;\n            vec2 param_21 = _2225;\n            vec4 _2320 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2049 > 1.5)\n            {\n                vec3 param_22 = _2320.xyz;\n                vec3 _2330 = fa_dc_to_srgb(param_22);\n                _2324 = _2330;\n            }\n            else\n            {\n                _2324 = _2320.xyz;\n            }\n            vec3 _2339 = (_2324 * 2.0) - vec3(1.0);\n            vec2 _2344 = _2339.xy * _2094.y;\n            vec3 _2366 = (normalize(_2122) * _2344.x) + (normalize(_2129) * _2344.y);\n            vec3 _2369 = normalize(normal);\n            normal = normalize(mix(_2369, normalize((_2369 * max(_2339.z, 0.0500000007450580596923828125)) + (_2366 - (_2369 * dot(_2369, _2366)))), vec3(clamp(_2197 * (_2250 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9389 = ix < org.x;\n    bool _9398;\n    if (!_9389)\n    {\n        _9398 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9398 = _9389;\n    }\n    bool _9406;\n    if (!_9398)\n    {\n        _9406 = iz < org.y;\n    }\n    else\n    {\n        _9406 = _9398;\n    }\n    bool _9415;\n    if (!_9406)\n    {\n        _9415 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9415 = _9406;\n    }\n    if (_9415)\n    {\n        return 0.0;\n    }\n    int _9425 = ((ix & 31) * 32) + (iz & 31);\n    int _9430 = base + (_9425 >> 2);\n    vec4 _9441 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9430 & 1023, _9430 >> 10), 0);\n    int _9444 = _9425 & 3;\n    float _9448;\n    if (_9444 == 0)\n    {\n        _9448 = _9441.x;\n    }\n    else\n    {\n        float _9456;\n        if (_9444 == 1)\n        {\n            _9456 = _9441.y;\n        }\n        else\n        {\n            float _9464;\n            if (_9444 == 2)\n            {\n                _9464 = _9441.z;\n            }\n            else\n            {\n                _9464 = _9441.w;\n            }\n            _9456 = _9464;\n        }\n        _9448 = _9456;\n    }\n    return float(y < (_9448 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9494 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9499 = _9494.xz - vec2(0.5);\n    vec2 _9502 = floor(_9499);\n    vec2 _9506 = _9499 - _9502;\n    int _9510 = int(_9502.x);\n    int _9514 = int(_9502.y);\n    int _9518 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9526 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9510;\n    int param_1 = _9514;\n    float _9534 = _9494.y;\n    float param_2 = _9534;\n    int param_3 = _9518;\n    ivec2 param_4 = _9526;\n    int _9542 = _9510 + 1;\n    int param_5 = _9542;\n    int param_6 = _9514;\n    float param_7 = _9534;\n    int param_8 = _9518;\n    ivec2 param_9 = _9526;\n    int _9556 = _9514 + 1;\n    int param_10 = _9510;\n    int param_11 = _9556;\n    float param_12 = _9534;\n    int param_13 = _9518;\n    ivec2 param_14 = _9526;\n    int param_15 = _9542;\n    int param_16 = _9556;\n    float param_17 = _9534;\n    int param_18 = _9518;\n    ivec2 param_19 = _9526;\n    float _9586 = _9506.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9586), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9586), _9506.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9176 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9186 = _9176 + vec3(dot(_9176, _9176.yzx + vec3(33.3300018310546875)));\n    return fract((_9186.x + _9186.y) * _9186.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9200 = floor(p);\n    vec2 _9203 = fract(p);\n    vec2 _9211 = (_9203 * _9203) * (vec2(3.0) - (_9203 * 2.0));\n    vec2 _9216 = mod(_9200, vec2(period));\n    vec2 _9223 = mod(_9200 + vec2(1.0), vec2(period));\n    vec2 param = _9216;\n    vec2 param_1 = vec2(_9223.x, _9216.y);\n    float _9235 = _9211.x;\n    vec2 param_2 = vec2(_9216.x, _9223.y);\n    vec2 param_3 = _9223;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9235), mix(fa_hash21(param_2), fa_hash21(param_3), _9235), _9211.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9278 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9278 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9286 = xz * 3.0;\n    vec2 _9292 = mod(floor(_9286), vec2(3840.0));\n    vec2 param = _9292 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9310 = fract(_9286) - vec2(0.5);\n    vec2 param_1 = _9292 + vec2(3.0);\n    vec2 param_2 = _9292 + vec2(29.0);\n    vec2 _9328 = _9310 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9292 + vec2(17.0);\n    float _9340 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9343 = length(_9328);\n    float _9348 = _9343 - (_9340 * 0.3499999940395355224609375);\n    return (_9328 / vec2(max(_9343, 9.9999997473787516355514526367188e-05))) * ((sin(_9348 * 70.0) * (((1.0 - _9340) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9348)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9310.x), abs(_9310.y))))) * _9278);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9602 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9602;\n    float _9606 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9606;\n    float _9610 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9610;\n    if (((_9602 <= 0.0) && (_9606 <= 0.0)) && (_9610 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9628 = 1.0 - fa_shelter(param);\n    float _9630 = wet;\n    float _9631 = _9630 * _9628;\n    wet = _9631;\n    float _9633 = snow;\n    float _9634 = _9633 * _9628;\n    snow = _9634;\n    float _9636 = pud;\n    float _9637 = _9636 * _9628;\n    pud = _9637;\n    if (((_9631 <= 0.0) && (_9634 <= 0.0)) && (_9637 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9652 = s.normal;\n    float _9656 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9652).y);\n    float _9659 = s.metallic;\n    float _9661 = 1.0 - clamp(_9659, 0.0, 1.0);\n    float _9665 = 1.0 - _9656;\n    float _9666 = wet * _9665;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9666) * _9661));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9666);\n    float _9689 = (0.300000011920928955078125 * _9666) * _9661;\n    if (_9689 > s.clearcoat)\n    {\n        s.clearcoat = _9689;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9702;\n    if (pud > 0.0)\n    {\n        _9702 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9702 = 0.0;\n    }\n    if (_9702 > 0.0)\n    {\n        vec2 _9720 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9720 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9720 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9754 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9702) * _9665;\n        if (_9754 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9754));\n            float _9769 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9769 > 0.0)\n            {\n                vec2 param_5 = _9720;\n                float param_6 = _9769;\n                float param_7 = fa_footprint;\n                vec2 _9781 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9781.x, 0.0, _9781.y) * _9754);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9754));\n            s.metallic *= (1.0 - _9754);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9754);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9754);\n            s.clearcoat = max(s.clearcoat, _9754);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9656 * 0.949999988079071044921875));\n    s.metallic *= _9665;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9656);\n    s.clearcoat *= _9665;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _10485 = float(3 << rootLevel);\n    float span = _10485;\n    vec3 _10491 = floor(rel / vec3(_10485));\n    bool _10494 = any(lessThan(_10491, vec3(0.0)));\n    bool _10502;\n    if (!_10494)\n    {\n        _10502 = any(greaterThanEqual(_10491, dims));\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    if (_10502)\n    {\n        return 0;\n    }\n    int _10522 = int((_10491.x + (dims.x * (_10491.y + (dims.y * _10491.z)))) + 0.5);\n    int param = base + (_10522 / 4);\n    int code = int(fa_light_texel(param)[_10522 & 3]);\n    vec3 org = _10491 * span;\n    int _10540 = rootLevel + 2;\n    for (int k = 0; (k < _10540) && (code > 0); k++)\n    {\n        float _10553 = span;\n        float _10554 = _10553 * 0.5;\n        span = _10554;\n        vec3 _10556 = org;\n        vec3 _10561 = step(_10556 + vec3(_10554), rel);\n        org = _10556 + (_10561 * _10554);\n        int _10579 = int(((_10561.x + (2.0 * _10561.y)) + (4.0 * _10561.z)) + 0.5);\n        int param_1 = (base + code) + (_10579 / 4);\n        code = int(fa_light_texel(param_1)[_10579 & 3]);\n    }\n    int _10596;\n    if (code < 0)\n    {\n        _10596 = -code;\n    }\n    else\n    {\n        _10596 = 0;\n    }\n    return _10596;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5629 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5632 = _5629.x;\n    float _5634 = _5629.z;\n    vec2 e = vec2(_5632, _5634);\n    if (_5629.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5634)) * ((_5632 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5632)) * ((_5634 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _10611 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _10619 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _10627 = fa_light_texel(param_2);\n    float _10631 = max(_10611.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10639 = (fa_world_pos - _10611.xyz) / vec3(_10631);\n    int _10646 = region + int(_10627.x + 0.5);\n    int param_3 = _10646;\n    vec3 param_4 = _10639;\n    vec3 param_5 = _10619.xyz;\n    int param_6 = int(_10619.w + 0.5);\n    int _10660 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10660 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _10674 = _10639 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10678 = _10646 + _10660;\n    int param_7 = _10678;\n    vec4 _10680 = fa_light_texel(param_7);\n    bool _10684 = _10680.x < 0.0;\n    int _10687;\n    if (_10684)\n    {\n        _10687 = min(int(_10680.y + 0.5), 8);\n    }\n    else\n    {\n        _10687 = 1;\n    }\n    float _10701 = 0.3257350027561187744140625 * n.y;\n    float _10705 = 0.3257350027561187744140625 * n.z;\n    float _10709 = 0.3257350027561187744140625 * n.x;\n    float _10716 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10723 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10732 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10739 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10752 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10762 = 8 + int(_10627.w);\n    int _10774;\n    float _10930;\n    float _10943;\n    float _10957;\n    for (int i = 0; i < _10687; i++)\n    {\n        if (_10684)\n        {\n            int param_8 = (_10678 + 1) + (i / 4);\n            _10774 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10774 = _10660;\n        }\n        vec4 brick = _10680;\n        if (_10684)\n        {\n            int param_9 = _10646 + _10774;\n            brick = fa_light_texel(param_9);\n        }\n        int _10807 = int(brick.x + 0.5);\n        int _10810 = _10807 & 15;\n        float _10814 = float(1 << _10810);\n        bool _10817 = !_10684;\n        bool _10823;\n        if (_10817)\n        {\n            _10823 = (_10807 & 16) != 0;\n        }\n        else\n        {\n            _10823 = _10817;\n        }\n        bool _10827 = (_10807 & 32) != 0;\n        vec3 spot = _10639;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10684)\n        {\n            vec3 _10836 = spot;\n            vec3 _10845 = clamp(_10836, brick.yzw, brick.yzw + vec3(3.0 * _10814));\n            float _10852 = 1.0 - (length(_10836 - _10845) / _10814);\n            within = _10852;\n            spot = _10845;\n            if (!(_10852 > 0.0))\n            {\n                continue;\n            }\n            float _10862 = 1.0 - within;\n            pull = within / max(_10862 * _10862, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10889 = (spot - brick.yzw) / vec3(_10814);\n        vec3 _10892 = floor(_10889);\n        vec3 _10893 = clamp(_10892, vec3(0.0), vec3(2.0));\n        vec3 _10898 = clamp(_10889 - _10893, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10762; k++)\n        {\n            float _10916 = float(k & 1);\n            float _10920 = float((k >> 1) & 1);\n            float _10924 = float((k >> 2) & 1);\n            if (_10916 > 0.5)\n            {\n                _10930 = _10898.x;\n            }\n            else\n            {\n                _10930 = 1.0 - _10898.x;\n            }\n            if (_10920 > 0.5)\n            {\n                _10943 = _10898.y;\n            }\n            else\n            {\n                _10943 = 1.0 - _10898.y;\n            }\n            if (_10924 > 0.5)\n            {\n                _10957 = _10898.z;\n            }\n            else\n            {\n                _10957 = 1.0 - _10898.z;\n            }\n            float w = (_10930 * _10943) * _10957;\n            vec3 _10971 = _10893 + vec3(_10916, _10920, _10924);\n            int _10984 = int(((_10971.x + (4.0 * _10971.y)) + (16.0 * _10971.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10646 + _10774) + 1) + (_10984 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _11004 = int(blocks[_10984 & 3]);\n            if (_11004 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_11004 < 0))\n            {\n                continue;\n            }\n            vec2 _11031 = vec2(float(_11004 % 102) * 10.0, 1024.0 + (float(_11004 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10827)\n            {\n                vec2 param_11 = _11031 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _11054 = ((_10674 - (brick.yzw + (_10971 * _10814))) * _10631) - moved;\n            float _11057 = length(_11054);\n            if (_11057 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _11066 = _11054 / vec3(_11057);\n                float _11073 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11066, n)) * 0.5);\n                w *= (_11073 * _11073);\n                if (!_10823)\n                {\n                    vec3 param_12 = _11066;\n                    vec2 param_13 = (_11031 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _11094 = fa_gi_fetch(param_13);\n                    float _11101 = min(_11057 / _10627.y, 1.0);\n                    float _11104 = _11094.x;\n                    if (_11101 > _11104)\n                    {\n                        float _11117 = max(_11094.y - (_11104 * _11104), 0.0);\n                        float _11122 = _11101 - _11104;\n                        float _11131 = _11117 / max(_11117 + (_11122 * _11122), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11131 * _11131) * _11131);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _11031 + vec2(0.5, 10.5);\n            vec4 _11151 = fa_gi_fetch(param_14);\n            vec2 param_15 = _11031 + vec2(1.5, 10.5);\n            vec4 _11156 = fa_gi_fetch(param_15);\n            vec2 param_16 = _11031 + vec2(2.5, 10.5);\n            vec4 _11161 = fa_gi_fetch(param_16);\n            vec2 param_17 = _11031 + vec2(3.5, 10.5);\n            vec4 _11166 = fa_gi_fetch(param_17);\n            vec2 param_18 = _11031 + vec2(4.5, 10.5);\n            vec4 _11171 = fa_gi_fetch(param_18);\n            vec2 param_19 = _11031 + vec2(5.5, 10.5);\n            vec4 _11176 = fa_gi_fetch(param_19);\n            vec2 param_20 = _11031 + vec2(6.5, 10.5);\n            here += ((((((((((_11151.xyz * 0.2820948064327239990234375) + (vec3(_11151.w, _11156.xy) * _10701)) + (vec3(_11156.zw, _11161.x) * _10705)) + (_11161.yzw * _10709)) + (_11166.xyz * _10716)) + (vec3(_11166.w, _11171.xy) * _10723)) + (vec3(_11171.zw, _11176.x) * _10732)) + (_11176.yzw * _10739)) + (fa_gi_fetch(param_20).xyz * _10752)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11267 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11267 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11267 / total));\n        weights += _11267;\n        if (_10817 || (_11267 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10892, vec3(1.0)), 2.0);\n        }\n        if (_10684 && (_11267 > strongest))\n        {\n            strongest = _11267;\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _10627.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _11341 = !moving;\n    bool _11348;\n    if (_11341)\n    {\n        _11348 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11348 = _11341;\n    }\n    if (_11348)\n    {\n        return;\n    }\n    vec4 _11353 = slot;\n    float _11355 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11353;\n    spacing = _11355;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _11364 = left * layer.w;\n    bool _11367 = !(left > 0.001000000047497451305389404296875);\n    bool _11374;\n    if (!_11367)\n    {\n        _11374 = !(_11364 > 0.0);\n    }\n    else\n    {\n        _11374 = _11367;\n    }\n    if (_11374)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11364);\n    left -= _11364;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _11392 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _11397 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _11397) && (i < 8); i++)\n    {\n        int param = _11392;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _11439 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _11439;\n        if (!(_11439.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11397 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5609 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5609;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6261 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6266 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6261 > 0.0005000000237487256526947021484375)\n    {\n        if (_6266)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6261;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6261;\n        }\n    }\n    bool _6316 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6316)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6347 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6347)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6266 || _6316) || _6347)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9870 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9875 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9880 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9885 = fa_light_texel(param_3);\n    bool _9888 = _9885.z < 0.5;\n    bool _9896;\n    if (!_9888)\n    {\n        _9896 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9896 = _9888;\n    }\n    if (_9896)\n    {\n        return vec3(0.0);\n    }\n    float _9903 = max(_9870.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9906 = _9875.xyz;\n    vec3 _9910 = _9870.xyz;\n    vec3 _9914 = (fa_world_pos - _9910) / vec3(_9903);\n    vec3 _9923 = min(_9914 + vec3(0.5), (_9906 - vec3(0.5)) - _9914);\n    float _9932 = min(_9923.x, min(_9923.y, _9923.z));\n    if (!(_9932 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9947 = _9906 - vec3(1.0);\n    vec3 _9948 = clamp(_9914, vec3(0.0), _9947);\n    vec3 _9956 = min(floor(_9948), max(_9906 - vec3(2.0), vec3(0.0)));\n    vec3 _9960 = _9948 - _9956;\n    vec3 _9971 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9903));\n    int _9976 = int(_9880.y + 0.5);\n    float _9981 = 0.3257350027561187744140625 * n.y;\n    float _9985 = 0.3257350027561187744140625 * n.z;\n    float _9989 = 0.3257350027561187744140625 * n.x;\n    float _9996 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10003 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10012 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10019 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10032 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10039 = 8 + int(_9885.w);\n    float _10066;\n    float _10079;\n    float _10093;\n    for (int k = 0; k < _10039; k++)\n    {\n        float _10052 = float(k & 1);\n        float _10056 = float((k >> 1) & 1);\n        float _10060 = float((k >> 2) & 1);\n        if (_10052 > 0.5)\n        {\n            _10066 = _9960.x;\n        }\n        else\n        {\n            _10066 = 1.0 - _9960.x;\n        }\n        if (_10056 > 0.5)\n        {\n            _10079 = _9960.y;\n        }\n        else\n        {\n            _10079 = 1.0 - _9960.y;\n        }\n        if (_10060 > 0.5)\n        {\n            _10093 = _9960.z;\n        }\n        else\n        {\n            _10093 = 1.0 - _9960.z;\n        }\n        float _10103 = (_10066 * _10079) * _10093;\n        if (!(_10103 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10116 = min(_9956 + vec3(_10052, _10056, _10060), _9947);\n        int _10136 = int(((_9880.x + _10116.x) + (_9875.x * (_10116.y + (_9875.y * _10116.z)))) + 0.5);\n        vec2 _10150 = vec2(float(_10136 % _9976) * 10.0, 1024.0 + (float(_10136 / _9976) * 11.0));\n        vec2 param_4 = _10150 + vec2(9.5, 10.5);\n        vec4 _10158 = fa_gi_fetch(param_4);\n        bool _10161 = _10158.y < 0.5;\n        bool _10170;\n        if (!_10161)\n        {\n            _10170 = _10158.x > _9885.y;\n        }\n        else\n        {\n            _10170 = _10161;\n        }\n        if (_10170)\n        {\n            continue;\n        }\n        vec3 _10182 = _9971 - (_9910 + (_10116 * _9903));\n        float _10185 = length(_10182);\n        vec3 _10191 = _10182 / vec3(max(_10185, 9.9999997473787516355514526367188e-05));\n        float _10201 = max(9.9999997473787516355514526367188e-05, (dot(-_10191, n) + 1.0) * 0.5);\n        float w = _10103 * (_10201 * _10201);\n        vec3 param_5 = _10191;\n        vec2 param_6 = (_10150 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10220 = fa_gi_fetch(param_6);\n        float _10227 = _10185 / max(_9880.z, 9.9999997473787516355514526367188e-05);\n        float _10230 = _10220.x;\n        if (_10227 > _10230)\n        {\n            float _10243 = max(_10220.y - (_10230 * _10230), 0.0);\n            float _10248 = _10227 - _10230;\n            float _10257 = _10243 / max(_10243 + (_10248 * _10248), 9.9999999600419720025001879548654e-13);\n            w *= ((_10257 * _10257) * _10257);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10150 + vec2(0.5, 10.5);\n        vec2 param_8 = _10150 + vec2(1.5, 10.5);\n        vec2 param_9 = _10150 + vec2(2.5, 10.5);\n        vec2 param_10 = _10150 + vec2(3.5, 10.5);\n        vec2 param_11 = _10150 + vec2(4.5, 10.5);\n        vec2 param_12 = _10150 + vec2(5.5, 10.5);\n        vec2 param_13 = _10150 + vec2(6.5, 10.5);\n        vec2 param_14 = _10150 + vec2(7.5, 10.5);\n        vec2 param_15 = _10150 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9981)) + (fa_gi_fetch(param_9).xyz * _9985)) + (fa_gi_fetch(param_10).xyz * _9989)) + (fa_gi_fetch(param_11).xyz * _9996)) + (fa_gi_fetch(param_12).xyz * _10003)) + (fa_gi_fetch(param_13).xyz * _10012)) + (fa_gi_fetch(param_14).xyz * _10019)) + (fa_gi_fetch(param_15).xyz * _10032)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9932 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10382;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10382 = _9885.x;\n    }\n    else\n    {\n        _10382 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9880.w * _10382);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _10402 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10410;\n    if (_10402)\n    {\n        _10410 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10410 = _10402;\n    }\n    vec4 _10411;\n    if (_10410)\n    {\n        _10411 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10411 = fa_mesh_fs_params[0];\n    }\n    vec3 _10423 = normalize(_10411.xyz - fa_world_pos);\n    int _10428 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10433 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10433) && (k < 8); k++)\n    {\n        int param = _10428 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10423;\n        vec3 _10458 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10463 = param_3 * left;\n        acc += (_10458 * _10463);\n        left -= _10463;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _11739 = 1.0 - fa_pv_cover;\n    float left = _11739;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_11739 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _11754 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _11754;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11795 = vec4(fa_world_pos, 1.0);\n        vec2 _11814 = vec2(dot(fa_mesh_fs_params[26], _11795), dot(fa_mesh_fs_params[27], _11795)) / vec2(max(dot(fa_mesh_fs_params[28], _11795), 9.9999997473787516355514526367188e-05));\n        float _11823;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11823 = (_11814.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11823 = 0.5 - (_11814.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11814.x * 0.5) + 0.5, _11823) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6449 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6457 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6460 = int(_6449);\n    int _6463 = int(_6457);\n    float _6473 = _6457 - float(_6463);\n    int _6528 = (_6460 * 9) + _6463;\n    int _6548 = ((_6460 + 1) * 9) + _6463;\n    return mix(mix(_6524[_6528], _6524[_6528 + 1], _6473), mix(_6524[_6548], _6524[_6548 + 1], _6473), _6449 - float(_6460));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13460 = false;\n    float _13461 = 1.0;\n    float _13462 = 1.0;\n    float _13463 = 1.0;\n    float _13464 = 0.0;\n    float _13465 = 0.0;\n    float _13466 = 0.0;\n    float _13467 = 0.0;\n    float _13469 = 1.0;\n    bool _13470 = false;\n    vec3 _13471 = vec3(0.0);\n    float _13472 = 1.0;\n    float _13473 = 1.0;\n    float _13474 = 1.0;\n    float _13475 = 0.0;\n    float _13476 = 0.0;\n    vec3 _13477 = vec3(1.0, 0.0, 0.0);\n    vec3 _13478 = vec3(0.0, 0.0, 1.0);\n    float _13479 = 1.0;\n    float _13480 = 1.0;\n    bool _13481 = false;\n    float _13482 = 0.0;\n    vec3 _13483 = vec3(1.0, 0.0, 0.0);\n    float _13484 = 0.0;\n    float _13485 = 0.0;\n    vec3 _13486 = vec3(1.0);\n    float _13487 = 0.0;\n    float _6607 = clamp(s.specular, 0.0, 1.0);\n    float _6611 = clamp(s.ior, 1.0, 3.0);\n    bool _6616 = (_6607 != 1.0) || (_6611 != 1.5);\n    bool _6624;\n    if (!_6616)\n    {\n        _6624 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6624 = _6616;\n    }\n    if (_6624)\n    {\n        float _6632 = (_6611 - 1.0) / (_6611 + 1.0);\n        f0 = mix(min(vec3(_6632 * _6632) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6607, s.albedo, vec3(metallic));\n        _13461 = mix(_6607, 1.0, metallic);\n        _13460 = true;\n    }\n    float _6659 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6659 > 0.0)\n    {\n        float _6667 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13464 = _6659;\n        _13465 = _6667;\n        float _6674 = _6667 * _6667;\n        _13466 = _6674;\n        _13467 = _6674 * _6674;\n        float _6686 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13469 = _6686;\n        _13462 = 1.0 - (_6659 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6686, 0.0, 1.0), 5.0))));\n        _13460 = true;\n    }\n    vec3 _6705 = max(s.sheen_color, vec3(0.0));\n    float _6714 = max(_6705.x, max(_6705.y, _6705.z));\n    if (_6714 > 0.0)\n    {\n        float _6722 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13470 = true;\n        _13471 = _6705;\n        _13472 = _6722;\n        _13473 = _6722 * _6722;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6722;\n        float _6739 = fa_sheen_albedo(param, param_1);\n        _13475 = _6739;\n        _13474 = 1.0 - min(_6714 * _6739, 1.0);\n        _13460 = true;\n    }\n    _13463 = _13462 * _13474;\n    float _6758 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6758 != 0.0)\n    {\n        vec3 _6773 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6773;\n        if (dot(_6773, _6773) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6785 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6785.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6785.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6785.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6789 = t;\n        vec3 _6790 = normalize(_6789);\n        t = _6790;\n        vec3 _6815 = normalize((_6790 * cos(s.anisotropy_rotation)) + ((cross(n, _6790) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13477 = _6815;\n        _13478 = cross(n, _6815);\n        float _6825 = roughness * roughness;\n        float _6831 = mix(_6825, 1.0, _6758 * _6758);\n        bool _6833 = _6758 > 0.0;\n        _13479 = _6833 ? _6831 : _6825;\n        _13480 = _6833 ? _6825 : _6831;\n        _13476 = _6758;\n        _13460 = true;\n    }\n    float _6850 = clamp(s.hair, 0.0, 1.0);\n    if (_6850 > 0.0)\n    {\n        vec3 _6865 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6865;\n        if (dot(_6865, _6865) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6876 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6876.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6876.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6876.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6880 = t_1;\n        vec3 _6881 = normalize(_6880);\n        t_1 = _6881;\n        vec3 _6890 = cross(n, _6881) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13483 = normalize((t_1 * s.hair_flow.x) + (_6890 * s.hair_flow.y));\n        }\n        else\n        {\n            _13483 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6890 * sin(s.anisotropy_rotation)));\n        }\n        _13481 = true;\n        _13482 = _6850;\n        _13484 = clamp(s.hair_shift, -1.0, 1.0);\n        _13485 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13486 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13487 = clamp(s.hair_wrap, 0.0, 1.0) * _6850;\n        _13460 = true;\n    }\n    return FaLayers(_13460, _13461, _13462, _13463, _13464, _13465, _13466, _13467, i.world_normal, _13469, _13470, _13471, _13472, _13473, _13474, _13475, _13476, _13477, _13478, _13479, _13480, _13481, _13482, _13483, _13484, _13485, _13486, _13487);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6413 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6416 = _6413.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6416 * _6416, exp2((-9.27999973297119140625) * ndv)) * _6416) + _6413.y)) + _6413.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5848 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5855 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5862 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5868 = dot(bx.xyz, d);\n    float _5872 = dot(by.xyz, d);\n    float _5876 = dot(bz.xyz, d);\n    float _5882;\n    if (_5868 > 9.9999999747524270787835121154785e-07)\n    {\n        _5882 = (1.0 - _5848) / _5868;\n    }\n    else\n    {\n        float _5896;\n        if (_5868 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5896 = ((-1.0) - _5848) / _5868;\n        }\n        else\n        {\n            _5896 = 1000000015047466219876688855040.0;\n        }\n        _5882 = _5896;\n    }\n    float tx = _5882;\n    float _5913;\n    if (_5872 > 9.9999999747524270787835121154785e-07)\n    {\n        _5913 = (1.0 - _5855) / _5872;\n    }\n    else\n    {\n        float _5926;\n        if (_5872 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5926 = ((-1.0) - _5855) / _5872;\n        }\n        else\n        {\n            _5926 = 1000000015047466219876688855040.0;\n        }\n        _5913 = _5926;\n    }\n    float ty = _5913;\n    float _5942;\n    if (_5876 > 9.9999999747524270787835121154785e-07)\n    {\n        _5942 = (1.0 - _5862) / _5876;\n    }\n    else\n    {\n        float _5955;\n        if (_5876 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5955 = ((-1.0) - _5862) / _5876;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0;\n        }\n        _5942 = _5955;\n    }\n    float _5967 = tx;\n    float _5970 = (_5967 > 0.0) ? _5967 : 1000000015047466219876688855040.0;\n    tx = _5970;\n    float _5971 = ty;\n    float _5974 = (_5971 > 0.0) ? _5971 : 1000000015047466219876688855040.0;\n    ty = _5974;\n    float _5984 = min(_5970, min(_5974, (_5942 > 0.0) ? _5942 : 1000000015047466219876688855040.0));\n    if (_5984 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6000 = (fa_world_pos + (d * _5984)) - posw.xyz;\n    vec3 _6005;\n    if (dot(_6000, _6000) > 1.0000000133514319600180897396058e-10)\n    {\n        _6005 = normalize(_6000);\n    }\n    else\n    {\n        _6005 = d;\n    }\n    return _6005;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5681;\n    if (lv == 0)\n    {\n        _5681 = 0.0;\n    }\n    else\n    {\n        _5681 = res + 2.0;\n    }\n    float _5691;\n    if (lv == 0)\n    {\n        _5691 = 0.0;\n    }\n    else\n    {\n        _5691 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5681, _5691)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5737;\n    if (res > 64.5)\n    {\n        _5737 = 5.0;\n    }\n    else\n    {\n        _5737 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5752 = clamp(rough, 0.0, 1.0) * (_5737 - 1.0);\n    int _5759 = int(min(floor(_5752), _5737 - 2.0));\n    float _5764 = _5752 - float(_5759);\n    vec3 param = d;\n    vec2 _5768 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5759;\n    vec2 param_4 = _5768;\n    vec3 _5778 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5764 < 0.00200000009499490261077880859375)\n    {\n        return _5778;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5759 + 1;\n    vec2 param_8 = _5768;\n    return mix(_5778, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5764));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6031 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6035 = _6031 > 0.0005000000237487256526947021484375;\n    bool _6041;\n    if (_6035)\n    {\n        _6041 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6041 = _6035;\n    }\n    if (_6041)\n    {\n        float _6047 = rough * rough;\n        float _6076 = 0.60000002384185791015625 * _6047;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6047)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6076, 0.0500000007450580596923828125 + _6076, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6047 * 0.60000002384185791015625)) * _6031;\n    }\n    vec4 _6140;\n    vec4 _6161;\n    vec4 _6175;\n    vec4 _6189;\n    vec4 _6203;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6031;\n        bool _6130;\n        if (_6035)\n        {\n            _6130 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6130 = _6035;\n        }\n        bool run = _6130;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6140 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6140 = fa_mesh_fs_params[47];\n            }\n            origin = _6140.xy;\n            res = _6140.z;\n            wgt = _6140.w;\n            run = _6140.w > 0.0;\n            if (t == 1)\n            {\n                _6161 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6161 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6175 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6175 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6189 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6189 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6203 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6203 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6161;\n                vec4 param_2 = _6175;\n                vec4 param_3 = _6189;\n                vec4 param_4 = _6203;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6969 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6969, _6969) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6969), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6997;\n            if (L.aniso >= 0.0)\n            {\n                _6997 = L.b;\n            }\n            else\n            {\n                _6997 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6997, v), _6997), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7028 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7028.x) + (vec3(L.f90) * _7028.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7098 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7098.x) + _7098.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7149 = clamp(s.metallic, 0.0, 1.0);\n    float _7153 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7164 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7164;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7149;\n    float param_5 = _7153;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7149));\n    FaLayers _7181 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7181;\n    vec3 param_8 = _7164;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7153;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7475;\n    if (fa_lm.z > 0.5)\n    {\n        _7475 = 0.0;\n    }\n    else\n    {\n        _7475 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7491 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7475 >= 1.0) && (!_7491))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7506 = fa_light_texel(param_1);\n    bool _7521;\n    if (_7491)\n    {\n        _7521 = (int(_7506.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7521 = _7491;\n    }\n    if (_7521)\n    {\n        return 0.0;\n    }\n    bool _7526 = _7475 < 1.0;\n    bool _7532;\n    if (_7526)\n    {\n        _7532 = _7506.w > 0.5;\n    }\n    else\n    {\n        _7532 = _7526;\n    }\n    return _7532 ? _7475 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _952 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _965 = (c - (ru * hx)) - p;\n        vec3 _971 = ru * (2.0 * hx);\n        float _977 = max(dot(_971, _971), 9.9999999392252902907785028219223e-09);\n        float _981 = dot(_965, _971);\n        float t = clamp((-_981) / _977, 0.0, 1.0);\n        if (_952)\n        {\n            float _996 = dot(r, _971);\n            float _1002 = _977 - (_996 * _996);\n            if (abs(_1002) > (9.9999997473787516355514526367188e-06 * _977))\n            {\n                t = clamp(((dot(r, _965) * _996) - _981) / _1002, 0.0, 1.0);\n            }\n        }\n        return (p + _965) + (_971 * t);\n    }\n    vec3 q = p;\n    float _1034 = dot(r, axis);\n    bool _1042;\n    if (_952)\n    {\n        _1042 = abs(_1034) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1042 = _952;\n    }\n    if (_1042)\n    {\n        float _1052 = dot(c - p, axis) / _1034;\n        if (_1052 > 0.0)\n        {\n            q = p + (r * _1052);\n        }\n    }\n    vec3 _1065 = q - c;\n    vec2 xy = vec2(dot(_1065, ru), dot(_1065, uu));\n    if (shape > 0.5)\n    {\n        float _1080 = length(xy);\n        if (_1080 > hx)\n        {\n            xy *= (hx / _1080);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _658 = abs(d);\n    float _660 = _658.x;\n    float _662 = _658.y;\n    bool _663 = _660 >= _662;\n    bool _671;\n    if (_663)\n    {\n        _671 = _660 >= _658.z;\n    }\n    else\n    {\n        _671 = _663;\n    }\n    int _672;\n    if (_671)\n    {\n        _672 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_662 >= _658.z)\n        {\n            _685 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0) ? 4 : 5;\n        }\n        _672 = _685;\n    }\n    return _672;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _871 = dot(d, right);\n    float _875 = dot(d, up);\n    float _886;\n    if (((_871 * _871) + (_875 * _875)) > 1.0000000133514319600180897396058e-10)\n    {\n        _886 = atan(_875, _871) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _886 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_886 - floor(_886)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1118 = fa_light_base(param);\n    bool _1122 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1118;\n    vec4 _1126 = fa_light_texel(param_1);\n    int param_2 = _1118 + 1;\n    vec4 _1131 = fa_light_texel(param_2);\n    float _1134 = _1131.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1144 = _1122 && (_1134 > 2.5);\n    fa_light_is_area = _1144;\n    bool _1146 = _1134 < 0.5;\n    vec3 l;\n    if (_1146)\n    {\n        l = normalize(_1126.xyz);\n        if (_1122)\n        {\n            int param_3 = _1118 + 6;\n            vec4 _1160 = fa_light_texel(param_3);\n            if (_1160.z > 0.5)\n            {\n                int param_4 = _1118 + 4;\n                vec4 _1170 = fa_light_texel(param_4);\n                int param_5 = _1118 + 5;\n                vec4 _1175 = fa_light_texel(param_5);\n                vec2 param_6 = _1160.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1170.xyz) * _1170.w, (-dot(world_pos, _1175.xyz)) * _1175.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1205 = _1126.xyz;\n        vec3 _1207 = _1205 - world_pos;\n        vec3 to_light = _1207;\n        float _1210 = length(_1207);\n        float reach = _1210;\n        bool front = true;\n        if (_1144)\n        {\n            int param_8 = _1118 + 7;\n            reach = max(_1210 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1118 + 4;\n            vec4 _1234 = fa_light_texel(param_9);\n            int param_10 = _1118 + 5;\n            vec4 _1239 = fa_light_texel(param_10);\n            int param_11 = _1118 + 6;\n            vec4 _1244 = fa_light_texel(param_11);\n            float _1245 = _1244.w;\n            int param_12 = _1118 + 2;\n            vec3 _1252 = normalize(fa_light_texel(param_12).xyz);\n            bool _1254 = _1245 > 1.5;\n            bool _1262;\n            if (!_1254)\n            {\n                _1262 = dot(_1252, to_light) < 0.0;\n            }\n            else\n            {\n                _1262 = _1254;\n            }\n            front = _1262;\n            vec3 r = vec3(0.0);\n            bool _1268 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1279;\n            if (_1268)\n            {\n                _1279 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1279 = _1268;\n            }\n            vec4 _1280;\n            if (_1279)\n            {\n                _1280 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1280 = fa_mesh_fs_params[0];\n            }\n            vec3 _1293 = _1280.xyz - world_pos;\n            bool _1297 = dot(n, n) > 0.5;\n            bool _1305;\n            if (_1297)\n            {\n                _1305 = dot(_1293, _1293) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1305 = _1297;\n            }\n            if (_1305)\n            {\n                r = reflect(-normalize(_1293), normalize(n));\n            }\n            vec3 param_13 = _1205;\n            vec3 param_14 = _1252;\n            vec3 param_15 = _1234.xyz;\n            vec3 param_16 = _1239.xyz;\n            float param_17 = _1234.w;\n            float param_18 = _1239.w;\n            float param_19 = _1245;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1341 = length(to_light);\n        dist = _1341;\n        l = to_light / vec3(max(_1341, 9.9999997473787516355514526367188e-05));\n        float _1355 = reach / max(_1126.w, 0.001000000047497451305389404296875);\n        float _1361 = clamp(1.0 - (_1355 * _1355), 0.0, 1.0);\n        float _1363;\n        if (front)\n        {\n            _1363 = _1361 * _1361;\n        }\n        else\n        {\n            _1363 = 0.0;\n        }\n        atten = _1363;\n        bool _1374 = _1134 < 2.5;\n        if ((_1134 > 1.5) && _1374)\n        {\n            int param_22 = _1118 + 2;\n            vec4 _1382 = fa_light_texel(param_22);\n            float _1392 = _1382.w;\n            int param_23 = _1118 + 3;\n            vec4 _1397 = fa_light_texel(param_23);\n            float _1398 = _1397.x;\n            float cos_inner = _1398;\n            if (_1398 > 1.5)\n            {\n                cos_inner = mix(_1392, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1392, cos_inner, dot(-l, normalize(_1382.xyz)));\n        }\n        if (_1122 && (_1134 < 1.5))\n        {\n            int param_24 = _1118 + 6;\n            vec4 _1422 = fa_light_texel(param_24);\n            if (_1422.z > 0.5)\n            {\n                vec3 _1430 = -to_light;\n                int param_25 = _1118 + 4;\n                int param_26 = _1118 + 5;\n                vec3 _1444 = fa_light_texel(param_25).xyz;\n                vec3 _1448 = fa_light_texel(param_26).xyz;\n                vec3 _1457 = vec3(dot(_1430, _1444), dot(_1430, _1448), dot(_1430, cross(_1444, _1448)));\n                vec3 param_27 = _1457;\n                int _1461 = fa_cube_face(param_27);\n                int param_28 = _1461;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1488 = vec2(dot(_1457, cross(param_29, param_30)), dot(_1457, param_30)) / vec2(max(dot(_1457, param_29), 9.9999997473787516355514526367188e-05));\n                int _1492 = _1461 / 3;\n                vec2 param_31 = _1422.xy + (vec2(float(_1461 - (_1492 * 3)), float(_1492)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1488.x), 0.5 - (0.5 * _1488.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1118 + 7;\n            vec4 _1522 = fa_light_texel(param_33);\n            if (_1522.z > 0.5)\n            {\n                int param_34 = _1118 + 2;\n                int param_35 = _1118 + 4;\n                int param_36 = _1118 + 5;\n                vec2 param_37 = _1522.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1122 && _1374)\n            {\n                int param_42 = _1118 + 6;\n                vec4 _1569 = fa_light_texel(param_42);\n                int param_43 = _1118 + 7;\n                vec4 _1574 = fa_light_texel(param_43);\n                bool _1577 = _1569.z > 0.5;\n                bool _1584;\n                if (!_1577)\n                {\n                    _1584 = _1574.z > 0.5;\n                }\n                else\n                {\n                    _1584 = _1577;\n                }\n                if (_1584)\n                {\n                    int param_44 = _1118 + 2;\n                    vec4 _1591 = fa_light_texel(param_44);\n                    vec3 _1595 = normalize(_1591.xyz);\n                    int param_45 = _1118 + 4;\n                    vec4 _1600 = fa_light_texel(param_45);\n                    int param_46 = _1118 + 5;\n                    vec4 _1605 = fa_light_texel(param_46);\n                    if (_1577)\n                    {\n                        vec3 _1613 = -to_light;\n                        float _1620 = _1591.w;\n                        float _1636 = 0.5 / max(dot(_1613, _1595) * (sqrt(max(1.0 - (_1620 * _1620), 0.0)) / max(_1620, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1569.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1613, _1600.xyz) * _1636), 0.5 - (dot(_1613, _1605.xyz) * _1636));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1574.z > 0.5)\n                    {\n                        vec2 param_49 = _1574.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1595;\n                        vec3 param_52 = _1600.xyz;\n                        vec3 param_53 = _1605.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13448 = _1131.xyz * atten;\n    if (_1122)\n    {\n        _13448 *= fa_light_tint;\n    }\n    int _1704;\n    if (_1146)\n    {\n        _1704 = 0;\n    }\n    else\n    {\n        _1704 = ((_1134 > 1.5) && (_1134 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13448, atten, 1.0, dist, _1704);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2448;\n    if (i == 0)\n    {\n        _2448 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2466;\n        if (i == 1)\n        {\n            _2466 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2474;\n            if (i == 2)\n            {\n                _2474 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2474 = fa_shadows[24].w;\n            }\n            _2466 = _2474;\n        }\n        _2448 = _2466;\n    }\n    return _2448;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2917 = fa_vsm_texel(param);\n    int _2920 = entry & 3;\n    float _2923;\n    if (_2920 == 0)\n    {\n        _2923 = _2917.x;\n    }\n    else\n    {\n        float _2931;\n        if (_2920 == 1)\n        {\n            _2931 = _2917.y;\n        }\n        else\n        {\n            float _2939;\n            if (_2920 == 2)\n            {\n                _2939 = _2917.z;\n            }\n            else\n            {\n                _2939 = _2917.w;\n            }\n            _2931 = _2939;\n        }\n        _2923 = _2931;\n    }\n    return _2923;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2966 = 0.125 * exp2(float(level));\n    float _2972 = exp2(float(got - level));\n    float _2995 = _2966 * _2972;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2966)) + vec2(0.5))) / vec2(_2972)) * _2995), _2995, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3014 = 0.125 * exp2(float(level));\n    vec2 _3023 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3014));\n    float _3025 = _3023.x;\n    bool _3026 = _3025 < 0.0;\n    bool _3033;\n    if (!_3026)\n    {\n        _3033 = _3023.y < 0.0;\n    }\n    else\n    {\n        _3033 = _3026;\n    }\n    bool _3040;\n    if (!_3033)\n    {\n        _3040 = _3025 >= 64.0;\n    }\n    else\n    {\n        _3040 = _3033;\n    }\n    bool _3047;\n    if (!_3040)\n    {\n        _3047 = _3023.y >= 64.0;\n    }\n    else\n    {\n        _3047 = _3040;\n    }\n    if (_3047)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3063 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3023)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3063.y * 64) + _3063.x;\n    float _3075 = fa_vsm_entry(param, param_1);\n    if (_3075 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3087 = (int(_3075 + 0.5) >> 14) & 15;\n    if (_3087 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3087;\n        vec2 param_4 = _3023;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3075);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3023 * _3014), _3014, _3075);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3124 = int(found.w + 0.5);\n    int _3132 = (_3124 & 16383) - 1;\n    int _3138 = int(fa_shadows[44].w + 0.5);\n    float _3142 = found.z * 0.0078125;\n    float _3147;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3147 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3147 = found.z * 0.01171875;\n    }\n    float _3160 = _3147 * b.z;\n    int _3186 = _3132 / _3138;\n    vec2 _3197 = vec2(float(_3132 - (_3186 * _3138)), float(_3186)) * 136.0;\n    uv = ((_3197 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3160)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3197 + vec2(0.5)) / fa_shadows[46].xy, (_3197 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3231 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3236;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3236 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3236 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3160)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3236 * (1.0 + (0.5 * b.w))) / _3231), _3142, _3231, ((_3142 * min(b.w, 3.0)) * 0.5) / _3231);\n    fa_vsm_fresh = float(_3124 >> 18);\n    return (_3124 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2764 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2769 = clamp(dot(n, l), 0.0, 1.0);\n    float _2775 = sqrt(1.0 - (_2769 * _2769));\n    float _2783 = min(_2775 / max(_2769, 0.20000000298023223876953125), 4.0);\n    float _2788;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2788 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2788 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2813 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2788 * _2775)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2813.xy;\n    z = vec4(0.0);\n    float _2821 = _2813.x;\n    bool _2824 = _2821 < rect.x;\n    bool _2833;\n    if (!_2824)\n    {\n        _2833 = _2821 > rect.z;\n    }\n    else\n    {\n        _2833 = _2824;\n    }\n    bool _2842;\n    if (!_2833)\n    {\n        _2842 = _2813.y < rect.y;\n    }\n    else\n    {\n        _2842 = _2833;\n    }\n    bool _2851;\n    if (!_2842)\n    {\n        _2851 = _2813.y > rect.w;\n    }\n    else\n    {\n        _2851 = _2842;\n    }\n    bool _2858;\n    if (!_2851)\n    {\n        _2858 = _2813.z > 1.0;\n    }\n    else\n    {\n        _2858 = _2851;\n    }\n    if (_2858)\n    {\n        return false;\n    }\n    float _2867;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2867 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2867 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2813.z - ((_2867 * (1.0 + (0.5 * _2783))) / _2764), fa_shadows[ci * 1 + 20].x, _2764, ((fa_shadows[ci * 1 + 20].x * min(_2783, 3.0)) * 0.5) / _2764);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2507 = fa_shadow_depth(param, param_1);\n    float _2511;\n    if (conv.x < 0.5)\n    {\n        _2511 = _2507;\n    }\n    else\n    {\n        _2511 = (conv.y * conv.z) / (conv.z - (_2507 * (conv.z - conv.y)));\n    }\n    return _2511;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2409;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2409 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2409 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2409, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2557 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2563 = vec2(cos(_2557), sin(_2557));\n    vec2 dir = _2563;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2572;\n        if (k < 0.0)\n        {\n            _2572 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        float _2595 = clamp((_2572 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2613 = sqrt((float(i) + 0.5) * 0.0625) * _2595;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2613));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2627 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2627 < (zr - (_2613 * plane)))\n            {\n                sum += _2627;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2655 = sum / cnt;\n        float _2665;\n        if (k < 0.0)\n        {\n            _2665 = (-k) / max(_2655, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2665 = k;\n        }\n        fa_shadow_want = ((max(zr - _2655, 0.0) * unit) * _2665) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2563;\n    }\n    float lit = 0.0;\n    int _2699 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2699; i_1++)\n    {\n        float _2718 = sqrt((float(i_1) + 0.5) / float(_2699)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2718));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2718 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2699);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4220 = int(fa_shadows[25].x + 0.5);\n    if (_4220 < 1)\n    {\n        return 1.0;\n    }\n    bool _4229 = fa_shadows[29].y > 0.5;\n    float _4239 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4242;\n    if (_4229)\n    {\n        _4242 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4220 - 1;\n        _4242 = fa_shadow_split_at(param);\n    }\n    if (_4239 > _4242)\n    {\n        return 1.0;\n    }\n    int _4264 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4229)\n    {\n        int _4281 = int(fa_shadows[45].w + 0.5);\n        float _4296 = log2(max(((fa_shadows[45].x * _4239) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4301 = clamp(int(floor(_4296)), 0, _4281);\n        own = _4301;\n        if (((fa_shadows[25].y > 0.0) && (_4296 > 0.0)) && (_4301 < _4281))\n        {\n            t = clamp((fract(_4296) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4326 = (_4264 == 2) && (own < _4281);\n        wide = _4326;\n        int _4328;\n        if (_4326)\n        {\n            _4328 = min((own + 2), _4281);\n        }\n        else\n        {\n            _4328 = own;\n        }\n        m = _4328;\n        end = _4281 + 1;\n        tries = _4281 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4344 = _4220 > 1;\n        bool _4351;\n        if (_4344)\n        {\n            _4351 = _4239 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4351 = _4344;\n        }\n        if (_4351)\n        {\n            m = 1;\n        }\n        bool _4355 = _4220 > 2;\n        bool _4362;\n        if (_4355)\n        {\n            _4362 = _4239 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4362 = _4355;\n        }\n        if (_4362)\n        {\n            m = 2;\n        }\n        bool _4366 = _4220 > 3;\n        bool _4373;\n        if (_4366)\n        {\n            _4373 = _4239 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4373 = _4366;\n        }\n        if (_4373)\n        {\n            m = 3;\n        }\n        int _4377 = min(_4220, 4);\n        end = _4377;\n        tries = _4377;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4229)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4413 = clamp(dot(n, l), 0.0, 1.0);\n        float _4419 = sqrt(1.0 - (_4413 * _4413));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4419, min(_4419 / max(_4413, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4512;\n    int _4583;\n    float _4611;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4229)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4466 = fa_vsm_page_at(param_1, param_2);\n            float _4468 = _4466.w;\n            bool _4469 = _4468 >= 0.0;\n            has = _4469;\n            none = (_4468 > (-1.5)) && (!_4469);\n            if (_4469)\n            {\n                vec4 param_3 = _4466;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4489 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4489;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4505 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4505;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4512 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4512 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4264;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4512;\n            float _4554 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4554;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4583 = end;\n            }\n            else\n            {\n                _4583 = m + 1;\n            }\n            m = _4583;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4229)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4611 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4611 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4630 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4611, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4239 - (fa_shadow_split_at(param_29) - _4630)) / _4630, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4229)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4229)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4679 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4239 - (fa_shadows[24].x - _4679)) / _4679, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4700;\n        if ((found + 1) < _4220)\n        {\n            _4700 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4700 = 1.0;\n        }\n        s = mix(s, _4700, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4890 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4896;\n    if (_4890)\n    {\n        _4896 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4896 = _4890;\n    }\n    if (_4896)\n    {\n        float _4910 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4918 = vec4(fa_world_pos, 1.0);\n        float _4924 = dot(fa_mesh_fs_params[28], _4918);\n        if (_4924 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4943 = vec2(dot(fa_mesh_fs_params[26], _4918), dot(fa_mesh_fs_params[27], _4918)) / vec2(_4924);\n            float _4948 = (_4943.x * 0.5) + 0.5;\n            float _4952;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4952 = (_4943.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4952 = 0.5 - (_4943.y * 0.5);\n            }\n            bool _4968 = _4948 >= 0.0;\n            bool _4974;\n            if (_4968)\n            {\n                _4974 = _4948 < 1.0;\n            }\n            else\n            {\n                _4974 = _4968;\n            }\n            bool _4980;\n            if (_4974)\n            {\n                _4980 = _4952 >= 0.0;\n            }\n            else\n            {\n                _4980 = _4974;\n            }\n            bool _4986;\n            if (_4980)\n            {\n                _4986 = _4952 < 1.0;\n            }\n            else\n            {\n                _4986 = _4980;\n            }\n            if (_4986)\n            {\n                ivec2 _5002 = clamp(ivec2(vec2(_4948, _4952) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5010 = texelFetch(fa_screen_tex_fa_shadow_smp, _5002, 0);\n                bool _5013 = _5010.w > 0.5;\n                bool _5029;\n                if (_5013)\n                {\n                    _5029 = abs(_4910 - _5010.x) <= (((0.00200000009499490261077880859375 * _4910) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5029 = _5013;\n                }\n                if (_5029)\n                {\n                    rt_hit = true;\n                    rt_vis = _5010.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5049 = texelFetch(fa_screen_tex_fa_shadow_smp, _5002 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5050 = _5049.x;\n                        if (_5050 < 16777214.0)\n                        {\n                            float param = _5050;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5063 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5063)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5076 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5076;\n    }\n    if (rt_hit)\n    {\n        float _5081;\n        if (_5063)\n        {\n            _5081 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5081 = rt_vis;\n        }\n        return _5081;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5099 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5106 = texelFetch(fa_screen_tex_fa_shadow_smp, _5099, 0);\n    bool _5109 = _5106.w > 0.5;\n    bool _5119;\n    if (_5109)\n    {\n        _5119 = abs(d - _5106.x) <= tol;\n    }\n    else\n    {\n        _5119 = _5109;\n    }\n    if (_5119)\n    {\n        best = min(best, mod(floor(_5106.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5099;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3295 = int(face.y + 0.5);\n    int _3306 = 32 >> _3295;\n    int _3309 = 32 >> ((want < _3295) ? _3295 : want);\n    int n = _3309;\n    vec2 _3321 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3333 = ivec2(clamp(floor(_3321 * float(_3309)), vec2(0.0), vec2(float(_3309 - 1))));\n    ivec2 page = _3333;\n    int _3351 = (((((_3306 * _3306) - (_3309 * _3309)) * 4) / 3) + (_3333.y * _3309)) + _3333.x;\n    int param = int(face.x + 0.5) + (_3351 >> 2);\n    vec4 _3361 = fa_light_texel(param);\n    int _3364 = _3351 & 3;\n    float _3368;\n    if (_3364 == 0)\n    {\n        _3368 = _3361.x;\n    }\n    else\n    {\n        float _3376;\n        if (_3364 == 1)\n        {\n            _3376 = _3361.y;\n        }\n        else\n        {\n            float _3384;\n            if (_3364 == 2)\n            {\n                _3384 = _3361.z;\n            }\n            else\n            {\n                _3384 = _3361.w;\n            }\n            _3376 = _3384;\n        }\n        _3368 = _3376;\n    }\n    if (_3368 < 0.5)\n    {\n        return -1;\n    }\n    int _3403 = int(_3368 + 0.5);\n    int _3407 = (_3403 >> 14) & 15;\n    int _3409 = 32 >> _3407;\n    n = _3409;\n    float _3412 = float(_3409);\n    page = ivec2(clamp(floor(_3321 * _3412), vec2(0.0), vec2(float(_3409 - 1))));\n    int _3424 = (_3403 & 16383) - 1;\n    int _3429 = int(fa_shadows[44].w + 0.5);\n    float _3440 = ((2.0 * face.z) * q.z) / (_3412 * 128.0);\n    float _3445;\n    if (biases.y > 0.0)\n    {\n        _3445 = biases.y;\n    }\n    else\n    {\n        _3445 = 1.5 * _3440;\n    }\n    vec3 _3459 = q + (dq * _3445);\n    float _3467 = _3459.z;\n    int _3487 = _3424 / _3429;\n    vec2 _3497 = vec2(float(_3424 - (_3487 * _3429)), float(_3487)) * 136.0;\n    uv = ((_3497 + vec2(4.0)) + clamp(((((_3459.xy / vec2((2.0 * face.z) * max(_3467, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3497 + vec2(0.5)) / fa_shadows[46].xy, (_3497 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3527;\n    if (biases.x > 0.0)\n    {\n        _3527 = biases.x;\n    }\n    else\n    {\n        _3527 = 1.5 * _3440;\n    }\n    z = vec4(_3467 - (_3527 * (1.0 + (0.5 * biases.z))), _3440, (_3440 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3403 >> 18);\n    return _3407;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3561 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3568;\n    if (!_3561)\n    {\n        _3568 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3568 = _3561;\n    }\n    if (_3568)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3581 = fa_light_texel(param);\n    float _3582 = _3581.x;\n    if (_3582 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3591 = int(_3582 + 0.5);\n    int param_1 = _3591;\n    vec4 _3595 = fa_light_texel(param_1);\n    int param_2 = _3591 + 1;\n    vec4 _3600 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3603 = _3595.y;\n    if (_3603 > 0.0)\n    {\n        float _3620 = 1.0 - smoothstep(0.75 * _3603, _3603, length(world - fa_shadows[27].xyz));\n        fade = _3620;\n        if (_3620 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3628 = _3595.x;\n    bool _3629 = _3628 > 2.5;\n    int face = 0;\n    bool _3633 = _3628 > 3.5;\n    bool _3645;\n    if (!_3633)\n    {\n        bool _3638 = !_3629;\n        bool _3644;\n        if (_3638)\n        {\n            _3644 = _3628 > 1.5;\n        }\n        else\n        {\n            _3644 = _3638;\n        }\n        _3645 = _3644;\n    }\n    else\n    {\n        _3645 = _3633;\n    }\n    if (_3645)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3659 = clamp(dot(n, l), 0.0, 1.0);\n    float _3665 = sqrt(1.0 - (_3659 * _3659));\n    int _3670 = int(_3595.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3629)\n    {\n        int param_4 = _3591 + 2;\n        vec4 _3689 = fa_light_texel(param_4);\n        int param_5 = (_3591 + 3) + face;\n        vec4 _3696 = fa_light_texel(param_5);\n        if (_3696.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3707 = world - lpos;\n        vec3 axis;\n        if (_3633)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3707;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3665;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3591 + 4;\n            vec3 _3737 = fa_light_texel(param_12).xyz;\n            int param_13 = _3591 + 5;\n            vec3 _3743 = fa_light_texel(param_13).xyz;\n            int param_14 = _3591 + 6;\n            vec3 _3749 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3707, _3737), dot(_3707, _3743), dot(_3707, _3749));\n            vec3 _3769 = vec3(dot(n, _3737), dot(n, _3743), dot(n, _3749));\n            axis = _3769;\n            dq = _3769 * _3665;\n        }\n        planes = _3689.xy;\n        bool _3779 = q.z < _3689.x;\n        bool _3788;\n        if (!_3779)\n        {\n            _3788 = q.z > planes.y;\n        }\n        else\n        {\n            _3788 = _3779;\n        }\n        bool _3801;\n        if (!_3788)\n        {\n            _3801 = abs(q.x) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3801 = _3788;\n        }\n        bool _3814;\n        if (!_3801)\n        {\n            _3814 = abs(q.y) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3814 = _3801;\n        }\n        if (_3814)\n        {\n            return 1.0;\n        }\n        float _3821 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3600.xy, min(sqrt(1.0 - (_3821 * _3821)) / max(abs(dot(n, _3707)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3696.xy, _3689.w, 0.0);\n        int _3894 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3689.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3600.z)), int(_3696.z + 0.5), 5);\n        own = _3894;\n        bool _3899 = (_3670 == 2) && (_3894 < 5);\n        wide = _3899;\n        tries = _3899 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3908 = (_3591 + 2) + (face * 6);\n        int param_15 = _3908;\n        int param_16 = _3908 + 1;\n        int param_17 = _3908 + 3;\n        vec4 _3922 = fa_light_texel(param_17);\n        int param_18 = _3908 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3908 + 5;\n        vec4 _3931 = fa_light_texel(param_19);\n        float _3943 = _3931.x * max(dot(_3922, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3960 = clamp(dot(n, _3922.xyz), -1.0, 1.0);\n        float _3979 = min(sqrt(1.0 - (_3960 * _3960)) / max(abs(dot(n, world - lpos)) / max(dot(_3922, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3982 = _3600.y;\n        float _3984;\n        if (_3982 > 0.0)\n        {\n            _3984 = _3982;\n        }\n        else\n        {\n            _3984 = 1.5 * _3943;\n        }\n        vec4 _4004 = vec4(world + (n * (_3984 * _3665)), 1.0);\n        float _4008 = dot(_3922, _4004);\n        if (_4008 < _3931.y)\n        {\n            return 1.0;\n        }\n        vec2 _4025 = vec2(dot(fa_light_texel(param_15), _4004), dot(fa_light_texel(param_16), _4004)) / vec2(_4008);\n        uv = _4025;\n        bool _4030 = _4025.x < rect.x;\n        bool _4039;\n        if (!_4030)\n        {\n            _4039 = uv.x > rect.z;\n        }\n        else\n        {\n            _4039 = _4030;\n        }\n        bool _4048;\n        if (!_4039)\n        {\n            _4048 = uv.y < rect.y;\n        }\n        else\n        {\n            _4048 = _4039;\n        }\n        bool _4057;\n        if (!_4048)\n        {\n            _4057 = uv.y > rect.w;\n        }\n        else\n        {\n            _4057 = _4048;\n        }\n        if (_4057)\n        {\n            return 1.0;\n        }\n        float _4063 = _3600.x;\n        float _4065;\n        if (_4063 > 0.0)\n        {\n            _4065 = _4063;\n        }\n        else\n        {\n            _4065 = 1.5 * _3943;\n        }\n        z = vec4(_4008 - (_4065 * (1.0 + (0.5 * _3979))), _3943, (_3943 * min(_3979, 3.0)) * 0.5, 0.0);\n        planes = _3931.yz;\n    }\n    float s = -1.0;\n    int _4105;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4137;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3629)\n        {\n            if (wide)\n            {\n                _4105 = min((own + 2), 5);\n            }\n            else\n            {\n                _4105 = own;\n            }\n            int param_20 = _4105;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4126 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4126;\n            if (_4126 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4137 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4137 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3670;\n        float param_37 = _3595.w;\n        float param_38 = _4137;\n        float _4180 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4180 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4180;\n        if (_3629)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4200;\n    if (s < 0.0)\n    {\n        _4200 = 1.0;\n    }\n    else\n    {\n        _4200 = mix(1.0, s, fade);\n    }\n    return _4200;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5139 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5145;\n    if (_5139)\n    {\n        _5145 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5145 = _5139;\n    }\n    bool _5151;\n    if (_5145)\n    {\n        _5151 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5151 = _5145;\n    }\n    if (_5151)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5163 = fa_light_texel(param);\n        float _5164 = _5163.z;\n        if (_5164 > 0.5)\n        {\n            traced = true;\n            float _5177 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5182 = fa_rt_slope;\n            float _5183 = ((0.00200000009499490261077880859375 * _5177) + 0.00999999977648258209228515625) + _5182;\n            vec4 _5189 = vec4(world, 1.0);\n            float _5194 = dot(fa_mesh_fs_params[28], _5189);\n            if (_5194 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5211 = vec2(dot(fa_mesh_fs_params[26], _5189), dot(fa_mesh_fs_params[27], _5189)) / vec2(_5194);\n                float _5216 = (_5211.x * 0.5) + 0.5;\n                float _5220;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5220 = (_5211.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5220 = 0.5 - (_5211.y * 0.5);\n                }\n                bool _5236 = _5216 >= 0.0;\n                bool _5242;\n                if (_5236)\n                {\n                    _5242 = _5216 < 1.0;\n                }\n                else\n                {\n                    _5242 = _5236;\n                }\n                bool _5248;\n                if (_5242)\n                {\n                    _5248 = _5220 >= 0.0;\n                }\n                else\n                {\n                    _5248 = _5242;\n                }\n                bool _5254;\n                if (_5248)\n                {\n                    _5254 = _5220 < 1.0;\n                }\n                else\n                {\n                    _5254 = _5248;\n                }\n                if (_5254)\n                {\n                    ivec2 _5261 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5272 = clamp(ivec2(vec2(_5216, _5220) * fa_mesh_fs_params[24].zw), ivec2(0), _5261 - ivec2(1));\n                    bool _5275 = _5164 < 1.5;\n                    float _5276;\n                    if (_5275)\n                    {\n                        _5276 = 1.0;\n                    }\n                    else\n                    {\n                        _5276 = (_5164 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5290 = texelFetch(fa_screen_tex_fa_shadow_smp, _5272, 0);\n                    bool _5293 = _5290.w > 0.5;\n                    bool _5303;\n                    if (_5293)\n                    {\n                        _5303 = abs(_5177 - _5290.x) <= _5183;\n                    }\n                    else\n                    {\n                        _5303 = _5293;\n                    }\n                    if (_5303)\n                    {\n                        best = mod(floor(_5290.z / _5276), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5272;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5272 + ivec2(-1);\n                        ivec2 param_2 = _5261;\n                        float param_3 = _5177;\n                        float param_4 = _5183;\n                        float param_5 = _5276;\n                        float param_6 = best;\n                        float _5328 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5328;\n                        ivec2 param_7 = _5272 + ivec2(0, -1);\n                        ivec2 param_8 = _5261;\n                        float param_9 = _5177;\n                        float param_10 = _5183;\n                        float param_11 = _5276;\n                        float param_12 = _5328;\n                        float _5343 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5343;\n                        ivec2 param_13 = _5272 + ivec2(1, -1);\n                        ivec2 param_14 = _5261;\n                        float param_15 = _5177;\n                        float param_16 = _5183;\n                        float param_17 = _5276;\n                        float param_18 = _5343;\n                        float _5358 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5358;\n                        ivec2 param_19 = _5272 + ivec2(-1, 0);\n                        ivec2 param_20 = _5261;\n                        float param_21 = _5177;\n                        float param_22 = _5183;\n                        float param_23 = _5276;\n                        float param_24 = _5358;\n                        float _5373 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5373;\n                        ivec2 param_25 = _5272 + ivec2(1, 0);\n                        ivec2 param_26 = _5261;\n                        float param_27 = _5177;\n                        float param_28 = _5183;\n                        float param_29 = _5276;\n                        float param_30 = _5373;\n                        float _5388 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5388;\n                        ivec2 param_31 = _5272 + ivec2(-1, 1);\n                        ivec2 param_32 = _5261;\n                        float param_33 = _5177;\n                        float param_34 = _5183;\n                        float param_35 = _5276;\n                        float param_36 = _5388;\n                        float _5403 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5403;\n                        ivec2 param_37 = _5272 + ivec2(0, 1);\n                        ivec2 param_38 = _5261;\n                        float param_39 = _5177;\n                        float param_40 = _5183;\n                        float param_41 = _5276;\n                        float param_42 = _5403;\n                        float _5418 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5418;\n                        ivec2 param_43 = _5272 + ivec2(1);\n                        ivec2 param_44 = _5261;\n                        float param_45 = _5177;\n                        float param_46 = _5183;\n                        float param_47 = _5276;\n                        float param_48 = _5418;\n                        float _5433 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5433;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5452 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5261.x, 0), 0);\n                        float _5456;\n                        if (_5275)\n                        {\n                            _5456 = _5452.y;\n                        }\n                        else\n                        {\n                            float _5464;\n                            if (_5164 < 2.5)\n                            {\n                                _5464 = _5452.z;\n                            }\n                            else\n                            {\n                                _5464 = _5452.w;\n                            }\n                            _5456 = _5464;\n                        }\n                        if (_5456 < 16777214.0)\n                        {\n                            float param_49 = _5456;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5483 = !traced;\n    bool _5490;\n    if (!_5483)\n    {\n        _5490 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5490 = _5483;\n    }\n    if (_5490)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5503 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5503;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7202 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7209;\n    if (!_7202)\n    {\n        _7209 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7209 = _7202;\n    }\n    if (_7209)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7222 = fa_light_texel(param);\n    float _7223 = _7222.y;\n    float len = _7223;\n    if (_7223 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7233 = fa_mesh_fs_params[71].x > 0.0;\n    bool _7241;\n    if (_7233)\n    {\n        _7241 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _7241 = _7233;\n    }\n    vec4 _7242;\n    if (_7241)\n    {\n        _7242 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _7242 = fa_mesh_fs_params[0];\n    }\n    float _7253 = length(world - _7242.xyz);\n    float _7262 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7253);\n    if (_7262 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7268 = len;\n    float _7271 = min(_7268, 0.89999997615814208984375 * dist);\n    len = _7271;\n    float _7276 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7253);\n    float _7281 = _7276 + (0.5 * _7271);\n    vec3 _7287 = world + (gn * _7276);\n    float _7289 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7350;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7304 = (float(k) + _7289) * 0.083333335816860198974609375;\n        vec3 _7312 = _7287 + (l * (_7304 * len));\n        vec4 _7318 = vec4(_7312, 1.0);\n        float _7323 = dot(fa_mesh_fs_params[28], _7318);\n        if (_7323 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7341 = vec2(dot(fa_mesh_fs_params[26], _7318), dot(fa_mesh_fs_params[27], _7318)) / vec2(_7323);\n        float _7345 = _7341.x * 0.5;\n        float _7346 = _7345 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7350 = (_7341.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7350 = 0.5 - (_7341.y * 0.5);\n        }\n        bool _7366 = _7346 < 0.0;\n        bool _7373;\n        if (!_7366)\n        {\n            _7373 = _7346 >= 1.0;\n        }\n        else\n        {\n            _7373 = _7366;\n        }\n        bool _7380;\n        if (!_7373)\n        {\n            _7380 = _7350 < 0.0;\n        }\n        else\n        {\n            _7380 = _7373;\n        }\n        bool _7387;\n        if (!_7380)\n        {\n            _7387 = _7350 >= 1.0;\n        }\n        else\n        {\n            _7387 = _7380;\n        }\n        if (_7387)\n        {\n            break;\n        }\n        vec4 _7411 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7346, _7350) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7411.w < 0.5)\n        {\n            continue;\n        }\n        float _7429 = (dot(fa_mesh_fs_params[29].xyz, _7312) + fa_mesh_fs_params[29].w) - _7411.x;\n        if ((_7429 > _7276) && (_7429 < _7281))\n        {\n            occ = max(occ, (1.0 - (_7304 * _7304)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7346, 0.5 - _7345), min(_7350, 1.0 - _7350))));\n        }\n    }\n    return 1.0 - (occ * _7262);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7599 = fa_baked_keep(param);\n    if (_7599 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7625 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13616 = _7625.color;\n    float _13617 = _7625.attenuation;\n    float _13618 = _7625.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7629 = shadow_always || fa_light_is_area;\n    bool _7636;\n    if (!_7629)\n    {\n        _7636 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7636 = _7629;\n    }\n    bool _7645;\n    if (!_7636)\n    {\n        _7645 = dot(seen, _7625.direction) > 0.0;\n    }\n    else\n    {\n        _7645 = _7636;\n    }\n    bool _7654;\n    if (!_7645)\n    {\n        _7654 = dot(coat, _7625.direction) > 0.0;\n    }\n    else\n    {\n        _7654 = _7645;\n    }\n    bool _7661;\n    if (_7654)\n    {\n        _7661 = _7625.type == 0;\n    }\n    else\n    {\n        _7661 = _7654;\n    }\n    if (_7661 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7625.direction;\n        float _7672 = fa_shadow_factor(param_5, param_6);\n        _13618 = _7672;\n        _13616 = (_13616 * _7672) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7689;\n        if (_7654)\n        {\n            _7689 = _7625.type != 0;\n        }\n        else\n        {\n            _7689 = _7654;\n        }\n        bool _7695;\n        if (_7689)\n        {\n            _7695 = _13617 > 0.0;\n        }\n        else\n        {\n            _7695 = _7689;\n        }\n        if (_7695)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7625.direction;\n            float _7714 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13618 = _7714;\n            _13616 = (_13616 * _7714) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7733;\n    if (_7654)\n    {\n        _7733 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7733 = _7654;\n    }\n    bool _7739;\n    if (_7733)\n    {\n        _7739 = _13617 > 0.0;\n    }\n    else\n    {\n        _7739 = _7733;\n    }\n    if (_7739)\n    {\n        float _7746;\n        if (_7625.type == 0)\n        {\n            _7746 = 1000000000.0;\n        }\n        else\n        {\n            _7746 = _7625._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7625.direction;\n        float param_18 = _7746;\n        float _7764 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13618 *= _7764;\n        _13616 *= _7764;\n    }\n    float _7777 = _13617;\n    float _7778 = _7777 * _7599;\n    _13617 = _7778;\n    vec3 _7782 = _13616;\n    vec3 _7783 = _7782 * _7599;\n    _13616 = _7783;\n    return LightSample(_7625.direction, _7783, _7778, _13618, _7625._distance, _7625.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4744 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4747;\n            if (_4744 == 0)\n            {\n                _4747 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4755;\n                if (_4744 == 1)\n                {\n                    _4755 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4763;\n                    if (_4744 == 2)\n                    {\n                        _4763 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4771;\n                        if (_4744 == 3)\n                        {\n                            _4771 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4781 = bvec3(_4744 == 4);\n                            _4771 = vec3(_4781.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4781.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4781.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4763 = _4771;\n                    }\n                    _4755 = _4763;\n                }\n                _4747 = _4755;\n            }\n            paint = mix(_4747, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4803 = int(fa_shadows[25].x + 0.5);\n    float _4813 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4816 = _4803 > 0;\n    bool _4825;\n    if (_4816)\n    {\n        int param = _4803 - 1;\n        _4825 = _4813 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4825 = _4816;\n    }\n    if (_4825)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4829 = _4803 > 1;\n        bool _4836;\n        if (_4829)\n        {\n            _4836 = _4813 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4836 = _4829;\n        }\n        if (_4836)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4840 = _4803 > 2;\n        bool _4847;\n        if (_4840)\n        {\n            _4847 = _4813 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4847 = _4840;\n        }\n        if (_4847)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4851 = _4803 > 3;\n        bool _4858;\n        if (_4851)\n        {\n            _4858 = _4813 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4858 = _4851;\n        }\n        if (_4858)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11688 = int(fa_pv_info.x + 0.5);\n    vec3 _11692;\n    if (_11688 == 0)\n    {\n        _11692 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _11699;\n        if (_11688 == 1)\n        {\n            _11699 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _11709 = bvec3(_11688 == 2);\n            _11699 = vec3(_11709.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _11709.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _11709.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _11692 = _11699;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11692 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8260 = ivec2(frag) & ivec2(3);\n    int _8263 = _8260.x;\n    int _8266 = _8260.y;\n    int _8267 = _8266 & 1;\n    int _8280 = _8266 >> 1;\n    return (float((4 * ((2 * ((_8263 & 1) ^ _8267)) + _8267)) + ((2 * ((_8263 >> 1) ^ _8280)) + _8280)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8303 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8303)\n    {\n        vec3 param = c;\n        vec3 _8308 = fa_linear_to_srgb(param);\n        c = _8308;\n    }\n    float _8313 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8318;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8328;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8328 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8328 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8328, 0.0);\n        _8318 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8318 = 0.5;\n    }\n    c = floor((c * _8313) + vec3(_8318)) / vec3(_8313);\n    if (_8303)\n    {\n        vec3 param_2 = c;\n        vec3 _8358 = fa_srgb_to_linear(param_2);\n        c = _8358;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13124 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13124 = -_13124;\n    }\n    vec2 param = fa_uv;\n    vec2 _12604 = fa_retro_uv(param);\n    bool _12611 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12619;\n    if (_12611)\n    {\n        _12619 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12619 = _12611;\n    }\n    vec4 _12620;\n    if (_12619)\n    {\n        _12620 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12620 = fa_mesh_fs_params[0];\n    }\n    vec3 _12632 = normalize(_12620.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing);\n    Surface _12640 = fa_standard_surface(param_2);\n    vec3 _13163 = _12640.albedo;\n    float _13164 = _12640.alpha;\n    vec3 _13165 = _12640.normal;\n    float _13166 = _12640.metallic;\n    float _13167 = _12640.roughness;\n    float _13168 = _12640.occlusion;\n    vec3 _13169 = _12640.emission;\n    float _13170 = _12640.clearcoat;\n    float _13171 = _12640.clearcoat_roughness;\n    vec3 _13172 = _12640.sheen_color;\n    float _13173 = _12640.sheen_roughness;\n    float _13174 = _12640.anisotropy;\n    float _13175 = _12640.anisotropy_rotation;\n    float _13176 = _12640.specular;\n    float _13177 = _12640.ior;\n    vec3 _13178 = _12640.specular_color;\n    float _13179 = _12640.transmission;\n    float _13180 = _12640.thickness;\n    vec3 _13181 = _12640.attenuation_color;\n    float _13182 = _12640.attenuation_distance;\n    float _13183 = _12640.hair;\n    float _13184 = _12640.hair_shift;\n    float _13185 = _12640.hair_secondary_shift;\n    vec3 _13186 = _12640.hair_secondary_color;\n    float _13187 = _12640.hair_wrap;\n    vec2 _13188 = _12640.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing);\n    Surface param_4 = _12640;\n    surface(param_3, param_4);\n    _13163 = param_4.albedo;\n    _13164 = param_4.alpha;\n    _13165 = param_4.normal;\n    _13166 = param_4.metallic;\n    _13167 = param_4.roughness;\n    _13168 = param_4.occlusion;\n    _13169 = param_4.emission;\n    _13170 = param_4.clearcoat;\n    _13171 = param_4.clearcoat_roughness;\n    _13172 = param_4.sheen_color;\n    _13173 = param_4.sheen_roughness;\n    _13174 = param_4.anisotropy;\n    _13175 = param_4.anisotropy_rotation;\n    _13176 = param_4.specular;\n    _13177 = param_4.ior;\n    _13178 = param_4.specular_color;\n    _13179 = param_4.transmission;\n    _13180 = param_4.thickness;\n    _13181 = param_4.attenuation_color;\n    _13182 = param_4.attenuation_distance;\n    _13183 = param_4.hair;\n    _13184 = param_4.hair_shift;\n    _13185 = param_4.hair_secondary_shift;\n    _13186 = param_4.hair_secondary_color;\n    _13187 = param_4.hair_wrap;\n    _13188 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188);\n        fa_ground_blend(param_5, param_6);\n        _13163 = param_6.albedo;\n        _13164 = param_6.alpha;\n        _13165 = param_6.normal;\n        _13166 = param_6.metallic;\n        _13167 = param_6.roughness;\n        _13168 = param_6.occlusion;\n        _13169 = param_6.emission;\n        _13170 = param_6.clearcoat;\n        _13171 = param_6.clearcoat_roughness;\n        _13172 = param_6.sheen_color;\n        _13173 = param_6.sheen_roughness;\n        _13174 = param_6.anisotropy;\n        _13175 = param_6.anisotropy_rotation;\n        _13176 = param_6.specular;\n        _13177 = param_6.ior;\n        _13178 = param_6.specular_color;\n        _13179 = param_6.transmission;\n        _13180 = param_6.thickness;\n        _13181 = param_6.attenuation_color;\n        _13182 = param_6.attenuation_distance;\n        _13183 = param_6.hair;\n        _13184 = param_6.hair_shift;\n        _13185 = param_6.hair_secondary_shift;\n        _13186 = param_6.hair_secondary_color;\n        _13187 = param_6.hair_wrap;\n        _13188 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _13124;\n    vec3 param_9 = _13163;\n    vec3 param_10 = _13165;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13163 = param_9;\n    _13165 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188);\n        vec3 param_12 = _13124;\n        fa_apply_weather(param_11, param_12);\n        _13163 = param_11.albedo;\n        _13164 = param_11.alpha;\n        _13165 = param_11.normal;\n        _13166 = param_11.metallic;\n        _13167 = param_11.roughness;\n        _13168 = param_11.occlusion;\n        _13169 = param_11.emission;\n        _13170 = param_11.clearcoat;\n        _13171 = param_11.clearcoat_roughness;\n        _13172 = param_11.sheen_color;\n        _13173 = param_11.sheen_roughness;\n        _13174 = param_11.anisotropy;\n        _13175 = param_11.anisotropy_rotation;\n        _13176 = param_11.specular;\n        _13177 = param_11.ior;\n        _13178 = param_11.specular_color;\n        _13179 = param_11.transmission;\n        _13180 = param_11.thickness;\n        _13181 = param_11.attenuation_color;\n        _13182 = param_11.attenuation_distance;\n        _13183 = param_11.hair;\n        _13184 = param_11.hair_shift;\n        _13185 = param_11.hair_secondary_shift;\n        _13186 = param_11.hair_secondary_color;\n        _13187 = param_11.hair_wrap;\n        _13188 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13163;\n    }\n    else\n    {\n        vec3 _12703 = _13165;\n        vec3 _12704 = normalize(_12703);\n        bool _12710 = fa_mesh_fs_params[54].y > 0.5;\n        bool _12716;\n        if (_12710)\n        {\n            _12716 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12716 = _12710;\n        }\n        if (_12716)\n        {\n            vec3 param_13 = _12704;\n            vec3 param_14 = _12632;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13165 = _12704;\n        vec3 param_15 = _12704;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing);\n        Surface param_17 = Surface(_13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _12739 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12739; ln++)\n        {\n            int param_19 = ln;\n            int _12752 = fa_cl_light(param_19);\n            int param_20 = _12752;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _12752;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _13124;\n            vec3 param_24 = _13124;\n            vec3 param_25 = _13124;\n            bool param_26 = true;\n            LightSample _12773 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing);\n            Surface param_28 = Surface(_13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188);\n            LightSample param_29 = _12773;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _12788 = result;\n    vec3 _12789 = _12788 + _13169;\n    result = _12789;\n    vec3 param_30 = _12789;\n    vec3 param_31 = fa_world_pos;\n    vec3 _12795 = fa_shadow_debug(param_30, param_31);\n    result = _12795;\n    vec3 param_32 = _12795;\n    result = fa_pv_debug(param_32);\n    bool _12801 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12808;\n    if (!_12801)\n    {\n        _12808 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12808 = _12801;\n    }\n    if (_12808)\n    {\n        bool _12824;\n        if (_12611)\n        {\n            _12824 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12824 = _12611;\n        }\n        vec4 _12825;\n        if (_12824)\n        {\n            _12825 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12825 = fa_mesh_fs_params[0];\n        }\n        vec3 _12835 = fa_world_pos - _12825.xyz;\n        float _12841 = dot(_12835, fa_mesh_fs_params[9].xyz);\n        bool _12845 = fa_mesh_fs_params[9].w > 0.5;\n        float _12846;\n        if (_12845)\n        {\n            _12846 = _12841;\n        }\n        else\n        {\n            _12846 = length(_12835);\n        }\n        float _12858 = _12846 - fa_mesh_fs_params[8].x;\n        if (_12858 > 0.0)\n        {\n            float _12867 = fa_mesh_fs_params[7].w * _12858;\n            float tau = _12867 * _12867;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12883;\n                if (_12845)\n                {\n                    _12883 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12841);\n                }\n                else\n                {\n                    bool _12903;\n                    if (_12611)\n                    {\n                        _12903 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _12903 = _12611;\n                    }\n                    vec4 _12904;\n                    if (_12903)\n                    {\n                        _12904 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _12904 = fa_mesh_fs_params[0];\n                    }\n                    _12883 = _12904.y;\n                }\n                float _12923 = mix(_12883, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12846, 0.0, 1.0));\n                float _12927 = fa_world_pos.y - _12923;\n                float _12932 = _12923 - fa_mesh_fs_params[8].z;\n                float _12937 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12940 = _12932 <= 0.0;\n                bool _12941 = !_12940;\n                bool _12947;\n                if (_12941)\n                {\n                    _12947 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12947 = _12940;\n                }\n                float _12948;\n                if (_12947)\n                {\n                    _12948 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12948 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12932, 80.0));\n                }\n                bool _12975;\n                if (_12941)\n                {\n                    _12975 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12975 = _12940;\n                }\n                float _12976;\n                if (_12975)\n                {\n                    _12976 = fa_mesh_fs_params[8].y * _12932;\n                }\n                else\n                {\n                    _12976 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12932, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13001 = _12937 <= 0.0;\n                bool _13008;\n                if (!_13001)\n                {\n                    _13008 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13008 = _13001;\n                }\n                float _13009;\n                if (_13008)\n                {\n                    _13009 = fa_mesh_fs_params[8].y * _12937;\n                }\n                else\n                {\n                    _13009 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12937, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13036;\n                if (abs(_12927) < 0.001000000047497451305389404296875)\n                {\n                    _13036 = _12948;\n                }\n                else\n                {\n                    _13036 = (_13009 - _12976) / _12927;\n                }\n                tau += (_12858 * max(_13036, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_12846 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _13084 = fa_tr_blend;\n    float _13088 = max(_13084, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _13088;\n    if (_13088 > 0.0)\n    {\n        float _13094 = 1.0 - fa_tr_blend;\n        result /= vec3(_13094);\n        _13164 *= _13094;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_33 = result;\n        vec3 _13111 = fa_retro_depth(param_33);\n        result = _13111;\n    }\n    fa_frag_color = vec4(result, _13164);\n}\n\n",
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
            "inst_name": "_785",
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
            "inst_name": "_2460",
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
            "inst_name": "_785",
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
            "inst_name": "_2460",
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
            "inst_name": "_785",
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
            "inst_name": "_2460",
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
            "inst_name": "_785",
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
            "inst_name": "_2460",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _669;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0)\n    {\n        _201 = (-1.0) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    vec4 _220 = fa_vt_texel(param);\n    vec2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    vec2 _246 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _249 = fract(uv);\n    vec2 _264 = min(floor((_249 * _246) * vec2(0.0078125)), ceil(_246 * vec2(0.0078125)) - vec2(1.0));\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    vec4 _289 = fa_vt_texel(param_1);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = max(_297 - 1.0, 0.0);\n    float _332 = floor(_327 * 0.000244140625);\n    float _337 = _327 - (_332 * 4096.0);\n    float _342 = floor(_337 * 0.015625);\n    int _352 = int(_332);\n    vec2 _363 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_352)), ivec2(1)));\n    return vec4((((vec2(_337 - (_342 * 64.0), _342) * 136.0) + vec2(4.0)) + clamp((_249 * _363) - (min(vec2(ivec2(_264 + vec2(0.5)) >> ivec2(max((_352 - level), 0))), ceil(_363 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _363 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _423 = dx * info.yz;\n    vec2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _468 = clamp((0.5 * log2(max(max(min(_432, _436), max(_432, _436) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_471 + 1.0, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _498 = dx * tap.zw;\n    vec2 _503 = dy * tap.zw;\n    float _511 = max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0)\n    {\n        _515 = 4.0 / _511;\n    }\n    else\n    {\n        _515 = 1.0;\n    }\n    return vec4(_498 * _515, _503 * _515);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _557 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _563 = min(_557, vec2(128.0) - _557);\n    vec3 _578 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _588 = bvec3(min(_563.x, _563.y) < 2.0);\n    return vec4(vec3(_588.x ? vec3(0.0).x : _578.x, _588.y ? vec3(0.0).y : _578.y, _588.z ? vec3(0.0).z : _578.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    vec3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    vec3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    vec3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _696 = dFdx(i.uv);\n    vec2 _700 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _696;\n        vec2 param_3 = _700;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _696;\n        vec2 param_9 = _700;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _696;\n        vec2 param_13 = _700;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _742.xy, _742.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _753.xy, _753.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _812 = fa_tex_fix(param_21, param_22);\n    vec4 _1969 = base_t;\n    _1969.x = _812.x;\n    _1969.y = _812.y;\n    _1969.z = _812.z;\n    base_t = _1969;\n    vec4 _827 = (_1969 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1901 = i.world_normal;\n    vec2 _1924 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _849 = dFdx(i.uv);\n        vec2 _853 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _849;\n            vec2 param_26 = _853;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _849;\n            vec2 param_32 = _853;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _849;\n            vec2 param_36 = _853;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _892.xy, _892.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _903.xy, _903.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _962 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_962 * 2.0) - vec3(1.0);\n        bool _969 = fa_mesh_fs_params[58].w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1924 = m.xy;\n        }\n        else\n        {\n            vec3 _985 = m;\n            vec2 _987 = _985.xy * fa_mesh_fs_params[6].x;\n            vec3 _1978 = _985;\n            _1978.x = _987.x;\n            _1978.y = _987.y;\n            m = _1978;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1978;\n            _1901 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1001 = dFdx(i.uv);\n    vec2 _1005 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1001;\n        vec2 param_51 = _1005;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1001;\n        vec2 param_57 = _1005;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1001;\n        vec2 param_61 = _1005;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1044.xy, _1044.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1055.xy, _1055.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1113 = fa_tex_fix(param_69, param_70);\n    vec4 _1982 = mrt;\n    _1982.x = _1113.x;\n    _1982.y = _1113.y;\n    _1982.z = _1113.z;\n    mrt = _1982;\n    vec2 _1139 = dFdx(i.uv);\n    vec2 _1143 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1139;\n        vec2 param_74 = _1143;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1139;\n        vec2 param_80 = _1143;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1139;\n        vec2 param_84 = _1143;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1182.xy, _1182.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1193.xy, _1193.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1253 = fa_tex_fix(param_92, param_93);\n    vec2 _1265 = dFdx(i.uv);\n    vec2 _1269 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1265;\n        vec2 param_97 = _1269;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1265;\n        vec2 param_103 = _1269;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1265;\n        vec2 param_107 = _1269;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1308.xy, _1308.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1319.xy, _1319.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1906 = fa_mesh_fs_params[20].x;\n    float _1907 = fa_mesh_fs_params[20].y;\n    float _1910 = fa_mesh_fs_params[20].z;\n    float _1909 = fa_mesh_fs_params[21].w;\n    float _1912 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1906 *= _1253.y;\n            _1907 *= _1253.z;\n            _1909 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1910 *= mrt.x;\n            _1912 *= mrt.w;\n        }\n    }\n    return Surface(_827.xyz, _827.w, _1901, clamp(fa_mesh_fs_params[5].x * _1113.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1253.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1389), _1906, _1907, fa_mesh_fs_params[21].xyz, _1909, _1910, fa_mesh_fs_params[20].w, _1912, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1924);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1772 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1772 = -_1772;\n    }\n    vec2 param = fa_uv;\n    vec2 _1557 = fa_retro_uv(param);\n    bool _1565 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    vec4 _1574;\n    if (_1573)\n    {\n        _1574 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1574 = fa_mesh_fs_params[0];\n    }\n    vec3 _1587 = normalize(_1574.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1772, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1772, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1602 = normalize(param_3.normal);\n    vec3 _1617 = normalize(vec3(dot(fa_pre_r0, _1602), dot(fa_pre_r1, _1602), dot(fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    vec2 e = _1617.xy / vec2((abs(_1617.x) + abs(_1617.y)) + abs(_1629));\n    if (_1629 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1672 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
