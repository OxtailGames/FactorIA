{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _418 = _278.world_pos;\n    fa_world_pos = _418;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_418, 1.0);\n    vec4 _307 = fa_retro_snap(param_6);\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4802[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[61];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6025;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6025 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6025 = uv;\n    }\n    return _6025;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1468 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1475;\n    if (!_1468)\n    {\n        _1475 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1475 = _1468;\n    }\n    bool _1483;\n    if (!_1475)\n    {\n        _1483 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1483 = _1475;\n    }\n    bool _1490;\n    if (!_1483)\n    {\n        _1490 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1490 = _1483;\n    }\n    bool _1497;\n    if (!_1490)\n    {\n        _1497 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1497 = _1490;\n    }\n    if (_1497)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1507 = vec4(world_pos, 1.0);\n    float _1513 = dot(fa_mesh_fs_params[16], _1507);\n    if (!(_1513 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1535 = vec2(dot(fa_mesh_fs_params[14], _1507), dot(fa_mesh_fs_params[15], _1507)) / vec2(_1513);\n    int _1539 = int(fa_mesh_fs_params[18].x);\n    int _1543 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1543) + clamp(int(floor(((_1535.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1543 - 1)) * _1539)) + clamp(int(floor(((_1535.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1539 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1619 = fa_cluster_texel(param);\n    return ivec2(int(_1619.x), int(_1619.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5768 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5771 = fwidth(_5768);\n    bool _5774 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5781;\n    if (!_5774)\n    {\n        _5781 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5781 = _5774;\n    }\n    if (_5781)\n    {\n        fa_rt_slope = min(1.5 * _5771, 0.100000001490116119384765625 * _5768);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5797 = fa_cluster_lookup(param);\n    fa_cl_slot = _5797.x;\n    fa_cl_local = _5797.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6009 = fa_linear_to_srgb(param);\n        c = _6009;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6017 = fa_srgb_to_linear(param_1);\n            c = _6017;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _423;\n    if (i.front_facing)\n    {\n        _423 = i.world_normal;\n    }\n    else\n    {\n        _423 = -i.world_normal;\n    }\n    vec3 _447 = normalize(i.world_tangent.xyz - (_423 * dot(_423, i.world_tangent.xyz)));\n    vec3 _474 = normalize(((_447 * m.x) + ((cross(_423, _447) * i.world_tangent.w) * m.y)) + (_423 * m.z));\n    vec3 _477;\n    if (i.front_facing)\n    {\n        _477 = _474;\n    }\n    else\n    {\n        _477 = -_474;\n    }\n    return _477;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6157 = fa_tex_fix(param_2, param_3);\n    vec4 _8990 = base_t;\n    _8990.x = _6157.x;\n    _8990.y = _6157.y;\n    _8990.z = _6157.z;\n    base_t = _8990;\n    vec4 _6171 = (_8990 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8752 = i.world_normal;\n    vec2 _8775 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6207 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6207 * 2.0) - vec3(1.0);\n        bool _6214 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6221;\n        if (_6214)\n        {\n            _6221 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6221 = _6214;\n        }\n        if (_6221)\n        {\n            _8775 = m.xy;\n        }\n        else\n        {\n            vec3 _6230 = m;\n            vec2 _6232 = _6230.xy * fa_mesh_fs_params[6].x;\n            vec3 _8998 = _6230;\n            _8998.x = _6232.x;\n            _8998.y = _6232.y;\n            m = _8998;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8998;\n            _8752 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6262 = fa_tex_fix(param_12, param_13);\n    vec4 _9001 = mrt;\n    _9001.x = _6262.x;\n    _9001.y = _6262.y;\n    _9001.z = _6262.z;\n    mrt = _9001;\n    vec4 _6292 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6292.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6303 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6335 = fa_tex_fix(param_20, param_21);\n    float _8757 = fa_mesh_fs_params[20].x;\n    float _8758 = fa_mesh_fs_params[20].y;\n    float _8761 = fa_mesh_fs_params[20].z;\n    float _8760 = fa_mesh_fs_params[21].w;\n    float _8763 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8757 *= _6303.y;\n            _8758 *= _6303.z;\n            _8760 *= _6292.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8761 *= mrt.x;\n            _8763 *= mrt.w;\n        }\n    }\n    return Surface(_6171.xyz, _6171.w, _8752, clamp(fa_mesh_fs_params[5].x * _6262.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6262.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6303.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6335), _8757, _8758, fa_mesh_fs_params[21].xyz, _8760, _8761, fa_mesh_fs_params[20].w, _8763, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8775);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1699 = rect.zw - rect.xy;\n    vec2 _1703 = _1699 * atlas;\n    vec2 _1707 = ddx * _1703;\n    vec2 _1711 = ddy * _1703;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1699), clamp(0.5 * log2(max(max(dot(_1707, _1707), dot(_1711, _1711)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1744 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return;\n    }\n    vec3 _1757 = dFdx(world_pos);\n    vec3 _1760 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1764 = fa_cluster_texel(param);\n    int _1768 = int(_1764.w);\n    if (_1768 < 1)\n    {\n        return;\n    }\n    int _1778 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1778;\n    vec4 _1782 = fa_light_texel(param_1);\n    vec2 _1785 = _1782.yz;\n    int _1789 = int(_1782.w);\n    int param_2 = _1778 + 1;\n    vec4 _1794 = fa_light_texel(param_2);\n    float _1795 = _1794.x;\n    int _1801 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1805 = int(_1764.z);\n    vec3 _2070;\n    for (int k = 0; k < _1768; k++)\n    {\n        int _1818 = _1805 + k;\n        int param_3 = _1789 + (_1818 >> 2);\n        int _1835 = (_1778 + 2) + (int(fa_light_texel(param_3)[_1818 & 3]) * 7);\n        int param_4 = _1835 + 6;\n        vec4 _1840 = fa_light_texel(param_4);\n        if (((int(_1840.w + 0.5) >> _1801) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1835;\n        vec4 _1855 = fa_light_texel(param_5);\n        int param_6 = _1835 + 1;\n        vec4 _1860 = fa_light_texel(param_6);\n        int param_7 = _1835 + 2;\n        vec4 _1865 = fa_light_texel(param_7);\n        vec3 _1868 = _1855.xyz;\n        float _1873 = dot(_1868, world_pos) + _1855.w;\n        vec3 _1875 = _1860.xyz;\n        float _1880 = dot(_1875, world_pos) + _1860.w;\n        vec3 _1882 = _1865.xyz;\n        float _1887 = dot(_1882, world_pos) + _1865.w;\n        bool _1892 = abs(_1873) > 0.5;\n        bool _1900;\n        if (!_1892)\n        {\n            _1900 = abs(_1880) > 0.5;\n        }\n        else\n        {\n            _1900 = _1892;\n        }\n        bool _1908;\n        if (!_1900)\n        {\n            _1908 = abs(_1887) > 0.5;\n        }\n        else\n        {\n            _1908 = _1900;\n        }\n        if (_1908)\n        {\n            continue;\n        }\n        float _1923 = clamp(dot(geo_normal, normalize(_1882)) * _1840.z, 0.0, 1.0);\n        if (_1923 <= 0.0)\n        {\n            continue;\n        }\n        float _1943 = (clamp((0.5 - abs(_1887)) * 10.0, 0.0, 1.0) * _1923) * _1840.x;\n        vec2 _1951 = vec2(_1873 + 0.5, 0.5 - _1880);\n        vec2 _1961 = vec2(dot(_1868, _1757), dot(_1875, _1757));\n        vec2 _1971 = vec2(dot(_1868, _1760), dot(_1875, _1760));\n        int param_8 = _1835 + 5;\n        vec4 _1976 = fa_light_texel(param_8);\n        int param_9 = _1835 + 3;\n        vec4 _1981 = fa_light_texel(param_9);\n        int param_10 = _1835 + 4;\n        vec4 _1986 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1976.xyz;\n        bool _1996 = _1981.z > _1981.x;\n        if (_1996)\n        {\n            vec4 param_11 = _1981;\n            vec2 param_12 = _1951;\n            vec2 param_13 = _1785;\n            vec2 param_14 = _1961;\n            vec2 param_15 = _1971;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1795 > 0.5) && (_1795 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2022 = fa_dc_to_linear(param_16);\n                vec4 _8852 = tx;\n                _8852.x = _2022.x;\n                _8852.y = _2022.y;\n                _8852.z = _2022.z;\n                tx = _8852;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1943 * tex_a) * _1976.w, 0.0, 1.0)));\n        if (_1986.z > _1986.x)\n        {\n            vec4 param_17 = _1986;\n            vec2 param_18 = _1951;\n            vec2 param_19 = _1785;\n            vec2 param_20 = _1961;\n            vec2 param_21 = _1971;\n            vec4 _2066 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1795 > 1.5)\n            {\n                vec3 param_22 = _2066.xyz;\n                vec3 _2076 = fa_dc_to_srgb(param_22);\n                _2070 = _2076;\n            }\n            else\n            {\n                _2070 = _2066.xyz;\n            }\n            vec3 _2085 = (_2070 * 2.0) - vec3(1.0);\n            vec2 _2090 = _2085.xy * _1840.y;\n            vec3 _2112 = (normalize(_1868) * _2090.x) + (normalize(_1875) * _2090.y);\n            vec3 _2115 = normalize(normal);\n            normal = normalize(mix(_2115, normalize((_2115 * max(_2085.z, 0.0500000007450580596923828125)) + (_2112 - (_2115 * dot(_2115, _2112)))), vec3(clamp(_1943 * (_1996 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _6617 = ix < org.x;\n    bool _6626;\n    if (!_6617)\n    {\n        _6626 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6626 = _6617;\n    }\n    bool _6634;\n    if (!_6626)\n    {\n        _6634 = iz < org.y;\n    }\n    else\n    {\n        _6634 = _6626;\n    }\n    bool _6643;\n    if (!_6634)\n    {\n        _6643 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6643 = _6634;\n    }\n    if (_6643)\n    {\n        return 0.0;\n    }\n    int _6653 = ((ix & 31) * 32) + (iz & 31);\n    int _6658 = base + (_6653 >> 2);\n    vec4 _6669 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_6658 & 1023, _6658 >> 10), 0);\n    int _6672 = _6653 & 3;\n    float _6676;\n    if (_6672 == 0)\n    {\n        _6676 = _6669.x;\n    }\n    else\n    {\n        float _6684;\n        if (_6672 == 1)\n        {\n            _6684 = _6669.y;\n        }\n        else\n        {\n            float _6692;\n            if (_6672 == 2)\n            {\n                _6692 = _6669.z;\n            }\n            else\n            {\n                _6692 = _6669.w;\n            }\n            _6684 = _6692;\n        }\n        _6676 = _6684;\n    }\n    return float(y < (_6676 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[60].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _6722 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _6727 = _6722.xz - vec2(0.5);\n    vec2 _6730 = floor(_6727);\n    vec2 _6734 = _6727 - _6730;\n    int _6738 = int(_6730.x);\n    int _6742 = int(_6730.y);\n    int _6746 = int(fa_mesh_fs_params[60].x);\n    ivec2 _6754 = ivec2(int(fa_mesh_fs_params[60].y), int(fa_mesh_fs_params[60].z));\n    int param = _6738;\n    int param_1 = _6742;\n    float _6762 = _6722.y;\n    float param_2 = _6762;\n    int param_3 = _6746;\n    ivec2 param_4 = _6754;\n    int _6770 = _6738 + 1;\n    int param_5 = _6770;\n    int param_6 = _6742;\n    float param_7 = _6762;\n    int param_8 = _6746;\n    ivec2 param_9 = _6754;\n    int _6784 = _6742 + 1;\n    int param_10 = _6738;\n    int param_11 = _6784;\n    float param_12 = _6762;\n    int param_13 = _6746;\n    ivec2 param_14 = _6754;\n    int param_15 = _6770;\n    int param_16 = _6784;\n    float param_17 = _6762;\n    int param_18 = _6746;\n    ivec2 param_19 = _6754;\n    float _6814 = _6734.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _6814), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _6814), _6734.y));\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _6453 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _6463 = _6453 + vec3(dot(_6453, _6453.yzx + vec3(33.3300018310546875)));\n    return fract((_6463.x + _6463.y) * _6463.z);\n}\n\nfloat fa_vnoise(vec2 p)\n{\n    vec2 _6477 = floor(p);\n    vec2 _6480 = fract(p);\n    vec2 _6488 = (_6480 * _6480) * (vec2(3.0) - (_6480 * 2.0));\n    vec2 param = _6477;\n    vec2 param_1 = _6477 + vec2(1.0, 0.0);\n    float _6498 = _6488.x;\n    vec2 param_2 = _6477 + vec2(0.0, 1.0);\n    vec2 param_3 = _6477 + vec2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6498), mix(fa_hash21(param_2), fa_hash21(param_3), _6498), _6488.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain)\n{\n    vec2 _6519 = xz * 3.0;\n    vec2 _6522 = floor(_6519);\n    vec2 param = _6522 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _6540 = fract(_6519) - vec2(0.5);\n    vec2 param_1 = _6522 + vec2(3.0);\n    vec2 param_2 = _6522 + vec2(29.0);\n    vec2 _6558 = _6540 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _6522 + vec2(17.0);\n    float _6570 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _6573 = length(_6558);\n    float _6578 = _6573 - (_6570 * 0.3499999940395355224609375);\n    return (_6558 / vec2(max(_6573, 9.9999997473787516355514526367188e-05))) * (sin(_6578 * 70.0) * (((1.0 - _6570) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6578)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_6540.x), abs(_6540.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _6830 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float wet = _6830;\n    float _6834 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float snow = _6834;\n    float _6838 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    float pud = _6838;\n    if (((_6830 <= 0.0) && (_6834 <= 0.0)) && (_6838 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _6854 = 1.0 - fa_shelter(param);\n    float _6856 = wet;\n    float _6857 = _6856 * _6854;\n    wet = _6857;\n    float _6859 = snow;\n    float _6860 = _6859 * _6854;\n    snow = _6860;\n    float _6862 = pud;\n    float _6863 = _6862 * _6854;\n    pud = _6863;\n    if (((_6857 <= 0.0) && (_6860 <= 0.0)) && (_6863 <= 0.0))\n    {\n        return;\n    }\n    vec3 _6878 = s.normal;\n    float _6882 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_6878).y);\n    float _6885 = s.metallic;\n    float _6887 = 1.0 - clamp(_6885, 0.0, 1.0);\n    float _6891 = 1.0 - _6882;\n    float _6892 = wet * _6891;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _6892) * _6887));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _6892);\n    float _6915 = (0.300000011920928955078125 * _6892) * _6887;\n    if (_6915 > s.clearcoat)\n    {\n        s.clearcoat = _6915;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _6928;\n    if (pud > 0.0)\n    {\n        _6928 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _6928 = 0.0;\n    }\n    if (_6928 > 0.0)\n    {\n        vec2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        vec2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float _6974 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _6928) * _6891;\n        if (_6974 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_6974));\n            float _6989 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_6989 > 0.0)\n            {\n                vec2 param_3 = fa_world_pos.xz;\n                float param_4 = _6989;\n                vec2 _6999 = fa_ripples(param_3, param_4);\n                n += (vec3(_6999.x, 0.0, _6999.y) * _6974);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _6974));\n            s.metallic *= (1.0 - _6974);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _6974);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _6974);\n            s.clearcoat = max(s.clearcoat, _6974);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_6882 * 0.949999988079071044921875));\n    s.metallic *= _6891;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _6882);\n    s.clearcoat *= _6891;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3882 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3882;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4538 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4543 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4538 > 0.0005000000237487256526947021484375)\n    {\n        if (_4543)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4538;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4538;\n        }\n    }\n    bool _4594 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4594)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4625 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4625)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4543 || _4594) || _4625)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3902 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3905 = _3902.x;\n    float _3907 = _3902.z;\n    vec2 e = vec2(_3905, _3907);\n    if (_3902.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3907)) * ((_3905 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3905)) * ((_3907 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7089 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7094 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7099 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7104 = fa_light_texel(param_3);\n    bool _7107 = _7104.z < 0.5;\n    bool _7115;\n    if (!_7107)\n    {\n        _7115 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7115 = _7107;\n    }\n    if (_7115)\n    {\n        return vec3(0.0);\n    }\n    float _7122 = max(_7089.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7125 = _7094.xyz;\n    vec3 _7129 = _7089.xyz;\n    vec3 _7133 = (fa_world_pos - _7129) / vec3(_7122);\n    vec3 _7142 = min(_7133 + vec3(0.5), (_7125 - vec3(0.5)) - _7133);\n    float _7151 = min(_7142.x, min(_7142.y, _7142.z));\n    if (!(_7151 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7166 = _7125 - vec3(1.0);\n    vec3 _7167 = clamp(_7133, vec3(0.0), _7166);\n    vec3 _7175 = min(floor(_7167), max(_7125 - vec3(2.0), vec3(0.0)));\n    vec3 _7179 = _7167 - _7175;\n    vec3 _7190 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7122));\n    int _7195 = int(_7099.y + 0.5);\n    float _7200 = 0.3257350027561187744140625 * n.y;\n    float _7204 = 0.3257350027561187744140625 * n.z;\n    float _7208 = 0.3257350027561187744140625 * n.x;\n    float _7215 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7222 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7231 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7238 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7251 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _7258 = 8 + int(_7104.w);\n    float _7285;\n    float _7298;\n    float _7312;\n    for (int k = 0; k < _7258; k++)\n    {\n        float _7271 = float(k & 1);\n        float _7275 = float((k >> 1) & 1);\n        float _7279 = float((k >> 2) & 1);\n        if (_7271 > 0.5)\n        {\n            _7285 = _7179.x;\n        }\n        else\n        {\n            _7285 = 1.0 - _7179.x;\n        }\n        if (_7275 > 0.5)\n        {\n            _7298 = _7179.y;\n        }\n        else\n        {\n            _7298 = 1.0 - _7179.y;\n        }\n        if (_7279 > 0.5)\n        {\n            _7312 = _7179.z;\n        }\n        else\n        {\n            _7312 = 1.0 - _7179.z;\n        }\n        float _7322 = (_7285 * _7298) * _7312;\n        if (!(_7322 > 0.0))\n        {\n            continue;\n        }\n        vec3 _7335 = min(_7175 + vec3(_7271, _7275, _7279), _7166);\n        int _7355 = int(((_7099.x + _7335.x) + (_7094.x * (_7335.y + (_7094.y * _7335.z)))) + 0.5);\n        vec2 _7370 = vec2(float(_7355 % _7195) * 10.0, 1024.0 + (float(_7355 / _7195) * 11.0));\n        vec2 param_4 = _7370 + vec2(9.5, 10.5);\n        vec4 _7378 = fa_gi_fetch(param_4);\n        bool _7381 = _7378.y < 0.5;\n        bool _7390;\n        if (!_7381)\n        {\n            _7390 = _7378.x > _7104.y;\n        }\n        else\n        {\n            _7390 = _7381;\n        }\n        if (_7390)\n        {\n            continue;\n        }\n        vec3 _7402 = _7190 - (_7129 + (_7335 * _7122));\n        float _7405 = length(_7402);\n        vec3 _7411 = _7402 / vec3(max(_7405, 9.9999997473787516355514526367188e-05));\n        float _7421 = max(9.9999997473787516355514526367188e-05, (dot(-_7411, n) + 1.0) * 0.5);\n        float w = _7322 * (_7421 * _7421);\n        vec3 param_5 = _7411;\n        vec2 param_6 = (_7370 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _7440 = fa_gi_fetch(param_6);\n        float _7447 = _7405 / max(_7099.z, 9.9999997473787516355514526367188e-05);\n        float _7450 = _7440.x;\n        if (_7447 > _7450)\n        {\n            float _7463 = max(_7440.y - (_7450 * _7450), 0.0);\n            float _7468 = _7447 - _7450;\n            float _7477 = _7463 / max(_7463 + (_7468 * _7468), 9.9999999600419720025001879548654e-13);\n            w *= ((_7477 * _7477) * _7477);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _7370 + vec2(0.5, 10.5);\n        vec2 param_8 = _7370 + vec2(1.5, 10.5);\n        vec2 param_9 = _7370 + vec2(2.5, 10.5);\n        vec2 param_10 = _7370 + vec2(3.5, 10.5);\n        vec2 param_11 = _7370 + vec2(4.5, 10.5);\n        vec2 param_12 = _7370 + vec2(5.5, 10.5);\n        vec2 param_13 = _7370 + vec2(6.5, 10.5);\n        vec2 param_14 = _7370 + vec2(7.5, 10.5);\n        vec2 param_15 = _7370 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7200)) + (fa_gi_fetch(param_9).xyz * _7204)) + (fa_gi_fetch(param_10).xyz * _7208)) + (fa_gi_fetch(param_11).xyz * _7215)) + (fa_gi_fetch(param_12).xyz * _7222)) + (fa_gi_fetch(param_13).xyz * _7231)) + (fa_gi_fetch(param_14).xyz * _7238)) + (fa_gi_fetch(param_15).xyz * _7251)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7151 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7601;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _7601 = _7104.x;\n    }\n    else\n    {\n        _7601 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7099.w * _7601);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _7625 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _7630 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _7635 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7635) && (k < 8); k++)\n    {\n        int param = _7630 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _7625;\n        vec3 _7660 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7665 = param_3 * left;\n        acc += (_7660 * _7665);\n        left -= _7665;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7694 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7694;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7736 = vec4(fa_world_pos, 1.0);\n        vec2 _7755 = vec2(dot(fa_mesh_fs_params[26], _7736), dot(fa_mesh_fs_params[27], _7736)) / vec2(max(dot(fa_mesh_fs_params[28], _7736), 9.9999997473787516355514526367188e-05));\n        float _7764;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7764 = (_7755.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7764 = 0.5 - (_7755.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7755.x * 0.5) + 0.5, _7764) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4727 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4735 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4738 = int(_4727);\n    int _4741 = int(_4735);\n    float _4751 = _4735 - float(_4741);\n    int _4806 = (_4738 * 9) + _4741;\n    int _4826 = ((_4738 + 1) * 9) + _4741;\n    return mix(mix(_4802[_4806], _4802[_4806 + 1], _4751), mix(_4802[_4826], _4802[_4826 + 1], _4751), _4727 - float(_4738));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _8576 = false;\n    float _8577 = 1.0;\n    float _8578 = 1.0;\n    float _8579 = 1.0;\n    float _8580 = 0.0;\n    float _8581 = 0.0;\n    float _8582 = 0.0;\n    float _8583 = 0.0;\n    float _8585 = 1.0;\n    bool _8586 = false;\n    vec3 _8587 = vec3(0.0);\n    float _8588 = 1.0;\n    float _8589 = 1.0;\n    float _8590 = 1.0;\n    float _8591 = 0.0;\n    float _8592 = 0.0;\n    vec3 _8593 = vec3(1.0, 0.0, 0.0);\n    vec3 _8594 = vec3(0.0, 0.0, 1.0);\n    float _8595 = 1.0;\n    float _8596 = 1.0;\n    bool _8597 = false;\n    float _8598 = 0.0;\n    vec3 _8599 = vec3(1.0, 0.0, 0.0);\n    float _8600 = 0.0;\n    float _8601 = 0.0;\n    vec3 _8602 = vec3(1.0);\n    float _8603 = 0.0;\n    float _4886 = clamp(s.specular, 0.0, 1.0);\n    float _4890 = clamp(s.ior, 1.0, 3.0);\n    bool _4895 = (_4886 != 1.0) || (_4890 != 1.5);\n    bool _4904;\n    if (!_4895)\n    {\n        _4904 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4904 = _4895;\n    }\n    if (_4904)\n    {\n        float _4912 = (_4890 - 1.0) / (_4890 + 1.0);\n        f0 = mix(min(vec3(_4912 * _4912) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4886, s.albedo, vec3(metallic));\n        _8577 = mix(_4886, 1.0, metallic);\n        _8576 = true;\n    }\n    float _4939 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4939 > 0.0)\n    {\n        float _4947 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _8580 = _4939;\n        _8581 = _4947;\n        float _4954 = _4947 * _4947;\n        _8582 = _4954;\n        _8583 = _4954 * _4954;\n        float _4966 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _8585 = _4966;\n        _8578 = 1.0 - (_4939 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4966, 0.0, 1.0), 5.0))));\n        _8576 = true;\n    }\n    vec3 _4985 = max(s.sheen_color, vec3(0.0));\n    float _4994 = max(_4985.x, max(_4985.y, _4985.z));\n    if (_4994 > 0.0)\n    {\n        float _5002 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _8586 = true;\n        _8587 = _4985;\n        _8588 = _5002;\n        _8589 = _5002 * _5002;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5002;\n        float _5019 = fa_sheen_albedo(param, param_1);\n        _8591 = _5019;\n        _8590 = 1.0 - min(_4994 * _5019, 1.0);\n        _8576 = true;\n    }\n    _8579 = _8578 * _8590;\n    float _5038 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5038 != 0.0)\n    {\n        vec3 _5053 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5053;\n        if (dot(_5053, _5053) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5065 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5065.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5065.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5065.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5069 = t;\n        vec3 _5070 = normalize(_5069);\n        t = _5070;\n        vec3 _5095 = normalize((_5070 * cos(s.anisotropy_rotation)) + ((cross(n, _5070) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _8593 = _5095;\n        _8594 = cross(n, _5095);\n        float _5105 = roughness * roughness;\n        float _5111 = mix(_5105, 1.0, _5038 * _5038);\n        bool _5113 = _5038 > 0.0;\n        _8595 = _5113 ? _5111 : _5105;\n        _8596 = _5113 ? _5105 : _5111;\n        _8592 = _5038;\n        _8576 = true;\n    }\n    float _5130 = clamp(s.hair, 0.0, 1.0);\n    if (_5130 > 0.0)\n    {\n        vec3 _5145 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5145;\n        if (dot(_5145, _5145) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5156 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5156.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5156.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5156.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5160 = t_1;\n        vec3 _5161 = normalize(_5160);\n        t_1 = _5161;\n        vec3 _5170 = cross(n, _5161) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _8599 = normalize((t_1 * s.hair_flow.x) + (_5170 * s.hair_flow.y));\n        }\n        else\n        {\n            _8599 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5170 * sin(s.anisotropy_rotation)));\n        }\n        _8597 = true;\n        _8598 = _5130;\n        _8600 = clamp(s.hair_shift, -1.0, 1.0);\n        _8601 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _8602 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _8603 = clamp(s.hair_wrap, 0.0, 1.0) * _5130;\n        _8576 = true;\n    }\n    return FaLayers(_8576, _8577, _8578, _8579, _8580, _8581, _8582, _8583, i.world_normal, _8585, _8586, _8587, _8588, _8589, _8590, _8591, _8592, _8593, _8594, _8595, _8596, _8597, _8598, _8599, _8600, _8601, _8602, _8603);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4691 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4694 = _4691.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4694 * _4694, exp2((-9.27999973297119140625) * ndv)) * _4694) + _4691.y)) + _4691.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4122 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4129 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4136 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4142 = dot(bx.xyz, d);\n    float _4146 = dot(by.xyz, d);\n    float _4150 = dot(bz.xyz, d);\n    float _4156;\n    if (_4142 > 9.9999999747524270787835121154785e-07)\n    {\n        _4156 = (1.0 - _4122) / _4142;\n    }\n    else\n    {\n        float _4170;\n        if (_4142 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4170 = ((-1.0) - _4122) / _4142;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0;\n        }\n        _4156 = _4170;\n    }\n    float tx = _4156;\n    float _4187;\n    if (_4146 > 9.9999999747524270787835121154785e-07)\n    {\n        _4187 = (1.0 - _4129) / _4146;\n    }\n    else\n    {\n        float _4200;\n        if (_4146 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4200 = ((-1.0) - _4129) / _4146;\n        }\n        else\n        {\n            _4200 = 1000000015047466219876688855040.0;\n        }\n        _4187 = _4200;\n    }\n    float ty = _4187;\n    float _4216;\n    if (_4150 > 9.9999999747524270787835121154785e-07)\n    {\n        _4216 = (1.0 - _4136) / _4150;\n    }\n    else\n    {\n        float _4229;\n        if (_4150 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4229 = ((-1.0) - _4136) / _4150;\n        }\n        else\n        {\n            _4229 = 1000000015047466219876688855040.0;\n        }\n        _4216 = _4229;\n    }\n    float _4241 = tx;\n    float _4244 = (_4241 > 0.0) ? _4241 : 1000000015047466219876688855040.0;\n    tx = _4244;\n    float _4245 = ty;\n    float _4248 = (_4245 > 0.0) ? _4245 : 1000000015047466219876688855040.0;\n    ty = _4248;\n    float _4258 = min(_4244, min(_4248, (_4216 > 0.0) ? _4216 : 1000000015047466219876688855040.0));\n    if (_4258 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4274 = (fa_world_pos + (d * _4258)) - posw.xyz;\n    vec3 _4279;\n    if (dot(_4274, _4274) > 1.0000000133514319600180897396058e-10)\n    {\n        _4279 = normalize(_4274);\n    }\n    else\n    {\n        _4279 = d;\n    }\n    return _4279;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3954;\n    if (lv == 0)\n    {\n        _3954 = 0.0;\n    }\n    else\n    {\n        _3954 = res + 2.0;\n    }\n    float _3964;\n    if (lv == 0)\n    {\n        _3964 = 0.0;\n    }\n    else\n    {\n        _3964 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3954, _3964)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4010;\n    if (res > 64.5)\n    {\n        _4010 = 5.0;\n    }\n    else\n    {\n        _4010 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4025 = clamp(rough, 0.0, 1.0) * (_4010 - 1.0);\n    int _4032 = int(min(floor(_4025), _4010 - 2.0));\n    float _4037 = _4025 - float(_4032);\n    vec3 param = d;\n    vec2 _4041 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4032;\n    vec2 param_4 = _4041;\n    vec3 _4051 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4037 < 0.00200000009499490261077880859375)\n    {\n        return _4051;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4032 + 1;\n    vec2 param_8 = _4041;\n    return mix(_4051, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4037));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4305 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4309 = _4305 > 0.0005000000237487256526947021484375;\n    bool _4316;\n    if (_4309)\n    {\n        _4316 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4316 = _4309;\n    }\n    if (_4316)\n    {\n        float _4322 = rough * rough;\n        float _4353 = 0.60000002384185791015625 * _4322;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4322)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4353, 0.0500000007450580596923828125 + _4353, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4322 * 0.60000002384185791015625)) * _4305;\n    }\n    vec4 _4417;\n    vec4 _4438;\n    vec4 _4452;\n    vec4 _4466;\n    vec4 _4480;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4305;\n        bool _4407;\n        if (_4309)\n        {\n            _4407 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4407 = _4309;\n        }\n        bool run = _4407;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4417 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4417 = fa_mesh_fs_params[47];\n            }\n            origin = _4417.xy;\n            res = _4417.z;\n            wgt = _4417.w;\n            run = _4417.w > 0.0;\n            if (t == 1)\n            {\n                _4438 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4438 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4452 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4452 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4466 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4466 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4480 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4480 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4438;\n                vec4 param_2 = _4452;\n                vec4 param_3 = _4466;\n                vec4 param_4 = _4480;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5249 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5249, _5249) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5249), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5277;\n            if (L.aniso >= 0.0)\n            {\n                _5277 = L.b;\n            }\n            else\n            {\n                _5277 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5277, v), _5277), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5308 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5308.x) + (vec3(L.f90) * _5308.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5378 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5378.x) + _5378.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5429 = clamp(s.metallic, 0.0, 1.0);\n    float _5433 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5444 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5444;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5429;\n    float param_5 = _5433;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5429));\n    FaLayers _5461 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5461;\n    vec3 param_8 = _5444;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5433;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5738;\n    if (fa_lm.z > 0.5)\n    {\n        _5738 = 0.0;\n    }\n    else\n    {\n        _5738 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5749 = _5738 < 1.0;\n    bool _5755;\n    if (_5749)\n    {\n        int param = li;\n        _5755 = fa_light_baked(param);\n    }\n    else\n    {\n        _5755 = _5749;\n    }\n    return _5755 ? _5738 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _718 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _731 = (c - (ru * hx)) - p;\n        vec3 _737 = ru * (2.0 * hx);\n        float _743 = max(dot(_737, _737), 9.9999999392252902907785028219223e-09);\n        float _747 = dot(_731, _737);\n        float t = clamp((-_747) / _743, 0.0, 1.0);\n        if (_718)\n        {\n            float _762 = dot(r, _737);\n            float _768 = _743 - (_762 * _762);\n            if (abs(_768) > (9.9999997473787516355514526367188e-06 * _743))\n            {\n                t = clamp(((dot(r, _731) * _762) - _747) / _768, 0.0, 1.0);\n            }\n        }\n        return (p + _731) + (_737 * t);\n    }\n    vec3 q = p;\n    float _800 = dot(r, axis);\n    bool _808;\n    if (_718)\n    {\n        _808 = abs(_800) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _808 = _718;\n    }\n    if (_808)\n    {\n        float _818 = dot(c - p, axis) / _800;\n        if (_818 > 0.0)\n        {\n            q = p + (r * _818);\n        }\n    }\n    vec3 _831 = q - c;\n    vec2 xy = vec2(dot(_831, ru), dot(_831, uu));\n    if (shape > 0.5)\n    {\n        float _846 = length(xy);\n        if (_846 > hx)\n        {\n            xy *= (hx / _846);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _638 = dot(d, right);\n    float _642 = dot(d, up);\n    float _653;\n    if (((_638 * _638) + (_642 * _642)) > 1.0000000133514319600180897396058e-10)\n    {\n        _653 = atan(_642, _638) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _653 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_653 - floor(_653)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _489 = abs(d);\n    float _491 = _489.x;\n    float _493 = _489.y;\n    bool _494 = _491 >= _493;\n    bool _502;\n    if (_494)\n    {\n        _502 = _491 >= _489.z;\n    }\n    else\n    {\n        _502 = _494;\n    }\n    int _503;\n    if (_502)\n    {\n        _503 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _517;\n        if (_493 >= _489.z)\n        {\n            _517 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _517 = (d.z > 0.0) ? 4 : 5;\n        }\n        _503 = _517;\n    }\n    return _503;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _884 = fa_light_base(param);\n    bool _888 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _884;\n    vec4 _892 = fa_light_texel(param_1);\n    int param_2 = _884 + 1;\n    vec4 _897 = fa_light_texel(param_2);\n    float _900 = _897.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _912 = _888 && (_900 > 2.5);\n    fa_light_is_area = _912;\n    bool _914 = _900 < 0.5;\n    vec3 l;\n    if (_914)\n    {\n        l = normalize(_892.xyz);\n        if (_888)\n        {\n            int param_3 = _884 + 6;\n            vec4 _928 = fa_light_texel(param_3);\n            if (_928.z > 0.5)\n            {\n                int param_4 = _884 + 4;\n                vec4 _938 = fa_light_texel(param_4);\n                int param_5 = _884 + 5;\n                vec4 _943 = fa_light_texel(param_5);\n                vec2 param_6 = _928.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _938.xyz) * _938.w, (-dot(world_pos, _943.xyz)) * _943.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _973 = _892.xyz;\n        vec3 _975 = _973 - world_pos;\n        vec3 to_light = _975;\n        float _978 = length(_975);\n        float reach = _978;\n        bool front = true;\n        if (_912)\n        {\n            int param_8 = _884 + 7;\n            reach = max(_978 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _884 + 4;\n            vec4 _1002 = fa_light_texel(param_9);\n            int param_10 = _884 + 5;\n            vec4 _1007 = fa_light_texel(param_10);\n            int param_11 = _884 + 6;\n            vec4 _1012 = fa_light_texel(param_11);\n            float _1013 = _1012.w;\n            int param_12 = _884 + 2;\n            vec3 _1020 = normalize(fa_light_texel(param_12).xyz);\n            bool _1022 = _1013 > 1.5;\n            bool _1030;\n            if (!_1022)\n            {\n                _1030 = dot(_1020, to_light) < 0.0;\n            }\n            else\n            {\n                _1030 = _1022;\n            }\n            front = _1030;\n            vec3 r = vec3(0.0);\n            vec3 _1039 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1043 = dot(n, n) > 0.5;\n            bool _1051;\n            if (_1043)\n            {\n                _1051 = dot(_1039, _1039) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1051 = _1043;\n            }\n            if (_1051)\n            {\n                r = reflect(-normalize(_1039), normalize(n));\n            }\n            vec3 param_13 = _973;\n            vec3 param_14 = _1020;\n            vec3 param_15 = _1002.xyz;\n            vec3 param_16 = _1007.xyz;\n            float param_17 = _1002.w;\n            float param_18 = _1007.w;\n            float param_19 = _1013;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1087 = length(to_light);\n        dist = _1087;\n        l = to_light / vec3(max(_1087, 9.9999997473787516355514526367188e-05));\n        float _1101 = reach / max(_892.w, 0.001000000047497451305389404296875);\n        float _1107 = clamp(1.0 - (_1101 * _1101), 0.0, 1.0);\n        float _1109;\n        if (front)\n        {\n            _1109 = _1107 * _1107;\n        }\n        else\n        {\n            _1109 = 0.0;\n        }\n        atten = _1109;\n        bool _1120 = _900 < 2.5;\n        if ((_900 > 1.5) && _1120)\n        {\n            int param_22 = _884 + 2;\n            vec4 _1128 = fa_light_texel(param_22);\n            float _1138 = _1128.w;\n            int param_23 = _884 + 3;\n            vec4 _1143 = fa_light_texel(param_23);\n            float _1144 = _1143.x;\n            float cos_inner = _1144;\n            if (_1144 > 1.5)\n            {\n                cos_inner = mix(_1138, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1138, cos_inner, dot(-l, normalize(_1128.xyz)));\n        }\n        if (_888 && (_900 < 1.5))\n        {\n            int param_24 = _884 + 6;\n            vec4 _1168 = fa_light_texel(param_24);\n            if (_1168.z > 0.5)\n            {\n                vec3 _1176 = -to_light;\n                int param_25 = _884 + 4;\n                int param_26 = _884 + 5;\n                vec3 _1190 = fa_light_texel(param_25).xyz;\n                vec3 _1194 = fa_light_texel(param_26).xyz;\n                vec3 _1203 = vec3(dot(_1176, _1190), dot(_1176, _1194), dot(_1176, cross(_1190, _1194)));\n                vec3 param_27 = _1203;\n                int _1207 = fa_cube_face(param_27);\n                int param_28 = _1207;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1234 = vec2(dot(_1203, cross(param_29, param_30)), dot(_1203, param_30)) / vec2(max(dot(_1203, param_29), 9.9999997473787516355514526367188e-05));\n                int _1238 = _1207 / 3;\n                vec2 param_31 = _1168.xy + (vec2(float(_1207 - (_1238 * 3)), float(_1238)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1234.x), 0.5 - (0.5 * _1234.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _884 + 7;\n            vec4 _1268 = fa_light_texel(param_33);\n            if (_1268.z > 0.5)\n            {\n                int param_34 = _884 + 2;\n                int param_35 = _884 + 4;\n                int param_36 = _884 + 5;\n                vec2 param_37 = _1268.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_888 && _1120)\n            {\n                int param_42 = _884 + 6;\n                vec4 _1315 = fa_light_texel(param_42);\n                int param_43 = _884 + 7;\n                vec4 _1320 = fa_light_texel(param_43);\n                bool _1323 = _1315.z > 0.5;\n                bool _1330;\n                if (!_1323)\n                {\n                    _1330 = _1320.z > 0.5;\n                }\n                else\n                {\n                    _1330 = _1323;\n                }\n                if (_1330)\n                {\n                    int param_44 = _884 + 2;\n                    vec4 _1337 = fa_light_texel(param_44);\n                    vec3 _1341 = normalize(_1337.xyz);\n                    int param_45 = _884 + 4;\n                    vec4 _1346 = fa_light_texel(param_45);\n                    int param_46 = _884 + 5;\n                    vec4 _1351 = fa_light_texel(param_46);\n                    if (_1323)\n                    {\n                        vec3 _1359 = -to_light;\n                        float _1366 = _1337.w;\n                        float _1382 = 0.5 / max(dot(_1359, _1341) * (sqrt(max(1.0 - (_1366 * _1366), 0.0)) / max(_1366, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1315.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1359, _1346.xyz) * _1382), 0.5 - (dot(_1359, _1351.xyz) * _1382));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1320.z > 0.5)\n                    {\n                        vec2 param_49 = _1320.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1341;\n                        vec3 param_52 = _1346.xyz;\n                        vec3 param_53 = _1351.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _8564 = _897.xyz * atten;\n    if (_888)\n    {\n        _8564 *= fa_light_tint;\n    }\n    int _1450;\n    if (_914)\n    {\n        _1450 = 0;\n    }\n    else\n    {\n        _1450 = ((_900 > 1.5) && (_900 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _8564, atten, 1.0, dist, _1450);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3424 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3427 = _3424.w > 0.5;\n    bool _3437;\n    if (_3427)\n    {\n        _3437 = abs(d - _3424.x) <= tol;\n    }\n    else\n    {\n        _3437 = _3427;\n    }\n    if (_3437)\n    {\n        best = min(best, mod(floor(_3424.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2239 = fa_shadow_depth(param, param_1);\n    float _2243;\n    if (conv.x < 0.5)\n    {\n        _2243 = _2239;\n    }\n    else\n    {\n        _2243 = (conv.y * conv.z) / (conv.z - (_2239 * (conv.z - conv.y)));\n    }\n    return _2243;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2289 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2295 = vec2(cos(_2289), sin(_2289));\n    vec2 dir = _2295;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2304;\n        if (k < 0.0)\n        {\n            _2304 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2304 = k;\n        }\n        float _2323 = clamp((_2304 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2342 = sqrt((float(i) + 0.5) * 0.0625) * _2323;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2342));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2356 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2356 < (zr - (_2342 * plane)))\n            {\n                sum += _2356;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2384 = sum / cnt;\n        float _2394;\n        if (k < 0.0)\n        {\n            _2394 = (-k) / max(_2384, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2394 = k;\n        }\n        radius = clamp(((max(zr - _2384, 0.0) * unit) * _2394) / texel_m, 1.5, 16.0);\n        dir = _2295;\n    }\n    float lit = 0.0;\n    int _2420 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2420; i_1++)\n    {\n        float _2439 = sqrt((float(i_1) + 0.5) / float(_2420)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2439));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2439 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2420);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2644 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2651;\n    if (!_2644)\n    {\n        _2651 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2651 = _2644;\n    }\n    if (_2651)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2664 = fa_light_texel(param);\n    float _2665 = _2664.x;\n    if (_2665 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2674 = int(_2665 + 0.5);\n    int param_1 = _2674;\n    vec4 _2678 = fa_light_texel(param_1);\n    int param_2 = _2674 + 1;\n    vec4 _2683 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2686 = _2678.y;\n    if (_2686 > 0.0)\n    {\n        float _2703 = 1.0 - smoothstep(0.75 * _2686, _2686, length(world - fa_shadows[27].xyz));\n        fade = _2703;\n        if (_2703 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2678.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2727 = (_2674 + 2) + (face * 6);\n    int param_4 = _2727;\n    int param_5 = _2727 + 1;\n    int param_6 = _2727 + 3;\n    vec4 _2741 = fa_light_texel(param_6);\n    int param_7 = _2727 + 4;\n    vec4 _2746 = fa_light_texel(param_7);\n    int param_8 = _2727 + 5;\n    vec4 _2751 = fa_light_texel(param_8);\n    float _2763 = _2751.x * max(dot(_2741, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2768 = clamp(dot(n, l), 0.0, 1.0);\n    float _2791 = clamp(dot(n, _2741.xyz), -1.0, 1.0);\n    float _2810 = min(sqrt(1.0 - (_2791 * _2791)) / max(abs(dot(n, world - lpos)) / max(dot(_2741, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2813 = _2683.y;\n    float _2815;\n    if (_2813 > 0.0)\n    {\n        _2815 = _2813;\n    }\n    else\n    {\n        _2815 = 1.5 * _2763;\n    }\n    vec4 _2835 = vec4(world + (n * (_2815 * sqrt(1.0 - (_2768 * _2768)))), 1.0);\n    float _2839 = dot(_2741, _2835);\n    float _2842 = _2751.y;\n    if (_2839 < _2842)\n    {\n        return 1.0;\n    }\n    vec2 _2857 = vec2(dot(fa_light_texel(param_4), _2835), dot(fa_light_texel(param_5), _2835)) / vec2(_2839);\n    float _2859 = _2857.x;\n    bool _2862 = _2859 < _2746.x;\n    bool _2871;\n    if (!_2862)\n    {\n        _2871 = _2859 > _2746.z;\n    }\n    else\n    {\n        _2871 = _2862;\n    }\n    bool _2880;\n    if (!_2871)\n    {\n        _2880 = _2857.y < _2746.y;\n    }\n    else\n    {\n        _2880 = _2871;\n    }\n    bool _2889;\n    if (!_2880)\n    {\n        _2889 = _2857.y > _2746.w;\n    }\n    else\n    {\n        _2889 = _2880;\n    }\n    if (_2889)\n    {\n        return 1.0;\n    }\n    float _2895 = _2683.x;\n    float _2897;\n    if (_2895 > 0.0)\n    {\n        _2897 = _2895;\n    }\n    else\n    {\n        _2897 = 1.5 * _2763;\n    }\n    vec2 param_9 = _2857;\n    vec4 param_10 = _2746;\n    float param_11 = _2839 - (_2897 * (1.0 + (0.5 * _2810)));\n    float param_12 = _2763;\n    float param_13 = 1.0;\n    float param_14 = _2751.z * 0.25;\n    float param_15 = (_2763 * min(_2810, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2842, _2751.z);\n    int param_17 = int(_2678.z + 0.5);\n    float param_18 = _2678.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3457 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3463;\n    if (_3457)\n    {\n        _3463 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3463 = _3457;\n    }\n    bool _3469;\n    if (_3463)\n    {\n        _3469 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3469 = _3463;\n    }\n    if (_3469)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3481 = fa_light_texel(param);\n        float _3482 = _3481.z;\n        if (_3482 > 0.5)\n        {\n            traced = true;\n            float _3495 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3501 = ((0.00200000009499490261077880859375 * _3495) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3507 = vec4(world, 1.0);\n            float _3512 = dot(fa_mesh_fs_params[28], _3507);\n            if (_3512 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3529 = vec2(dot(fa_mesh_fs_params[26], _3507), dot(fa_mesh_fs_params[27], _3507)) / vec2(_3512);\n                float _3534 = (_3529.x * 0.5) + 0.5;\n                float _3538;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3538 = (_3529.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3538 = 0.5 - (_3529.y * 0.5);\n                }\n                bool _3554 = _3534 >= 0.0;\n                bool _3560;\n                if (_3554)\n                {\n                    _3560 = _3534 < 1.0;\n                }\n                else\n                {\n                    _3560 = _3554;\n                }\n                bool _3566;\n                if (_3560)\n                {\n                    _3566 = _3538 >= 0.0;\n                }\n                else\n                {\n                    _3566 = _3560;\n                }\n                bool _3572;\n                if (_3566)\n                {\n                    _3572 = _3538 < 1.0;\n                }\n                else\n                {\n                    _3572 = _3566;\n                }\n                if (_3572)\n                {\n                    ivec2 _3579 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3590 = clamp(ivec2(vec2(_3534, _3538) * fa_mesh_fs_params[24].zw), ivec2(0), _3579 - ivec2(1));\n                    float _3594;\n                    if (_3482 < 1.5)\n                    {\n                        _3594 = 1.0;\n                    }\n                    else\n                    {\n                        _3594 = (_3482 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3609 = texelFetch(fa_screen_tex_fa_shadow_smp, _3590, 0);\n                    bool _3612 = _3609.w > 0.5;\n                    bool _3622;\n                    if (_3612)\n                    {\n                        _3622 = abs(_3495 - _3609.x) <= _3501;\n                    }\n                    else\n                    {\n                        _3622 = _3612;\n                    }\n                    if (_3622)\n                    {\n                        best = mod(floor(_3609.z / _3594), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3590 + ivec2(-1);\n                        ivec2 param_2 = _3579;\n                        float param_3 = _3495;\n                        float param_4 = _3501;\n                        float param_5 = _3594;\n                        float param_6 = best;\n                        float _3648 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3648;\n                        ivec2 param_7 = _3590 + ivec2(0, -1);\n                        ivec2 param_8 = _3579;\n                        float param_9 = _3495;\n                        float param_10 = _3501;\n                        float param_11 = _3594;\n                        float param_12 = _3648;\n                        float _3663 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3663;\n                        ivec2 param_13 = _3590 + ivec2(1, -1);\n                        ivec2 param_14 = _3579;\n                        float param_15 = _3495;\n                        float param_16 = _3501;\n                        float param_17 = _3594;\n                        float param_18 = _3663;\n                        float _3678 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3678;\n                        ivec2 param_19 = _3590 + ivec2(-1, 0);\n                        ivec2 param_20 = _3579;\n                        float param_21 = _3495;\n                        float param_22 = _3501;\n                        float param_23 = _3594;\n                        float param_24 = _3678;\n                        float _3693 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3693;\n                        ivec2 param_25 = _3590 + ivec2(1, 0);\n                        ivec2 param_26 = _3579;\n                        float param_27 = _3495;\n                        float param_28 = _3501;\n                        float param_29 = _3594;\n                        float param_30 = _3693;\n                        float _3708 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3708;\n                        ivec2 param_31 = _3590 + ivec2(-1, 1);\n                        ivec2 param_32 = _3579;\n                        float param_33 = _3495;\n                        float param_34 = _3501;\n                        float param_35 = _3594;\n                        float param_36 = _3708;\n                        float _3723 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3723;\n                        ivec2 param_37 = _3590 + ivec2(0, 1);\n                        ivec2 param_38 = _3579;\n                        float param_39 = _3495;\n                        float param_40 = _3501;\n                        float param_41 = _3594;\n                        float param_42 = _3723;\n                        float _3738 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3738;\n                        ivec2 param_43 = _3590 + ivec2(1);\n                        ivec2 param_44 = _3579;\n                        float param_45 = _3495;\n                        float param_46 = _3501;\n                        float param_47 = _3594;\n                        float param_48 = _3738;\n                        float _3753 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3753;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3756 = !traced;\n    bool _3763;\n    if (!_3756)\n    {\n        _3763 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3763 = _3756;\n    }\n    if (_3763)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2182;\n    if (i == 0)\n    {\n        _2182 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2198;\n        if (i == 1)\n        {\n            _2198 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2206;\n            if (i == 2)\n            {\n                _2206 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2206 = fa_shadows[24].w;\n            }\n            _2198 = _2206;\n        }\n        _2182 = _2198;\n    }\n    return _2182;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2485 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2490 = clamp(dot(n, l), 0.0, 1.0);\n    float _2496 = sqrt(1.0 - (_2490 * _2490));\n    float _2504 = min(_2496 / max(_2490, 0.20000000298023223876953125), 4.0);\n    float _2509;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2509 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2509 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2534 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2509 * _2496)), 1.0);\n    float _2541 = _2534.x;\n    bool _2544 = _2541 < fa_shadows[ci * 1 + 16].x;\n    bool _2553;\n    if (!_2544)\n    {\n        _2553 = _2541 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2553 = _2544;\n    }\n    bool _2562;\n    if (!_2553)\n    {\n        _2562 = _2534.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2562 = _2553;\n    }\n    bool _2571;\n    if (!_2562)\n    {\n        _2571 = _2534.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2571 = _2562;\n    }\n    bool _2578;\n    if (!_2571)\n    {\n        _2578 = _2534.z > 1.0;\n    }\n    else\n    {\n        _2578 = _2571;\n    }\n    if (_2578)\n    {\n        return -1.0;\n    }\n    float _2586;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2586 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2586 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2534.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2534.z - ((_2586 * (1.0 + (0.5 * _2504))) / _2485);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2485;\n    float param_5 = _2485 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2504, 3.0)) * 0.5) / _2485;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2964 = int(fa_shadows[25].x + 0.5);\n    if (_2964 < 1)\n    {\n        return 1.0;\n    }\n    float _2979 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2964 - 1;\n    if (_2979 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2991 = _2964 > 1;\n    bool _2998;\n    if (_2991)\n    {\n        _2998 = _2979 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2998 = _2991;\n    }\n    if (_2998)\n    {\n        ci = 1;\n    }\n    bool _3002 = _2964 > 2;\n    bool _3009;\n    if (_3002)\n    {\n        _3009 = _2979 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3009 = _3002;\n    }\n    if (_3009)\n    {\n        ci = 2;\n    }\n    bool _3013 = _2964 > 3;\n    bool _3020;\n    if (_3013)\n    {\n        _3020 = _2979 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3020 = _3013;\n    }\n    if (_3020)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3031 = min(_2964, 4);\n    float _3072;\n    for (int c = ci; c < _3031; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3051 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3051;\n            break;\n        }\n        if (_3051 < 0.0)\n        {\n            continue;\n        }\n        s = _3051;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3072 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3072 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3091 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3072, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2979 - (fa_shadow_split_at(param_7) - _3091)) / _3091, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3123;\n        if ((ci + 1) < _2964)\n        {\n            _3123 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3123 = 1.0;\n        }\n        s = mix(s, _3123, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3231 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3237;\n    if (_3231)\n    {\n        _3237 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3237 = _3231;\n    }\n    if (_3237)\n    {\n        float _3251 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3259 = vec4(fa_world_pos, 1.0);\n        float _3265 = dot(fa_mesh_fs_params[28], _3259);\n        if (_3265 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3284 = vec2(dot(fa_mesh_fs_params[26], _3259), dot(fa_mesh_fs_params[27], _3259)) / vec2(_3265);\n            float _3289 = (_3284.x * 0.5) + 0.5;\n            float _3293;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3293 = (_3284.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3293 = 0.5 - (_3284.y * 0.5);\n            }\n            bool _3309 = _3289 >= 0.0;\n            bool _3315;\n            if (_3309)\n            {\n                _3315 = _3289 < 1.0;\n            }\n            else\n            {\n                _3315 = _3309;\n            }\n            bool _3321;\n            if (_3315)\n            {\n                _3321 = _3293 >= 0.0;\n            }\n            else\n            {\n                _3321 = _3315;\n            }\n            bool _3327;\n            if (_3321)\n            {\n                _3327 = _3293 < 1.0;\n            }\n            else\n            {\n                _3327 = _3321;\n            }\n            if (_3327)\n            {\n                vec4 _3352 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3289, _3293) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3355 = _3352.w > 0.5;\n                bool _3371;\n                if (_3355)\n                {\n                    _3371 = abs(_3251 - _3352.x) <= (((0.00200000009499490261077880859375 * _3251) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3371 = _3355;\n                }\n                if (_3371)\n                {\n                    rt_hit = true;\n                    rt_vis = _3352.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3378 = !rt_hit;\n    bool _3385;\n    if (!_3378)\n    {\n        _3385 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3385 = _3378;\n    }\n    if (_3385)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3401;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3401 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3401 = rt_vis;\n        }\n        return _3401;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5482 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5489;\n    if (!_5482)\n    {\n        _5489 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5489 = _5482;\n    }\n    if (_5489)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5502 = fa_light_texel(param);\n    float _5503 = _5502.y;\n    float len = _5503;\n    if (_5503 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5515 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5524 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5515);\n    if (_5524 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5530 = len;\n    float _5533 = min(_5530, 0.89999997615814208984375 * dist);\n    len = _5533;\n    float _5538 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5515);\n    float _5543 = _5538 + (0.5 * _5533);\n    vec3 _5549 = world + (gn * _5538);\n    float _5551 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5612;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5566 = (float(k) + _5551) * 0.083333335816860198974609375;\n        vec3 _5574 = _5549 + (l * (_5566 * len));\n        vec4 _5580 = vec4(_5574, 1.0);\n        float _5585 = dot(fa_mesh_fs_params[28], _5580);\n        if (_5585 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5603 = vec2(dot(fa_mesh_fs_params[26], _5580), dot(fa_mesh_fs_params[27], _5580)) / vec2(_5585);\n        float _5607 = _5603.x * 0.5;\n        float _5608 = _5607 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5612 = (_5603.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5612 = 0.5 - (_5603.y * 0.5);\n        }\n        bool _5628 = _5608 < 0.0;\n        bool _5635;\n        if (!_5628)\n        {\n            _5635 = _5608 >= 1.0;\n        }\n        else\n        {\n            _5635 = _5628;\n        }\n        bool _5642;\n        if (!_5635)\n        {\n            _5642 = _5612 < 0.0;\n        }\n        else\n        {\n            _5642 = _5635;\n        }\n        bool _5649;\n        if (!_5642)\n        {\n            _5649 = _5612 >= 1.0;\n        }\n        else\n        {\n            _5649 = _5642;\n        }\n        if (_5649)\n        {\n            break;\n        }\n        vec4 _5673 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5608, _5612) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5673.w < 0.5)\n        {\n            continue;\n        }\n        float _5691 = (dot(fa_mesh_fs_params[29].xyz, _5574) + fa_mesh_fs_params[29].w) - _5673.x;\n        if ((_5691 > _5538) && (_5691 < _5543))\n        {\n            occ = max(occ, (1.0 - (_5566 * _5566)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5608, 0.5 - _5607), min(_5612, 1.0 - _5612))));\n        }\n    }\n    return 1.0 - (occ * _5524);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5823 = fa_baked_keep(param);\n    if (_5823 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5849 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _8732 = _5849.color;\n    float _8733 = _5849.attenuation;\n    float _8734 = _5849.shadow;\n    bool _5852 = _5849.type == 0;\n    if (_5852 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5849.direction;\n        float _5863 = fa_shadow_factor(param_5, param_6);\n        _8734 = _5863;\n        _8732 *= _5863;\n    }\n    else\n    {\n        bool _5874 = _5849.type != 0;\n        bool _5880;\n        if (_5874)\n        {\n            _5880 = _8733 > 0.0;\n        }\n        else\n        {\n            _5880 = _5874;\n        }\n        if (_5880)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5849.direction;\n            float _5899 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8734 = _5899;\n            _8732 *= _5899;\n        }\n    }\n    bool _5909 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5915;\n    if (_5909)\n    {\n        _5915 = _8733 > 0.0;\n    }\n    else\n    {\n        _5915 = _5909;\n    }\n    if (_5915)\n    {\n        float _5922;\n        if (_5852)\n        {\n            _5922 = 1000000000.0;\n        }\n        else\n        {\n            _5922 = _5849._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5849.direction;\n        float param_18 = _5922;\n        float _5940 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8734 *= _5940;\n        _8732 *= _5940;\n    }\n    float _5953 = _8733;\n    float _5954 = _5953 * _5823;\n    _8733 = _5954;\n    vec3 _5958 = _8732;\n    vec3 _5959 = _5958 * _5823;\n    _8732 = _5959;\n    return LightSample(_5849.direction, _5959, _5954, _8734, _5849._distance, _5849.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3151 = int(fa_shadows[25].x + 0.5);\n    float _3161 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3166 = _3151 > 0;\n    bool _3175;\n    if (_3166)\n    {\n        int param = _3151 - 1;\n        _3175 = _3161 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3175 = _3166;\n    }\n    if (_3175)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3181 = _3151 > 1;\n        bool _3188;\n        if (_3181)\n        {\n            _3188 = _3161 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3188 = _3181;\n        }\n        if (_3188)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3194 = _3151 > 2;\n        bool _3201;\n        if (_3194)\n        {\n            _3201 = _3161 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3201 = _3194;\n        }\n        if (_3201)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3207 = _3151 > 3;\n        bool _3214;\n        if (_3207)\n        {\n            _3214 = _3161 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3214 = _3207;\n        }\n        if (_3214)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6041 = ivec2(frag) & ivec2(3);\n    int _6044 = _6041.x;\n    int _6047 = _6041.y;\n    int _6048 = _6047 & 1;\n    int _6061 = _6047 >> 1;\n    return (float((4 * ((2 * ((_6044 & 1) ^ _6048)) + _6048)) + ((2 * ((_6044 >> 1) ^ _6061)) + _6061)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6084 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6084)\n    {\n        vec3 param = c;\n        vec3 _6089 = fa_linear_to_srgb(param);\n        c = _6089;\n    }\n    float _6094 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6099;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _6099 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6099 = 0.5;\n    }\n    c = floor((c * _6094) + vec3(_6099)) / vec3(_6094);\n    if (_6084)\n    {\n        vec3 param_2 = c;\n        vec3 _6125 = fa_srgb_to_linear(param_2);\n        c = _6125;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _8293 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8293 = -_8293;\n    }\n    vec2 param = fa_uv;\n    vec2 _7869 = fa_retro_uv(param);\n    vec3 _7879 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _8293, fa_world_tangent, _7869, fa_vertex_color, _7879, gl_FrontFacing);\n    Surface _7887 = fa_standard_surface(param_2);\n    vec3 _8332 = _7887.albedo;\n    float _8333 = _7887.alpha;\n    vec3 _8334 = _7887.normal;\n    float _8335 = _7887.metallic;\n    float _8336 = _7887.roughness;\n    float _8337 = _7887.occlusion;\n    vec3 _8338 = _7887.emission;\n    float _8339 = _7887.clearcoat;\n    float _8340 = _7887.clearcoat_roughness;\n    vec3 _8341 = _7887.sheen_color;\n    float _8342 = _7887.sheen_roughness;\n    float _8343 = _7887.anisotropy;\n    float _8344 = _7887.anisotropy_rotation;\n    float _8345 = _7887.specular;\n    float _8346 = _7887.ior;\n    vec3 _8347 = _7887.specular_color;\n    float _8348 = _7887.transmission;\n    float _8349 = _7887.thickness;\n    vec3 _8350 = _7887.attenuation_color;\n    float _8351 = _7887.attenuation_distance;\n    float _8352 = _7887.hair;\n    float _8353 = _7887.hair_shift;\n    float _8354 = _7887.hair_secondary_shift;\n    vec3 _8355 = _7887.hair_secondary_color;\n    float _8356 = _7887.hair_wrap;\n    vec2 _8357 = _7887.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _8293, fa_world_tangent, _7869, fa_vertex_color, _7879, gl_FrontFacing);\n    Surface param_4 = _7887;\n    surface(param_3, param_4);\n    _8332 = param_4.albedo;\n    _8333 = param_4.alpha;\n    _8334 = param_4.normal;\n    _8335 = param_4.metallic;\n    _8336 = param_4.roughness;\n    _8337 = param_4.occlusion;\n    _8338 = param_4.emission;\n    _8339 = param_4.clearcoat;\n    _8340 = param_4.clearcoat_roughness;\n    _8341 = param_4.sheen_color;\n    _8342 = param_4.sheen_roughness;\n    _8343 = param_4.anisotropy;\n    _8344 = param_4.anisotropy_rotation;\n    _8345 = param_4.specular;\n    _8346 = param_4.ior;\n    _8347 = param_4.specular_color;\n    _8348 = param_4.transmission;\n    _8349 = param_4.thickness;\n    _8350 = param_4.attenuation_color;\n    _8351 = param_4.attenuation_distance;\n    _8352 = param_4.hair;\n    _8353 = param_4.hair_shift;\n    _8354 = param_4.hair_secondary_shift;\n    _8355 = param_4.hair_secondary_color;\n    _8356 = param_4.hair_wrap;\n    _8357 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _8293;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8332 = param_7;\n    _8334 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_8332, _8333, _8334, _8335, _8336, _8337, _8338, _8339, _8340, _8341, _8342, _8343, _8344, _8345, _8346, _8347, _8348, _8349, _8350, _8351, _8352, _8353, _8354, _8355, _8356, _8357);\n        vec3 param_10 = _8293;\n        fa_apply_weather(param_9, param_10);\n        _8332 = param_9.albedo;\n        _8333 = param_9.alpha;\n        _8334 = param_9.normal;\n        _8335 = param_9.metallic;\n        _8336 = param_9.roughness;\n        _8337 = param_9.occlusion;\n        _8338 = param_9.emission;\n        _8339 = param_9.clearcoat;\n        _8340 = param_9.clearcoat_roughness;\n        _8341 = param_9.sheen_color;\n        _8342 = param_9.sheen_roughness;\n        _8343 = param_9.anisotropy;\n        _8344 = param_9.anisotropy_rotation;\n        _8345 = param_9.specular;\n        _8346 = param_9.ior;\n        _8347 = param_9.specular_color;\n        _8348 = param_9.transmission;\n        _8349 = param_9.thickness;\n        _8350 = param_9.attenuation_color;\n        _8351 = param_9.attenuation_distance;\n        _8352 = param_9.hair;\n        _8353 = param_9.hair_shift;\n        _8354 = param_9.hair_secondary_shift;\n        _8355 = param_9.hair_secondary_color;\n        _8356 = param_9.hair_wrap;\n        _8357 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _8332;\n    }\n    else\n    {\n        vec3 _7938 = _8334;\n        vec3 _7939 = normalize(_7938);\n        _8334 = _7939;\n        vec3 param_11 = _7939;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _8293, fa_world_tangent, _7869, fa_vertex_color, _7879, gl_FrontFacing);\n        Surface param_13 = Surface(_8332, _8333, _8334, _8335, _8336, _8337, _8338, _8339, _8340, _8341, _8342, _8343, _8344, _8345, _8346, _8347, _8348, _8349, _8350, _8351, _8352, _8353, _8354, _8355, _8356, _8357);\n        vec3 param_14 = fa_indirect_diffuse(param_11);\n        vec3 lit = ambient(param_12, param_13, param_14);\n        int _7958 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7958; ln++)\n        {\n            int param_15 = ln;\n            int _7971 = fa_cl_light(param_15);\n            int param_16 = _7971;\n            if (fa_baked_keep(param_16) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _7971;\n            vec3 param_18 = fa_world_pos;\n            vec3 param_19 = _8293;\n            LightSample _7987 = fa_light_shadowed(param_17, param_18, param_19);\n            SurfaceInput param_20 = SurfaceInput(fa_world_pos, _8293, fa_world_tangent, _7869, fa_vertex_color, _7879, gl_FrontFacing);\n            Surface param_21 = Surface(_8332, _8333, _8334, _8335, _8336, _8337, _8338, _8339, _8340, _8341, _8342, _8343, _8344, _8345, _8346, _8347, _8348, _8349, _8350, _8351, _8352, _8353, _8354, _8355, _8356, _8357);\n            LightSample param_22 = _7987;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    vec3 _8002 = result;\n    vec3 _8003 = _8002 + _8338;\n    result = _8003;\n    vec3 param_23 = _8003;\n    vec3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _8012 = fa_mesh_fs_params[7].w > 0.0;\n    bool _8019;\n    if (!_8012)\n    {\n        _8019 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _8019 = _8012;\n    }\n    if (_8019)\n    {\n        vec3 _8028 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _8034 = dot(_8028, fa_mesh_fs_params[9].xyz);\n        bool _8038 = fa_mesh_fs_params[9].w > 0.5;\n        float _8039;\n        if (_8038)\n        {\n            _8039 = _8034;\n        }\n        else\n        {\n            _8039 = length(_8028);\n        }\n        float _8051 = _8039 - fa_mesh_fs_params[8].x;\n        if (_8051 > 0.0)\n        {\n            float _8060 = fa_mesh_fs_params[7].w * _8051;\n            float tau = _8060 * _8060;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _8076;\n                if (_8038)\n                {\n                    _8076 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _8034);\n                }\n                else\n                {\n                    _8076 = fa_mesh_fs_params[0].y;\n                }\n                float _8097 = mix(_8076, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _8039, 0.0, 1.0));\n                float _8101 = fa_world_pos.y - _8097;\n                float _8106 = _8097 - fa_mesh_fs_params[8].z;\n                float _8111 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _8114 = _8106 <= 0.0;\n                bool _8115 = !_8114;\n                bool _8121;\n                if (_8115)\n                {\n                    _8121 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8121 = _8114;\n                }\n                float _8122;\n                if (_8121)\n                {\n                    _8122 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _8122 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _8106, 80.0));\n                }\n                bool _8149;\n                if (_8115)\n                {\n                    _8149 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8149 = _8114;\n                }\n                float _8150;\n                if (_8149)\n                {\n                    _8150 = fa_mesh_fs_params[8].y * _8106;\n                }\n                else\n                {\n                    _8150 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8106, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _8175 = _8111 <= 0.0;\n                bool _8182;\n                if (!_8175)\n                {\n                    _8182 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8182 = _8175;\n                }\n                float _8183;\n                if (_8182)\n                {\n                    _8183 = fa_mesh_fs_params[8].y * _8111;\n                }\n                else\n                {\n                    _8183 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8111, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _8210;\n                if (abs(_8101) < 0.001000000047497451305389404296875)\n                {\n                    _8210 = _8122;\n                }\n                else\n                {\n                    _8210 = (_8183 - _8150) / _8101;\n                }\n                tau += (_8051 * max(_8210, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_8039 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_25 = result;\n        vec3 _8280 = fa_retro_depth(param_25);\n        result = _8280;\n    }\n    fa_frag_color = vec4(result, _8333);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_540",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2192",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _484 = tangent;\n    vec3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _673 = _518.world_pos;\n    fa_world_pos = _673;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_673, 1.0);\n    vec4 _547 = fa_retro_snap(param_6);\n    vec2 param_7 = _518.uv;\n    vec4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_540",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2192",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _584 = _432.world_pos;\n    fa_world_pos = _584;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_584, 1.0);\n    vec4 _461 = fa_retro_snap(param_6);\n    vec2 param_7 = _432.uv;\n    vec4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _542 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _542;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_309",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_540",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2192",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _456 = int(fa_skin[0].y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    vec4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexID >= _475)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        vec4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexID) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _609 = tangent;\n    vec3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _810 = _643.world_pos;\n    fa_world_pos = _810;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_810, 1.0);\n    vec4 _672 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _773;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_88",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_540",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
            "inst_name": "_2192",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _604 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_604, 1.0);\n    fa_world_pos = _604;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 _394 = fa_retro_snap(param_6);\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = _394;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _454 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_604 + (fa_prev_model() * _454).xyz) - (model * _454).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[61];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_75",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
          }
        ],
        "samplers": [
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _357 = int(fa_skin[0].y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    vec4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexID >= _376)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        vec4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexID) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _510 = tangent;\n    vec3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexID >= _548)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexID) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _632 = int(fa_skin[0].z);\n    if (_632 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _632;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1015 = _757.world_pos;\n    mat4 _761 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _768 = vec4(_1015, 1.0);\n    fa_world_pos = _1015;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _768;\n    vec4 _789 = fa_retro_snap(param_6);\n    vec2 param_7 = _757.uv;\n    vec4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_761 * _768).z;\n    fa_pre_r0 = vec3(_761[0].x, _761[1].x, _761[2].x);\n    fa_pre_r1 = vec3(_761[0].y, _761[1].y, _761[2].y);\n    fa_pre_r2 = vec3(_761[0].z, _761[1].z, _761[2].z);\n    gl_Position = _789;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_742)\n    {\n        vec4 _848 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _768).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1015 + (fa_prev_model() * _848).xyz) - (model * _848).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_738",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _805;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _910 = _643.world_pos;\n    mat4 _647 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _654 = vec4(_910, 1.0);\n    fa_world_pos = _910;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _654;\n    vec4 _675 = fa_retro_snap(param_6);\n    vec2 param_7 = _643.uv;\n    vec4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_647 * _654).z;\n    fa_pre_r0 = vec3(_647[0].x, _647[1].x, _647[2].x);\n    fa_pre_r1 = vec3(_647[0].y, _647[1].y, _647[2].y);\n    fa_pre_r2 = vec3(_647[0].z, _647[1].z, _647[2].z);\n    gl_Position = _675;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_628)\n    {\n        vec4 _735 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _654).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_910 + (fa_prev_model() * _735).xyz) - (model * _735).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _865 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _865;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_95",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_338",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_624",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _609 = int(fa_skin[0].y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    vec4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexID >= _628)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        vec4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexID) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _762 = tangent;\n    vec3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexID >= _800)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexID) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _884 = int(fa_skin[0].z);\n    if (_884 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _884;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1165) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1288 = _1004.world_pos;\n    mat4 _1008 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1015 = vec4(_1288, 1.0);\n    fa_world_pos = _1288;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1015;\n    vec4 _1036 = fa_retro_snap(param_6);\n    vec2 param_7 = _1004.uv;\n    vec4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1008 * _1015).z;\n    fa_pre_r0 = vec3(_1008[0].x, _1008[1].x, _1008[2].x);\n    fa_pre_r1 = vec3(_1008[0].y, _1008[1].y, _1008[2].y);\n    fa_pre_r2 = vec3(_1008[0].z, _1008[1].z, _1008[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_989)\n    {\n        vec4 _1095 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1015).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1288 + (fa_prev_model() * _1095).xyz) - (model * _1095).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1247;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 14,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_985",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 61,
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
    }
  }
}
