{
  "format": "factoria.shader/1",
  "engine": "0.42.1",
  "template": "be65d94785e7b88e420a6681c0731cf2a704ae732b7e81d255f567111d9d6d75",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _69 = cross(model[1].xyz, model[2].xyz);\n    float _75 = (dot(model[0].xyz, _69) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_69 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _75, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _75), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _160 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _276 = _160.world_pos;\n    fa_world_pos = _276;\n    fa_world_normal = _160.world_normal;\n    fa_world_tangent = _160.world_tangent;\n    fa_uv = _160.uv;\n    fa_vertex_color = _160.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_276, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4946[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1630 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    bool _1645;\n    if (!_1637)\n    {\n        _1645 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1645 = _1637;\n    }\n    bool _1652;\n    if (!_1645)\n    {\n        _1652 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1652 = _1645;\n    }\n    bool _1659;\n    if (!_1652)\n    {\n        _1659 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1669 = vec4(world_pos, 1.0);\n    float _1675 = dot(fa_mesh_fs_params[16], _1669);\n    if (!(_1675 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1697 = vec2(dot(fa_mesh_fs_params[14], _1669), dot(fa_mesh_fs_params[15], _1669)) / vec2(_1675);\n    int _1701 = int(fa_mesh_fs_params[18].x);\n    int _1705 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1705) + clamp(int(floor(((_1697.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1705 - 1)) * _1701)) + clamp(int(floor(((_1697.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1701 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1781 = fa_cluster_texel(param);\n    return ivec2(int(_1781.x), int(_1781.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6608 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6611 = fwidth(_6608);\n    bool _6614 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6621;\n    if (!_6614)\n    {\n        _6621 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6621 = _6614;\n    }\n    if (_6621)\n    {\n        fa_rt_slope = min(1.5 * _6611, 0.100000001490116119384765625 * _6608);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6637 = fa_cluster_lookup(param);\n    fa_cl_slot = _6637.x;\n    fa_cl_local = _6637.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7807 = fa_linear_to_srgb(param);\n        c = _7807;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7815 = fa_srgb_to_linear(param_1);\n            c = _7815;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _537;\n    if (i.front_facing)\n    {\n        _537 = i.world_normal;\n    }\n    else\n    {\n        _537 = -i.world_normal;\n    }\n    vec3 _561 = normalize(i.world_tangent.xyz - (_537 * dot(_537, i.world_tangent.xyz)));\n    vec3 _588 = normalize(((_561 * m.x) + ((cross(_537, _561) * i.world_tangent.w) * m.y)) + (_537 * m.z));\n    vec3 _591;\n    if (i.front_facing)\n    {\n        _591 = _588;\n    }\n    else\n    {\n        _591 = -_588;\n    }\n    return _591;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7847 = fa_tex_fix(param_2, param_3);\n    vec4 _10213 = base_t;\n    _10213.x = _7847.x;\n    _10213.y = _7847.y;\n    _10213.z = _7847.z;\n    base_t = _10213;\n    vec4 _7861 = (_10213 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9960 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7895 = fa_tex_fix(param_6, param_7);\n        vec3 _7898 = (_7895 * 2.0) - vec3(1.0);\n        vec2 _7903 = _7898.xy * fa_mesh_fs_params[6].x;\n        vec3 _10221 = _7898;\n        _10221.x = _7903.x;\n        _10221.y = _7903.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10221;\n        _9960 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7933 = fa_tex_fix(param_12, param_13);\n    vec4 _10224 = mrt;\n    _10224.x = _7933.x;\n    _10224.y = _7933.y;\n    _10224.z = _7933.z;\n    mrt = _10224;\n    vec4 _7963 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7963.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7974 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8006 = fa_tex_fix(param_20, param_21);\n    float _9965 = fa_mesh_fs_params[20].x;\n    float _9966 = fa_mesh_fs_params[20].y;\n    float _9969 = fa_mesh_fs_params[20].z;\n    float _9968 = fa_mesh_fs_params[21].w;\n    float _9971 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9965 *= _7974.y;\n            _9966 *= _7974.z;\n            _9968 *= _7963.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9969 *= mrt.x;\n            _9971 *= mrt.w;\n        }\n    }\n    return Surface(_7861.xyz, _7861.w, _9960, clamp(fa_mesh_fs_params[5].x * _7933.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7933.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7974.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8006), _9965, _9966, fa_mesh_fs_params[21].xyz, _9968, _9969, fa_mesh_fs_params[20].w, _9971, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1861 = rect.zw - rect.xy;\n    vec2 _1865 = _1861 * atlas;\n    vec2 _1869 = ddx * _1865;\n    vec2 _1873 = ddy * _1865;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1861), clamp(0.5 * log2(max(max(dot(_1869, _1869), dot(_1873, _1873)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1906 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1913;\n    if (!_1906)\n    {\n        _1913 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1913 = _1906;\n    }\n    if (_1913)\n    {\n        return;\n    }\n    vec3 _1919 = dFdx(world_pos);\n    vec3 _1922 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1926 = fa_cluster_texel(param);\n    int _1930 = int(_1926.w);\n    if (_1930 < 1)\n    {\n        return;\n    }\n    int _1940 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1940;\n    vec4 _1944 = fa_light_texel(param_1);\n    vec2 _1947 = _1944.yz;\n    int _1951 = int(_1944.w);\n    int param_2 = _1940 + 1;\n    vec4 _1956 = fa_light_texel(param_2);\n    float _1957 = _1956.x;\n    int _1963 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1967 = int(_1926.z);\n    vec3 _2232;\n    for (int k = 0; k < _1930; k++)\n    {\n        int _1980 = _1967 + k;\n        int param_3 = _1951 + (_1980 >> 2);\n        int _1997 = (_1940 + 2) + (int(fa_light_texel(param_3)[_1980 & 3]) * 7);\n        int param_4 = _1997 + 6;\n        vec4 _2002 = fa_light_texel(param_4);\n        if (((int(_2002.w + 0.5) >> _1963) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1997;\n        vec4 _2017 = fa_light_texel(param_5);\n        int param_6 = _1997 + 1;\n        vec4 _2022 = fa_light_texel(param_6);\n        int param_7 = _1997 + 2;\n        vec4 _2027 = fa_light_texel(param_7);\n        vec3 _2030 = _2017.xyz;\n        float _2035 = dot(_2030, world_pos) + _2017.w;\n        vec3 _2037 = _2022.xyz;\n        float _2042 = dot(_2037, world_pos) + _2022.w;\n        vec3 _2044 = _2027.xyz;\n        float _2049 = dot(_2044, world_pos) + _2027.w;\n        bool _2054 = abs(_2035) > 0.5;\n        bool _2062;\n        if (!_2054)\n        {\n            _2062 = abs(_2042) > 0.5;\n        }\n        else\n        {\n            _2062 = _2054;\n        }\n        bool _2070;\n        if (!_2062)\n        {\n            _2070 = abs(_2049) > 0.5;\n        }\n        else\n        {\n            _2070 = _2062;\n        }\n        if (_2070)\n        {\n            continue;\n        }\n        float _2085 = clamp(dot(geo_normal, normalize(_2044)) * _2002.z, 0.0, 1.0);\n        if (_2085 <= 0.0)\n        {\n            continue;\n        }\n        float _2105 = (clamp((0.5 - abs(_2049)) * 10.0, 0.0, 1.0) * _2085) * _2002.x;\n        vec2 _2113 = vec2(_2035 + 0.5, 0.5 - _2042);\n        vec2 _2123 = vec2(dot(_2030, _1919), dot(_2037, _1919));\n        vec2 _2133 = vec2(dot(_2030, _1922), dot(_2037, _1922));\n        int param_8 = _1997 + 5;\n        vec4 _2138 = fa_light_texel(param_8);\n        int param_9 = _1997 + 3;\n        vec4 _2143 = fa_light_texel(param_9);\n        int param_10 = _1997 + 4;\n        vec4 _2148 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2138.xyz;\n        bool _2158 = _2143.z > _2143.x;\n        if (_2158)\n        {\n            vec4 param_11 = _2143;\n            vec2 param_12 = _2113;\n            vec2 param_13 = _1947;\n            vec2 param_14 = _2123;\n            vec2 param_15 = _2133;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1957 > 0.5) && (_1957 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2184 = fa_dc_to_linear(param_16);\n                vec4 _10048 = tx;\n                _10048.x = _2184.x;\n                _10048.y = _2184.y;\n                _10048.z = _2184.z;\n                tx = _10048;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2105 * tex_a) * _2138.w, 0.0, 1.0)));\n        if (_2148.z > _2148.x)\n        {\n            vec4 param_17 = _2148;\n            vec2 param_18 = _2113;\n            vec2 param_19 = _1947;\n            vec2 param_20 = _2123;\n            vec2 param_21 = _2133;\n            vec4 _2228 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1957 > 1.5)\n            {\n                vec3 param_22 = _2228.xyz;\n                vec3 _2238 = fa_dc_to_srgb(param_22);\n                _2232 = _2238;\n            }\n            else\n            {\n                _2232 = _2228.xyz;\n            }\n            vec3 _2247 = (_2232 * 2.0) - vec3(1.0);\n            vec2 _2252 = _2247.xy * _2002.y;\n            vec3 _2274 = (normalize(_2030) * _2252.x) + (normalize(_2037) * _2252.y);\n            vec3 _2277 = normalize(normal);\n            normal = normalize(mix(_2277, normalize((_2277 * max(_2247.z, 0.0500000007450580596923828125)) + (_2274 - (_2277 * dot(_2277, _2274)))), vec3(clamp(_2105 * (_2158 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _626 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _629;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _629 = _626 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _629 = _626 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_629)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4871 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4879 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4882 = int(_4871);\n    int _4885 = int(_4879);\n    float _4895 = _4879 - float(_4885);\n    int _4950 = (_4882 * 9) + _4885;\n    int _4970 = ((_4882 + 1) * 9) + _4885;\n    return mix(mix(_4946[_4950], _4946[_4950 + 1], _4895), mix(_4946[_4970], _4946[_4970 + 1], _4895), _4871 - float(_4882));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9883 = false;\n    float _9884 = 1.0;\n    float _9885 = 1.0;\n    float _9886 = 1.0;\n    float _9887 = 0.0;\n    float _9888 = 0.0;\n    float _9889 = 0.0;\n    float _9890 = 0.0;\n    float _9892 = 1.0;\n    bool _9893 = false;\n    vec3 _9894 = vec3(0.0);\n    float _9895 = 1.0;\n    float _9896 = 1.0;\n    float _9897 = 1.0;\n    float _9898 = 0.0;\n    float _9899 = 0.0;\n    vec3 _9900 = vec3(1.0, 0.0, 0.0);\n    vec3 _9901 = vec3(0.0, 0.0, 1.0);\n    float _9902 = 1.0;\n    float _9903 = 1.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _9884 = mix(_5020, 1.0, metallic);\n        _9883 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9887 = _5073;\n        _9888 = _5081;\n        float _5088 = _5081 * _5081;\n        _9889 = _5088;\n        _9890 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9892 = _5100;\n        _9885 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _9883 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9893 = true;\n        _9894 = _5119;\n        _9895 = _5136;\n        _9896 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _9898 = _5153;\n        _9897 = 1.0 - min(_5128 * _5153, 1.0);\n        _9883 = true;\n    }\n    _9886 = _9885 * _9897;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9900 = _5229;\n        _9901 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _9902 = _5247 ? _5245 : _5239;\n        _9903 = _5247 ? _5239 : _5245;\n        _9899 = _5172;\n        _9883 = true;\n    }\n    return FaLayers(_9883, _9884, _9885, _9886, _9887, _9888, _9889, _9890, i.world_normal, _9892, _9893, _9894, _9895, _9896, _9897, _9898, _9899, _9900, _9901, _9902, _9903);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4038 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4038;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4684 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4689 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4684 > 0.0005000000237487256526947021484375)\n    {\n        if (_4689)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4684;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4684;\n        }\n    }\n    bool _4740 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4740)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4771 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4771)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4689 || _4740) || _4771)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4058 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4061 = _4058.x;\n    float _4063 = _4058.z;\n    vec2 e = vec2(_4061, _4063);\n    if (_4058.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4063)) * ((_4061 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4061)) * ((_4063 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8116 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8121 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8126 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8131 = fa_light_texel(param_3);\n    bool _8134 = _8131.z < 0.5;\n    bool _8142;\n    if (!_8134)\n    {\n        _8142 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8142 = _8134;\n    }\n    if (_8142)\n    {\n        return vec3(0.0);\n    }\n    float _8149 = max(_8116.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8152 = _8121.xyz;\n    vec3 _8156 = _8116.xyz;\n    vec3 _8160 = (fa_world_pos - _8156) / vec3(_8149);\n    vec3 _8169 = min(_8160 + vec3(0.5), (_8152 - vec3(0.5)) - _8160);\n    float _8178 = min(_8169.x, min(_8169.y, _8169.z));\n    if (!(_8178 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8193 = _8152 - vec3(1.0);\n    vec3 _8194 = clamp(_8160, vec3(0.0), _8193);\n    vec3 _8202 = min(floor(_8194), max(_8152 - vec3(2.0), vec3(0.0)));\n    vec3 _8206 = _8194 - _8202;\n    vec3 _8217 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8149));\n    int _8222 = int(_8126.y + 0.5);\n    float _8227 = 0.3257350027561187744140625 * n.y;\n    float _8231 = 0.3257350027561187744140625 * n.z;\n    float _8235 = 0.3257350027561187744140625 * n.x;\n    float _8242 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8249 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8258 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8265 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8278 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8285 = 8 + int(_8131.w);\n    float _8312;\n    float _8325;\n    float _8339;\n    for (int k = 0; k < _8285; k++)\n    {\n        float _8298 = float(k & 1);\n        float _8302 = float((k >> 1) & 1);\n        float _8306 = float((k >> 2) & 1);\n        if (_8298 > 0.5)\n        {\n            _8312 = _8206.x;\n        }\n        else\n        {\n            _8312 = 1.0 - _8206.x;\n        }\n        if (_8302 > 0.5)\n        {\n            _8325 = _8206.y;\n        }\n        else\n        {\n            _8325 = 1.0 - _8206.y;\n        }\n        if (_8306 > 0.5)\n        {\n            _8339 = _8206.z;\n        }\n        else\n        {\n            _8339 = 1.0 - _8206.z;\n        }\n        float _8349 = (_8312 * _8325) * _8339;\n        if (!(_8349 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8362 = min(_8202 + vec3(_8298, _8302, _8306), _8193);\n        int _8382 = int(((_8126.x + _8362.x) + (_8121.x * (_8362.y + (_8121.y * _8362.z)))) + 0.5);\n        vec2 _8397 = vec2(float(_8382 % _8222) * 10.0, 1024.0 + (float(_8382 / _8222) * 11.0));\n        vec2 param_4 = _8397 + vec2(9.5, 10.5);\n        vec4 _8405 = fa_gi_fetch(param_4);\n        bool _8408 = _8405.y < 0.5;\n        bool _8417;\n        if (!_8408)\n        {\n            _8417 = _8405.x > _8131.y;\n        }\n        else\n        {\n            _8417 = _8408;\n        }\n        if (_8417)\n        {\n            continue;\n        }\n        vec3 _8429 = _8217 - (_8156 + (_8362 * _8149));\n        float _8432 = length(_8429);\n        vec3 _8438 = _8429 / vec3(max(_8432, 9.9999997473787516355514526367188e-05));\n        float _8448 = max(9.9999997473787516355514526367188e-05, (dot(-_8438, n) + 1.0) * 0.5);\n        float w = _8349 * (_8448 * _8448);\n        vec3 param_5 = _8438;\n        vec2 param_6 = (_8397 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8467 = fa_gi_fetch(param_6);\n        float _8474 = _8432 / max(_8126.z, 9.9999997473787516355514526367188e-05);\n        float _8477 = _8467.x;\n        if (_8474 > _8477)\n        {\n            float _8490 = max(_8467.y - (_8477 * _8477), 0.0);\n            float _8495 = _8474 - _8477;\n            float _8504 = _8490 / max(_8490 + (_8495 * _8495), 9.9999999600419720025001879548654e-13);\n            w *= ((_8504 * _8504) * _8504);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8397 + vec2(0.5, 10.5);\n        vec2 param_8 = _8397 + vec2(1.5, 10.5);\n        vec2 param_9 = _8397 + vec2(2.5, 10.5);\n        vec2 param_10 = _8397 + vec2(3.5, 10.5);\n        vec2 param_11 = _8397 + vec2(4.5, 10.5);\n        vec2 param_12 = _8397 + vec2(5.5, 10.5);\n        vec2 param_13 = _8397 + vec2(6.5, 10.5);\n        vec2 param_14 = _8397 + vec2(7.5, 10.5);\n        vec2 param_15 = _8397 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8227)) + (fa_gi_fetch(param_9).xyz * _8231)) + (fa_gi_fetch(param_10).xyz * _8235)) + (fa_gi_fetch(param_11).xyz * _8242)) + (fa_gi_fetch(param_12).xyz * _8249)) + (fa_gi_fetch(param_13).xyz * _8258)) + (fa_gi_fetch(param_14).xyz * _8265)) + (fa_gi_fetch(param_15).xyz * _8278)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8178 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8628;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8628 = _8131.x;\n    }\n    else\n    {\n        _8628 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8126.w * _8628);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8652 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8657 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8662 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8662) && (k < 8); k++)\n    {\n        int param = _8657 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8652;\n        vec3 _8687 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8692 = param_3 * left;\n        acc += (_8687 * _8692);\n        left -= _8692;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8721 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8721;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8763 = vec4(fa_world_pos, 1.0);\n        vec2 _8782 = vec2(dot(fa_mesh_fs_params[26], _8763), dot(fa_mesh_fs_params[27], _8763)) / vec2(max(dot(fa_mesh_fs_params[28], _8763), 9.9999997473787516355514526367188e-05));\n        float _8791;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8791 = (_8782.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8791 = 0.5 - (_8782.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8782.x * 0.5) + 0.5, _8791) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6578;\n    if (fa_lm.z > 0.5)\n    {\n        _6578 = 0.0;\n    }\n    else\n    {\n        _6578 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6589 = _6578 < 1.0;\n    bool _6595;\n    if (_6589)\n    {\n        int param = li;\n        _6595 = fa_light_baked(param);\n    }\n    else\n    {\n        _6595 = _6589;\n    }\n    return _6595 ? _6578 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _879 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _892 = (c - (ru * hx)) - p;\n        vec3 _898 = ru * (2.0 * hx);\n        float _904 = max(dot(_898, _898), 9.9999999392252902907785028219223e-09);\n        float _908 = dot(_892, _898);\n        float t = clamp((-_908) / _904, 0.0, 1.0);\n        if (_879)\n        {\n            float _923 = dot(r, _898);\n            float _929 = _904 - (_923 * _923);\n            if (abs(_929) > (9.9999997473787516355514526367188e-06 * _904))\n            {\n                t = clamp(((dot(r, _892) * _923) - _908) / _929, 0.0, 1.0);\n            }\n        }\n        return (p + _892) + (_898 * t);\n    }\n    vec3 q = p;\n    float _961 = dot(r, axis);\n    bool _969;\n    if (_879)\n    {\n        _969 = abs(_961) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _969 = _879;\n    }\n    if (_969)\n    {\n        float _979 = dot(c - p, axis) / _961;\n        if (_979 > 0.0)\n        {\n            q = p + (r * _979);\n        }\n    }\n    vec3 _992 = q - c;\n    vec2 xy = vec2(dot(_992, ru), dot(_992, uu));\n    if (shape > 0.5)\n    {\n        float _1007 = length(xy);\n        if (_1007 > hx)\n        {\n            xy *= (hx / _1007);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _646 = abs(d);\n    float _648 = _646.x;\n    float _650 = _646.y;\n    bool _651 = _648 >= _650;\n    bool _659;\n    if (_651)\n    {\n        _659 = _648 >= _646.z;\n    }\n    else\n    {\n        _659 = _651;\n    }\n    int _660;\n    if (_659)\n    {\n        _660 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _674;\n        if (_650 >= _646.z)\n        {\n            _674 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _674 = (d.z > 0.0) ? 4 : 5;\n        }\n        _660 = _674;\n    }\n    return _660;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _799 = dot(d, right);\n    float _803 = dot(d, up);\n    float _814;\n    if (((_799 * _799) + (_803 * _803)) > 1.0000000133514319600180897396058e-10)\n    {\n        _814 = atan(_803, _799) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _814 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_814 - floor(_814)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1045 = fa_light_base(param);\n    bool _1049 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1045;\n    vec4 _1053 = fa_light_texel(param_1);\n    int param_2 = _1045 + 1;\n    vec4 _1058 = fa_light_texel(param_2);\n    float _1061 = _1058.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1073 = _1049 && (_1061 > 2.5);\n    fa_light_is_area = _1073;\n    bool _1075 = _1061 < 0.5;\n    vec3 l;\n    if (_1075)\n    {\n        l = normalize(_1053.xyz);\n        if (_1049)\n        {\n            int param_3 = _1045 + 6;\n            vec4 _1089 = fa_light_texel(param_3);\n            if (_1089.z > 0.5)\n            {\n                int param_4 = _1045 + 4;\n                vec4 _1099 = fa_light_texel(param_4);\n                int param_5 = _1045 + 5;\n                vec4 _1104 = fa_light_texel(param_5);\n                vec2 param_6 = _1089.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1099.xyz) * _1099.w, (-dot(world_pos, _1104.xyz)) * _1104.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1134 = _1053.xyz;\n        vec3 _1136 = _1134 - world_pos;\n        vec3 to_light = _1136;\n        float _1139 = length(_1136);\n        float reach = _1139;\n        bool front = true;\n        if (_1073)\n        {\n            int param_8 = _1045 + 7;\n            reach = max(_1139 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1045 + 4;\n            vec4 _1163 = fa_light_texel(param_9);\n            int param_10 = _1045 + 5;\n            vec4 _1168 = fa_light_texel(param_10);\n            int param_11 = _1045 + 6;\n            vec4 _1173 = fa_light_texel(param_11);\n            float _1174 = _1173.w;\n            int param_12 = _1045 + 2;\n            vec3 _1181 = normalize(fa_light_texel(param_12).xyz);\n            bool _1183 = _1174 > 1.5;\n            bool _1191;\n            if (!_1183)\n            {\n                _1191 = dot(_1181, to_light) < 0.0;\n            }\n            else\n            {\n                _1191 = _1183;\n            }\n            front = _1191;\n            vec3 r = vec3(0.0);\n            vec3 _1200 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1204 = dot(n, n) > 0.5;\n            bool _1212;\n            if (_1204)\n            {\n                _1212 = dot(_1200, _1200) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1212 = _1204;\n            }\n            if (_1212)\n            {\n                r = reflect(-normalize(_1200), normalize(n));\n            }\n            vec3 param_13 = _1134;\n            vec3 param_14 = _1181;\n            vec3 param_15 = _1163.xyz;\n            vec3 param_16 = _1168.xyz;\n            float param_17 = _1163.w;\n            float param_18 = _1168.w;\n            float param_19 = _1174;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1248 = length(to_light);\n        dist = _1248;\n        l = to_light / vec3(max(_1248, 9.9999997473787516355514526367188e-05));\n        float _1262 = reach / max(_1053.w, 0.001000000047497451305389404296875);\n        float _1268 = clamp(1.0 - (_1262 * _1262), 0.0, 1.0);\n        float _1270;\n        if (front)\n        {\n            _1270 = _1268 * _1268;\n        }\n        else\n        {\n            _1270 = 0.0;\n        }\n        atten = _1270;\n        bool _1281 = _1061 < 2.5;\n        if ((_1061 > 1.5) && _1281)\n        {\n            int param_22 = _1045 + 2;\n            vec4 _1289 = fa_light_texel(param_22);\n            float _1299 = _1289.w;\n            int param_23 = _1045 + 3;\n            vec4 _1304 = fa_light_texel(param_23);\n            float _1305 = _1304.x;\n            float cos_inner = _1305;\n            if (_1305 > 1.5)\n            {\n                cos_inner = mix(_1299, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1299, cos_inner, dot(-l, normalize(_1289.xyz)));\n        }\n        if (_1049 && (_1061 < 1.5))\n        {\n            int param_24 = _1045 + 6;\n            vec4 _1329 = fa_light_texel(param_24);\n            if (_1329.z > 0.5)\n            {\n                vec3 _1337 = -to_light;\n                int param_25 = _1045 + 4;\n                int param_26 = _1045 + 5;\n                vec3 _1351 = fa_light_texel(param_25).xyz;\n                vec3 _1355 = fa_light_texel(param_26).xyz;\n                vec3 _1364 = vec3(dot(_1337, _1351), dot(_1337, _1355), dot(_1337, cross(_1351, _1355)));\n                vec3 param_27 = _1364;\n                int _1368 = fa_cube_face(param_27);\n                int param_28 = _1368;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1395 = vec2(dot(_1364, cross(param_29, param_30)), dot(_1364, param_30)) / vec2(max(dot(_1364, param_29), 9.9999997473787516355514526367188e-05));\n                int _1399 = _1368 / 3;\n                vec2 param_31 = _1329.xy + (vec2(float(_1368 - (_1399 * 3)), float(_1399)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1395.x), 0.5 - (0.5 * _1395.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1045 + 7;\n            vec4 _1429 = fa_light_texel(param_33);\n            if (_1429.z > 0.5)\n            {\n                int param_34 = _1045 + 2;\n                int param_35 = _1045 + 4;\n                int param_36 = _1045 + 5;\n                vec2 param_37 = _1429.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1049 && _1281)\n            {\n                int param_42 = _1045 + 6;\n                vec4 _1476 = fa_light_texel(param_42);\n                int param_43 = _1045 + 7;\n                vec4 _1481 = fa_light_texel(param_43);\n                bool _1484 = _1476.z > 0.5;\n                bool _1491;\n                if (!_1484)\n                {\n                    _1491 = _1481.z > 0.5;\n                }\n                else\n                {\n                    _1491 = _1484;\n                }\n                if (_1491)\n                {\n                    int param_44 = _1045 + 2;\n                    vec4 _1498 = fa_light_texel(param_44);\n                    vec3 _1502 = normalize(_1498.xyz);\n                    int param_45 = _1045 + 4;\n                    vec4 _1507 = fa_light_texel(param_45);\n                    int param_46 = _1045 + 5;\n                    vec4 _1512 = fa_light_texel(param_46);\n                    if (_1484)\n                    {\n                        vec3 _1520 = -to_light;\n                        float _1527 = _1498.w;\n                        float _1543 = 0.5 / max(dot(_1520, _1502) * (sqrt(max(1.0 - (_1527 * _1527), 0.0)) / max(_1527, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1476.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1520, _1507.xyz) * _1543), 0.5 - (dot(_1520, _1512.xyz) * _1543));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1481.z > 0.5)\n                    {\n                        vec2 param_49 = _1481.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1502;\n                        vec3 param_52 = _1507.xyz;\n                        vec3 param_53 = _1512.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9871 = _1058.xyz * atten;\n    if (_1049)\n    {\n        _9871 *= fa_light_tint;\n    }\n    int _1612;\n    if (_1075)\n    {\n        _1612 = 0;\n    }\n    else\n    {\n        _1612 = ((_1061 > 1.5) && (_1061 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9871, atten, 1.0, dist, _1612);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2338;\n    if (i == 0)\n    {\n        _2338 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2354;\n        if (i == 1)\n        {\n            _2354 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2362;\n            if (i == 2)\n            {\n                _2362 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2362 = fa_shadows[24].w;\n            }\n            _2354 = _2362;\n        }\n        _2338 = _2354;\n    }\n    return _2338;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2395 = fa_shadow_depth(param, param_1);\n    float _2399;\n    if (conv.x < 0.5)\n    {\n        _2399 = _2395;\n    }\n    else\n    {\n        _2399 = (conv.y * conv.z) / (conv.z - (_2395 * (conv.z - conv.y)));\n    }\n    return _2399;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2445 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2451 = vec2(cos(_2445), sin(_2445));\n    vec2 dir = _2451;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2460;\n        if (k < 0.0)\n        {\n            _2460 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2460 = k;\n        }\n        float _2479 = clamp((_2460 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2498 = sqrt((float(i) + 0.5) * 0.0625) * _2479;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2498));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2512 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2512 < (zr - (_2498 * plane)))\n            {\n                sum += _2512;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2540 = sum / cnt;\n        float _2550;\n        if (k < 0.0)\n        {\n            _2550 = (-k) / max(_2540, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2550 = k;\n        }\n        radius = clamp(((max(zr - _2540, 0.0) * unit) * _2550) / texel_m, 1.5, 16.0);\n        dir = _2451;\n    }\n    float lit = 0.0;\n    int _2576 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2576; i_1++)\n    {\n        float _2595 = sqrt((float(i_1) + 0.5) / float(_2576)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2595));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2595 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2576);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2641 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2646 = clamp(dot(n, l), 0.0, 1.0);\n    float _2652 = sqrt(1.0 - (_2646 * _2646));\n    float _2660 = min(_2652 / max(_2646, 0.20000000298023223876953125), 4.0);\n    float _2665;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2665 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2665 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2690 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2665 * _2652)), 1.0);\n    float _2697 = _2690.x;\n    bool _2700 = _2697 < fa_shadows[ci * 1 + 16].x;\n    bool _2709;\n    if (!_2700)\n    {\n        _2709 = _2697 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2709 = _2700;\n    }\n    bool _2718;\n    if (!_2709)\n    {\n        _2718 = _2690.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2718 = _2709;\n    }\n    bool _2727;\n    if (!_2718)\n    {\n        _2727 = _2690.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2727 = _2718;\n    }\n    bool _2734;\n    if (!_2727)\n    {\n        _2734 = _2690.z > 1.0;\n    }\n    else\n    {\n        _2734 = _2727;\n    }\n    if (_2734)\n    {\n        return -1.0;\n    }\n    float _2742;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2742 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2742 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2690.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2690.z - ((_2742 * (1.0 + (0.5 * _2660))) / _2641);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2641;\n    float param_5 = _2641 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2660, 3.0)) * 0.5) / _2641;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3120 = int(fa_shadows[25].x + 0.5);\n    if (_3120 < 1)\n    {\n        return 1.0;\n    }\n    float _3135 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3120 - 1;\n    if (_3135 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3147 = _3120 > 1;\n    bool _3154;\n    if (_3147)\n    {\n        _3154 = _3135 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    if (_3154)\n    {\n        ci = 1;\n    }\n    bool _3158 = _3120 > 2;\n    bool _3165;\n    if (_3158)\n    {\n        _3165 = _3135 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3165 = _3158;\n    }\n    if (_3165)\n    {\n        ci = 2;\n    }\n    bool _3169 = _3120 > 3;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3135 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3187 = min(_3120, 4);\n    float _3228;\n    for (int c = ci; c < _3187; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3207 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3207;\n            break;\n        }\n        if (_3207 < 0.0)\n        {\n            continue;\n        }\n        s = _3207;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3228 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3228 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3247 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3228, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3135 - (fa_shadow_split_at(param_7) - _3247)) / _3247, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3279;\n        if ((ci + 1) < _3120)\n        {\n            _3279 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3279 = 1.0;\n        }\n        s = mix(s, _3279, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3387 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3393;\n    if (_3387)\n    {\n        _3393 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3393 = _3387;\n    }\n    if (_3393)\n    {\n        float _3407 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3415 = vec4(fa_world_pos, 1.0);\n        float _3421 = dot(fa_mesh_fs_params[28], _3415);\n        if (_3421 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3440 = vec2(dot(fa_mesh_fs_params[26], _3415), dot(fa_mesh_fs_params[27], _3415)) / vec2(_3421);\n            float _3445 = (_3440.x * 0.5) + 0.5;\n            float _3449;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3449 = (_3440.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3449 = 0.5 - (_3440.y * 0.5);\n            }\n            bool _3465 = _3445 >= 0.0;\n            bool _3471;\n            if (_3465)\n            {\n                _3471 = _3445 < 1.0;\n            }\n            else\n            {\n                _3471 = _3465;\n            }\n            bool _3477;\n            if (_3471)\n            {\n                _3477 = _3449 >= 0.0;\n            }\n            else\n            {\n                _3477 = _3471;\n            }\n            bool _3483;\n            if (_3477)\n            {\n                _3483 = _3449 < 1.0;\n            }\n            else\n            {\n                _3483 = _3477;\n            }\n            if (_3483)\n            {\n                vec4 _3508 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3445, _3449) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3511 = _3508.w > 0.5;\n                bool _3527;\n                if (_3511)\n                {\n                    _3527 = abs(_3407 - _3508.x) <= (((0.00200000009499490261077880859375 * _3407) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3527 = _3511;\n                }\n                if (_3527)\n                {\n                    rt_hit = true;\n                    rt_vis = _3508.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3534 = !rt_hit;\n    bool _3541;\n    if (!_3534)\n    {\n        _3541 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3541 = _3534;\n    }\n    if (_3541)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3557;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3557 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3557 = rt_vis;\n        }\n        return _3557;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3580 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3583 = _3580.w > 0.5;\n    bool _3593;\n    if (_3583)\n    {\n        _3593 = abs(d - _3580.x) <= tol;\n    }\n    else\n    {\n        _3593 = _3583;\n    }\n    if (_3593)\n    {\n        best = min(best, mod(floor(_3580.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2800 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2807;\n    if (!_2800)\n    {\n        _2807 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2807 = _2800;\n    }\n    if (_2807)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2820 = fa_light_texel(param);\n    float _2821 = _2820.x;\n    if (_2821 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2830 = int(_2821 + 0.5);\n    int param_1 = _2830;\n    vec4 _2834 = fa_light_texel(param_1);\n    int param_2 = _2830 + 1;\n    vec4 _2839 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2842 = _2834.y;\n    if (_2842 > 0.0)\n    {\n        float _2859 = 1.0 - smoothstep(0.75 * _2842, _2842, length(world - fa_shadows[27].xyz));\n        fade = _2859;\n        if (_2859 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2834.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2883 = (_2830 + 2) + (face * 6);\n    int param_4 = _2883;\n    int param_5 = _2883 + 1;\n    int param_6 = _2883 + 3;\n    vec4 _2897 = fa_light_texel(param_6);\n    int param_7 = _2883 + 4;\n    vec4 _2902 = fa_light_texel(param_7);\n    int param_8 = _2883 + 5;\n    vec4 _2907 = fa_light_texel(param_8);\n    float _2919 = _2907.x * max(dot(_2897, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2924 = clamp(dot(n, l), 0.0, 1.0);\n    float _2947 = clamp(dot(n, _2897.xyz), -1.0, 1.0);\n    float _2966 = min(sqrt(1.0 - (_2947 * _2947)) / max(abs(dot(n, world - lpos)) / max(dot(_2897, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2969 = _2839.y;\n    float _2971;\n    if (_2969 > 0.0)\n    {\n        _2971 = _2969;\n    }\n    else\n    {\n        _2971 = 1.5 * _2919;\n    }\n    vec4 _2991 = vec4(world + (n * (_2971 * sqrt(1.0 - (_2924 * _2924)))), 1.0);\n    float _2995 = dot(_2897, _2991);\n    float _2998 = _2907.y;\n    if (_2995 < _2998)\n    {\n        return 1.0;\n    }\n    vec2 _3013 = vec2(dot(fa_light_texel(param_4), _2991), dot(fa_light_texel(param_5), _2991)) / vec2(_2995);\n    float _3015 = _3013.x;\n    bool _3018 = _3015 < _2902.x;\n    bool _3027;\n    if (!_3018)\n    {\n        _3027 = _3015 > _2902.z;\n    }\n    else\n    {\n        _3027 = _3018;\n    }\n    bool _3036;\n    if (!_3027)\n    {\n        _3036 = _3013.y < _2902.y;\n    }\n    else\n    {\n        _3036 = _3027;\n    }\n    bool _3045;\n    if (!_3036)\n    {\n        _3045 = _3013.y > _2902.w;\n    }\n    else\n    {\n        _3045 = _3036;\n    }\n    if (_3045)\n    {\n        return 1.0;\n    }\n    float _3051 = _2839.x;\n    float _3053;\n    if (_3051 > 0.0)\n    {\n        _3053 = _3051;\n    }\n    else\n    {\n        _3053 = 1.5 * _2919;\n    }\n    vec2 param_9 = _3013;\n    vec4 param_10 = _2902;\n    float param_11 = _2995 - (_3053 * (1.0 + (0.5 * _2966)));\n    float param_12 = _2919;\n    float param_13 = 1.0;\n    float param_14 = _2907.z * 0.25;\n    float param_15 = (_2919 * min(_2966, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2998, _2907.z);\n    int param_17 = int(_2834.z + 0.5);\n    float param_18 = _2834.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3613 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3619;\n    if (_3613)\n    {\n        _3619 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3619 = _3613;\n    }\n    bool _3625;\n    if (_3619)\n    {\n        _3625 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3625 = _3619;\n    }\n    if (_3625)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3637 = fa_light_texel(param);\n        float _3638 = _3637.z;\n        if (_3638 > 0.5)\n        {\n            traced = true;\n            float _3651 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3657 = ((0.00200000009499490261077880859375 * _3651) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3663 = vec4(world, 1.0);\n            float _3668 = dot(fa_mesh_fs_params[28], _3663);\n            if (_3668 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3685 = vec2(dot(fa_mesh_fs_params[26], _3663), dot(fa_mesh_fs_params[27], _3663)) / vec2(_3668);\n                float _3690 = (_3685.x * 0.5) + 0.5;\n                float _3694;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3694 = (_3685.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3694 = 0.5 - (_3685.y * 0.5);\n                }\n                bool _3710 = _3690 >= 0.0;\n                bool _3716;\n                if (_3710)\n                {\n                    _3716 = _3690 < 1.0;\n                }\n                else\n                {\n                    _3716 = _3710;\n                }\n                bool _3722;\n                if (_3716)\n                {\n                    _3722 = _3694 >= 0.0;\n                }\n                else\n                {\n                    _3722 = _3716;\n                }\n                bool _3728;\n                if (_3722)\n                {\n                    _3728 = _3694 < 1.0;\n                }\n                else\n                {\n                    _3728 = _3722;\n                }\n                if (_3728)\n                {\n                    ivec2 _3735 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3746 = clamp(ivec2(vec2(_3690, _3694) * fa_mesh_fs_params[24].zw), ivec2(0), _3735 - ivec2(1));\n                    float _3750;\n                    if (_3638 < 1.5)\n                    {\n                        _3750 = 1.0;\n                    }\n                    else\n                    {\n                        _3750 = (_3638 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3765 = texelFetch(fa_screen_tex_fa_shadow_smp, _3746, 0);\n                    bool _3768 = _3765.w > 0.5;\n                    bool _3778;\n                    if (_3768)\n                    {\n                        _3778 = abs(_3651 - _3765.x) <= _3657;\n                    }\n                    else\n                    {\n                        _3778 = _3768;\n                    }\n                    if (_3778)\n                    {\n                        best = mod(floor(_3765.z / _3750), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3746 + ivec2(-1);\n                        ivec2 param_2 = _3735;\n                        float param_3 = _3651;\n                        float param_4 = _3657;\n                        float param_5 = _3750;\n                        float param_6 = best;\n                        float _3804 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3804;\n                        ivec2 param_7 = _3746 + ivec2(0, -1);\n                        ivec2 param_8 = _3735;\n                        float param_9 = _3651;\n                        float param_10 = _3657;\n                        float param_11 = _3750;\n                        float param_12 = _3804;\n                        float _3819 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3819;\n                        ivec2 param_13 = _3746 + ivec2(1, -1);\n                        ivec2 param_14 = _3735;\n                        float param_15 = _3651;\n                        float param_16 = _3657;\n                        float param_17 = _3750;\n                        float param_18 = _3819;\n                        float _3834 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3834;\n                        ivec2 param_19 = _3746 + ivec2(-1, 0);\n                        ivec2 param_20 = _3735;\n                        float param_21 = _3651;\n                        float param_22 = _3657;\n                        float param_23 = _3750;\n                        float param_24 = _3834;\n                        float _3849 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3849;\n                        ivec2 param_25 = _3746 + ivec2(1, 0);\n                        ivec2 param_26 = _3735;\n                        float param_27 = _3651;\n                        float param_28 = _3657;\n                        float param_29 = _3750;\n                        float param_30 = _3849;\n                        float _3864 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3864;\n                        ivec2 param_31 = _3746 + ivec2(-1, 1);\n                        ivec2 param_32 = _3735;\n                        float param_33 = _3651;\n                        float param_34 = _3657;\n                        float param_35 = _3750;\n                        float param_36 = _3864;\n                        float _3879 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3879;\n                        ivec2 param_37 = _3746 + ivec2(0, 1);\n                        ivec2 param_38 = _3735;\n                        float param_39 = _3651;\n                        float param_40 = _3657;\n                        float param_41 = _3750;\n                        float param_42 = _3879;\n                        float _3894 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3894;\n                        ivec2 param_43 = _3746 + ivec2(1);\n                        ivec2 param_44 = _3735;\n                        float param_45 = _3651;\n                        float param_46 = _3657;\n                        float param_47 = _3750;\n                        float param_48 = _3894;\n                        float _3909 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3909;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3912 = !traced;\n    bool _3919;\n    if (!_3912)\n    {\n        _3919 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3919 = _3912;\n    }\n    if (_3919)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5792 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5799;\n    if (!_5792)\n    {\n        _5799 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5799 = _5792;\n    }\n    if (_5799)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5812 = fa_light_texel(param);\n    float _5813 = _5812.y;\n    float len = _5813;\n    if (_5813 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5825 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5834 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5825);\n    if (_5834 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5840 = len;\n    float _5843 = min(_5840, 0.89999997615814208984375 * dist);\n    len = _5843;\n    float _5848 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5825);\n    float _5853 = _5848 + (0.5 * _5843);\n    vec3 _5859 = world + (gn * _5848);\n    float _5861 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5922;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5876 = (float(k) + _5861) * 0.083333335816860198974609375;\n        vec3 _5884 = _5859 + (l * (_5876 * len));\n        vec4 _5890 = vec4(_5884, 1.0);\n        float _5895 = dot(fa_mesh_fs_params[28], _5890);\n        if (_5895 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5913 = vec2(dot(fa_mesh_fs_params[26], _5890), dot(fa_mesh_fs_params[27], _5890)) / vec2(_5895);\n        float _5917 = _5913.x * 0.5;\n        float _5918 = _5917 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5922 = (_5913.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5922 = 0.5 - (_5913.y * 0.5);\n        }\n        bool _5938 = _5918 < 0.0;\n        bool _5945;\n        if (!_5938)\n        {\n            _5945 = _5918 >= 1.0;\n        }\n        else\n        {\n            _5945 = _5938;\n        }\n        bool _5952;\n        if (!_5945)\n        {\n            _5952 = _5922 < 0.0;\n        }\n        else\n        {\n            _5952 = _5945;\n        }\n        bool _5959;\n        if (!_5952)\n        {\n            _5959 = _5922 >= 1.0;\n        }\n        else\n        {\n            _5959 = _5952;\n        }\n        if (_5959)\n        {\n            break;\n        }\n        vec4 _5983 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5918, _5922) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5983.w < 0.5)\n        {\n            continue;\n        }\n        float _6001 = (dot(fa_mesh_fs_params[29].xyz, _5884) + fa_mesh_fs_params[29].w) - _5983.x;\n        if ((_6001 > _5848) && (_6001 < _5853))\n        {\n            occ = max(occ, (1.0 - (_5876 * _5876)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5918, 0.5 - _5917), min(_5922, 1.0 - _5922))));\n        }\n    }\n    return 1.0 - (occ * _5834);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6663 = fa_baked_keep(param);\n    if (_6663 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6689 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9940 = _6689.color;\n    float _9941 = _6689.attenuation;\n    float _9942 = _6689.shadow;\n    bool _6692 = _6689.type == 0;\n    if (_6692 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6689.direction;\n        float _6703 = fa_shadow_factor(param_5, param_6);\n        _9942 = _6703;\n        _9940 *= _6703;\n    }\n    else\n    {\n        bool _6714 = _6689.type != 0;\n        bool _6720;\n        if (_6714)\n        {\n            _6720 = _9941 > 0.0;\n        }\n        else\n        {\n            _6720 = _6714;\n        }\n        if (_6720)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6689.direction;\n            float _6739 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9942 = _6739;\n            _9940 *= _6739;\n        }\n    }\n    bool _6749 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6755;\n    if (_6749)\n    {\n        _6755 = _9941 > 0.0;\n    }\n    else\n    {\n        _6755 = _6749;\n    }\n    if (_6755)\n    {\n        float _6762;\n        if (_6692)\n        {\n            _6762 = 1000000000.0;\n        }\n        else\n        {\n            _6762 = _6689._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6689.direction;\n        float param_18 = _6762;\n        float _6780 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9942 *= _6780;\n        _9940 *= _6780;\n    }\n    float _6793 = _9941;\n    float _6794 = _6793 * _6663;\n    _9941 = _6794;\n    vec3 _6798 = _9940;\n    vec3 _6799 = _6798 * _6663;\n    _9940 = _6799;\n    return LightSample(_6689.direction, _6799, _6794, _9942, _6689._distance, _6689.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6833 = v - (n * dot(v, n));\n    vec3 t = _6833;\n    float _6837 = dot(_6833, _6833);\n    float l2 = _6837;\n    if (_6837 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6847;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6847 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6847 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6847;\n        l2 = dot(_6847, _6847);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7234;\n    if ((j == 0) || (j == 7))\n    {\n        _7234 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7244;\n        if ((j == 3) || (j == 4))\n        {\n            _7244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7244 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7234 = _7244;\n    }\n    float _7265;\n    if ((j == 1) || (j == 2))\n    {\n        _7265 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7274;\n        if ((j == 5) || (j == 6))\n        {\n            _7274 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7274 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7265 = _7274;\n    }\n    return (pc + (ex * _7234)) + (ey * _7265);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6882 = dot(a, a);\n    float _6886 = dot(b, b);\n    if ((_6882 < 1.0000000195414813782625560981111e-24) || (_6886 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6900 = a * inversesqrt(_6882);\n    vec3 _6905 = b * inversesqrt(_6886);\n    float _6909 = dot(_6900, _6905);\n    float _6912 = abs(_6909);\n    float g = (((((((((((0.0416471660137176513671875 * _6912) - 0.1924748718738555908203125) * _6912) + 0.4179156124591827392578125) * _6912) - 0.616057217121124267578125) * _6912) + 0.777722418308258056640625) * _6912) - 0.999542415142059326171875) * _6912) + 1.570791721343994140625;\n    if (_6909 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6909 * _6909), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6900, _6905) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6969 = a.z > 0.0;\n    bool _6973 = b.z > 0.0;\n    if (_6969 && _6973)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6969 != _6973)\n        {\n            vec3 _7008 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7008.z = 0.0;\n            if (_6969)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7008;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7008;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7008;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7008;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7057 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7083 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7109 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7135 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7057;\n    vec3 param_1 = _7083;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7083;\n    vec3 param_7 = _7109;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7109;\n    vec3 param_13 = _7135;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7135;\n    vec3 param_19 = _7057;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7303 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7321;\n    for (int k = 0; k < (2 * _7303); k++)\n    {\n        bool _7318 = k >= _7303;\n        if (_7318)\n        {\n            _7321 = k - _7303;\n        }\n        else\n        {\n            _7321 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7303 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7367 = 2 * _7321;\n            int param_4 = _7367 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7367 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7367 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7404 = bvec4(_7318);\n        vec4 param_16 = vec4(_7404.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7404.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7404.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7404.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7415 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7318)\n        {\n            vec2 _10196 = sum;\n            _10196.y = _10196.y + _7415;\n            sum = _10196;\n        }\n        else\n        {\n            vec2 _10199 = sum;\n            _10199.x = _10199.x + _7415;\n            sum = _10199;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7439 = fa_light_base(param);\n    int param_1 = _7439;\n    int param_2 = _7439 + 1;\n    int param_3 = _7439 + 2;\n    int param_4 = _7439 + 4;\n    vec4 _7461 = fa_light_texel(param_4);\n    int param_5 = _7439 + 5;\n    vec4 _7466 = fa_light_texel(param_5);\n    int param_6 = _7439 + 6;\n    vec4 _7471 = fa_light_texel(param_6);\n    float _7472 = _7471.w;\n    vec3 _7477 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7479 = _7472 < 1.5;\n    bool _7486;\n    if (_7479)\n    {\n        _7486 = dot(normalize(fa_light_texel(param_3).xyz), _7477) >= 0.0;\n    }\n    else\n    {\n        _7486 = _7479;\n    }\n    if (_7486)\n    {\n        return vec3(0.0);\n    }\n    bool _7495 = (_7472 > 0.5) && _7479;\n    float _7499 = _7495 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7502 = _7461.xyz;\n    float _7504 = _7461.w;\n    vec3 _7510 = _7466.xyz;\n    float _7512 = _7466.w;\n    vec3 up = _7510 * (_7512 * _7499);\n    float _7518;\n    if (_7495)\n    {\n        _7518 = (3.1415927410125732421875 * _7504) * _7504;\n    }\n    else\n    {\n        _7518 = (4.0 * _7504) * _7512;\n    }\n    if (_7472 > 1.5)\n    {\n        vec3 _7544 = cross(_7502, -_7477);\n        vec3 perp = _7544;\n        float _7548 = dot(_7544, _7544);\n        vec3 _7551;\n        if (_7548 > 1.0000000133514319600180897396058e-10)\n        {\n            _7551 = perp * inversesqrt(_7548);\n        }\n        else\n        {\n            _7551 = _7510;\n        }\n        perp = _7551;\n        up = _7551 * _7512;\n    }\n    float _7572 = max(_7518, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7582 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7582;\n    vec3 param_10 = n;\n    vec3 param_11 = _7477;\n    vec3 param_12 = _7582;\n    vec3 param_13 = n;\n    vec3 param_14 = _7502 * (_7504 * _7499);\n    vec3 param_15 = _7582;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7613 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7613;\n    vec2 param_21 = _7613 + vec2(64.0, 0.0);\n    vec4 _7623 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7472;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7635 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7635.x) + (((f0 * _7623.x) + ((vec3(f90) - f0) * _7623.y)) * _7635.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7477, _7477)) + _7572) / _7572) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5529 = 1.0 / alpha;\n    return ((2.0 + _5529) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5529)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5564 = max(dot(L.nc, l), 0.0);\n    float _5570 = max(dot(L.nc, h), 0.0);\n    float _5579 = ((_5570 * _5570) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5579) * _5579)) * (0.5 / max(mix((2.0 * _5564) * L.coat_ndv, _5564 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5564)) * _5564;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7672;\n    if (L.sheen_on)\n    {\n        _7672 = L.sheen_scale;\n    }\n    else\n    {\n        _7672 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7672);\n    vec3 _7685 = normalize(l + v);\n    int param = li;\n    vec3 _7696 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7705 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7685), 0.0);\n        float param_3 = _7705;\n        float param_4 = ndv;\n        result += ((L.sheen * _7696) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7705)) * _7705) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7685;\n        float param_8 = max(dot(v, _7685), 0.0);\n        result += (_7696 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5432 = tdh / at;\n    float _5436 = bdh / ab;\n    float _5448 = ((_5432 * _5432) + (_5436 * _5436)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5448) * _5448);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5628 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5707 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5707) * _5707);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5628);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5628));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4835 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4838 = _4835.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4838 * _4838, exp2((-9.27999973297119140625) * ndv)) * _4838) + _4835.y)) + _4835.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4278 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4285 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4292 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4298 = dot(bx.xyz, d);\n    float _4302 = dot(by.xyz, d);\n    float _4306 = dot(bz.xyz, d);\n    float _4312;\n    if (_4298 > 9.9999999747524270787835121154785e-07)\n    {\n        _4312 = (1.0 - _4278) / _4298;\n    }\n    else\n    {\n        float _4326;\n        if (_4298 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4326 = ((-1.0) - _4278) / _4298;\n        }\n        else\n        {\n            _4326 = 1000000015047466219876688855040.0;\n        }\n        _4312 = _4326;\n    }\n    float tx = _4312;\n    float _4343;\n    if (_4302 > 9.9999999747524270787835121154785e-07)\n    {\n        _4343 = (1.0 - _4285) / _4302;\n    }\n    else\n    {\n        float _4356;\n        if (_4302 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4356 = ((-1.0) - _4285) / _4302;\n        }\n        else\n        {\n            _4356 = 1000000015047466219876688855040.0;\n        }\n        _4343 = _4356;\n    }\n    float ty = _4343;\n    float _4372;\n    if (_4306 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4292) / _4306;\n    }\n    else\n    {\n        float _4385;\n        if (_4306 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4292) / _4306;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float _4397 = tx;\n    float _4400 = (_4397 > 0.0) ? _4397 : 1000000015047466219876688855040.0;\n    tx = _4400;\n    float _4401 = ty;\n    float _4404 = (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0;\n    ty = _4404;\n    float _4414 = min(_4400, min(_4404, (_4372 > 0.0) ? _4372 : 1000000015047466219876688855040.0));\n    if (_4414 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4430 = (fa_world_pos + (d * _4414)) - posw.xyz;\n    vec3 _4435;\n    if (dot(_4430, _4430) > 1.0000000133514319600180897396058e-10)\n    {\n        _4435 = normalize(_4430);\n    }\n    else\n    {\n        _4435 = d;\n    }\n    return _4435;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = res + 2.0;\n    }\n    float _4120;\n    if (lv == 0)\n    {\n        _4120 = 0.0;\n    }\n    else\n    {\n        _4120 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4110, _4120)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4166;\n    if (res > 64.5)\n    {\n        _4166 = 5.0;\n    }\n    else\n    {\n        _4166 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4181 = clamp(rough, 0.0, 1.0) * (_4166 - 1.0);\n    int _4188 = int(min(floor(_4181), _4166 - 2.0));\n    float _4193 = _4181 - float(_4188);\n    vec3 param = d;\n    vec2 _4197 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4188;\n    vec2 param_4 = _4197;\n    vec3 _4207 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4193 < 0.00200000009499490261077880859375)\n    {\n        return _4207;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4188 + 1;\n    vec2 param_8 = _4197;\n    return mix(_4207, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4193));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4453 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4457 = _4453 > 0.0005000000237487256526947021484375;\n    bool _4464;\n    if (_4457)\n    {\n        _4464 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4464 = _4457;\n    }\n    if (_4464)\n    {\n        float _4470 = rough * rough;\n        float _4501 = 0.60000002384185791015625 * _4470;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4470)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4501, 0.0500000007450580596923828125 + _4501, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4470 * 0.60000002384185791015625)) * _4453;\n    }\n    vec4 _4565;\n    vec4 _4586;\n    vec4 _4600;\n    vec4 _4614;\n    vec4 _4628;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4453;\n        bool _4555;\n        if (_4457)\n        {\n            _4555 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4555 = _4457;\n        }\n        bool run = _4555;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4565 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4565 = fa_mesh_fs_params[47];\n            }\n            origin = _4565.xy;\n            res = _4565.z;\n            wgt = _4565.w;\n            run = _4565.w > 0.0;\n            if (t == 1)\n            {\n                _4586 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4586 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4600 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4600 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4614 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4614 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4628 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4628 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4586;\n                vec4 param_2 = _4600;\n                vec4 param_3 = _4614;\n                vec4 param_4 = _4628;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5280;\n        if (L.aniso >= 0.0)\n        {\n            _5280 = L.b;\n        }\n        else\n        {\n            _5280 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5280, v), _5280), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5311 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5311.x) + (vec3(L.f90) * _5311.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5381 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5381.x) + _5381.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6105 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6109 = fa_xm_origin(param_1);\n    vec2 _6115 = (uv * _6105) - vec2(0.5);\n    vec2 _6118 = fract(_6115);\n    vec2 _6121 = floor(_6115);\n    vec2 param_2 = _6105;\n    vec2 param_3 = _6109;\n    vec2 param_4 = _6121;\n    vec2 param_5 = _6105;\n    vec2 param_6 = _6109;\n    vec2 param_7 = _6121 + vec2(1.0, 0.0);\n    vec2 param_8 = _6105;\n    vec2 param_9 = _6109;\n    vec2 param_10 = _6121 + vec2(0.0, 1.0);\n    vec2 param_11 = _6105;\n    vec2 param_12 = _6109;\n    vec2 param_13 = _6121 + vec2(1.0);\n    vec3 _6163 = vec3(_6118.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6163), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6163), vec3(_6118.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6182 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6186 = clamp(lod, 0.0, _6182);\n    int _6190 = int(floor(_6186));\n    int param = _6190;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6200 = float(_6190);\n    float _6201 = _6186 - _6200;\n    bool _6203 = _6201 > 0.001000000047497451305389404296875;\n    bool _6210;\n    if (_6203)\n    {\n        _6210 = _6200 < _6182;\n    }\n    else\n    {\n        _6210 = _6203;\n    }\n    if (_6210)\n    {\n        int param_2 = _6190 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6201));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6236 = fa_env_brdf(param, param_1);\n    vec3 _6260 = ((vec3(1.0) - clamp((f0 * _6236.x) + (vec3(f90) * _6236.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6260;\n    float _6266 = max(s.thickness, 0.0);\n    bool _6271 = _6266 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6271)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6266);\n    }\n    bool _6296 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6302;\n    if (_6296)\n    {\n        _6302 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6302 = _6296;\n    }\n    bool _6309;\n    if (!_6302)\n    {\n        _6309 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6309 = _6302;\n    }\n    if (_6309)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6324 = vec4(fa_world_pos, 1.0);\n    float _6329 = dot(fa_mesh_fs_params[28], _6324);\n    vec2 uv0 = vec2(0.5);\n    if (_6329 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6347 = vec2(dot(fa_mesh_fs_params[26], _6324), dot(fa_mesh_fs_params[27], _6324)) / vec2(_6329);\n        float _6355;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6355 = (_6347.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6355 = 0.5 - (_6347.y * 0.5);\n        }\n        uv0 = vec2((_6347.x * 0.5) + 0.5, _6355);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6376 = fa_xm_size(param_2);\n        vec2 _6384 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6376);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6384), 0).w > 0.5)\n        {\n            int _6404 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6427 = abs(dx) > _6404;\n                    bool _6435;\n                    if (!_6427)\n                    {\n                        _6435 = abs(dy) > _6404;\n                    }\n                    else\n                    {\n                        _6435 = _6427;\n                    }\n                    if (_6435)\n                    {\n                        continue;\n                    }\n                    vec4 _6456 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6384 + vec2(float(dx), float(dy)), vec2(0.0), _6376 - vec2(1.0))), 0);\n                    if (_6456.w > 0.5)\n                    {\n                        acc += _6456.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6260 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6271)\n    {\n        vec4 _6504 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6266), 1.0);\n        float _6509 = dot(fa_mesh_fs_params[28], _6504);\n        uv = vec2(0.5);\n        if (_6509 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6526 = vec2(dot(fa_mesh_fs_params[26], _6504), dot(fa_mesh_fs_params[27], _6504)) / vec2(_6509);\n            float _6534;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6534 = (_6526.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6534 = 0.5 - (_6526.y * 0.5);\n            }\n            uv = vec2((_6526.x * 0.5) + 0.5, _6534);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3307 = int(fa_shadows[25].x + 0.5);\n    float _3317 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3322 = _3307 > 0;\n    bool _3331;\n    if (_3322)\n    {\n        int param = _3307 - 1;\n        _3331 = _3317 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3331 = _3322;\n    }\n    if (_3331)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3337 = _3307 > 1;\n        bool _3344;\n        if (_3337)\n        {\n            _3344 = _3317 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3344 = _3337;\n        }\n        if (_3344)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3350 = _3307 > 2;\n        bool _3357;\n        if (_3350)\n        {\n            _3357 = _3317 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3357 = _3350;\n        }\n        if (_3357)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3363 = _3307 > 3;\n        bool _3370;\n        if (_3363)\n        {\n            _3370 = _3317 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3370 = _3363;\n        }\n        if (_3370)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9599 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9599 = -_9599;\n    }\n    vec3 _8904 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n    Surface _8912 = fa_standard_surface(param_1);\n    vec3 _9630 = _8912.albedo;\n    float _9631 = _8912.alpha;\n    vec3 _9632 = _8912.normal;\n    float _9633 = _8912.metallic;\n    float _9634 = _8912.roughness;\n    float _9635 = _8912.occlusion;\n    vec3 _9636 = _8912.emission;\n    float _9637 = _8912.clearcoat;\n    float _9638 = _8912.clearcoat_roughness;\n    vec3 _9639 = _8912.sheen_color;\n    float _9640 = _8912.sheen_roughness;\n    float _9641 = _8912.anisotropy;\n    float _9642 = _8912.anisotropy_rotation;\n    float _9643 = _8912.specular;\n    float _9644 = _8912.ior;\n    vec3 _9645 = _8912.specular_color;\n    float _9646 = _8912.transmission;\n    float _9647 = _8912.thickness;\n    vec3 _9648 = _8912.attenuation_color;\n    float _9649 = _8912.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n    Surface param_3 = _8912;\n    surface(param_2, param_3);\n    _9630 = param_3.albedo;\n    _9631 = param_3.alpha;\n    _9632 = param_3.normal;\n    _9633 = param_3.metallic;\n    _9634 = param_3.roughness;\n    _9635 = param_3.occlusion;\n    _9636 = param_3.emission;\n    _9637 = param_3.clearcoat;\n    _9638 = param_3.clearcoat_roughness;\n    _9639 = param_3.sheen_color;\n    _9640 = param_3.sheen_roughness;\n    _9641 = param_3.anisotropy;\n    _9642 = param_3.anisotropy_rotation;\n    _9643 = param_3.specular;\n    _9644 = param_3.ior;\n    _9645 = param_3.specular_color;\n    _9646 = param_3.transmission;\n    _9647 = param_3.thickness;\n    _9648 = param_3.attenuation_color;\n    _9649 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _9599;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9630 = param_6;\n    _9632 = param_7;\n    if (_9631 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9630;\n    }\n    else\n    {\n        vec3 _8964 = normalize(_9632);\n        float _8971 = clamp(_9633, 0.0, 1.0);\n        float _8975 = clamp(_9634, 0.0500000007450580596923828125, 1.0);\n        float _8979 = _8975 * _8975;\n        float _8983 = _8979 * _8979;\n        float _8988 = max(dot(_8964, _8904), 9.9999997473787516355514526367188e-05);\n        float _8994 = 1.0 - _8971;\n        float _8995 = clamp(_9646, 0.0, 1.0) * _8994;\n        vec3 _9004 = (_9630 * _8994) * (1.0 - _8995);\n        vec3 _9011 = mix(vec3(0.039999999105930328369140625), _9630, vec3(_8971));\n        vec3 f0 = _9011;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n        Surface param_9 = Surface(_9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649);\n        vec3 param_10 = _8964;\n        vec3 param_11 = _8904;\n        float param_12 = _8971;\n        float param_13 = _8975;\n        vec3 param_14 = _9011;\n        FaLayers _9027 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        vec3 param_15 = _8964;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _9004) * _9635;\n        if (_9027.on)\n        {\n            lit *= _9027.base_scale;\n        }\n        int _9049 = fa_cl_ndir + fa_cl_local;\n        float _9114;\n        for (int ln = 0; ln < _9049; ln++)\n        {\n            int param_16 = ln;\n            int _9062 = fa_cl_light(param_16);\n            int param_17 = _9062;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _9062;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _9599;\n            LightSample _9078 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9086 = max(dot(_8964, _9078.direction), 0.0);\n            float _9092 = _9078.attenuation * _9078.shadow;\n            vec3 _9097 = normalize(_9078.direction + _8904);\n            float _9102 = max(dot(_8964, _9097), 0.0);\n            float _9107 = max(dot(_8904, _9097), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9027.on)\n                {\n                    _9114 = _9027.f90;\n                }\n                else\n                {\n                    _9114 = 1.0;\n                }\n                int param_21 = _9062;\n                vec3 param_22 = fa_world_pos;\n                vec3 param_23 = _8964;\n                vec3 param_24 = _8904;\n                vec3 param_25 = _9004;\n                vec3 param_26 = f0;\n                float param_27 = _9114;\n                float param_28 = _8975;\n                float param_29 = _8988;\n                float param_30 = _9092;\n                vec3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_9027.on)\n                {\n                    FaLayers param_31 = _9027;\n                    vec3 param_32 = area;\n                    int param_33 = _9062;\n                    vec3 param_34 = _8964;\n                    vec3 param_35 = _8904;\n                    vec3 param_36 = _9078.direction;\n                    float param_37 = _8988;\n                    float param_38 = _9092;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9027.on)\n                {\n                    FaLayers param_39 = _9027;\n                    vec3 param_40 = _9004;\n                    vec3 param_41 = f0;\n                    vec3 param_42 = _8964;\n                    vec3 param_43 = _8904;\n                    vec3 param_44 = _9078.direction;\n                    vec3 param_45 = _9097;\n                    float param_46 = _9086;\n                    float param_47 = _8988;\n                    float param_48 = _9102;\n                    float param_49 = _9107;\n                    float param_50 = _8979;\n                    float param_51 = _8983;\n                    int param_52 = _9062;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9092));\n                }\n                else\n                {\n                    float _9216 = ((_9102 * _9102) * (_8983 - 1.0)) + 1.0;\n                    int param_53 = _9062;\n                    lit += (((_9004 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9107, 5.0))) * (((_8983 / ((3.1415927410125732421875 * _9216) * _9216)) * (0.5 / max(mix((2.0 * _9086) * _8988, _9086 + _8988, _8979), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9086))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9086 * _9092));\n                }\n            }\n        }\n        FaLayers param_54 = _9027;\n        vec3 param_55 = _8964;\n        vec3 param_56 = _8904;\n        vec3 param_57 = f0;\n        float param_58 = _8975;\n        float param_59 = _9635;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8995 > 0.0)\n        {\n            float _9295;\n            if (_9027.on)\n            {\n                _9295 = _9027.f90;\n            }\n            else\n            {\n                _9295 = 1.0;\n            }\n            float _9303;\n            if (_9027.on)\n            {\n                _9303 = _9027.base_scale;\n            }\n            else\n            {\n                _9303 = 1.0;\n            }\n            Surface param_60 = Surface(_9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649);\n            vec3 param_61 = _8964;\n            vec3 param_62 = _8904;\n            float param_63 = _8975;\n            vec3 param_64 = f0;\n            float param_65 = _9295;\n            float param_66 = _9303;\n            float param_67 = _8995;\n            float param_68 = fa_tr_blend;\n            vec3 _9327 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9327;\n        }\n        result = lit;\n    }\n    vec3 _9334 = result;\n    vec3 _9335 = _9334 + _9636;\n    result = _9335;\n    vec3 param_69 = _9335;\n    vec3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9344 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9351;\n    if (!_9344)\n    {\n        _9351 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9351 = _9344;\n    }\n    if (_9351)\n    {\n        vec3 _9360 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9366 = dot(_9360, fa_mesh_fs_params[9].xyz);\n        bool _9370 = fa_mesh_fs_params[9].w > 0.5;\n        float _9371;\n        if (_9370)\n        {\n            _9371 = _9366;\n        }\n        else\n        {\n            _9371 = length(_9360);\n        }\n        float _9383 = _9371 - fa_mesh_fs_params[8].x;\n        if (_9383 > 0.0)\n        {\n            float _9392 = fa_mesh_fs_params[7].w * _9383;\n            float tau = _9392 * _9392;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9408;\n                if (_9370)\n                {\n                    _9408 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9366);\n                }\n                else\n                {\n                    _9408 = fa_mesh_fs_params[0].y;\n                }\n                float _9429 = mix(_9408, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9371, 0.0, 1.0));\n                float _9433 = fa_world_pos.y - _9429;\n                float _9438 = _9429 - fa_mesh_fs_params[8].z;\n                float _9443 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9446 = _9438 <= 0.0;\n                bool _9447 = !_9446;\n                bool _9453;\n                if (_9447)\n                {\n                    _9453 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9453 = _9446;\n                }\n                float _9454;\n                if (_9453)\n                {\n                    _9454 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9454 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9438, 80.0));\n                }\n                bool _9481;\n                if (_9447)\n                {\n                    _9481 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9481 = _9446;\n                }\n                float _9482;\n                if (_9481)\n                {\n                    _9482 = fa_mesh_fs_params[8].y * _9438;\n                }\n                else\n                {\n                    _9482 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9438, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9507 = _9443 <= 0.0;\n                bool _9514;\n                if (!_9507)\n                {\n                    _9514 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9514 = _9507;\n                }\n                float _9515;\n                if (_9514)\n                {\n                    _9515 = fa_mesh_fs_params[8].y * _9443;\n                }\n                else\n                {\n                    _9515 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9443, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9542;\n                if (abs(_9433) < 0.001000000047497451305389404296875)\n                {\n                    _9542 = _9454;\n                }\n                else\n                {\n                    _9542 = (_9515 - _9482) / _9433;\n                }\n                tau += (_9383 * max(_9542, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9578 = 1.0 - fa_tr_blend;\n        result /= vec3(_9578);\n        _9631 *= _9578;\n    }\n    fa_frag_color = vec4(result, _9631);\n}\n\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_605",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2348",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_8940",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _174 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_174 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_174 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_174 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _74 = cross(model[1].xyz, model[2].xyz);\n    float _80 = (dot(model[0].xyz, _74) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_74 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _80, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _80), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _273 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _397 = _273.world_pos;\n    fa_world_pos = _397;\n    fa_world_normal = _273.world_normal;\n    fa_world_tangent = _273.world_tangent;\n    fa_uv = _273.uv;\n    fa_vertex_color = _273.color;\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_397, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n};\n\nconst float _4946[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1630 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    bool _1645;\n    if (!_1637)\n    {\n        _1645 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1645 = _1637;\n    }\n    bool _1652;\n    if (!_1645)\n    {\n        _1652 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1652 = _1645;\n    }\n    bool _1659;\n    if (!_1652)\n    {\n        _1659 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1669 = vec4(world_pos, 1.0);\n    float _1675 = dot(fa_mesh_fs_params[16], _1669);\n    if (!(_1675 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1697 = vec2(dot(fa_mesh_fs_params[14], _1669), dot(fa_mesh_fs_params[15], _1669)) / vec2(_1675);\n    int _1701 = int(fa_mesh_fs_params[18].x);\n    int _1705 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1705) + clamp(int(floor(((_1697.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1705 - 1)) * _1701)) + clamp(int(floor(((_1697.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1701 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1781 = fa_cluster_texel(param);\n    return ivec2(int(_1781.x), int(_1781.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6608 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6611 = fwidth(_6608);\n    bool _6614 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6621;\n    if (!_6614)\n    {\n        _6621 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6621 = _6614;\n    }\n    if (_6621)\n    {\n        fa_rt_slope = min(1.5 * _6611, 0.100000001490116119384765625 * _6608);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6637 = fa_cluster_lookup(param);\n    fa_cl_slot = _6637.x;\n    fa_cl_local = _6637.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7807 = fa_linear_to_srgb(param);\n        c = _7807;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7815 = fa_srgb_to_linear(param_1);\n            c = _7815;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _537;\n    if (i.front_facing)\n    {\n        _537 = i.world_normal;\n    }\n    else\n    {\n        _537 = -i.world_normal;\n    }\n    vec3 _561 = normalize(i.world_tangent.xyz - (_537 * dot(_537, i.world_tangent.xyz)));\n    vec3 _588 = normalize(((_561 * m.x) + ((cross(_537, _561) * i.world_tangent.w) * m.y)) + (_537 * m.z));\n    vec3 _591;\n    if (i.front_facing)\n    {\n        _591 = _588;\n    }\n    else\n    {\n        _591 = -_588;\n    }\n    return _591;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7847 = fa_tex_fix(param_2, param_3);\n    vec4 _10213 = base_t;\n    _10213.x = _7847.x;\n    _10213.y = _7847.y;\n    _10213.z = _7847.z;\n    base_t = _10213;\n    vec4 _7861 = (_10213 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9960 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7895 = fa_tex_fix(param_6, param_7);\n        vec3 _7898 = (_7895 * 2.0) - vec3(1.0);\n        vec2 _7903 = _7898.xy * fa_mesh_fs_params[6].x;\n        vec3 _10221 = _7898;\n        _10221.x = _7903.x;\n        _10221.y = _7903.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _10221;\n        _9960 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7933 = fa_tex_fix(param_12, param_13);\n    vec4 _10224 = mrt;\n    _10224.x = _7933.x;\n    _10224.y = _7933.y;\n    _10224.z = _7933.z;\n    mrt = _10224;\n    vec4 _7963 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7963.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7974 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8006 = fa_tex_fix(param_20, param_21);\n    float _9965 = fa_mesh_fs_params[20].x;\n    float _9966 = fa_mesh_fs_params[20].y;\n    float _9969 = fa_mesh_fs_params[20].z;\n    float _9968 = fa_mesh_fs_params[21].w;\n    float _9971 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9965 *= _7974.y;\n            _9966 *= _7974.z;\n            _9968 *= _7963.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9969 *= mrt.x;\n            _9971 *= mrt.w;\n        }\n    }\n    return Surface(_7861.xyz, _7861.w, _9960, clamp(fa_mesh_fs_params[5].x * _7933.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7933.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7974.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8006), _9965, _9966, fa_mesh_fs_params[21].xyz, _9968, _9969, fa_mesh_fs_params[20].w, _9971, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1861 = rect.zw - rect.xy;\n    vec2 _1865 = _1861 * atlas;\n    vec2 _1869 = ddx * _1865;\n    vec2 _1873 = ddy * _1865;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1861), clamp(0.5 * log2(max(max(dot(_1869, _1869), dot(_1873, _1873)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1906 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1913;\n    if (!_1906)\n    {\n        _1913 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1913 = _1906;\n    }\n    if (_1913)\n    {\n        return;\n    }\n    vec3 _1919 = dFdx(world_pos);\n    vec3 _1922 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1926 = fa_cluster_texel(param);\n    int _1930 = int(_1926.w);\n    if (_1930 < 1)\n    {\n        return;\n    }\n    int _1940 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1940;\n    vec4 _1944 = fa_light_texel(param_1);\n    vec2 _1947 = _1944.yz;\n    int _1951 = int(_1944.w);\n    int param_2 = _1940 + 1;\n    vec4 _1956 = fa_light_texel(param_2);\n    float _1957 = _1956.x;\n    int _1963 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1967 = int(_1926.z);\n    vec3 _2232;\n    for (int k = 0; k < _1930; k++)\n    {\n        int _1980 = _1967 + k;\n        int param_3 = _1951 + (_1980 >> 2);\n        int _1997 = (_1940 + 2) + (int(fa_light_texel(param_3)[_1980 & 3]) * 7);\n        int param_4 = _1997 + 6;\n        vec4 _2002 = fa_light_texel(param_4);\n        if (((int(_2002.w + 0.5) >> _1963) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1997;\n        vec4 _2017 = fa_light_texel(param_5);\n        int param_6 = _1997 + 1;\n        vec4 _2022 = fa_light_texel(param_6);\n        int param_7 = _1997 + 2;\n        vec4 _2027 = fa_light_texel(param_7);\n        vec3 _2030 = _2017.xyz;\n        float _2035 = dot(_2030, world_pos) + _2017.w;\n        vec3 _2037 = _2022.xyz;\n        float _2042 = dot(_2037, world_pos) + _2022.w;\n        vec3 _2044 = _2027.xyz;\n        float _2049 = dot(_2044, world_pos) + _2027.w;\n        bool _2054 = abs(_2035) > 0.5;\n        bool _2062;\n        if (!_2054)\n        {\n            _2062 = abs(_2042) > 0.5;\n        }\n        else\n        {\n            _2062 = _2054;\n        }\n        bool _2070;\n        if (!_2062)\n        {\n            _2070 = abs(_2049) > 0.5;\n        }\n        else\n        {\n            _2070 = _2062;\n        }\n        if (_2070)\n        {\n            continue;\n        }\n        float _2085 = clamp(dot(geo_normal, normalize(_2044)) * _2002.z, 0.0, 1.0);\n        if (_2085 <= 0.0)\n        {\n            continue;\n        }\n        float _2105 = (clamp((0.5 - abs(_2049)) * 10.0, 0.0, 1.0) * _2085) * _2002.x;\n        vec2 _2113 = vec2(_2035 + 0.5, 0.5 - _2042);\n        vec2 _2123 = vec2(dot(_2030, _1919), dot(_2037, _1919));\n        vec2 _2133 = vec2(dot(_2030, _1922), dot(_2037, _1922));\n        int param_8 = _1997 + 5;\n        vec4 _2138 = fa_light_texel(param_8);\n        int param_9 = _1997 + 3;\n        vec4 _2143 = fa_light_texel(param_9);\n        int param_10 = _1997 + 4;\n        vec4 _2148 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2138.xyz;\n        bool _2158 = _2143.z > _2143.x;\n        if (_2158)\n        {\n            vec4 param_11 = _2143;\n            vec2 param_12 = _2113;\n            vec2 param_13 = _1947;\n            vec2 param_14 = _2123;\n            vec2 param_15 = _2133;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1957 > 0.5) && (_1957 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2184 = fa_dc_to_linear(param_16);\n                vec4 _10048 = tx;\n                _10048.x = _2184.x;\n                _10048.y = _2184.y;\n                _10048.z = _2184.z;\n                tx = _10048;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2105 * tex_a) * _2138.w, 0.0, 1.0)));\n        if (_2148.z > _2148.x)\n        {\n            vec4 param_17 = _2148;\n            vec2 param_18 = _2113;\n            vec2 param_19 = _1947;\n            vec2 param_20 = _2123;\n            vec2 param_21 = _2133;\n            vec4 _2228 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1957 > 1.5)\n            {\n                vec3 param_22 = _2228.xyz;\n                vec3 _2238 = fa_dc_to_srgb(param_22);\n                _2232 = _2238;\n            }\n            else\n            {\n                _2232 = _2228.xyz;\n            }\n            vec3 _2247 = (_2232 * 2.0) - vec3(1.0);\n            vec2 _2252 = _2247.xy * _2002.y;\n            vec3 _2274 = (normalize(_2030) * _2252.x) + (normalize(_2037) * _2252.y);\n            vec3 _2277 = normalize(normal);\n            normal = normalize(mix(_2277, normalize((_2277 * max(_2247.z, 0.0500000007450580596923828125)) + (_2274 - (_2277 * dot(_2277, _2274)))), vec3(clamp(_2105 * (_2158 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _626 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _629;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _629 = _626 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _629 = _626 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_629)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4871 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4879 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4882 = int(_4871);\n    int _4885 = int(_4879);\n    float _4895 = _4879 - float(_4885);\n    int _4950 = (_4882 * 9) + _4885;\n    int _4970 = ((_4882 + 1) * 9) + _4885;\n    return mix(mix(_4946[_4950], _4946[_4950 + 1], _4895), mix(_4946[_4970], _4946[_4970 + 1], _4895), _4871 - float(_4882));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9883 = false;\n    float _9884 = 1.0;\n    float _9885 = 1.0;\n    float _9886 = 1.0;\n    float _9887 = 0.0;\n    float _9888 = 0.0;\n    float _9889 = 0.0;\n    float _9890 = 0.0;\n    float _9892 = 1.0;\n    bool _9893 = false;\n    vec3 _9894 = vec3(0.0);\n    float _9895 = 1.0;\n    float _9896 = 1.0;\n    float _9897 = 1.0;\n    float _9898 = 0.0;\n    float _9899 = 0.0;\n    vec3 _9900 = vec3(1.0, 0.0, 0.0);\n    vec3 _9901 = vec3(0.0, 0.0, 1.0);\n    float _9902 = 1.0;\n    float _9903 = 1.0;\n    float _5020 = clamp(s.specular, 0.0, 1.0);\n    float _5024 = clamp(s.ior, 1.0, 3.0);\n    bool _5029 = (_5020 != 1.0) || (_5024 != 1.5);\n    bool _5038;\n    if (!_5029)\n    {\n        _5038 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        float _5046 = (_5024 - 1.0) / (_5024 + 1.0);\n        f0 = mix(min(vec3(_5046 * _5046) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5020, s.albedo, vec3(metallic));\n        _9884 = mix(_5020, 1.0, metallic);\n        _9883 = true;\n    }\n    float _5073 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5073 > 0.0)\n    {\n        float _5081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9887 = _5073;\n        _9888 = _5081;\n        float _5088 = _5081 * _5081;\n        _9889 = _5088;\n        _9890 = _5088 * _5088;\n        float _5100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9892 = _5100;\n        _9885 = 1.0 - (_5073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5100, 0.0, 1.0), 5.0))));\n        _9883 = true;\n    }\n    vec3 _5119 = max(s.sheen_color, vec3(0.0));\n    float _5128 = max(_5119.x, max(_5119.y, _5119.z));\n    if (_5128 > 0.0)\n    {\n        float _5136 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9893 = true;\n        _9894 = _5119;\n        _9895 = _5136;\n        _9896 = _5136 * _5136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5136;\n        float _5153 = fa_sheen_albedo(param, param_1);\n        _9898 = _5153;\n        _9897 = 1.0 - min(_5128 * _5153, 1.0);\n        _9883 = true;\n    }\n    _9886 = _9885 * _9897;\n    float _5172 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5172 != 0.0)\n    {\n        vec3 _5187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5187;\n        if (dot(_5187, _5187) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5199 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5199.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5199.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5199.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5203 = t;\n        vec3 _5204 = normalize(_5203);\n        t = _5204;\n        vec3 _5229 = normalize((_5204 * cos(s.anisotropy_rotation)) + ((cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9900 = _5229;\n        _9901 = cross(n, _5229);\n        float _5239 = roughness * roughness;\n        float _5245 = mix(_5239, 1.0, _5172 * _5172);\n        bool _5247 = _5172 > 0.0;\n        _9902 = _5247 ? _5245 : _5239;\n        _9903 = _5247 ? _5239 : _5245;\n        _9899 = _5172;\n        _9883 = true;\n    }\n    return FaLayers(_9883, _9884, _9885, _9886, _9887, _9888, _9889, _9890, i.world_normal, _9892, _9893, _9894, _9895, _9896, _9897, _9898, _9899, _9900, _9901, _9902, _9903);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4038 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4038;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4684 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4689 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4684 > 0.0005000000237487256526947021484375)\n    {\n        if (_4689)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4684;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4684;\n        }\n    }\n    bool _4740 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4740)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4771 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4771)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4689 || _4740) || _4771)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4058 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4061 = _4058.x;\n    float _4063 = _4058.z;\n    vec2 e = vec2(_4061, _4063);\n    if (_4058.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4063)) * ((_4061 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4061)) * ((_4063 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8116 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8121 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8126 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8131 = fa_light_texel(param_3);\n    bool _8134 = _8131.z < 0.5;\n    bool _8142;\n    if (!_8134)\n    {\n        _8142 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8142 = _8134;\n    }\n    if (_8142)\n    {\n        return vec3(0.0);\n    }\n    float _8149 = max(_8116.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8152 = _8121.xyz;\n    vec3 _8156 = _8116.xyz;\n    vec3 _8160 = (fa_world_pos - _8156) / vec3(_8149);\n    vec3 _8169 = min(_8160 + vec3(0.5), (_8152 - vec3(0.5)) - _8160);\n    float _8178 = min(_8169.x, min(_8169.y, _8169.z));\n    if (!(_8178 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8193 = _8152 - vec3(1.0);\n    vec3 _8194 = clamp(_8160, vec3(0.0), _8193);\n    vec3 _8202 = min(floor(_8194), max(_8152 - vec3(2.0), vec3(0.0)));\n    vec3 _8206 = _8194 - _8202;\n    vec3 _8217 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8149));\n    int _8222 = int(_8126.y + 0.5);\n    float _8227 = 0.3257350027561187744140625 * n.y;\n    float _8231 = 0.3257350027561187744140625 * n.z;\n    float _8235 = 0.3257350027561187744140625 * n.x;\n    float _8242 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8249 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8258 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8265 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8278 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8285 = 8 + int(_8131.w);\n    float _8312;\n    float _8325;\n    float _8339;\n    for (int k = 0; k < _8285; k++)\n    {\n        float _8298 = float(k & 1);\n        float _8302 = float((k >> 1) & 1);\n        float _8306 = float((k >> 2) & 1);\n        if (_8298 > 0.5)\n        {\n            _8312 = _8206.x;\n        }\n        else\n        {\n            _8312 = 1.0 - _8206.x;\n        }\n        if (_8302 > 0.5)\n        {\n            _8325 = _8206.y;\n        }\n        else\n        {\n            _8325 = 1.0 - _8206.y;\n        }\n        if (_8306 > 0.5)\n        {\n            _8339 = _8206.z;\n        }\n        else\n        {\n            _8339 = 1.0 - _8206.z;\n        }\n        float _8349 = (_8312 * _8325) * _8339;\n        if (!(_8349 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8362 = min(_8202 + vec3(_8298, _8302, _8306), _8193);\n        int _8382 = int(((_8126.x + _8362.x) + (_8121.x * (_8362.y + (_8121.y * _8362.z)))) + 0.5);\n        vec2 _8397 = vec2(float(_8382 % _8222) * 10.0, 1024.0 + (float(_8382 / _8222) * 11.0));\n        vec2 param_4 = _8397 + vec2(9.5, 10.5);\n        vec4 _8405 = fa_gi_fetch(param_4);\n        bool _8408 = _8405.y < 0.5;\n        bool _8417;\n        if (!_8408)\n        {\n            _8417 = _8405.x > _8131.y;\n        }\n        else\n        {\n            _8417 = _8408;\n        }\n        if (_8417)\n        {\n            continue;\n        }\n        vec3 _8429 = _8217 - (_8156 + (_8362 * _8149));\n        float _8432 = length(_8429);\n        vec3 _8438 = _8429 / vec3(max(_8432, 9.9999997473787516355514526367188e-05));\n        float _8448 = max(9.9999997473787516355514526367188e-05, (dot(-_8438, n) + 1.0) * 0.5);\n        float w = _8349 * (_8448 * _8448);\n        vec3 param_5 = _8438;\n        vec2 param_6 = (_8397 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8467 = fa_gi_fetch(param_6);\n        float _8474 = _8432 / max(_8126.z, 9.9999997473787516355514526367188e-05);\n        float _8477 = _8467.x;\n        if (_8474 > _8477)\n        {\n            float _8490 = max(_8467.y - (_8477 * _8477), 0.0);\n            float _8495 = _8474 - _8477;\n            float _8504 = _8490 / max(_8490 + (_8495 * _8495), 9.9999999600419720025001879548654e-13);\n            w *= ((_8504 * _8504) * _8504);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8397 + vec2(0.5, 10.5);\n        vec2 param_8 = _8397 + vec2(1.5, 10.5);\n        vec2 param_9 = _8397 + vec2(2.5, 10.5);\n        vec2 param_10 = _8397 + vec2(3.5, 10.5);\n        vec2 param_11 = _8397 + vec2(4.5, 10.5);\n        vec2 param_12 = _8397 + vec2(5.5, 10.5);\n        vec2 param_13 = _8397 + vec2(6.5, 10.5);\n        vec2 param_14 = _8397 + vec2(7.5, 10.5);\n        vec2 param_15 = _8397 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8227)) + (fa_gi_fetch(param_9).xyz * _8231)) + (fa_gi_fetch(param_10).xyz * _8235)) + (fa_gi_fetch(param_11).xyz * _8242)) + (fa_gi_fetch(param_12).xyz * _8249)) + (fa_gi_fetch(param_13).xyz * _8258)) + (fa_gi_fetch(param_14).xyz * _8265)) + (fa_gi_fetch(param_15).xyz * _8278)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8178 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8628;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8628 = _8131.x;\n    }\n    else\n    {\n        _8628 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8126.w * _8628);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _8652 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _8657 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8662 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8662) && (k < 8); k++)\n    {\n        int param = _8657 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8652;\n        vec3 _8687 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8692 = param_3 * left;\n        acc += (_8687 * _8692);\n        left -= _8692;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8721 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8721;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8763 = vec4(fa_world_pos, 1.0);\n        vec2 _8782 = vec2(dot(fa_mesh_fs_params[26], _8763), dot(fa_mesh_fs_params[27], _8763)) / vec2(max(dot(fa_mesh_fs_params[28], _8763), 9.9999997473787516355514526367188e-05));\n        float _8791;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8791 = (_8782.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8791 = 0.5 - (_8782.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8782.x * 0.5) + 0.5, _8791) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6578;\n    if (fa_lm.z > 0.5)\n    {\n        _6578 = 0.0;\n    }\n    else\n    {\n        _6578 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6589 = _6578 < 1.0;\n    bool _6595;\n    if (_6589)\n    {\n        int param = li;\n        _6595 = fa_light_baked(param);\n    }\n    else\n    {\n        _6595 = _6589;\n    }\n    return _6595 ? _6578 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _879 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _892 = (c - (ru * hx)) - p;\n        vec3 _898 = ru * (2.0 * hx);\n        float _904 = max(dot(_898, _898), 9.9999999392252902907785028219223e-09);\n        float _908 = dot(_892, _898);\n        float t = clamp((-_908) / _904, 0.0, 1.0);\n        if (_879)\n        {\n            float _923 = dot(r, _898);\n            float _929 = _904 - (_923 * _923);\n            if (abs(_929) > (9.9999997473787516355514526367188e-06 * _904))\n            {\n                t = clamp(((dot(r, _892) * _923) - _908) / _929, 0.0, 1.0);\n            }\n        }\n        return (p + _892) + (_898 * t);\n    }\n    vec3 q = p;\n    float _961 = dot(r, axis);\n    bool _969;\n    if (_879)\n    {\n        _969 = abs(_961) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _969 = _879;\n    }\n    if (_969)\n    {\n        float _979 = dot(c - p, axis) / _961;\n        if (_979 > 0.0)\n        {\n            q = p + (r * _979);\n        }\n    }\n    vec3 _992 = q - c;\n    vec2 xy = vec2(dot(_992, ru), dot(_992, uu));\n    if (shape > 0.5)\n    {\n        float _1007 = length(xy);\n        if (_1007 > hx)\n        {\n            xy *= (hx / _1007);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _646 = abs(d);\n    float _648 = _646.x;\n    float _650 = _646.y;\n    bool _651 = _648 >= _650;\n    bool _659;\n    if (_651)\n    {\n        _659 = _648 >= _646.z;\n    }\n    else\n    {\n        _659 = _651;\n    }\n    int _660;\n    if (_659)\n    {\n        _660 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _674;\n        if (_650 >= _646.z)\n        {\n            _674 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _674 = (d.z > 0.0) ? 4 : 5;\n        }\n        _660 = _674;\n    }\n    return _660;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _799 = dot(d, right);\n    float _803 = dot(d, up);\n    float _814;\n    if (((_799 * _799) + (_803 * _803)) > 1.0000000133514319600180897396058e-10)\n    {\n        _814 = atan(_803, _799) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _814 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_814 - floor(_814)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1045 = fa_light_base(param);\n    bool _1049 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1045;\n    vec4 _1053 = fa_light_texel(param_1);\n    int param_2 = _1045 + 1;\n    vec4 _1058 = fa_light_texel(param_2);\n    float _1061 = _1058.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1073 = _1049 && (_1061 > 2.5);\n    fa_light_is_area = _1073;\n    bool _1075 = _1061 < 0.5;\n    vec3 l;\n    if (_1075)\n    {\n        l = normalize(_1053.xyz);\n        if (_1049)\n        {\n            int param_3 = _1045 + 6;\n            vec4 _1089 = fa_light_texel(param_3);\n            if (_1089.z > 0.5)\n            {\n                int param_4 = _1045 + 4;\n                vec4 _1099 = fa_light_texel(param_4);\n                int param_5 = _1045 + 5;\n                vec4 _1104 = fa_light_texel(param_5);\n                vec2 param_6 = _1089.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1099.xyz) * _1099.w, (-dot(world_pos, _1104.xyz)) * _1104.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1134 = _1053.xyz;\n        vec3 _1136 = _1134 - world_pos;\n        vec3 to_light = _1136;\n        float _1139 = length(_1136);\n        float reach = _1139;\n        bool front = true;\n        if (_1073)\n        {\n            int param_8 = _1045 + 7;\n            reach = max(_1139 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1045 + 4;\n            vec4 _1163 = fa_light_texel(param_9);\n            int param_10 = _1045 + 5;\n            vec4 _1168 = fa_light_texel(param_10);\n            int param_11 = _1045 + 6;\n            vec4 _1173 = fa_light_texel(param_11);\n            float _1174 = _1173.w;\n            int param_12 = _1045 + 2;\n            vec3 _1181 = normalize(fa_light_texel(param_12).xyz);\n            bool _1183 = _1174 > 1.5;\n            bool _1191;\n            if (!_1183)\n            {\n                _1191 = dot(_1181, to_light) < 0.0;\n            }\n            else\n            {\n                _1191 = _1183;\n            }\n            front = _1191;\n            vec3 r = vec3(0.0);\n            vec3 _1200 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1204 = dot(n, n) > 0.5;\n            bool _1212;\n            if (_1204)\n            {\n                _1212 = dot(_1200, _1200) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1212 = _1204;\n            }\n            if (_1212)\n            {\n                r = reflect(-normalize(_1200), normalize(n));\n            }\n            vec3 param_13 = _1134;\n            vec3 param_14 = _1181;\n            vec3 param_15 = _1163.xyz;\n            vec3 param_16 = _1168.xyz;\n            float param_17 = _1163.w;\n            float param_18 = _1168.w;\n            float param_19 = _1174;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1248 = length(to_light);\n        dist = _1248;\n        l = to_light / vec3(max(_1248, 9.9999997473787516355514526367188e-05));\n        float _1262 = reach / max(_1053.w, 0.001000000047497451305389404296875);\n        float _1268 = clamp(1.0 - (_1262 * _1262), 0.0, 1.0);\n        float _1270;\n        if (front)\n        {\n            _1270 = _1268 * _1268;\n        }\n        else\n        {\n            _1270 = 0.0;\n        }\n        atten = _1270;\n        bool _1281 = _1061 < 2.5;\n        if ((_1061 > 1.5) && _1281)\n        {\n            int param_22 = _1045 + 2;\n            vec4 _1289 = fa_light_texel(param_22);\n            float _1299 = _1289.w;\n            int param_23 = _1045 + 3;\n            vec4 _1304 = fa_light_texel(param_23);\n            float _1305 = _1304.x;\n            float cos_inner = _1305;\n            if (_1305 > 1.5)\n            {\n                cos_inner = mix(_1299, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1299, cos_inner, dot(-l, normalize(_1289.xyz)));\n        }\n        if (_1049 && (_1061 < 1.5))\n        {\n            int param_24 = _1045 + 6;\n            vec4 _1329 = fa_light_texel(param_24);\n            if (_1329.z > 0.5)\n            {\n                vec3 _1337 = -to_light;\n                int param_25 = _1045 + 4;\n                int param_26 = _1045 + 5;\n                vec3 _1351 = fa_light_texel(param_25).xyz;\n                vec3 _1355 = fa_light_texel(param_26).xyz;\n                vec3 _1364 = vec3(dot(_1337, _1351), dot(_1337, _1355), dot(_1337, cross(_1351, _1355)));\n                vec3 param_27 = _1364;\n                int _1368 = fa_cube_face(param_27);\n                int param_28 = _1368;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1395 = vec2(dot(_1364, cross(param_29, param_30)), dot(_1364, param_30)) / vec2(max(dot(_1364, param_29), 9.9999997473787516355514526367188e-05));\n                int _1399 = _1368 / 3;\n                vec2 param_31 = _1329.xy + (vec2(float(_1368 - (_1399 * 3)), float(_1399)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1395.x), 0.5 - (0.5 * _1395.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1045 + 7;\n            vec4 _1429 = fa_light_texel(param_33);\n            if (_1429.z > 0.5)\n            {\n                int param_34 = _1045 + 2;\n                int param_35 = _1045 + 4;\n                int param_36 = _1045 + 5;\n                vec2 param_37 = _1429.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1049 && _1281)\n            {\n                int param_42 = _1045 + 6;\n                vec4 _1476 = fa_light_texel(param_42);\n                int param_43 = _1045 + 7;\n                vec4 _1481 = fa_light_texel(param_43);\n                bool _1484 = _1476.z > 0.5;\n                bool _1491;\n                if (!_1484)\n                {\n                    _1491 = _1481.z > 0.5;\n                }\n                else\n                {\n                    _1491 = _1484;\n                }\n                if (_1491)\n                {\n                    int param_44 = _1045 + 2;\n                    vec4 _1498 = fa_light_texel(param_44);\n                    vec3 _1502 = normalize(_1498.xyz);\n                    int param_45 = _1045 + 4;\n                    vec4 _1507 = fa_light_texel(param_45);\n                    int param_46 = _1045 + 5;\n                    vec4 _1512 = fa_light_texel(param_46);\n                    if (_1484)\n                    {\n                        vec3 _1520 = -to_light;\n                        float _1527 = _1498.w;\n                        float _1543 = 0.5 / max(dot(_1520, _1502) * (sqrt(max(1.0 - (_1527 * _1527), 0.0)) / max(_1527, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1476.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1520, _1507.xyz) * _1543), 0.5 - (dot(_1520, _1512.xyz) * _1543));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1481.z > 0.5)\n                    {\n                        vec2 param_49 = _1481.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1502;\n                        vec3 param_52 = _1507.xyz;\n                        vec3 param_53 = _1512.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9871 = _1058.xyz * atten;\n    if (_1049)\n    {\n        _9871 *= fa_light_tint;\n    }\n    int _1612;\n    if (_1075)\n    {\n        _1612 = 0;\n    }\n    else\n    {\n        _1612 = ((_1061 > 1.5) && (_1061 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9871, atten, 1.0, dist, _1612);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2338;\n    if (i == 0)\n    {\n        _2338 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2354;\n        if (i == 1)\n        {\n            _2354 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2362;\n            if (i == 2)\n            {\n                _2362 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2362 = fa_shadows[24].w;\n            }\n            _2354 = _2362;\n        }\n        _2338 = _2354;\n    }\n    return _2338;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2395 = fa_shadow_depth(param, param_1);\n    float _2399;\n    if (conv.x < 0.5)\n    {\n        _2399 = _2395;\n    }\n    else\n    {\n        _2399 = (conv.y * conv.z) / (conv.z - (_2395 * (conv.z - conv.y)));\n    }\n    return _2399;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2445 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2451 = vec2(cos(_2445), sin(_2445));\n    vec2 dir = _2451;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2460;\n        if (k < 0.0)\n        {\n            _2460 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2460 = k;\n        }\n        float _2479 = clamp((_2460 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2498 = sqrt((float(i) + 0.5) * 0.0625) * _2479;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2498));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2512 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2512 < (zr - (_2498 * plane)))\n            {\n                sum += _2512;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2540 = sum / cnt;\n        float _2550;\n        if (k < 0.0)\n        {\n            _2550 = (-k) / max(_2540, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2550 = k;\n        }\n        radius = clamp(((max(zr - _2540, 0.0) * unit) * _2550) / texel_m, 1.5, 16.0);\n        dir = _2451;\n    }\n    float lit = 0.0;\n    int _2576 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2576; i_1++)\n    {\n        float _2595 = sqrt((float(i_1) + 0.5) / float(_2576)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2595));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2595 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2576);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2641 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2646 = clamp(dot(n, l), 0.0, 1.0);\n    float _2652 = sqrt(1.0 - (_2646 * _2646));\n    float _2660 = min(_2652 / max(_2646, 0.20000000298023223876953125), 4.0);\n    float _2665;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2665 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2665 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2690 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2665 * _2652)), 1.0);\n    float _2697 = _2690.x;\n    bool _2700 = _2697 < fa_shadows[ci * 1 + 16].x;\n    bool _2709;\n    if (!_2700)\n    {\n        _2709 = _2697 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2709 = _2700;\n    }\n    bool _2718;\n    if (!_2709)\n    {\n        _2718 = _2690.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2718 = _2709;\n    }\n    bool _2727;\n    if (!_2718)\n    {\n        _2727 = _2690.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2727 = _2718;\n    }\n    bool _2734;\n    if (!_2727)\n    {\n        _2734 = _2690.z > 1.0;\n    }\n    else\n    {\n        _2734 = _2727;\n    }\n    if (_2734)\n    {\n        return -1.0;\n    }\n    float _2742;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2742 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2742 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2690.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2690.z - ((_2742 * (1.0 + (0.5 * _2660))) / _2641);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2641;\n    float param_5 = _2641 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2660, 3.0)) * 0.5) / _2641;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3120 = int(fa_shadows[25].x + 0.5);\n    if (_3120 < 1)\n    {\n        return 1.0;\n    }\n    float _3135 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3120 - 1;\n    if (_3135 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3147 = _3120 > 1;\n    bool _3154;\n    if (_3147)\n    {\n        _3154 = _3135 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    if (_3154)\n    {\n        ci = 1;\n    }\n    bool _3158 = _3120 > 2;\n    bool _3165;\n    if (_3158)\n    {\n        _3165 = _3135 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3165 = _3158;\n    }\n    if (_3165)\n    {\n        ci = 2;\n    }\n    bool _3169 = _3120 > 3;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3135 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3187 = min(_3120, 4);\n    float _3228;\n    for (int c = ci; c < _3187; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3207 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3207;\n            break;\n        }\n        if (_3207 < 0.0)\n        {\n            continue;\n        }\n        s = _3207;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3228 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3228 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3247 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3228, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3135 - (fa_shadow_split_at(param_7) - _3247)) / _3247, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3279;\n        if ((ci + 1) < _3120)\n        {\n            _3279 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3279 = 1.0;\n        }\n        s = mix(s, _3279, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3387 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3393;\n    if (_3387)\n    {\n        _3393 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3393 = _3387;\n    }\n    if (_3393)\n    {\n        float _3407 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3415 = vec4(fa_world_pos, 1.0);\n        float _3421 = dot(fa_mesh_fs_params[28], _3415);\n        if (_3421 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3440 = vec2(dot(fa_mesh_fs_params[26], _3415), dot(fa_mesh_fs_params[27], _3415)) / vec2(_3421);\n            float _3445 = (_3440.x * 0.5) + 0.5;\n            float _3449;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3449 = (_3440.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3449 = 0.5 - (_3440.y * 0.5);\n            }\n            bool _3465 = _3445 >= 0.0;\n            bool _3471;\n            if (_3465)\n            {\n                _3471 = _3445 < 1.0;\n            }\n            else\n            {\n                _3471 = _3465;\n            }\n            bool _3477;\n            if (_3471)\n            {\n                _3477 = _3449 >= 0.0;\n            }\n            else\n            {\n                _3477 = _3471;\n            }\n            bool _3483;\n            if (_3477)\n            {\n                _3483 = _3449 < 1.0;\n            }\n            else\n            {\n                _3483 = _3477;\n            }\n            if (_3483)\n            {\n                vec4 _3508 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3445, _3449) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3511 = _3508.w > 0.5;\n                bool _3527;\n                if (_3511)\n                {\n                    _3527 = abs(_3407 - _3508.x) <= (((0.00200000009499490261077880859375 * _3407) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3527 = _3511;\n                }\n                if (_3527)\n                {\n                    rt_hit = true;\n                    rt_vis = _3508.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3534 = !rt_hit;\n    bool _3541;\n    if (!_3534)\n    {\n        _3541 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3541 = _3534;\n    }\n    if (_3541)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3557;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3557 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3557 = rt_vis;\n        }\n        return _3557;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3580 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3583 = _3580.w > 0.5;\n    bool _3593;\n    if (_3583)\n    {\n        _3593 = abs(d - _3580.x) <= tol;\n    }\n    else\n    {\n        _3593 = _3583;\n    }\n    if (_3593)\n    {\n        best = min(best, mod(floor(_3580.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2800 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2807;\n    if (!_2800)\n    {\n        _2807 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2807 = _2800;\n    }\n    if (_2807)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2820 = fa_light_texel(param);\n    float _2821 = _2820.x;\n    if (_2821 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2830 = int(_2821 + 0.5);\n    int param_1 = _2830;\n    vec4 _2834 = fa_light_texel(param_1);\n    int param_2 = _2830 + 1;\n    vec4 _2839 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2842 = _2834.y;\n    if (_2842 > 0.0)\n    {\n        float _2859 = 1.0 - smoothstep(0.75 * _2842, _2842, length(world - fa_shadows[27].xyz));\n        fade = _2859;\n        if (_2859 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2834.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2883 = (_2830 + 2) + (face * 6);\n    int param_4 = _2883;\n    int param_5 = _2883 + 1;\n    int param_6 = _2883 + 3;\n    vec4 _2897 = fa_light_texel(param_6);\n    int param_7 = _2883 + 4;\n    vec4 _2902 = fa_light_texel(param_7);\n    int param_8 = _2883 + 5;\n    vec4 _2907 = fa_light_texel(param_8);\n    float _2919 = _2907.x * max(dot(_2897, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2924 = clamp(dot(n, l), 0.0, 1.0);\n    float _2947 = clamp(dot(n, _2897.xyz), -1.0, 1.0);\n    float _2966 = min(sqrt(1.0 - (_2947 * _2947)) / max(abs(dot(n, world - lpos)) / max(dot(_2897, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2969 = _2839.y;\n    float _2971;\n    if (_2969 > 0.0)\n    {\n        _2971 = _2969;\n    }\n    else\n    {\n        _2971 = 1.5 * _2919;\n    }\n    vec4 _2991 = vec4(world + (n * (_2971 * sqrt(1.0 - (_2924 * _2924)))), 1.0);\n    float _2995 = dot(_2897, _2991);\n    float _2998 = _2907.y;\n    if (_2995 < _2998)\n    {\n        return 1.0;\n    }\n    vec2 _3013 = vec2(dot(fa_light_texel(param_4), _2991), dot(fa_light_texel(param_5), _2991)) / vec2(_2995);\n    float _3015 = _3013.x;\n    bool _3018 = _3015 < _2902.x;\n    bool _3027;\n    if (!_3018)\n    {\n        _3027 = _3015 > _2902.z;\n    }\n    else\n    {\n        _3027 = _3018;\n    }\n    bool _3036;\n    if (!_3027)\n    {\n        _3036 = _3013.y < _2902.y;\n    }\n    else\n    {\n        _3036 = _3027;\n    }\n    bool _3045;\n    if (!_3036)\n    {\n        _3045 = _3013.y > _2902.w;\n    }\n    else\n    {\n        _3045 = _3036;\n    }\n    if (_3045)\n    {\n        return 1.0;\n    }\n    float _3051 = _2839.x;\n    float _3053;\n    if (_3051 > 0.0)\n    {\n        _3053 = _3051;\n    }\n    else\n    {\n        _3053 = 1.5 * _2919;\n    }\n    vec2 param_9 = _3013;\n    vec4 param_10 = _2902;\n    float param_11 = _2995 - (_3053 * (1.0 + (0.5 * _2966)));\n    float param_12 = _2919;\n    float param_13 = 1.0;\n    float param_14 = _2907.z * 0.25;\n    float param_15 = (_2919 * min(_2966, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2998, _2907.z);\n    int param_17 = int(_2834.z + 0.5);\n    float param_18 = _2834.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3613 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3619;\n    if (_3613)\n    {\n        _3619 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3619 = _3613;\n    }\n    bool _3625;\n    if (_3619)\n    {\n        _3625 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3625 = _3619;\n    }\n    if (_3625)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3637 = fa_light_texel(param);\n        float _3638 = _3637.z;\n        if (_3638 > 0.5)\n        {\n            traced = true;\n            float _3651 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3657 = ((0.00200000009499490261077880859375 * _3651) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3663 = vec4(world, 1.0);\n            float _3668 = dot(fa_mesh_fs_params[28], _3663);\n            if (_3668 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3685 = vec2(dot(fa_mesh_fs_params[26], _3663), dot(fa_mesh_fs_params[27], _3663)) / vec2(_3668);\n                float _3690 = (_3685.x * 0.5) + 0.5;\n                float _3694;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3694 = (_3685.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3694 = 0.5 - (_3685.y * 0.5);\n                }\n                bool _3710 = _3690 >= 0.0;\n                bool _3716;\n                if (_3710)\n                {\n                    _3716 = _3690 < 1.0;\n                }\n                else\n                {\n                    _3716 = _3710;\n                }\n                bool _3722;\n                if (_3716)\n                {\n                    _3722 = _3694 >= 0.0;\n                }\n                else\n                {\n                    _3722 = _3716;\n                }\n                bool _3728;\n                if (_3722)\n                {\n                    _3728 = _3694 < 1.0;\n                }\n                else\n                {\n                    _3728 = _3722;\n                }\n                if (_3728)\n                {\n                    ivec2 _3735 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3746 = clamp(ivec2(vec2(_3690, _3694) * fa_mesh_fs_params[24].zw), ivec2(0), _3735 - ivec2(1));\n                    float _3750;\n                    if (_3638 < 1.5)\n                    {\n                        _3750 = 1.0;\n                    }\n                    else\n                    {\n                        _3750 = (_3638 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3765 = texelFetch(fa_screen_tex_fa_shadow_smp, _3746, 0);\n                    bool _3768 = _3765.w > 0.5;\n                    bool _3778;\n                    if (_3768)\n                    {\n                        _3778 = abs(_3651 - _3765.x) <= _3657;\n                    }\n                    else\n                    {\n                        _3778 = _3768;\n                    }\n                    if (_3778)\n                    {\n                        best = mod(floor(_3765.z / _3750), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3746 + ivec2(-1);\n                        ivec2 param_2 = _3735;\n                        float param_3 = _3651;\n                        float param_4 = _3657;\n                        float param_5 = _3750;\n                        float param_6 = best;\n                        float _3804 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3804;\n                        ivec2 param_7 = _3746 + ivec2(0, -1);\n                        ivec2 param_8 = _3735;\n                        float param_9 = _3651;\n                        float param_10 = _3657;\n                        float param_11 = _3750;\n                        float param_12 = _3804;\n                        float _3819 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3819;\n                        ivec2 param_13 = _3746 + ivec2(1, -1);\n                        ivec2 param_14 = _3735;\n                        float param_15 = _3651;\n                        float param_16 = _3657;\n                        float param_17 = _3750;\n                        float param_18 = _3819;\n                        float _3834 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3834;\n                        ivec2 param_19 = _3746 + ivec2(-1, 0);\n                        ivec2 param_20 = _3735;\n                        float param_21 = _3651;\n                        float param_22 = _3657;\n                        float param_23 = _3750;\n                        float param_24 = _3834;\n                        float _3849 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3849;\n                        ivec2 param_25 = _3746 + ivec2(1, 0);\n                        ivec2 param_26 = _3735;\n                        float param_27 = _3651;\n                        float param_28 = _3657;\n                        float param_29 = _3750;\n                        float param_30 = _3849;\n                        float _3864 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3864;\n                        ivec2 param_31 = _3746 + ivec2(-1, 1);\n                        ivec2 param_32 = _3735;\n                        float param_33 = _3651;\n                        float param_34 = _3657;\n                        float param_35 = _3750;\n                        float param_36 = _3864;\n                        float _3879 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3879;\n                        ivec2 param_37 = _3746 + ivec2(0, 1);\n                        ivec2 param_38 = _3735;\n                        float param_39 = _3651;\n                        float param_40 = _3657;\n                        float param_41 = _3750;\n                        float param_42 = _3879;\n                        float _3894 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3894;\n                        ivec2 param_43 = _3746 + ivec2(1);\n                        ivec2 param_44 = _3735;\n                        float param_45 = _3651;\n                        float param_46 = _3657;\n                        float param_47 = _3750;\n                        float param_48 = _3894;\n                        float _3909 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3909;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3912 = !traced;\n    bool _3919;\n    if (!_3912)\n    {\n        _3919 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3919 = _3912;\n    }\n    if (_3919)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5792 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5799;\n    if (!_5792)\n    {\n        _5799 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5799 = _5792;\n    }\n    if (_5799)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5812 = fa_light_texel(param);\n    float _5813 = _5812.y;\n    float len = _5813;\n    if (_5813 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5825 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5834 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5825);\n    if (_5834 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5840 = len;\n    float _5843 = min(_5840, 0.89999997615814208984375 * dist);\n    len = _5843;\n    float _5848 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5825);\n    float _5853 = _5848 + (0.5 * _5843);\n    vec3 _5859 = world + (gn * _5848);\n    float _5861 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5922;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5876 = (float(k) + _5861) * 0.083333335816860198974609375;\n        vec3 _5884 = _5859 + (l * (_5876 * len));\n        vec4 _5890 = vec4(_5884, 1.0);\n        float _5895 = dot(fa_mesh_fs_params[28], _5890);\n        if (_5895 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5913 = vec2(dot(fa_mesh_fs_params[26], _5890), dot(fa_mesh_fs_params[27], _5890)) / vec2(_5895);\n        float _5917 = _5913.x * 0.5;\n        float _5918 = _5917 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5922 = (_5913.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5922 = 0.5 - (_5913.y * 0.5);\n        }\n        bool _5938 = _5918 < 0.0;\n        bool _5945;\n        if (!_5938)\n        {\n            _5945 = _5918 >= 1.0;\n        }\n        else\n        {\n            _5945 = _5938;\n        }\n        bool _5952;\n        if (!_5945)\n        {\n            _5952 = _5922 < 0.0;\n        }\n        else\n        {\n            _5952 = _5945;\n        }\n        bool _5959;\n        if (!_5952)\n        {\n            _5959 = _5922 >= 1.0;\n        }\n        else\n        {\n            _5959 = _5952;\n        }\n        if (_5959)\n        {\n            break;\n        }\n        vec4 _5983 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5918, _5922) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5983.w < 0.5)\n        {\n            continue;\n        }\n        float _6001 = (dot(fa_mesh_fs_params[29].xyz, _5884) + fa_mesh_fs_params[29].w) - _5983.x;\n        if ((_6001 > _5848) && (_6001 < _5853))\n        {\n            occ = max(occ, (1.0 - (_5876 * _5876)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5918, 0.5 - _5917), min(_5922, 1.0 - _5922))));\n        }\n    }\n    return 1.0 - (occ * _5834);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6663 = fa_baked_keep(param);\n    if (_6663 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6689 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9940 = _6689.color;\n    float _9941 = _6689.attenuation;\n    float _9942 = _6689.shadow;\n    bool _6692 = _6689.type == 0;\n    if (_6692 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6689.direction;\n        float _6703 = fa_shadow_factor(param_5, param_6);\n        _9942 = _6703;\n        _9940 *= _6703;\n    }\n    else\n    {\n        bool _6714 = _6689.type != 0;\n        bool _6720;\n        if (_6714)\n        {\n            _6720 = _9941 > 0.0;\n        }\n        else\n        {\n            _6720 = _6714;\n        }\n        if (_6720)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6689.direction;\n            float _6739 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9942 = _6739;\n            _9940 *= _6739;\n        }\n    }\n    bool _6749 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6755;\n    if (_6749)\n    {\n        _6755 = _9941 > 0.0;\n    }\n    else\n    {\n        _6755 = _6749;\n    }\n    if (_6755)\n    {\n        float _6762;\n        if (_6692)\n        {\n            _6762 = 1000000000.0;\n        }\n        else\n        {\n            _6762 = _6689._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6689.direction;\n        float param_18 = _6762;\n        float _6780 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9942 *= _6780;\n        _9940 *= _6780;\n    }\n    float _6793 = _9941;\n    float _6794 = _6793 * _6663;\n    _9941 = _6794;\n    vec3 _6798 = _9940;\n    vec3 _6799 = _6798 * _6663;\n    _9940 = _6799;\n    return LightSample(_6689.direction, _6799, _6794, _9942, _6689._distance, _6689.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _6833 = v - (n * dot(v, n));\n    vec3 t = _6833;\n    float _6837 = dot(_6833, _6833);\n    float l2 = _6837;\n    if (_6837 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _6847;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _6847 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _6847 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _6847;\n        l2 = dot(_6847, _6847);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7234;\n    if ((j == 0) || (j == 7))\n    {\n        _7234 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7244;\n        if ((j == 3) || (j == 4))\n        {\n            _7244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7244 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7234 = _7244;\n    }\n    float _7265;\n    if ((j == 1) || (j == 2))\n    {\n        _7265 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7274;\n        if ((j == 5) || (j == 6))\n        {\n            _7274 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7274 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7265 = _7274;\n    }\n    return (pc + (ex * _7234)) + (ey * _7265);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _6882 = dot(a, a);\n    float _6886 = dot(b, b);\n    if ((_6882 < 1.0000000195414813782625560981111e-24) || (_6886 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6900 = a * inversesqrt(_6882);\n    vec3 _6905 = b * inversesqrt(_6886);\n    float _6909 = dot(_6900, _6905);\n    float _6912 = abs(_6909);\n    float g = (((((((((((0.0416471660137176513671875 * _6912) - 0.1924748718738555908203125) * _6912) + 0.4179156124591827392578125) * _6912) - 0.616057217121124267578125) * _6912) + 0.777722418308258056640625) * _6912) - 0.999542415142059326171875) * _6912) + 1.570791721343994140625;\n    if (_6909 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_6909 * _6909), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_6900, _6905) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _6969 = a.z > 0.0;\n    bool _6973 = b.z > 0.0;\n    if (_6969 && _6973)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_6969 != _6973)\n        {\n            vec3 _7008 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7008.z = 0.0;\n            if (_6969)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7008;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7008;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7008;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7008;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7057 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7083 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7109 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7135 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7057;\n    vec3 param_1 = _7083;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7083;\n    vec3 param_7 = _7109;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7109;\n    vec3 param_13 = _7135;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7135;\n    vec3 param_19 = _7057;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7303 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7321;\n    for (int k = 0; k < (2 * _7303); k++)\n    {\n        bool _7318 = k >= _7303;\n        if (_7318)\n        {\n            _7321 = k - _7303;\n        }\n        else\n        {\n            _7321 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7303 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7367 = 2 * _7321;\n            int param_4 = _7367 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7367 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7367 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7404 = bvec4(_7318);\n        vec4 param_16 = vec4(_7404.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7404.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7404.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7404.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7415 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7318)\n        {\n            vec2 _10196 = sum;\n            _10196.y = _10196.y + _7415;\n            sum = _10196;\n        }\n        else\n        {\n            vec2 _10199 = sum;\n            _10199.x = _10199.x + _7415;\n            sum = _10199;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7439 = fa_light_base(param);\n    int param_1 = _7439;\n    int param_2 = _7439 + 1;\n    int param_3 = _7439 + 2;\n    int param_4 = _7439 + 4;\n    vec4 _7461 = fa_light_texel(param_4);\n    int param_5 = _7439 + 5;\n    vec4 _7466 = fa_light_texel(param_5);\n    int param_6 = _7439 + 6;\n    vec4 _7471 = fa_light_texel(param_6);\n    float _7472 = _7471.w;\n    vec3 _7477 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7479 = _7472 < 1.5;\n    bool _7486;\n    if (_7479)\n    {\n        _7486 = dot(normalize(fa_light_texel(param_3).xyz), _7477) >= 0.0;\n    }\n    else\n    {\n        _7486 = _7479;\n    }\n    if (_7486)\n    {\n        return vec3(0.0);\n    }\n    bool _7495 = (_7472 > 0.5) && _7479;\n    float _7499 = _7495 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7502 = _7461.xyz;\n    float _7504 = _7461.w;\n    vec3 _7510 = _7466.xyz;\n    float _7512 = _7466.w;\n    vec3 up = _7510 * (_7512 * _7499);\n    float _7518;\n    if (_7495)\n    {\n        _7518 = (3.1415927410125732421875 * _7504) * _7504;\n    }\n    else\n    {\n        _7518 = (4.0 * _7504) * _7512;\n    }\n    if (_7472 > 1.5)\n    {\n        vec3 _7544 = cross(_7502, -_7477);\n        vec3 perp = _7544;\n        float _7548 = dot(_7544, _7544);\n        vec3 _7551;\n        if (_7548 > 1.0000000133514319600180897396058e-10)\n        {\n            _7551 = perp * inversesqrt(_7548);\n        }\n        else\n        {\n            _7551 = _7510;\n        }\n        perp = _7551;\n        up = _7551 * _7512;\n    }\n    float _7572 = max(_7518, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7582 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7582;\n    vec3 param_10 = n;\n    vec3 param_11 = _7477;\n    vec3 param_12 = _7582;\n    vec3 param_13 = n;\n    vec3 param_14 = _7502 * (_7504 * _7499);\n    vec3 param_15 = _7582;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7613 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7613;\n    vec2 param_21 = _7613 + vec2(64.0, 0.0);\n    vec4 _7623 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7472;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7635 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7635.x) + (((f0 * _7623.x) + ((vec3(f90) - f0) * _7623.y)) * _7635.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7477, _7477)) + _7572) / _7572) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5529 = 1.0 / alpha;\n    return ((2.0 + _5529) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5529)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5564 = max(dot(L.nc, l), 0.0);\n    float _5570 = max(dot(L.nc, h), 0.0);\n    float _5579 = ((_5570 * _5570) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5579) * _5579)) * (0.5 / max(mix((2.0 * _5564) * L.coat_ndv, _5564 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5564)) * _5564;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7672;\n    if (L.sheen_on)\n    {\n        _7672 = L.sheen_scale;\n    }\n    else\n    {\n        _7672 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7672);\n    vec3 _7685 = normalize(l + v);\n    int param = li;\n    vec3 _7696 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7705 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7685), 0.0);\n        float param_3 = _7705;\n        float param_4 = ndv;\n        result += ((L.sheen * _7696) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7705)) * _7705) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7685;\n        float param_8 = max(dot(v, _7685), 0.0);\n        result += (_7696 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5432 = tdh / at;\n    float _5436 = bdh / ab;\n    float _5448 = ((_5432 * _5432) + (_5436 * _5436)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5448) * _5448);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5628 = step(9.9999997473787516355514526367188e-05, ndl);\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5707 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5707) * _5707);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + (((f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0))) * ((d_ggx * vis) * 3.1415927410125732421875)) * _5628);\n    if (L.sheen_on)\n    {\n        float param_13 = L.sheen_alpha;\n        float param_14 = ndh;\n        float param_15 = ndl;\n        float param_16 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_13, param_14) * fa_v_ashikhmin(param_15, param_16)) * 3.1415927410125732421875) * _5628));\n    }\n    vec3 result = base * (L.keep * ndl);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_17 = L;\n        vec3 param_18 = l;\n        vec3 param_19 = h;\n        float param_20 = vdh;\n        result += vec3(fa_layers_coat(param_17, param_18, param_19, param_20));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4835 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4838 = _4835.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4838 * _4838, exp2((-9.27999973297119140625) * ndv)) * _4838) + _4835.y)) + _4835.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4278 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4285 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4292 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4298 = dot(bx.xyz, d);\n    float _4302 = dot(by.xyz, d);\n    float _4306 = dot(bz.xyz, d);\n    float _4312;\n    if (_4298 > 9.9999999747524270787835121154785e-07)\n    {\n        _4312 = (1.0 - _4278) / _4298;\n    }\n    else\n    {\n        float _4326;\n        if (_4298 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4326 = ((-1.0) - _4278) / _4298;\n        }\n        else\n        {\n            _4326 = 1000000015047466219876688855040.0;\n        }\n        _4312 = _4326;\n    }\n    float tx = _4312;\n    float _4343;\n    if (_4302 > 9.9999999747524270787835121154785e-07)\n    {\n        _4343 = (1.0 - _4285) / _4302;\n    }\n    else\n    {\n        float _4356;\n        if (_4302 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4356 = ((-1.0) - _4285) / _4302;\n        }\n        else\n        {\n            _4356 = 1000000015047466219876688855040.0;\n        }\n        _4343 = _4356;\n    }\n    float ty = _4343;\n    float _4372;\n    if (_4306 > 9.9999999747524270787835121154785e-07)\n    {\n        _4372 = (1.0 - _4292) / _4306;\n    }\n    else\n    {\n        float _4385;\n        if (_4306 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4385 = ((-1.0) - _4292) / _4306;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0;\n        }\n        _4372 = _4385;\n    }\n    float _4397 = tx;\n    float _4400 = (_4397 > 0.0) ? _4397 : 1000000015047466219876688855040.0;\n    tx = _4400;\n    float _4401 = ty;\n    float _4404 = (_4401 > 0.0) ? _4401 : 1000000015047466219876688855040.0;\n    ty = _4404;\n    float _4414 = min(_4400, min(_4404, (_4372 > 0.0) ? _4372 : 1000000015047466219876688855040.0));\n    if (_4414 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4430 = (fa_world_pos + (d * _4414)) - posw.xyz;\n    vec3 _4435;\n    if (dot(_4430, _4430) > 1.0000000133514319600180897396058e-10)\n    {\n        _4435 = normalize(_4430);\n    }\n    else\n    {\n        _4435 = d;\n    }\n    return _4435;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = res + 2.0;\n    }\n    float _4120;\n    if (lv == 0)\n    {\n        _4120 = 0.0;\n    }\n    else\n    {\n        _4120 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4110, _4120)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4166;\n    if (res > 64.5)\n    {\n        _4166 = 5.0;\n    }\n    else\n    {\n        _4166 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4181 = clamp(rough, 0.0, 1.0) * (_4166 - 1.0);\n    int _4188 = int(min(floor(_4181), _4166 - 2.0));\n    float _4193 = _4181 - float(_4188);\n    vec3 param = d;\n    vec2 _4197 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4188;\n    vec2 param_4 = _4197;\n    vec3 _4207 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4193 < 0.00200000009499490261077880859375)\n    {\n        return _4207;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4188 + 1;\n    vec2 param_8 = _4197;\n    return mix(_4207, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4193));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4453 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4457 = _4453 > 0.0005000000237487256526947021484375;\n    bool _4464;\n    if (_4457)\n    {\n        _4464 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4464 = _4457;\n    }\n    if (_4464)\n    {\n        float _4470 = rough * rough;\n        float _4501 = 0.60000002384185791015625 * _4470;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4470)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4501, 0.0500000007450580596923828125 + _4501, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4470 * 0.60000002384185791015625)) * _4453;\n    }\n    vec4 _4565;\n    vec4 _4586;\n    vec4 _4600;\n    vec4 _4614;\n    vec4 _4628;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4453;\n        bool _4555;\n        if (_4457)\n        {\n            _4555 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4555 = _4457;\n        }\n        bool run = _4555;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4565 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4565 = fa_mesh_fs_params[47];\n            }\n            origin = _4565.xy;\n            res = _4565.z;\n            wgt = _4565.w;\n            run = _4565.w > 0.0;\n            if (t == 1)\n            {\n                _4586 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4586 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4600 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4600 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4614 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4614 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4628 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4628 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4586;\n                vec4 param_2 = _4600;\n                vec4 param_3 = _4614;\n                vec4 param_4 = _4628;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.aniso != 0.0)\n    {\n        vec3 _5280;\n        if (L.aniso >= 0.0)\n        {\n            _5280 = L.b;\n        }\n        else\n        {\n            _5280 = L.t;\n        }\n        rn = normalize(mix(n, cross(cross(_5280, v), _5280), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5311 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5311.x) + (vec3(L.f90) * _5311.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5381 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5381.x) + _5381.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6105 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6109 = fa_xm_origin(param_1);\n    vec2 _6115 = (uv * _6105) - vec2(0.5);\n    vec2 _6118 = fract(_6115);\n    vec2 _6121 = floor(_6115);\n    vec2 param_2 = _6105;\n    vec2 param_3 = _6109;\n    vec2 param_4 = _6121;\n    vec2 param_5 = _6105;\n    vec2 param_6 = _6109;\n    vec2 param_7 = _6121 + vec2(1.0, 0.0);\n    vec2 param_8 = _6105;\n    vec2 param_9 = _6109;\n    vec2 param_10 = _6121 + vec2(0.0, 1.0);\n    vec2 param_11 = _6105;\n    vec2 param_12 = _6109;\n    vec2 param_13 = _6121 + vec2(1.0);\n    vec3 _6163 = vec3(_6118.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6163), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6163), vec3(_6118.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6182 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6186 = clamp(lod, 0.0, _6182);\n    int _6190 = int(floor(_6186));\n    int param = _6190;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6200 = float(_6190);\n    float _6201 = _6186 - _6200;\n    bool _6203 = _6201 > 0.001000000047497451305389404296875;\n    bool _6210;\n    if (_6203)\n    {\n        _6210 = _6200 < _6182;\n    }\n    else\n    {\n        _6210 = _6203;\n    }\n    if (_6210)\n    {\n        int param_2 = _6190 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6201));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6236 = fa_env_brdf(param, param_1);\n    vec3 _6260 = ((vec3(1.0) - clamp((f0 * _6236.x) + (vec3(f90) * _6236.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6260;\n    float _6266 = max(s.thickness, 0.0);\n    bool _6271 = _6266 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6271)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6266);\n    }\n    bool _6296 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6302;\n    if (_6296)\n    {\n        _6302 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6302 = _6296;\n    }\n    bool _6309;\n    if (!_6302)\n    {\n        _6309 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6309 = _6302;\n    }\n    if (_6309)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6324 = vec4(fa_world_pos, 1.0);\n    float _6329 = dot(fa_mesh_fs_params[28], _6324);\n    vec2 uv0 = vec2(0.5);\n    if (_6329 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6347 = vec2(dot(fa_mesh_fs_params[26], _6324), dot(fa_mesh_fs_params[27], _6324)) / vec2(_6329);\n        float _6355;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6355 = (_6347.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6355 = 0.5 - (_6347.y * 0.5);\n        }\n        uv0 = vec2((_6347.x * 0.5) + 0.5, _6355);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6376 = fa_xm_size(param_2);\n        vec2 _6384 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6376);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6384), 0).w > 0.5)\n        {\n            int _6404 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6427 = abs(dx) > _6404;\n                    bool _6435;\n                    if (!_6427)\n                    {\n                        _6435 = abs(dy) > _6404;\n                    }\n                    else\n                    {\n                        _6435 = _6427;\n                    }\n                    if (_6435)\n                    {\n                        continue;\n                    }\n                    vec4 _6456 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6384 + vec2(float(dx), float(dy)), vec2(0.0), _6376 - vec2(1.0))), 0);\n                    if (_6456.w > 0.5)\n                    {\n                        acc += _6456.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6260 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6271)\n    {\n        vec4 _6504 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6266), 1.0);\n        float _6509 = dot(fa_mesh_fs_params[28], _6504);\n        uv = vec2(0.5);\n        if (_6509 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6526 = vec2(dot(fa_mesh_fs_params[26], _6504), dot(fa_mesh_fs_params[27], _6504)) / vec2(_6509);\n            float _6534;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6534 = (_6526.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6534 = 0.5 - (_6526.y * 0.5);\n            }\n            uv = vec2((_6526.x * 0.5) + 0.5, _6534);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3307 = int(fa_shadows[25].x + 0.5);\n    float _3317 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3322 = _3307 > 0;\n    bool _3331;\n    if (_3322)\n    {\n        int param = _3307 - 1;\n        _3331 = _3317 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3331 = _3322;\n    }\n    if (_3331)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3337 = _3307 > 1;\n        bool _3344;\n        if (_3337)\n        {\n            _3344 = _3317 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3344 = _3337;\n        }\n        if (_3344)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3350 = _3307 > 2;\n        bool _3357;\n        if (_3350)\n        {\n            _3357 = _3317 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3357 = _3350;\n        }\n        if (_3357)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3363 = _3307 > 3;\n        bool _3370;\n        if (_3363)\n        {\n            _3370 = _3317 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3370 = _3363;\n        }\n        if (_3370)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _9599 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9599 = -_9599;\n    }\n    vec3 _8904 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param = fa_world_pos;\n    fa_cluster_begin(param);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n    Surface _8912 = fa_standard_surface(param_1);\n    vec3 _9630 = _8912.albedo;\n    float _9631 = _8912.alpha;\n    vec3 _9632 = _8912.normal;\n    float _9633 = _8912.metallic;\n    float _9634 = _8912.roughness;\n    float _9635 = _8912.occlusion;\n    vec3 _9636 = _8912.emission;\n    float _9637 = _8912.clearcoat;\n    float _9638 = _8912.clearcoat_roughness;\n    vec3 _9639 = _8912.sheen_color;\n    float _9640 = _8912.sheen_roughness;\n    float _9641 = _8912.anisotropy;\n    float _9642 = _8912.anisotropy_rotation;\n    float _9643 = _8912.specular;\n    float _9644 = _8912.ior;\n    vec3 _9645 = _8912.specular_color;\n    float _9646 = _8912.transmission;\n    float _9647 = _8912.thickness;\n    vec3 _9648 = _8912.attenuation_color;\n    float _9649 = _8912.attenuation_distance;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n    Surface param_3 = _8912;\n    surface(param_2, param_3);\n    _9630 = param_3.albedo;\n    _9631 = param_3.alpha;\n    _9632 = param_3.normal;\n    _9633 = param_3.metallic;\n    _9634 = param_3.roughness;\n    _9635 = param_3.occlusion;\n    _9636 = param_3.emission;\n    _9637 = param_3.clearcoat;\n    _9638 = param_3.clearcoat_roughness;\n    _9639 = param_3.sheen_color;\n    _9640 = param_3.sheen_roughness;\n    _9641 = param_3.anisotropy;\n    _9642 = param_3.anisotropy_rotation;\n    _9643 = param_3.specular;\n    _9644 = param_3.ior;\n    _9645 = param_3.specular_color;\n    _9646 = param_3.transmission;\n    _9647 = param_3.thickness;\n    _9648 = param_3.attenuation_color;\n    _9649 = param_3.attenuation_distance;\n    vec3 param_4 = fa_world_pos;\n    vec3 param_5 = _9599;\n    vec3 param_6 = param_3.albedo;\n    vec3 param_7 = param_3.normal;\n    fa_apply_decals(param_4, param_5, param_6, param_7);\n    _9630 = param_6;\n    _9632 = param_7;\n    if (_9631 < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9630;\n    }\n    else\n    {\n        vec3 _8964 = normalize(_9632);\n        float _8971 = clamp(_9633, 0.0, 1.0);\n        float _8975 = clamp(_9634, 0.0500000007450580596923828125, 1.0);\n        float _8979 = _8975 * _8975;\n        float _8983 = _8979 * _8979;\n        float _8988 = max(dot(_8964, _8904), 9.9999997473787516355514526367188e-05);\n        float _8994 = 1.0 - _8971;\n        float _8995 = clamp(_9646, 0.0, 1.0) * _8994;\n        vec3 _9004 = (_9630 * _8994) * (1.0 - _8995);\n        vec3 _9011 = mix(vec3(0.039999999105930328369140625), _9630, vec3(_8971));\n        vec3 f0 = _9011;\n        SurfaceInput param_8 = SurfaceInput(fa_world_pos, _9599, fa_world_tangent, fa_uv, fa_vertex_color, _8904, gl_FrontFacing);\n        Surface param_9 = Surface(_9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649);\n        vec3 param_10 = _8964;\n        vec3 param_11 = _8904;\n        float param_12 = _8971;\n        float param_13 = _8975;\n        vec3 param_14 = _9011;\n        FaLayers _9027 = fa_layers_setup(param_8, param_9, param_10, param_11, param_12, param_13, param_14);\n        f0 = param_14;\n        vec3 param_15 = _8964;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _9004) * _9635;\n        if (_9027.on)\n        {\n            lit *= _9027.base_scale;\n        }\n        int _9049 = fa_cl_ndir + fa_cl_local;\n        float _9114;\n        for (int ln = 0; ln < _9049; ln++)\n        {\n            int param_16 = ln;\n            int _9062 = fa_cl_light(param_16);\n            int param_17 = _9062;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _9062;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _9599;\n            LightSample _9078 = fa_light_shadowed(param_18, param_19, param_20);\n            float _9086 = max(dot(_8964, _9078.direction), 0.0);\n            float _9092 = _9078.attenuation * _9078.shadow;\n            vec3 _9097 = normalize(_9078.direction + _8904);\n            float _9102 = max(dot(_8964, _9097), 0.0);\n            float _9107 = max(dot(_8904, _9097), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9027.on)\n                {\n                    _9114 = _9027.f90;\n                }\n                else\n                {\n                    _9114 = 1.0;\n                }\n                int param_21 = _9062;\n                vec3 param_22 = fa_world_pos;\n                vec3 param_23 = _8964;\n                vec3 param_24 = _8904;\n                vec3 param_25 = _9004;\n                vec3 param_26 = f0;\n                float param_27 = _9114;\n                float param_28 = _8975;\n                float param_29 = _8988;\n                float param_30 = _9092;\n                vec3 area = fa_area_shade(param_21, param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n                if (_9027.on)\n                {\n                    FaLayers param_31 = _9027;\n                    vec3 param_32 = area;\n                    int param_33 = _9062;\n                    vec3 param_34 = _8964;\n                    vec3 param_35 = _8904;\n                    vec3 param_36 = _9078.direction;\n                    float param_37 = _8988;\n                    float param_38 = _9092;\n                    area = fa_area_layers(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9027.on)\n                {\n                    FaLayers param_39 = _9027;\n                    vec3 param_40 = _9004;\n                    vec3 param_41 = f0;\n                    vec3 param_42 = _8964;\n                    vec3 param_43 = _8904;\n                    vec3 param_44 = _9078.direction;\n                    vec3 param_45 = _9097;\n                    float param_46 = _9086;\n                    float param_47 = _8988;\n                    float param_48 = _9102;\n                    float param_49 = _9107;\n                    float param_50 = _8979;\n                    float param_51 = _8983;\n                    int param_52 = _9062;\n                    lit += (fa_layers_light(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51) * ((fa_light_rgb(param_52) * fa_light_tint) * _9092));\n                }\n                else\n                {\n                    float _9216 = ((_9102 * _9102) * (_8983 - 1.0)) + 1.0;\n                    int param_53 = _9062;\n                    lit += (((_9004 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9107, 5.0))) * (((_8983 / ((3.1415927410125732421875 * _9216) * _9216)) * (0.5 / max(mix((2.0 * _9086) * _8988, _9086 + _8988, _8979), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9086))) * (fa_light_rgb(param_53) * fa_light_tint)) * (_9086 * _9092));\n                }\n            }\n        }\n        FaLayers param_54 = _9027;\n        vec3 param_55 = _8964;\n        vec3 param_56 = _8904;\n        vec3 param_57 = f0;\n        float param_58 = _8975;\n        float param_59 = _9635;\n        lit += fa_layers_ibl(param_54, param_55, param_56, param_57, param_58, param_59);\n        if (_8995 > 0.0)\n        {\n            float _9295;\n            if (_9027.on)\n            {\n                _9295 = _9027.f90;\n            }\n            else\n            {\n                _9295 = 1.0;\n            }\n            float _9303;\n            if (_9027.on)\n            {\n                _9303 = _9027.base_scale;\n            }\n            else\n            {\n                _9303 = 1.0;\n            }\n            Surface param_60 = Surface(_9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649);\n            vec3 param_61 = _8964;\n            vec3 param_62 = _8904;\n            float param_63 = _8975;\n            vec3 param_64 = f0;\n            float param_65 = _9295;\n            float param_66 = _9303;\n            float param_67 = _8995;\n            float param_68 = fa_tr_blend;\n            vec3 _9327 = fa_transmitted(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68);\n            fa_tr_blend = param_68;\n            lit += _9327;\n        }\n        result = lit;\n    }\n    vec3 _9334 = result;\n    vec3 _9335 = _9334 + _9636;\n    result = _9335;\n    vec3 param_69 = _9335;\n    vec3 param_70 = fa_world_pos;\n    result = fa_shadow_debug(param_69, param_70);\n    bool _9344 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9351;\n    if (!_9344)\n    {\n        _9351 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9351 = _9344;\n    }\n    if (_9351)\n    {\n        vec3 _9360 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9366 = dot(_9360, fa_mesh_fs_params[9].xyz);\n        bool _9370 = fa_mesh_fs_params[9].w > 0.5;\n        float _9371;\n        if (_9370)\n        {\n            _9371 = _9366;\n        }\n        else\n        {\n            _9371 = length(_9360);\n        }\n        float _9383 = _9371 - fa_mesh_fs_params[8].x;\n        if (_9383 > 0.0)\n        {\n            float _9392 = fa_mesh_fs_params[7].w * _9383;\n            float tau = _9392 * _9392;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9408;\n                if (_9370)\n                {\n                    _9408 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9366);\n                }\n                else\n                {\n                    _9408 = fa_mesh_fs_params[0].y;\n                }\n                float _9429 = mix(_9408, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9371, 0.0, 1.0));\n                float _9433 = fa_world_pos.y - _9429;\n                float _9438 = _9429 - fa_mesh_fs_params[8].z;\n                float _9443 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9446 = _9438 <= 0.0;\n                bool _9447 = !_9446;\n                bool _9453;\n                if (_9447)\n                {\n                    _9453 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9453 = _9446;\n                }\n                float _9454;\n                if (_9453)\n                {\n                    _9454 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9454 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9438, 80.0));\n                }\n                bool _9481;\n                if (_9447)\n                {\n                    _9481 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9481 = _9446;\n                }\n                float _9482;\n                if (_9481)\n                {\n                    _9482 = fa_mesh_fs_params[8].y * _9438;\n                }\n                else\n                {\n                    _9482 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9438, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9507 = _9443 <= 0.0;\n                bool _9514;\n                if (!_9507)\n                {\n                    _9514 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9514 = _9507;\n                }\n                float _9515;\n                if (_9514)\n                {\n                    _9515 = fa_mesh_fs_params[8].y * _9443;\n                }\n                else\n                {\n                    _9515 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9443, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9542;\n                if (abs(_9433) < 0.001000000047497451305389404296875)\n                {\n                    _9542 = _9454;\n                }\n                else\n                {\n                    _9542 = (_9515 - _9482) / _9433;\n                }\n                tau += (_9383 * max(_9542, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9578 = 1.0 - fa_tr_blend;\n        result /= vec3(_9578);\n        _9631 *= _9578;\n    }\n    fa_frag_color = vec4(result, _9631);\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_136",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_183",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_605",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2348",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_8940",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _97 = cross(model[1].xyz, model[2].xyz);\n    float _101 = (dot(model[0].xyz, _97) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_97 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _101, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _101), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _231;\n    if (has_prev)\n    {\n        _231 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _231 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _246 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _464 = _246.world_pos;\n    mat4 _250 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _257 = vec4(_464, 1.0);\n    fa_world_pos = _464;\n    fa_world_normal = _246.world_normal;\n    fa_world_tangent = _246.world_tangent;\n    fa_uv = _246.uv;\n    fa_vertex_color = _246.color;\n    fa_pre_depth = -(_250 * _257).z;\n    fa_pre_r0 = vec3(_250[0].x, _250[1].x, _250[2].x);\n    fa_pre_r1 = vec3(_250[0].y, _250[1].y, _250[2].y);\n    fa_pre_r2 = vec3(_250[0].z, _250[1].z, _250[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _257;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_231)\n    {\n        vec4 _330 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _257).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_464 + (fa_prev_model() * _330).xyz) - (model * _330).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _237 = fa_linear_to_srgb(param);\n        c = _237;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _246 = fa_srgb_to_linear(param_1);\n            c = _246;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _58;\n    if (i.front_facing)\n    {\n        _58 = i.world_normal;\n    }\n    else\n    {\n        _58 = -i.world_normal;\n    }\n    vec3 _83 = normalize(i.world_tangent.xyz - (_58 * dot(_58, i.world_tangent.xyz)));\n    vec3 _111 = normalize(((_83 * m.x) + ((cross(_58, _83) * i.world_tangent.w) * m.y)) + (_58 * m.z));\n    vec3 _114;\n    if (i.front_facing)\n    {\n        _114 = _111;\n    }\n    else\n    {\n        _114 = -_111;\n    }\n    return _114;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _282 = fa_tex_fix(param_2, param_3);\n    vec4 _901 = base_t;\n    _901.x = _282.x;\n    _901.y = _282.y;\n    _901.z = _282.z;\n    base_t = _901;\n    vec4 _298 = (_901 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _856 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _334 = fa_tex_fix(param_6, param_7);\n        vec3 _337 = (_334 * 2.0) - vec3(1.0);\n        vec2 _342 = _337.xy * fa_mesh_fs_params[6].x;\n        vec3 _909 = _337;\n        _909.x = _342.x;\n        _909.y = _342.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _909;\n        _856 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _373 = fa_tex_fix(param_12, param_13);\n    vec4 _912 = mrt;\n    _912.x = _373.x;\n    _912.y = _373.y;\n    _912.z = _373.z;\n    mrt = _912;\n    vec4 _405 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _405.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _417 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _449 = fa_tex_fix(param_20, param_21);\n    float _861 = fa_mesh_fs_params[20].x;\n    float _862 = fa_mesh_fs_params[20].y;\n    float _865 = fa_mesh_fs_params[20].z;\n    float _864 = fa_mesh_fs_params[21].w;\n    float _867 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _861 *= _417.y;\n            _862 *= _417.z;\n            _864 *= _405.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _865 *= mrt.x;\n            _867 *= mrt.w;\n        }\n    }\n    return Surface(_298.xyz, _298.w, _856, clamp(fa_mesh_fs_params[5].x * _373.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _373.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_417.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _449), _861, _862, fa_mesh_fs_params[21].xyz, _864, _865, fa_mesh_fs_params[20].w, _867, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _151 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _154;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _154 = _151 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _154 = _151 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_154)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _751 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _751 = -_751;\n    }\n    vec3 _600 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _751, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing);\n    Surface _605 = fa_standard_surface(param);\n    vec3 _775 = _605.normal;\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _751, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing);\n    Surface param_2 = _605;\n    surface(param_1, param_2);\n    _775 = param_2.normal;\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _627 = normalize(_775);\n    vec3 _642 = normalize(vec3(dot(fa_pre_r0, _627), dot(fa_pre_r1, _627), dot(fa_pre_r2, _627)));\n    float _654 = _642.z;\n    vec2 e = _642.xy / vec2((abs(_642.x) + abs(_642.y)) + abs(_654));\n    if (_654 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _698 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _705;\n    if (_698)\n    {\n        _705 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _705 = _698;\n    }\n    if (_705)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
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
            "inst_name": "_225",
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
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_129",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_prev_pal_tex_fa_prev_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _204 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_204 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_204 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_204 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _113 = cross(model[1].xyz, model[2].xyz);\n    float _117 = (dot(model[0].xyz, _113) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_113 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _117, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _117), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_prev_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _332 = base + (int((joints[i] * 255.0) + 0.5) * 3);\n        int param = _332;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _332 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _332 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _475;\n    if (has_prev)\n    {\n        _475 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _475 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _490 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _725 = _490.world_pos;\n    mat4 _494 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _501 = vec4(_725, 1.0);\n    fa_world_pos = _725;\n    fa_world_normal = _490.world_normal;\n    fa_world_tangent = _490.world_tangent;\n    fa_uv = _490.uv;\n    fa_vertex_color = _490.color;\n    fa_pre_depth = -(_494 * _501).z;\n    fa_pre_r0 = vec3(_494[0].x, _494[1].x, _494[2].x);\n    fa_pre_r1 = vec3(_494[0].y, _494[1].y, _494[2].y);\n    fa_pre_r2 = vec3(_494[0].z, _494[1].z, _494[2].z);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _501;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_475)\n    {\n        vec4 _574 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _501).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_725 + (fa_prev_model() * _574).xyz) - (model * _574).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _237 = fa_linear_to_srgb(param);\n        c = _237;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _246 = fa_srgb_to_linear(param_1);\n            c = _246;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _58;\n    if (i.front_facing)\n    {\n        _58 = i.world_normal;\n    }\n    else\n    {\n        _58 = -i.world_normal;\n    }\n    vec3 _83 = normalize(i.world_tangent.xyz - (_58 * dot(_58, i.world_tangent.xyz)));\n    vec3 _111 = normalize(((_83 * m.x) + ((cross(_58, _83) * i.world_tangent.w) * m.y)) + (_58 * m.z));\n    vec3 _114;\n    if (i.front_facing)\n    {\n        _114 = _111;\n    }\n    else\n    {\n        _114 = -_111;\n    }\n    return _114;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _282 = fa_tex_fix(param_2, param_3);\n    vec4 _901 = base_t;\n    _901.x = _282.x;\n    _901.y = _282.y;\n    _901.z = _282.z;\n    base_t = _901;\n    vec4 _298 = (_901 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _856 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _334 = fa_tex_fix(param_6, param_7);\n        vec3 _337 = (_334 * 2.0) - vec3(1.0);\n        vec2 _342 = _337.xy * fa_mesh_fs_params[6].x;\n        vec3 _909 = _337;\n        _909.x = _342.x;\n        _909.y = _342.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _909;\n        _856 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _373 = fa_tex_fix(param_12, param_13);\n    vec4 _912 = mrt;\n    _912.x = _373.x;\n    _912.y = _373.y;\n    _912.z = _373.z;\n    mrt = _912;\n    vec4 _405 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _405.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _417 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _449 = fa_tex_fix(param_20, param_21);\n    float _861 = fa_mesh_fs_params[20].x;\n    float _862 = fa_mesh_fs_params[20].y;\n    float _865 = fa_mesh_fs_params[20].z;\n    float _864 = fa_mesh_fs_params[21].w;\n    float _867 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _861 *= _417.y;\n            _862 *= _417.z;\n            _864 *= _405.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _865 *= mrt.x;\n            _867 *= mrt.w;\n        }\n    }\n    return Surface(_298.xyz, _298.w, _856, clamp(fa_mesh_fs_params[5].x * _373.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _373.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_417.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _449), _861, _862, fa_mesh_fs_params[21].xyz, _864, _865, fa_mesh_fs_params[20].w, _867, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _151 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n        bool _154;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _154 = _151 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _154 = _151 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_154)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _751 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _751 = -_751;\n    }\n    vec3 _600 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _751, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing);\n    Surface _605 = fa_standard_surface(param);\n    vec3 _775 = _605.normal;\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _751, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing);\n    Surface param_2 = _605;\n    surface(param_1, param_2);\n    _775 = param_2.normal;\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_lod_dither();\n    vec3 _627 = normalize(_775);\n    vec3 _642 = normalize(vec3(dot(fa_pre_r0, _627), dot(fa_pre_r1, _627), dot(fa_pre_r2, _627)));\n    float _654 = _642.z;\n    vec2 e = _642.xy / vec2((abs(_642.x) + abs(_642.y)) + abs(_654));\n    if (_654 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _698 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _705;\n    if (_698)\n    {\n        _705 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _705 = _698;\n    }\n    if (_705)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_213",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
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
            "inst_name": "_470",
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
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_129",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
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
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_prev_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "fa_prev_pal_tex_fa_prev_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_prev_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_prev_pal_smp"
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _60 = cross(model[1].xyz, model[2].xyz);\n    float _66 = (dot(model[0].xyz, _60) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_60 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _66, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _66), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _190 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _239 = _190.world_pos;\n    fa_world_pos = _239;\n    fa_world_normal = _190.world_normal;\n    fa_world_tangent = _190.world_tangent;\n    fa_uv = _190.uv;\n    fa_vertex_color = _190.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_239, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _744 = base_t;\n    _744.x = _242.x;\n    _744.y = _242.y;\n    _744.z = _242.z;\n    base_t = _744;\n    vec4 _258 = (_744 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _705 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _294 = fa_tex_fix(param_6, param_7);\n        vec3 _297 = (_294 * 2.0) - vec3(1.0);\n        vec2 _302 = _297.xy * fa_mesh_fs_params[6].x;\n        vec3 _752 = _297;\n        _752.x = _302.x;\n        _752.y = _302.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _752;\n        _705 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _333 = fa_tex_fix(param_12, param_13);\n    vec4 _755 = mrt;\n    _755.x = _333.x;\n    _755.y = _333.y;\n    _755.z = _333.z;\n    mrt = _755;\n    vec4 _365 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _365.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _377 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _409 = fa_tex_fix(param_20, param_21);\n    float _710 = fa_mesh_fs_params[20].x;\n    float _711 = fa_mesh_fs_params[20].y;\n    float _714 = fa_mesh_fs_params[20].z;\n    float _713 = fa_mesh_fs_params[21].w;\n    float _716 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _710 *= _377.y;\n            _711 *= _377.z;\n            _713 *= _365.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _714 *= mrt.x;\n            _716 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _705, clamp(fa_mesh_fs_params[5].x * _333.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _333.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_377.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _409), _710, _711, fa_mesh_fs_params[21].xyz, _713, _714, fa_mesh_fs_params[20].w, _716, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _600 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _600 = -_600;\n    }\n    vec3 _561 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_122",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_577",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[11];\nuniform vec4 fa_skin[192];\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _165 = int((joints[i] * 255.0) + 0.5) * 3;\n        r0 += (fa_skin[_165 * 1 + 0] * weights[i]);\n        r1 += (fa_skin[(_165 + 1) * 1 + 0] * weights[i]);\n        r2 += (fa_skin[(_165 + 2) * 1 + 0] * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _65 = cross(model[1].xyz, model[2].xyz);\n    float _71 = (dot(model[0].xyz, _65) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_65 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _71, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _71), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData _311 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vec3 _360 = _311.world_pos;\n    fa_world_pos = _360;\n    fa_world_normal = _311.world_normal;\n    fa_world_tangent = _311.world_tangent;\n    fa_uv = _311.uv;\n    fa_vertex_color = _311.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_360, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n};\n\nuniform vec4 fa_mesh_fs_params[54];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    vec3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    vec3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    vec3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _242 = fa_tex_fix(param_2, param_3);\n    vec4 _744 = base_t;\n    _744.x = _242.x;\n    _744.y = _242.y;\n    _744.z = _242.z;\n    base_t = _744;\n    vec4 _258 = (_744 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _705 = i.world_normal;\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _294 = fa_tex_fix(param_6, param_7);\n        vec3 _297 = (_294 * 2.0) - vec3(1.0);\n        vec2 _302 = _297.xy * fa_mesh_fs_params[6].x;\n        vec3 _752 = _297;\n        _752.x = _302.x;\n        _752.y = _302.y;\n        SurfaceInput param_8 = i;\n        vec3 param_9 = _752;\n        _705 = fa_tangent_normal(param_8, param_9);\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _333 = fa_tex_fix(param_12, param_13);\n    vec4 _755 = mrt;\n    _755.x = _333.x;\n    _755.y = _333.y;\n    _755.z = _333.z;\n    mrt = _755;\n    vec4 _365 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _365.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _377 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _409 = fa_tex_fix(param_20, param_21);\n    float _710 = fa_mesh_fs_params[20].x;\n    float _711 = fa_mesh_fs_params[20].y;\n    float _714 = fa_mesh_fs_params[20].z;\n    float _713 = fa_mesh_fs_params[21].w;\n    float _716 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _710 *= _377.y;\n            _711 *= _377.z;\n            _713 *= _365.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _714 *= mrt.x;\n            _716 *= mrt.w;\n        }\n    }\n    return Surface(_258.xyz, _258.w, _705, clamp(fa_mesh_fs_params[5].x * _333.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _333.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_377.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _409), _710, _711, fa_mesh_fs_params[21].xyz, _713, _714, fa_mesh_fs_params[20].w, _716, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _600 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _600 = -_600;\n    }\n    vec3 _561 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _600, fa_world_tangent, fa_uv, fa_vertex_color, _561, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 176,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_127",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 11,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 3072,
            "struct_name": "fa_skin",
            "inst_name": "_174",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 192,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 864,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 54,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_577",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    }
  }
}
