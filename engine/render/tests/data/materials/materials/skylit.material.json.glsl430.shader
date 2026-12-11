{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _345 = _230.world_pos;\n    fa_world_pos = _345;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_345, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4760[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5983;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5983 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5983 = uv;\n    }\n    return _5983;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1438 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1453;\n    if (!_1445)\n    {\n        _1453 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1453 = _1445;\n    }\n    bool _1460;\n    if (!_1453)\n    {\n        _1460 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1460 = _1453;\n    }\n    bool _1467;\n    if (!_1460)\n    {\n        _1467 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1467 = _1460;\n    }\n    if (_1467)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1477 = vec4(world_pos, 1.0);\n    float _1483 = dot(fa_mesh_fs_params[16], _1477);\n    if (!(_1483 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1505 = vec2(dot(fa_mesh_fs_params[14], _1477), dot(fa_mesh_fs_params[15], _1477)) / vec2(_1483);\n    int _1509 = int(fa_mesh_fs_params[18].x);\n    int _1513 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1513) + clamp(int(floor(((_1505.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1513 - 1)) * _1509)) + clamp(int(floor(((_1505.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1509 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1589 = fa_cluster_texel(param);\n    return ivec2(int(_1589.x), int(_1589.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5726 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5729 = fwidth(_5726);\n    bool _5732 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5739;\n    if (!_5732)\n    {\n        _5739 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5739 = _5732;\n    }\n    if (_5739)\n    {\n        fa_rt_slope = min(1.5 * _5729, 0.100000001490116119384765625 * _5726);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5755 = fa_cluster_lookup(param);\n    fa_cl_slot = _5755.x;\n    fa_cl_local = _5755.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5967 = fa_linear_to_srgb(param);\n        c = _5967;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5975 = fa_srgb_to_linear(param_1);\n            c = _5975;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    vec3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    vec3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    vec3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6115 = fa_tex_fix(param_2, param_3);\n    vec4 _8256 = base_t;\n    _8256.x = _6115.x;\n    _8256.y = _6115.y;\n    _8256.z = _6115.z;\n    base_t = _8256;\n    vec4 _6129 = (_8256 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8018 = i.world_normal;\n    vec2 _8041 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6165 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6165 * 2.0) - vec3(1.0);\n        bool _6172 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6179;\n        if (_6172)\n        {\n            _6179 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6179 = _6172;\n        }\n        if (_6179)\n        {\n            _8041 = m.xy;\n        }\n        else\n        {\n            vec3 _6188 = m;\n            vec2 _6190 = _6188.xy * fa_mesh_fs_params[6].x;\n            vec3 _8264 = _6188;\n            _8264.x = _6190.x;\n            _8264.y = _6190.y;\n            m = _8264;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8264;\n            _8018 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6220 = fa_tex_fix(param_12, param_13);\n    vec4 _8267 = mrt;\n    _8267.x = _6220.x;\n    _8267.y = _6220.y;\n    _8267.z = _6220.z;\n    mrt = _8267;\n    vec4 _6250 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6250.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6261 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6293 = fa_tex_fix(param_20, param_21);\n    float _8023 = fa_mesh_fs_params[20].x;\n    float _8024 = fa_mesh_fs_params[20].y;\n    float _8027 = fa_mesh_fs_params[20].z;\n    float _8026 = fa_mesh_fs_params[21].w;\n    float _8029 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8023 *= _6261.y;\n            _8024 *= _6261.z;\n            _8026 *= _6250.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8027 *= mrt.x;\n            _8029 *= mrt.w;\n        }\n    }\n    return Surface(_6129.xyz, _6129.w, _8018, clamp(fa_mesh_fs_params[5].x * _6220.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6220.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6261.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6293), _8023, _8024, fa_mesh_fs_params[21].xyz, _8026, _8027, fa_mesh_fs_params[20].w, _8029, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8041);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1669 = rect.zw - rect.xy;\n    vec2 _1673 = _1669 * atlas;\n    vec2 _1677 = ddx * _1673;\n    vec2 _1681 = ddy * _1673;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1669), clamp(0.5 * log2(max(max(dot(_1677, _1677), dot(_1681, _1681)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1714 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    if (_1721)\n    {\n        return;\n    }\n    vec3 _1727 = dFdx(world_pos);\n    vec3 _1730 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1734 = fa_cluster_texel(param);\n    int _1738 = int(_1734.w);\n    if (_1738 < 1)\n    {\n        return;\n    }\n    int _1748 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1748;\n    vec4 _1752 = fa_light_texel(param_1);\n    vec2 _1755 = _1752.yz;\n    int _1759 = int(_1752.w);\n    int param_2 = _1748 + 1;\n    vec4 _1764 = fa_light_texel(param_2);\n    float _1765 = _1764.x;\n    int _1771 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1775 = int(_1734.z);\n    vec3 _2040;\n    for (int k = 0; k < _1738; k++)\n    {\n        int _1788 = _1775 + k;\n        int param_3 = _1759 + (_1788 >> 2);\n        int _1805 = (_1748 + 2) + (int(fa_light_texel(param_3)[_1788 & 3]) * 7);\n        int param_4 = _1805 + 6;\n        vec4 _1810 = fa_light_texel(param_4);\n        if (((int(_1810.w + 0.5) >> _1771) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1805;\n        vec4 _1825 = fa_light_texel(param_5);\n        int param_6 = _1805 + 1;\n        vec4 _1830 = fa_light_texel(param_6);\n        int param_7 = _1805 + 2;\n        vec4 _1835 = fa_light_texel(param_7);\n        vec3 _1838 = _1825.xyz;\n        float _1843 = dot(_1838, world_pos) + _1825.w;\n        vec3 _1845 = _1830.xyz;\n        float _1850 = dot(_1845, world_pos) + _1830.w;\n        vec3 _1852 = _1835.xyz;\n        float _1857 = dot(_1852, world_pos) + _1835.w;\n        bool _1862 = abs(_1843) > 0.5;\n        bool _1870;\n        if (!_1862)\n        {\n            _1870 = abs(_1850) > 0.5;\n        }\n        else\n        {\n            _1870 = _1862;\n        }\n        bool _1878;\n        if (!_1870)\n        {\n            _1878 = abs(_1857) > 0.5;\n        }\n        else\n        {\n            _1878 = _1870;\n        }\n        if (_1878)\n        {\n            continue;\n        }\n        float _1893 = clamp(dot(geo_normal, normalize(_1852)) * _1810.z, 0.0, 1.0);\n        if (_1893 <= 0.0)\n        {\n            continue;\n        }\n        float _1913 = (clamp((0.5 - abs(_1857)) * 10.0, 0.0, 1.0) * _1893) * _1810.x;\n        vec2 _1921 = vec2(_1843 + 0.5, 0.5 - _1850);\n        vec2 _1931 = vec2(dot(_1838, _1727), dot(_1845, _1727));\n        vec2 _1941 = vec2(dot(_1838, _1730), dot(_1845, _1730));\n        int param_8 = _1805 + 5;\n        vec4 _1946 = fa_light_texel(param_8);\n        int param_9 = _1805 + 3;\n        vec4 _1951 = fa_light_texel(param_9);\n        int param_10 = _1805 + 4;\n        vec4 _1956 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1946.xyz;\n        bool _1966 = _1951.z > _1951.x;\n        if (_1966)\n        {\n            vec4 param_11 = _1951;\n            vec2 param_12 = _1921;\n            vec2 param_13 = _1755;\n            vec2 param_14 = _1931;\n            vec2 param_15 = _1941;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1765 > 0.5) && (_1765 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1992 = fa_dc_to_linear(param_16);\n                vec4 _8118 = tx;\n                _8118.x = _1992.x;\n                _8118.y = _1992.y;\n                _8118.z = _1992.z;\n                tx = _8118;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1913 * tex_a) * _1946.w, 0.0, 1.0)));\n        if (_1956.z > _1956.x)\n        {\n            vec4 param_17 = _1956;\n            vec2 param_18 = _1921;\n            vec2 param_19 = _1755;\n            vec2 param_20 = _1931;\n            vec2 param_21 = _1941;\n            vec4 _2036 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1765 > 1.5)\n            {\n                vec3 param_22 = _2036.xyz;\n                vec3 _2046 = fa_dc_to_srgb(param_22);\n                _2040 = _2046;\n            }\n            else\n            {\n                _2040 = _2036.xyz;\n            }\n            vec3 _2055 = (_2040 * 2.0) - vec3(1.0);\n            vec2 _2060 = _2055.xy * _1810.y;\n            vec3 _2082 = (normalize(_1838) * _2060.x) + (normalize(_1845) * _2060.y);\n            vec3 _2085 = normalize(normal);\n            normal = normalize(mix(_2085, normalize((_2085 * max(_2055.z, 0.0500000007450580596923828125)) + (_2082 - (_2085 * dot(_2085, _2082)))), vec3(clamp(_1913 * (_1966 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3852 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3852;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4498 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4503 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4498 > 0.0005000000237487256526947021484375)\n    {\n        if (_4503)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4498;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4498;\n        }\n    }\n    bool _4554 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4554)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4585 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4585)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4503 || _4554) || _4585)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3872 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3875 = _3872.x;\n    float _3877 = _3872.z;\n    vec2 e = vec2(_3875, _3877);\n    if (_3872.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3877)) * ((_3875 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3875)) * ((_3877 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6433 = fa_light_texel(param_3);\n    bool _6436 = _6433.z < 0.5;\n    bool _6444;\n    if (!_6436)\n    {\n        _6444 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6444 = _6436;\n    }\n    if (_6444)\n    {\n        return vec3(0.0);\n    }\n    float _6451 = max(_6418.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6454 = _6423.xyz;\n    vec3 _6458 = _6418.xyz;\n    vec3 _6462 = (fa_world_pos - _6458) / vec3(_6451);\n    vec3 _6471 = min(_6462 + vec3(0.5), (_6454 - vec3(0.5)) - _6462);\n    float _6480 = min(_6471.x, min(_6471.y, _6471.z));\n    if (!(_6480 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6495 = _6454 - vec3(1.0);\n    vec3 _6496 = clamp(_6462, vec3(0.0), _6495);\n    vec3 _6504 = min(floor(_6496), max(_6454 - vec3(2.0), vec3(0.0)));\n    vec3 _6508 = _6496 - _6504;\n    vec3 _6519 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6451));\n    int _6524 = int(_6428.y + 0.5);\n    float _6529 = 0.3257350027561187744140625 * n.y;\n    float _6533 = 0.3257350027561187744140625 * n.z;\n    float _6537 = 0.3257350027561187744140625 * n.x;\n    float _6544 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6551 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6560 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6567 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6580 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6587 = 8 + int(_6433.w);\n    float _6614;\n    float _6627;\n    float _6641;\n    for (int k = 0; k < _6587; k++)\n    {\n        float _6600 = float(k & 1);\n        float _6604 = float((k >> 1) & 1);\n        float _6608 = float((k >> 2) & 1);\n        if (_6600 > 0.5)\n        {\n            _6614 = _6508.x;\n        }\n        else\n        {\n            _6614 = 1.0 - _6508.x;\n        }\n        if (_6604 > 0.5)\n        {\n            _6627 = _6508.y;\n        }\n        else\n        {\n            _6627 = 1.0 - _6508.y;\n        }\n        if (_6608 > 0.5)\n        {\n            _6641 = _6508.z;\n        }\n        else\n        {\n            _6641 = 1.0 - _6508.z;\n        }\n        float _6651 = (_6614 * _6627) * _6641;\n        if (!(_6651 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6664 = min(_6504 + vec3(_6600, _6604, _6608), _6495);\n        int _6684 = int(((_6428.x + _6664.x) + (_6423.x * (_6664.y + (_6423.y * _6664.z)))) + 0.5);\n        vec2 _6699 = vec2(float(_6684 % _6524) * 10.0, 1024.0 + (float(_6684 / _6524) * 11.0));\n        vec2 param_4 = _6699 + vec2(9.5, 10.5);\n        vec4 _6707 = fa_gi_fetch(param_4);\n        bool _6710 = _6707.y < 0.5;\n        bool _6719;\n        if (!_6710)\n        {\n            _6719 = _6707.x > _6433.y;\n        }\n        else\n        {\n            _6719 = _6710;\n        }\n        if (_6719)\n        {\n            continue;\n        }\n        vec3 _6731 = _6519 - (_6458 + (_6664 * _6451));\n        float _6734 = length(_6731);\n        vec3 _6740 = _6731 / vec3(max(_6734, 9.9999997473787516355514526367188e-05));\n        float _6750 = max(9.9999997473787516355514526367188e-05, (dot(-_6740, n) + 1.0) * 0.5);\n        float w = _6651 * (_6750 * _6750);\n        vec3 param_5 = _6740;\n        vec2 param_6 = (_6699 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6769 = fa_gi_fetch(param_6);\n        float _6776 = _6734 / max(_6428.z, 9.9999997473787516355514526367188e-05);\n        float _6779 = _6769.x;\n        if (_6776 > _6779)\n        {\n            float _6792 = max(_6769.y - (_6779 * _6779), 0.0);\n            float _6797 = _6776 - _6779;\n            float _6806 = _6792 / max(_6792 + (_6797 * _6797), 9.9999999600419720025001879548654e-13);\n            w *= ((_6806 * _6806) * _6806);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6699 + vec2(0.5, 10.5);\n        vec2 param_8 = _6699 + vec2(1.5, 10.5);\n        vec2 param_9 = _6699 + vec2(2.5, 10.5);\n        vec2 param_10 = _6699 + vec2(3.5, 10.5);\n        vec2 param_11 = _6699 + vec2(4.5, 10.5);\n        vec2 param_12 = _6699 + vec2(5.5, 10.5);\n        vec2 param_13 = _6699 + vec2(6.5, 10.5);\n        vec2 param_14 = _6699 + vec2(7.5, 10.5);\n        vec2 param_15 = _6699 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6529)) + (fa_gi_fetch(param_9).xyz * _6533)) + (fa_gi_fetch(param_10).xyz * _6537)) + (fa_gi_fetch(param_11).xyz * _6544)) + (fa_gi_fetch(param_12).xyz * _6551)) + (fa_gi_fetch(param_13).xyz * _6560)) + (fa_gi_fetch(param_14).xyz * _6567)) + (fa_gi_fetch(param_15).xyz * _6580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6480 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6932;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6932 = _6433.x;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6428.w * _6932);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6956 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6961 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6966 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6966) && (k < 8); k++)\n    {\n        int param = _6961 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6956;\n        vec3 _6991 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6996 = param_3 * left;\n        acc += (_6991 * _6996);\n        left -= _6996;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7025 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7025;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7067 = vec4(fa_world_pos, 1.0);\n        vec2 _7086 = vec2(dot(fa_mesh_fs_params[26], _7067), dot(fa_mesh_fs_params[27], _7067)) / vec2(max(dot(fa_mesh_fs_params[28], _7067), 9.9999997473787516355514526367188e-05));\n        float _7095;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7095 = (_7086.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7095 = 0.5 - (_7086.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7086.x * 0.5) + 0.5, _7095) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4685 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4693 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4696 = int(_4685);\n    int _4699 = int(_4693);\n    float _4709 = _4693 - float(_4699);\n    int _4764 = (_4696 * 9) + _4699;\n    int _4784 = ((_4696 + 1) * 9) + _4699;\n    return mix(mix(_4760[_4764], _4760[_4764 + 1], _4709), mix(_4760[_4784], _4760[_4784 + 1], _4709), _4685 - float(_4696));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7842 = false;\n    float _7843 = 1.0;\n    float _7844 = 1.0;\n    float _7845 = 1.0;\n    float _7846 = 0.0;\n    float _7847 = 0.0;\n    float _7848 = 0.0;\n    float _7849 = 0.0;\n    float _7851 = 1.0;\n    bool _7852 = false;\n    vec3 _7853 = vec3(0.0);\n    float _7854 = 1.0;\n    float _7855 = 1.0;\n    float _7856 = 1.0;\n    float _7857 = 0.0;\n    float _7858 = 0.0;\n    vec3 _7859 = vec3(1.0, 0.0, 0.0);\n    vec3 _7860 = vec3(0.0, 0.0, 1.0);\n    float _7861 = 1.0;\n    float _7862 = 1.0;\n    bool _7863 = false;\n    float _7864 = 0.0;\n    vec3 _7865 = vec3(1.0, 0.0, 0.0);\n    float _7866 = 0.0;\n    float _7867 = 0.0;\n    vec3 _7868 = vec3(1.0);\n    float _7869 = 0.0;\n    float _4844 = clamp(s.specular, 0.0, 1.0);\n    float _4848 = clamp(s.ior, 1.0, 3.0);\n    bool _4853 = (_4844 != 1.0) || (_4848 != 1.5);\n    bool _4862;\n    if (!_4853)\n    {\n        _4862 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4862 = _4853;\n    }\n    if (_4862)\n    {\n        float _4870 = (_4848 - 1.0) / (_4848 + 1.0);\n        f0 = mix(min(vec3(_4870 * _4870) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4844, s.albedo, vec3(metallic));\n        _7843 = mix(_4844, 1.0, metallic);\n        _7842 = true;\n    }\n    float _4897 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4897 > 0.0)\n    {\n        float _4905 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7846 = _4897;\n        _7847 = _4905;\n        float _4912 = _4905 * _4905;\n        _7848 = _4912;\n        _7849 = _4912 * _4912;\n        float _4924 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7851 = _4924;\n        _7844 = 1.0 - (_4897 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4924, 0.0, 1.0), 5.0))));\n        _7842 = true;\n    }\n    vec3 _4943 = max(s.sheen_color, vec3(0.0));\n    float _4952 = max(_4943.x, max(_4943.y, _4943.z));\n    if (_4952 > 0.0)\n    {\n        float _4960 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7852 = true;\n        _7853 = _4943;\n        _7854 = _4960;\n        _7855 = _4960 * _4960;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4960;\n        float _4977 = fa_sheen_albedo(param, param_1);\n        _7857 = _4977;\n        _7856 = 1.0 - min(_4952 * _4977, 1.0);\n        _7842 = true;\n    }\n    _7845 = _7844 * _7856;\n    float _4996 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4996 != 0.0)\n    {\n        vec3 _5011 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5011;\n        if (dot(_5011, _5011) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5023 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5023.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5023.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5023.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5027 = t;\n        vec3 _5028 = normalize(_5027);\n        t = _5028;\n        vec3 _5053 = normalize((_5028 * cos(s.anisotropy_rotation)) + ((cross(n, _5028) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7859 = _5053;\n        _7860 = cross(n, _5053);\n        float _5063 = roughness * roughness;\n        float _5069 = mix(_5063, 1.0, _4996 * _4996);\n        bool _5071 = _4996 > 0.0;\n        _7861 = _5071 ? _5069 : _5063;\n        _7862 = _5071 ? _5063 : _5069;\n        _7858 = _4996;\n        _7842 = true;\n    }\n    float _5088 = clamp(s.hair, 0.0, 1.0);\n    if (_5088 > 0.0)\n    {\n        vec3 _5103 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5103;\n        if (dot(_5103, _5103) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5114 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5114.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5114.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5114.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5118 = t_1;\n        vec3 _5119 = normalize(_5118);\n        t_1 = _5119;\n        vec3 _5128 = cross(n, _5119) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7865 = normalize((t_1 * s.hair_flow.x) + (_5128 * s.hair_flow.y));\n        }\n        else\n        {\n            _7865 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5128 * sin(s.anisotropy_rotation)));\n        }\n        _7863 = true;\n        _7864 = _5088;\n        _7866 = clamp(s.hair_shift, -1.0, 1.0);\n        _7867 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7868 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _7869 = clamp(s.hair_wrap, 0.0, 1.0) * _5088;\n        _7842 = true;\n    }\n    return FaLayers(_7842, _7843, _7844, _7845, _7846, _7847, _7848, _7849, i.world_normal, _7851, _7852, _7853, _7854, _7855, _7856, _7857, _7858, _7859, _7860, _7861, _7862, _7863, _7864, _7865, _7866, _7867, _7868, _7869);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4649 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4652 = _4649.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4652 * _4652, exp2((-9.27999973297119140625) * ndv)) * _4652) + _4649.y)) + _4649.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4092 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4099 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4106 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4112 = dot(bx.xyz, d);\n    float _4116 = dot(by.xyz, d);\n    float _4120 = dot(bz.xyz, d);\n    float _4126;\n    if (_4112 > 9.9999999747524270787835121154785e-07)\n    {\n        _4126 = (1.0 - _4092) / _4112;\n    }\n    else\n    {\n        float _4140;\n        if (_4112 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4140 = ((-1.0) - _4092) / _4112;\n        }\n        else\n        {\n            _4140 = 1000000015047466219876688855040.0;\n        }\n        _4126 = _4140;\n    }\n    float tx = _4126;\n    float _4157;\n    if (_4116 > 9.9999999747524270787835121154785e-07)\n    {\n        _4157 = (1.0 - _4099) / _4116;\n    }\n    else\n    {\n        float _4170;\n        if (_4116 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4170 = ((-1.0) - _4099) / _4116;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0;\n        }\n        _4157 = _4170;\n    }\n    float ty = _4157;\n    float _4186;\n    if (_4120 > 9.9999999747524270787835121154785e-07)\n    {\n        _4186 = (1.0 - _4106) / _4120;\n    }\n    else\n    {\n        float _4199;\n        if (_4120 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4199 = ((-1.0) - _4106) / _4120;\n        }\n        else\n        {\n            _4199 = 1000000015047466219876688855040.0;\n        }\n        _4186 = _4199;\n    }\n    float _4211 = tx;\n    float _4214 = (_4211 > 0.0) ? _4211 : 1000000015047466219876688855040.0;\n    tx = _4214;\n    float _4215 = ty;\n    float _4218 = (_4215 > 0.0) ? _4215 : 1000000015047466219876688855040.0;\n    ty = _4218;\n    float _4228 = min(_4214, min(_4218, (_4186 > 0.0) ? _4186 : 1000000015047466219876688855040.0));\n    if (_4228 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4244 = (fa_world_pos + (d * _4228)) - posw.xyz;\n    vec3 _4249;\n    if (dot(_4244, _4244) > 1.0000000133514319600180897396058e-10)\n    {\n        _4249 = normalize(_4244);\n    }\n    else\n    {\n        _4249 = d;\n    }\n    return _4249;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = res + 2.0;\n    }\n    float _3934;\n    if (lv == 0)\n    {\n        _3934 = 0.0;\n    }\n    else\n    {\n        _3934 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3924, _3934)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3980;\n    if (res > 64.5)\n    {\n        _3980 = 5.0;\n    }\n    else\n    {\n        _3980 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3995 = clamp(rough, 0.0, 1.0) * (_3980 - 1.0);\n    int _4002 = int(min(floor(_3995), _3980 - 2.0));\n    float _4007 = _3995 - float(_4002);\n    vec3 param = d;\n    vec2 _4011 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4002;\n    vec2 param_4 = _4011;\n    vec3 _4021 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4007 < 0.00200000009499490261077880859375)\n    {\n        return _4021;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4002 + 1;\n    vec2 param_8 = _4011;\n    return mix(_4021, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4007));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4267 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4271 = _4267 > 0.0005000000237487256526947021484375;\n    bool _4278;\n    if (_4271)\n    {\n        _4278 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float _4284 = rough * rough;\n        float _4315 = 0.60000002384185791015625 * _4284;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4284)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4315, 0.0500000007450580596923828125 + _4315, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4284 * 0.60000002384185791015625)) * _4267;\n    }\n    vec4 _4379;\n    vec4 _4400;\n    vec4 _4414;\n    vec4 _4428;\n    vec4 _4442;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4267;\n        bool _4369;\n        if (_4271)\n        {\n            _4369 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4369 = _4271;\n        }\n        bool run = _4369;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4379 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4379 = fa_mesh_fs_params[47];\n            }\n            origin = _4379.xy;\n            res = _4379.z;\n            wgt = _4379.w;\n            run = _4379.w > 0.0;\n            if (t == 1)\n            {\n                _4400 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4400 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4414 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4414 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4428 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4428 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4442 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4442 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4400;\n                vec4 param_2 = _4414;\n                vec4 param_3 = _4428;\n                vec4 param_4 = _4442;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5207 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5207, _5207) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5207), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5235;\n            if (L.aniso >= 0.0)\n            {\n                _5235 = L.b;\n            }\n            else\n            {\n                _5235 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5235, v), _5235), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5266 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5266.x) + (vec3(L.f90) * _5266.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5336 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5336.x) + _5336.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5387 = clamp(s.metallic, 0.0, 1.0);\n    float _5391 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5402 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5402;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5387;\n    float param_5 = _5391;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5387));\n    FaLayers _5419 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5419;\n    vec3 param_8 = _5402;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5391;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5696;\n    if (fa_lm.z > 0.5)\n    {\n        _5696 = 0.0;\n    }\n    else\n    {\n        _5696 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5707 = _5696 < 1.0;\n    bool _5713;\n    if (_5707)\n    {\n        int param = li;\n        _5713 = fa_light_baked(param);\n    }\n    else\n    {\n        _5713 = _5707;\n    }\n    return _5713 ? _5696 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _688 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _701 = (c - (ru * hx)) - p;\n        vec3 _707 = ru * (2.0 * hx);\n        float _713 = max(dot(_707, _707), 9.9999999392252902907785028219223e-09);\n        float _717 = dot(_701, _707);\n        float t = clamp((-_717) / _713, 0.0, 1.0);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06 * _713))\n            {\n                t = clamp(((dot(r, _701) * _732) - _717) / _738, 0.0, 1.0);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    vec3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0)\n        {\n            q = p + (r * _788);\n        }\n    }\n    vec3 _801 = q - c;\n    vec2 xy = vec2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10)\n    {\n        _623 = atan(_612, _608) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _623 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_623 - floor(_623)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _459 = abs(d);\n    float _461 = _459.x;\n    float _463 = _459.y;\n    bool _464 = _461 >= _463;\n    bool _472;\n    if (_464)\n    {\n        _472 = _461 >= _459.z;\n    }\n    else\n    {\n        _472 = _464;\n    }\n    int _473;\n    if (_472)\n    {\n        _473 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _487;\n        if (_463 >= _459.z)\n        {\n            _487 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _487 = (d.z > 0.0) ? 4 : 5;\n        }\n        _473 = _487;\n    }\n    return _473;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _854 = fa_light_base(param);\n    bool _858 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _854;\n    vec4 _862 = fa_light_texel(param_1);\n    int param_2 = _854 + 1;\n    vec4 _867 = fa_light_texel(param_2);\n    float _870 = _867.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _882 = _858 && (_870 > 2.5);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5;\n    vec3 l;\n    if (_884)\n    {\n        l = normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            vec4 _898 = fa_light_texel(param_3);\n            if (_898.z > 0.5)\n            {\n                int param_4 = _854 + 4;\n                vec4 _908 = fa_light_texel(param_4);\n                int param_5 = _854 + 5;\n                vec4 _913 = fa_light_texel(param_5);\n                vec2 param_6 = _898.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _943 = _862.xyz;\n        vec3 _945 = _943 - world_pos;\n        vec3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = max(_948 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _854 + 4;\n            vec4 _972 = fa_light_texel(param_9);\n            int param_10 = _854 + 5;\n            vec4 _977 = fa_light_texel(param_10);\n            int param_11 = _854 + 6;\n            vec4 _982 = fa_light_texel(param_11);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            vec3 _990 = normalize(fa_light_texel(param_12).xyz);\n            bool _992 = _983 > 1.5;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            vec3 r = vec3(0.0);\n            vec3 _1009 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-normalize(_1009), normalize(n));\n            }\n            vec3 param_13 = _943;\n            vec3 param_14 = _990;\n            vec3 param_15 = _972.xyz;\n            vec3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / vec3(max(_1057, 9.9999997473787516355514526367188e-05));\n        float _1071 = reach / max(_862.w, 0.001000000047497451305389404296875);\n        float _1077 = clamp(1.0 - (_1071 * _1071), 0.0, 1.0);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5;\n        if ((_870 > 1.5) && _1090)\n        {\n            int param_22 = _854 + 2;\n            vec4 _1098 = fa_light_texel(param_22);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            vec4 _1113 = fa_light_texel(param_23);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5)\n            {\n                cos_inner = mix(_1108, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5))\n        {\n            int param_24 = _854 + 6;\n            vec4 _1138 = fa_light_texel(param_24);\n            if (_1138.z > 0.5)\n            {\n                vec3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                vec3 _1160 = fa_light_texel(param_25).xyz;\n                vec3 _1164 = fa_light_texel(param_26).xyz;\n                vec3 _1173 = vec3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                vec3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1204 = vec2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / vec2(max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05));\n                int _1208 = _1177 / 3;\n                vec2 param_31 = _1138.xy + (vec2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1204.x), 0.5 - (0.5 * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _854 + 7;\n            vec4 _1238 = fa_light_texel(param_33);\n            if (_1238.z > 0.5)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                vec2 param_37 = _1238.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                vec4 _1285 = fa_light_texel(param_42);\n                int param_43 = _854 + 7;\n                vec4 _1290 = fa_light_texel(param_43);\n                bool _1293 = _1285.z > 0.5;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    vec4 _1307 = fa_light_texel(param_44);\n                    vec3 _1311 = normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    vec4 _1316 = fa_light_texel(param_45);\n                    int param_46 = _854 + 5;\n                    vec4 _1321 = fa_light_texel(param_46);\n                    if (_1293)\n                    {\n                        vec3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5 / max(dot(_1329, _1311) * (sqrt(max(1.0 - (_1336 * _1336), 0.0)) / max(_1336, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1285.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1329, _1316.xyz) * _1352), 0.5 - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1290.z > 0.5)\n                    {\n                        vec2 param_49 = _1290.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1311;\n                        vec3 param_52 = _1316.xyz;\n                        vec3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7830 = _867.xyz * atten;\n    if (_858)\n    {\n        _7830 *= fa_light_tint;\n    }\n    int _1420;\n    if (_884)\n    {\n        _1420 = 0;\n    }\n    else\n    {\n        _1420 = ((_870 > 1.5) && (_870 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7830, atten, 1.0, dist, _1420);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3394 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3397 = _3394.w > 0.5;\n    bool _3407;\n    if (_3397)\n    {\n        _3407 = abs(d - _3394.x) <= tol;\n    }\n    else\n    {\n        _3407 = _3397;\n    }\n    if (_3407)\n    {\n        best = min(best, mod(floor(_3394.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2209 = fa_shadow_depth(param, param_1);\n    float _2213;\n    if (conv.x < 0.5)\n    {\n        _2213 = _2209;\n    }\n    else\n    {\n        _2213 = (conv.y * conv.z) / (conv.z - (_2209 * (conv.z - conv.y)));\n    }\n    return _2213;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2259 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2265 = vec2(cos(_2259), sin(_2259));\n    vec2 dir = _2265;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2274;\n        if (k < 0.0)\n        {\n            _2274 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2274 = k;\n        }\n        float _2293 = clamp((_2274 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2312 = sqrt((float(i) + 0.5) * 0.0625) * _2293;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2312));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2326 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2326 < (zr - (_2312 * plane)))\n            {\n                sum += _2326;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2354 = sum / cnt;\n        float _2364;\n        if (k < 0.0)\n        {\n            _2364 = (-k) / max(_2354, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2364 = k;\n        }\n        radius = clamp(((max(zr - _2354, 0.0) * unit) * _2364) / texel_m, 1.5, 16.0);\n        dir = _2265;\n    }\n    float lit = 0.0;\n    int _2390 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2390; i_1++)\n    {\n        float _2409 = sqrt((float(i_1) + 0.5) / float(_2390)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2409));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2409 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2390);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2614 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2634 = fa_light_texel(param);\n    float _2635 = _2634.x;\n    if (_2635 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2644 = int(_2635 + 0.5);\n    int param_1 = _2644;\n    vec4 _2648 = fa_light_texel(param_1);\n    int param_2 = _2644 + 1;\n    vec4 _2653 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2656 = _2648.y;\n    if (_2656 > 0.0)\n    {\n        float _2673 = 1.0 - smoothstep(0.75 * _2656, _2656, length(world - fa_shadows[27].xyz));\n        fade = _2673;\n        if (_2673 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2648.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2697 = (_2644 + 2) + (face * 6);\n    int param_4 = _2697;\n    int param_5 = _2697 + 1;\n    int param_6 = _2697 + 3;\n    vec4 _2711 = fa_light_texel(param_6);\n    int param_7 = _2697 + 4;\n    vec4 _2716 = fa_light_texel(param_7);\n    int param_8 = _2697 + 5;\n    vec4 _2721 = fa_light_texel(param_8);\n    float _2733 = _2721.x * max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2738 = clamp(dot(n, l), 0.0, 1.0);\n    float _2761 = clamp(dot(n, _2711.xyz), -1.0, 1.0);\n    float _2780 = min(sqrt(1.0 - (_2761 * _2761)) / max(abs(dot(n, world - lpos)) / max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2783 = _2653.y;\n    float _2785;\n    if (_2783 > 0.0)\n    {\n        _2785 = _2783;\n    }\n    else\n    {\n        _2785 = 1.5 * _2733;\n    }\n    vec4 _2805 = vec4(world + (n * (_2785 * sqrt(1.0 - (_2738 * _2738)))), 1.0);\n    float _2809 = dot(_2711, _2805);\n    float _2812 = _2721.y;\n    if (_2809 < _2812)\n    {\n        return 1.0;\n    }\n    vec2 _2827 = vec2(dot(fa_light_texel(param_4), _2805), dot(fa_light_texel(param_5), _2805)) / vec2(_2809);\n    float _2829 = _2827.x;\n    bool _2832 = _2829 < _2716.x;\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2829 > _2716.z;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2827.y < _2716.y;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2859;\n    if (!_2850)\n    {\n        _2859 = _2827.y > _2716.w;\n    }\n    else\n    {\n        _2859 = _2850;\n    }\n    if (_2859)\n    {\n        return 1.0;\n    }\n    float _2865 = _2653.x;\n    float _2867;\n    if (_2865 > 0.0)\n    {\n        _2867 = _2865;\n    }\n    else\n    {\n        _2867 = 1.5 * _2733;\n    }\n    vec2 param_9 = _2827;\n    vec4 param_10 = _2716;\n    float param_11 = _2809 - (_2867 * (1.0 + (0.5 * _2780)));\n    float param_12 = _2733;\n    float param_13 = 1.0;\n    float param_14 = _2721.z * 0.25;\n    float param_15 = (_2733 * min(_2780, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2812, _2721.z);\n    int param_17 = int(_2648.z + 0.5);\n    float param_18 = _2648.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3427 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3433;\n    if (_3427)\n    {\n        _3433 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3433 = _3427;\n    }\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    if (_3439)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3451 = fa_light_texel(param);\n        float _3452 = _3451.z;\n        if (_3452 > 0.5)\n        {\n            traced = true;\n            float _3465 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3471 = ((0.00200000009499490261077880859375 * _3465) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3477 = vec4(world, 1.0);\n            float _3482 = dot(fa_mesh_fs_params[28], _3477);\n            if (_3482 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3499 = vec2(dot(fa_mesh_fs_params[26], _3477), dot(fa_mesh_fs_params[27], _3477)) / vec2(_3482);\n                float _3504 = (_3499.x * 0.5) + 0.5;\n                float _3508;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3508 = (_3499.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3508 = 0.5 - (_3499.y * 0.5);\n                }\n                bool _3524 = _3504 >= 0.0;\n                bool _3530;\n                if (_3524)\n                {\n                    _3530 = _3504 < 1.0;\n                }\n                else\n                {\n                    _3530 = _3524;\n                }\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3508 >= 0.0;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3508 < 1.0;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                if (_3542)\n                {\n                    ivec2 _3549 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3560 = clamp(ivec2(vec2(_3504, _3508) * fa_mesh_fs_params[24].zw), ivec2(0), _3549 - ivec2(1));\n                    float _3564;\n                    if (_3452 < 1.5)\n                    {\n                        _3564 = 1.0;\n                    }\n                    else\n                    {\n                        _3564 = (_3452 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3579 = texelFetch(fa_screen_tex_fa_shadow_smp, _3560, 0);\n                    bool _3582 = _3579.w > 0.5;\n                    bool _3592;\n                    if (_3582)\n                    {\n                        _3592 = abs(_3465 - _3579.x) <= _3471;\n                    }\n                    else\n                    {\n                        _3592 = _3582;\n                    }\n                    if (_3592)\n                    {\n                        best = mod(floor(_3579.z / _3564), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3560 + ivec2(-1);\n                        ivec2 param_2 = _3549;\n                        float param_3 = _3465;\n                        float param_4 = _3471;\n                        float param_5 = _3564;\n                        float param_6 = best;\n                        float _3618 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3618;\n                        ivec2 param_7 = _3560 + ivec2(0, -1);\n                        ivec2 param_8 = _3549;\n                        float param_9 = _3465;\n                        float param_10 = _3471;\n                        float param_11 = _3564;\n                        float param_12 = _3618;\n                        float _3633 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3633;\n                        ivec2 param_13 = _3560 + ivec2(1, -1);\n                        ivec2 param_14 = _3549;\n                        float param_15 = _3465;\n                        float param_16 = _3471;\n                        float param_17 = _3564;\n                        float param_18 = _3633;\n                        float _3648 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3648;\n                        ivec2 param_19 = _3560 + ivec2(-1, 0);\n                        ivec2 param_20 = _3549;\n                        float param_21 = _3465;\n                        float param_22 = _3471;\n                        float param_23 = _3564;\n                        float param_24 = _3648;\n                        float _3663 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3663;\n                        ivec2 param_25 = _3560 + ivec2(1, 0);\n                        ivec2 param_26 = _3549;\n                        float param_27 = _3465;\n                        float param_28 = _3471;\n                        float param_29 = _3564;\n                        float param_30 = _3663;\n                        float _3678 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3678;\n                        ivec2 param_31 = _3560 + ivec2(-1, 1);\n                        ivec2 param_32 = _3549;\n                        float param_33 = _3465;\n                        float param_34 = _3471;\n                        float param_35 = _3564;\n                        float param_36 = _3678;\n                        float _3693 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3693;\n                        ivec2 param_37 = _3560 + ivec2(0, 1);\n                        ivec2 param_38 = _3549;\n                        float param_39 = _3465;\n                        float param_40 = _3471;\n                        float param_41 = _3564;\n                        float param_42 = _3693;\n                        float _3708 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3708;\n                        ivec2 param_43 = _3560 + ivec2(1);\n                        ivec2 param_44 = _3549;\n                        float param_45 = _3465;\n                        float param_46 = _3471;\n                        float param_47 = _3564;\n                        float param_48 = _3708;\n                        float _3723 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3723;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3726 = !traced;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2152;\n    if (i == 0)\n    {\n        _2152 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2168;\n        if (i == 1)\n        {\n            _2168 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2176;\n            if (i == 2)\n            {\n                _2176 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2176 = fa_shadows[24].w;\n            }\n            _2168 = _2176;\n        }\n        _2152 = _2168;\n    }\n    return _2152;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2455 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2460 = clamp(dot(n, l), 0.0, 1.0);\n    float _2466 = sqrt(1.0 - (_2460 * _2460));\n    float _2474 = min(_2466 / max(_2460, 0.20000000298023223876953125), 4.0);\n    float _2479;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2479 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2504 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2479 * _2466)), 1.0);\n    float _2511 = _2504.x;\n    bool _2514 = _2511 < fa_shadows[ci * 1 + 16].x;\n    bool _2523;\n    if (!_2514)\n    {\n        _2523 = _2511 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2523 = _2514;\n    }\n    bool _2532;\n    if (!_2523)\n    {\n        _2532 = _2504.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2532 = _2523;\n    }\n    bool _2541;\n    if (!_2532)\n    {\n        _2541 = _2504.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2541 = _2532;\n    }\n    bool _2548;\n    if (!_2541)\n    {\n        _2548 = _2504.z > 1.0;\n    }\n    else\n    {\n        _2548 = _2541;\n    }\n    if (_2548)\n    {\n        return -1.0;\n    }\n    float _2556;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2556 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2556 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2504.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2504.z - ((_2556 * (1.0 + (0.5 * _2474))) / _2455);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2455;\n    float param_5 = _2455 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2474, 3.0)) * 0.5) / _2455;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2934 = int(fa_shadows[25].x + 0.5);\n    if (_2934 < 1)\n    {\n        return 1.0;\n    }\n    float _2949 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2934 - 1;\n    if (_2949 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2961 = _2934 > 1;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2949 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 1;\n    }\n    bool _2972 = _2934 > 2;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2949 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 2;\n    }\n    bool _2983 = _2934 > 3;\n    bool _2990;\n    if (_2983)\n    {\n        _2990 = _2949 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3001 = min(_2934, 4);\n    float _3042;\n    for (int c = ci; c < _3001; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3021 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3021;\n            break;\n        }\n        if (_3021 < 0.0)\n        {\n            continue;\n        }\n        s = _3021;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3042 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3042 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3061 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3042, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2949 - (fa_shadow_split_at(param_7) - _3061)) / _3061, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3093;\n        if ((ci + 1) < _2934)\n        {\n            _3093 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3093 = 1.0;\n        }\n        s = mix(s, _3093, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3201 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    if (_3207)\n    {\n        float _3221 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3229 = vec4(fa_world_pos, 1.0);\n        float _3235 = dot(fa_mesh_fs_params[28], _3229);\n        if (_3235 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3254 = vec2(dot(fa_mesh_fs_params[26], _3229), dot(fa_mesh_fs_params[27], _3229)) / vec2(_3235);\n            float _3259 = (_3254.x * 0.5) + 0.5;\n            float _3263;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3263 = (_3254.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3263 = 0.5 - (_3254.y * 0.5);\n            }\n            bool _3279 = _3259 >= 0.0;\n            bool _3285;\n            if (_3279)\n            {\n                _3285 = _3259 < 1.0;\n            }\n            else\n            {\n                _3285 = _3279;\n            }\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3263 >= 0.0;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3263 < 1.0;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            if (_3297)\n            {\n                vec4 _3322 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3259, _3263) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3325 = _3322.w > 0.5;\n                bool _3341;\n                if (_3325)\n                {\n                    _3341 = abs(_3221 - _3322.x) <= (((0.00200000009499490261077880859375 * _3221) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3341 = _3325;\n                }\n                if (_3341)\n                {\n                    rt_hit = true;\n                    rt_vis = _3322.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3348 = !rt_hit;\n    bool _3355;\n    if (!_3348)\n    {\n        _3355 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3355 = _3348;\n    }\n    if (_3355)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3371;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3371 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3371 = rt_vis;\n        }\n        return _3371;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5440 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5447;\n    if (!_5440)\n    {\n        _5447 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5447 = _5440;\n    }\n    if (_5447)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5460 = fa_light_texel(param);\n    float _5461 = _5460.y;\n    float len = _5461;\n    if (_5461 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5473 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5482 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5473);\n    if (_5482 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5488 = len;\n    float _5491 = min(_5488, 0.89999997615814208984375 * dist);\n    len = _5491;\n    float _5496 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5473);\n    float _5501 = _5496 + (0.5 * _5491);\n    vec3 _5507 = world + (gn * _5496);\n    float _5509 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5570;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5524 = (float(k) + _5509) * 0.083333335816860198974609375;\n        vec3 _5532 = _5507 + (l * (_5524 * len));\n        vec4 _5538 = vec4(_5532, 1.0);\n        float _5543 = dot(fa_mesh_fs_params[28], _5538);\n        if (_5543 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5561 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(_5543);\n        float _5565 = _5561.x * 0.5;\n        float _5566 = _5565 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5570 = (_5561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5570 = 0.5 - (_5561.y * 0.5);\n        }\n        bool _5586 = _5566 < 0.0;\n        bool _5593;\n        if (!_5586)\n        {\n            _5593 = _5566 >= 1.0;\n        }\n        else\n        {\n            _5593 = _5586;\n        }\n        bool _5600;\n        if (!_5593)\n        {\n            _5600 = _5570 < 0.0;\n        }\n        else\n        {\n            _5600 = _5593;\n        }\n        bool _5607;\n        if (!_5600)\n        {\n            _5607 = _5570 >= 1.0;\n        }\n        else\n        {\n            _5607 = _5600;\n        }\n        if (_5607)\n        {\n            break;\n        }\n        vec4 _5631 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5566, _5570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5631.w < 0.5)\n        {\n            continue;\n        }\n        float _5649 = (dot(fa_mesh_fs_params[29].xyz, _5532) + fa_mesh_fs_params[29].w) - _5631.x;\n        if ((_5649 > _5496) && (_5649 < _5501))\n        {\n            occ = max(occ, (1.0 - (_5524 * _5524)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5566, 0.5 - _5565), min(_5570, 1.0 - _5570))));\n        }\n    }\n    return 1.0 - (occ * _5482);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5781 = fa_baked_keep(param);\n    if (_5781 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5807 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7998 = _5807.color;\n    float _7999 = _5807.attenuation;\n    float _8000 = _5807.shadow;\n    bool _5810 = _5807.type == 0;\n    if (_5810 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5807.direction;\n        float _5821 = fa_shadow_factor(param_5, param_6);\n        _8000 = _5821;\n        _7998 *= _5821;\n    }\n    else\n    {\n        bool _5832 = _5807.type != 0;\n        bool _5838;\n        if (_5832)\n        {\n            _5838 = _7999 > 0.0;\n        }\n        else\n        {\n            _5838 = _5832;\n        }\n        if (_5838)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5807.direction;\n            float _5857 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8000 = _5857;\n            _7998 *= _5857;\n        }\n    }\n    bool _5867 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5873;\n    if (_5867)\n    {\n        _5873 = _7999 > 0.0;\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    if (_5873)\n    {\n        float _5880;\n        if (_5810)\n        {\n            _5880 = 1000000000.0;\n        }\n        else\n        {\n            _5880 = _5807._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5807.direction;\n        float param_18 = _5880;\n        float _5898 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8000 *= _5898;\n        _7998 *= _5898;\n    }\n    float _5911 = _7999;\n    float _5912 = _5911 * _5781;\n    _7999 = _5912;\n    vec3 _5916 = _7998;\n    vec3 _5917 = _5916 * _5781;\n    _7998 = _5917;\n    return LightSample(_5807.direction, _5917, _5912, _8000, _5807._distance, _5807.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3121 = int(fa_shadows[25].x + 0.5);\n    float _3131 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3136 = _3121 > 0;\n    bool _3145;\n    if (_3136)\n    {\n        int param = _3121 - 1;\n        _3145 = _3131 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3145 = _3136;\n    }\n    if (_3145)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3151 = _3121 > 1;\n        bool _3158;\n        if (_3151)\n        {\n            _3158 = _3131 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3158 = _3151;\n        }\n        if (_3158)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3164 = _3121 > 2;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3131 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3177 = _3121 > 3;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3131 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5999 = ivec2(frag) & ivec2(3);\n    int _6002 = _5999.x;\n    int _6005 = _5999.y;\n    int _6006 = _6005 & 1;\n    int _6019 = _6005 >> 1;\n    return (float((4 * ((2 * ((_6002 & 1) ^ _6006)) + _6006)) + ((2 * ((_6002 >> 1) ^ _6019)) + _6019)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6042 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6042)\n    {\n        vec3 param = c;\n        vec3 _6047 = fa_linear_to_srgb(param);\n        c = _6047;\n    }\n    float _6052 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6057;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _6057 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6057 = 0.5;\n    }\n    c = floor((c * _6052) + vec3(_6057)) / vec3(_6052);\n    if (_6042)\n    {\n        vec3 param_2 = c;\n        vec3 _6083 = fa_srgb_to_linear(param_2);\n        c = _6083;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7612 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7612 = -_7612;\n    }\n    vec2 param = fa_uv;\n    vec2 _7200 = fa_retro_uv(param);\n    vec3 _7210 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface _7218 = fa_standard_surface(param_2);\n    vec3 _7651 = _7218.albedo;\n    float _7652 = _7218.alpha;\n    vec3 _7653 = _7218.normal;\n    float _7654 = _7218.metallic;\n    float _7655 = _7218.roughness;\n    float _7656 = _7218.occlusion;\n    vec3 _7657 = _7218.emission;\n    float _7658 = _7218.clearcoat;\n    float _7659 = _7218.clearcoat_roughness;\n    vec3 _7660 = _7218.sheen_color;\n    float _7661 = _7218.sheen_roughness;\n    float _7662 = _7218.anisotropy;\n    float _7663 = _7218.anisotropy_rotation;\n    float _7664 = _7218.specular;\n    float _7665 = _7218.ior;\n    vec3 _7666 = _7218.specular_color;\n    float _7667 = _7218.transmission;\n    float _7668 = _7218.thickness;\n    vec3 _7669 = _7218.attenuation_color;\n    float _7670 = _7218.attenuation_distance;\n    float _7671 = _7218.hair;\n    float _7672 = _7218.hair_shift;\n    float _7673 = _7218.hair_secondary_shift;\n    vec3 _7674 = _7218.hair_secondary_color;\n    float _7675 = _7218.hair_wrap;\n    vec2 _7676 = _7218.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface param_4 = _7218;\n    surface(param_3, param_4);\n    _7651 = param_4.albedo;\n    _7652 = param_4.alpha;\n    _7653 = param_4.normal;\n    _7654 = param_4.metallic;\n    _7655 = param_4.roughness;\n    _7656 = param_4.occlusion;\n    _7657 = param_4.emission;\n    _7658 = param_4.clearcoat;\n    _7659 = param_4.clearcoat_roughness;\n    _7660 = param_4.sheen_color;\n    _7661 = param_4.sheen_roughness;\n    _7662 = param_4.anisotropy;\n    _7663 = param_4.anisotropy_rotation;\n    _7664 = param_4.specular;\n    _7665 = param_4.ior;\n    _7666 = param_4.specular_color;\n    _7667 = param_4.transmission;\n    _7668 = param_4.thickness;\n    _7669 = param_4.attenuation_color;\n    _7670 = param_4.attenuation_distance;\n    _7671 = param_4.hair;\n    _7672 = param_4.hair_shift;\n    _7673 = param_4.hair_secondary_shift;\n    _7674 = param_4.hair_secondary_color;\n    _7675 = param_4.hair_wrap;\n    _7676 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _7612;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7651 = param_7;\n    _7653 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7651;\n    }\n    else\n    {\n        vec3 _7257 = _7653;\n        vec3 _7258 = normalize(_7257);\n        _7653 = _7258;\n        vec3 param_9 = _7258;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n        Surface param_11 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _7277 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7277; ln++)\n        {\n            int param_13 = ln;\n            int _7290 = fa_cl_light(param_13);\n            int param_14 = _7290;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _7290;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _7612;\n            LightSample _7306 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n            Surface param_19 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n            LightSample param_20 = _7306;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _7321 = result;\n    vec3 _7322 = _7321 + _7657;\n    result = _7322;\n    vec3 param_21 = _7322;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _7331 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7338;\n    if (!_7331)\n    {\n        _7338 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7338 = _7331;\n    }\n    if (_7338)\n    {\n        vec3 _7347 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7353 = dot(_7347, fa_mesh_fs_params[9].xyz);\n        bool _7357 = fa_mesh_fs_params[9].w > 0.5;\n        float _7358;\n        if (_7357)\n        {\n            _7358 = _7353;\n        }\n        else\n        {\n            _7358 = length(_7347);\n        }\n        float _7370 = _7358 - fa_mesh_fs_params[8].x;\n        if (_7370 > 0.0)\n        {\n            float _7379 = fa_mesh_fs_params[7].w * _7370;\n            float tau = _7379 * _7379;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7395;\n                if (_7357)\n                {\n                    _7395 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7353);\n                }\n                else\n                {\n                    _7395 = fa_mesh_fs_params[0].y;\n                }\n                float _7416 = mix(_7395, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7358, 0.0, 1.0));\n                float _7420 = fa_world_pos.y - _7416;\n                float _7425 = _7416 - fa_mesh_fs_params[8].z;\n                float _7430 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7433 = _7425 <= 0.0;\n                bool _7434 = !_7433;\n                bool _7440;\n                if (_7434)\n                {\n                    _7440 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7440 = _7433;\n                }\n                float _7441;\n                if (_7440)\n                {\n                    _7441 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7441 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0));\n                }\n                bool _7468;\n                if (_7434)\n                {\n                    _7468 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7468 = _7433;\n                }\n                float _7469;\n                if (_7468)\n                {\n                    _7469 = fa_mesh_fs_params[8].y * _7425;\n                }\n                else\n                {\n                    _7469 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7494 = _7430 <= 0.0;\n                bool _7501;\n                if (!_7494)\n                {\n                    _7501 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7501 = _7494;\n                }\n                float _7502;\n                if (_7501)\n                {\n                    _7502 = fa_mesh_fs_params[8].y * _7430;\n                }\n                else\n                {\n                    _7502 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7430, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7529;\n                if (abs(_7420) < 0.001000000047497451305389404296875)\n                {\n                    _7529 = _7441;\n                }\n                else\n                {\n                    _7529 = (_7502 - _7469) / _7420;\n                }\n                tau += (_7370 * max(_7529, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7358 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _7599 = fa_retro_depth(param_23);\n        result = _7599;\n    }\n    fa_frag_color = vec4(result, _7652);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_48",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2162",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _284 = int(fa_skin[0].y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    vec4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexID >= _303)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        vec4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexID) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _437 = tangent;\n    vec3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _81 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _601 = _471.world_pos;\n    fa_world_pos = _601;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_601, 1.0);\n    vec4 _500 = fa_retro_snap(param_6);\n    vec2 param_7 = _471.uv;\n    vec4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4760[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5983;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5983 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5983 = uv;\n    }\n    return _5983;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1438 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1453;\n    if (!_1445)\n    {\n        _1453 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1453 = _1445;\n    }\n    bool _1460;\n    if (!_1453)\n    {\n        _1460 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1460 = _1453;\n    }\n    bool _1467;\n    if (!_1460)\n    {\n        _1467 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1467 = _1460;\n    }\n    if (_1467)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1477 = vec4(world_pos, 1.0);\n    float _1483 = dot(fa_mesh_fs_params[16], _1477);\n    if (!(_1483 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1505 = vec2(dot(fa_mesh_fs_params[14], _1477), dot(fa_mesh_fs_params[15], _1477)) / vec2(_1483);\n    int _1509 = int(fa_mesh_fs_params[18].x);\n    int _1513 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1513) + clamp(int(floor(((_1505.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1513 - 1)) * _1509)) + clamp(int(floor(((_1505.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1509 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1589 = fa_cluster_texel(param);\n    return ivec2(int(_1589.x), int(_1589.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5726 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5729 = fwidth(_5726);\n    bool _5732 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5739;\n    if (!_5732)\n    {\n        _5739 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5739 = _5732;\n    }\n    if (_5739)\n    {\n        fa_rt_slope = min(1.5 * _5729, 0.100000001490116119384765625 * _5726);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5755 = fa_cluster_lookup(param);\n    fa_cl_slot = _5755.x;\n    fa_cl_local = _5755.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5967 = fa_linear_to_srgb(param);\n        c = _5967;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5975 = fa_srgb_to_linear(param_1);\n            c = _5975;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    vec3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    vec3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    vec3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6115 = fa_tex_fix(param_2, param_3);\n    vec4 _8256 = base_t;\n    _8256.x = _6115.x;\n    _8256.y = _6115.y;\n    _8256.z = _6115.z;\n    base_t = _8256;\n    vec4 _6129 = (_8256 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8018 = i.world_normal;\n    vec2 _8041 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6165 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6165 * 2.0) - vec3(1.0);\n        bool _6172 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6179;\n        if (_6172)\n        {\n            _6179 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6179 = _6172;\n        }\n        if (_6179)\n        {\n            _8041 = m.xy;\n        }\n        else\n        {\n            vec3 _6188 = m;\n            vec2 _6190 = _6188.xy * fa_mesh_fs_params[6].x;\n            vec3 _8264 = _6188;\n            _8264.x = _6190.x;\n            _8264.y = _6190.y;\n            m = _8264;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8264;\n            _8018 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6220 = fa_tex_fix(param_12, param_13);\n    vec4 _8267 = mrt;\n    _8267.x = _6220.x;\n    _8267.y = _6220.y;\n    _8267.z = _6220.z;\n    mrt = _8267;\n    vec4 _6250 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6250.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6261 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6293 = fa_tex_fix(param_20, param_21);\n    float _8023 = fa_mesh_fs_params[20].x;\n    float _8024 = fa_mesh_fs_params[20].y;\n    float _8027 = fa_mesh_fs_params[20].z;\n    float _8026 = fa_mesh_fs_params[21].w;\n    float _8029 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8023 *= _6261.y;\n            _8024 *= _6261.z;\n            _8026 *= _6250.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8027 *= mrt.x;\n            _8029 *= mrt.w;\n        }\n    }\n    return Surface(_6129.xyz, _6129.w, _8018, clamp(fa_mesh_fs_params[5].x * _6220.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6220.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6261.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6293), _8023, _8024, fa_mesh_fs_params[21].xyz, _8026, _8027, fa_mesh_fs_params[20].w, _8029, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8041);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1669 = rect.zw - rect.xy;\n    vec2 _1673 = _1669 * atlas;\n    vec2 _1677 = ddx * _1673;\n    vec2 _1681 = ddy * _1673;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1669), clamp(0.5 * log2(max(max(dot(_1677, _1677), dot(_1681, _1681)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1714 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    if (_1721)\n    {\n        return;\n    }\n    vec3 _1727 = dFdx(world_pos);\n    vec3 _1730 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1734 = fa_cluster_texel(param);\n    int _1738 = int(_1734.w);\n    if (_1738 < 1)\n    {\n        return;\n    }\n    int _1748 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1748;\n    vec4 _1752 = fa_light_texel(param_1);\n    vec2 _1755 = _1752.yz;\n    int _1759 = int(_1752.w);\n    int param_2 = _1748 + 1;\n    vec4 _1764 = fa_light_texel(param_2);\n    float _1765 = _1764.x;\n    int _1771 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1775 = int(_1734.z);\n    vec3 _2040;\n    for (int k = 0; k < _1738; k++)\n    {\n        int _1788 = _1775 + k;\n        int param_3 = _1759 + (_1788 >> 2);\n        int _1805 = (_1748 + 2) + (int(fa_light_texel(param_3)[_1788 & 3]) * 7);\n        int param_4 = _1805 + 6;\n        vec4 _1810 = fa_light_texel(param_4);\n        if (((int(_1810.w + 0.5) >> _1771) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1805;\n        vec4 _1825 = fa_light_texel(param_5);\n        int param_6 = _1805 + 1;\n        vec4 _1830 = fa_light_texel(param_6);\n        int param_7 = _1805 + 2;\n        vec4 _1835 = fa_light_texel(param_7);\n        vec3 _1838 = _1825.xyz;\n        float _1843 = dot(_1838, world_pos) + _1825.w;\n        vec3 _1845 = _1830.xyz;\n        float _1850 = dot(_1845, world_pos) + _1830.w;\n        vec3 _1852 = _1835.xyz;\n        float _1857 = dot(_1852, world_pos) + _1835.w;\n        bool _1862 = abs(_1843) > 0.5;\n        bool _1870;\n        if (!_1862)\n        {\n            _1870 = abs(_1850) > 0.5;\n        }\n        else\n        {\n            _1870 = _1862;\n        }\n        bool _1878;\n        if (!_1870)\n        {\n            _1878 = abs(_1857) > 0.5;\n        }\n        else\n        {\n            _1878 = _1870;\n        }\n        if (_1878)\n        {\n            continue;\n        }\n        float _1893 = clamp(dot(geo_normal, normalize(_1852)) * _1810.z, 0.0, 1.0);\n        if (_1893 <= 0.0)\n        {\n            continue;\n        }\n        float _1913 = (clamp((0.5 - abs(_1857)) * 10.0, 0.0, 1.0) * _1893) * _1810.x;\n        vec2 _1921 = vec2(_1843 + 0.5, 0.5 - _1850);\n        vec2 _1931 = vec2(dot(_1838, _1727), dot(_1845, _1727));\n        vec2 _1941 = vec2(dot(_1838, _1730), dot(_1845, _1730));\n        int param_8 = _1805 + 5;\n        vec4 _1946 = fa_light_texel(param_8);\n        int param_9 = _1805 + 3;\n        vec4 _1951 = fa_light_texel(param_9);\n        int param_10 = _1805 + 4;\n        vec4 _1956 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1946.xyz;\n        bool _1966 = _1951.z > _1951.x;\n        if (_1966)\n        {\n            vec4 param_11 = _1951;\n            vec2 param_12 = _1921;\n            vec2 param_13 = _1755;\n            vec2 param_14 = _1931;\n            vec2 param_15 = _1941;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1765 > 0.5) && (_1765 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1992 = fa_dc_to_linear(param_16);\n                vec4 _8118 = tx;\n                _8118.x = _1992.x;\n                _8118.y = _1992.y;\n                _8118.z = _1992.z;\n                tx = _8118;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1913 * tex_a) * _1946.w, 0.0, 1.0)));\n        if (_1956.z > _1956.x)\n        {\n            vec4 param_17 = _1956;\n            vec2 param_18 = _1921;\n            vec2 param_19 = _1755;\n            vec2 param_20 = _1931;\n            vec2 param_21 = _1941;\n            vec4 _2036 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1765 > 1.5)\n            {\n                vec3 param_22 = _2036.xyz;\n                vec3 _2046 = fa_dc_to_srgb(param_22);\n                _2040 = _2046;\n            }\n            else\n            {\n                _2040 = _2036.xyz;\n            }\n            vec3 _2055 = (_2040 * 2.0) - vec3(1.0);\n            vec2 _2060 = _2055.xy * _1810.y;\n            vec3 _2082 = (normalize(_1838) * _2060.x) + (normalize(_1845) * _2060.y);\n            vec3 _2085 = normalize(normal);\n            normal = normalize(mix(_2085, normalize((_2085 * max(_2055.z, 0.0500000007450580596923828125)) + (_2082 - (_2085 * dot(_2085, _2082)))), vec3(clamp(_1913 * (_1966 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3852 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3852;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4498 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4503 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4498 > 0.0005000000237487256526947021484375)\n    {\n        if (_4503)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4498;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4498;\n        }\n    }\n    bool _4554 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4554)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4585 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4585)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4503 || _4554) || _4585)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3872 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3875 = _3872.x;\n    float _3877 = _3872.z;\n    vec2 e = vec2(_3875, _3877);\n    if (_3872.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3877)) * ((_3875 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3875)) * ((_3877 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6433 = fa_light_texel(param_3);\n    bool _6436 = _6433.z < 0.5;\n    bool _6444;\n    if (!_6436)\n    {\n        _6444 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6444 = _6436;\n    }\n    if (_6444)\n    {\n        return vec3(0.0);\n    }\n    float _6451 = max(_6418.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6454 = _6423.xyz;\n    vec3 _6458 = _6418.xyz;\n    vec3 _6462 = (fa_world_pos - _6458) / vec3(_6451);\n    vec3 _6471 = min(_6462 + vec3(0.5), (_6454 - vec3(0.5)) - _6462);\n    float _6480 = min(_6471.x, min(_6471.y, _6471.z));\n    if (!(_6480 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6495 = _6454 - vec3(1.0);\n    vec3 _6496 = clamp(_6462, vec3(0.0), _6495);\n    vec3 _6504 = min(floor(_6496), max(_6454 - vec3(2.0), vec3(0.0)));\n    vec3 _6508 = _6496 - _6504;\n    vec3 _6519 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6451));\n    int _6524 = int(_6428.y + 0.5);\n    float _6529 = 0.3257350027561187744140625 * n.y;\n    float _6533 = 0.3257350027561187744140625 * n.z;\n    float _6537 = 0.3257350027561187744140625 * n.x;\n    float _6544 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6551 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6560 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6567 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6580 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6587 = 8 + int(_6433.w);\n    float _6614;\n    float _6627;\n    float _6641;\n    for (int k = 0; k < _6587; k++)\n    {\n        float _6600 = float(k & 1);\n        float _6604 = float((k >> 1) & 1);\n        float _6608 = float((k >> 2) & 1);\n        if (_6600 > 0.5)\n        {\n            _6614 = _6508.x;\n        }\n        else\n        {\n            _6614 = 1.0 - _6508.x;\n        }\n        if (_6604 > 0.5)\n        {\n            _6627 = _6508.y;\n        }\n        else\n        {\n            _6627 = 1.0 - _6508.y;\n        }\n        if (_6608 > 0.5)\n        {\n            _6641 = _6508.z;\n        }\n        else\n        {\n            _6641 = 1.0 - _6508.z;\n        }\n        float _6651 = (_6614 * _6627) * _6641;\n        if (!(_6651 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6664 = min(_6504 + vec3(_6600, _6604, _6608), _6495);\n        int _6684 = int(((_6428.x + _6664.x) + (_6423.x * (_6664.y + (_6423.y * _6664.z)))) + 0.5);\n        vec2 _6699 = vec2(float(_6684 % _6524) * 10.0, 1024.0 + (float(_6684 / _6524) * 11.0));\n        vec2 param_4 = _6699 + vec2(9.5, 10.5);\n        vec4 _6707 = fa_gi_fetch(param_4);\n        bool _6710 = _6707.y < 0.5;\n        bool _6719;\n        if (!_6710)\n        {\n            _6719 = _6707.x > _6433.y;\n        }\n        else\n        {\n            _6719 = _6710;\n        }\n        if (_6719)\n        {\n            continue;\n        }\n        vec3 _6731 = _6519 - (_6458 + (_6664 * _6451));\n        float _6734 = length(_6731);\n        vec3 _6740 = _6731 / vec3(max(_6734, 9.9999997473787516355514526367188e-05));\n        float _6750 = max(9.9999997473787516355514526367188e-05, (dot(-_6740, n) + 1.0) * 0.5);\n        float w = _6651 * (_6750 * _6750);\n        vec3 param_5 = _6740;\n        vec2 param_6 = (_6699 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6769 = fa_gi_fetch(param_6);\n        float _6776 = _6734 / max(_6428.z, 9.9999997473787516355514526367188e-05);\n        float _6779 = _6769.x;\n        if (_6776 > _6779)\n        {\n            float _6792 = max(_6769.y - (_6779 * _6779), 0.0);\n            float _6797 = _6776 - _6779;\n            float _6806 = _6792 / max(_6792 + (_6797 * _6797), 9.9999999600419720025001879548654e-13);\n            w *= ((_6806 * _6806) * _6806);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6699 + vec2(0.5, 10.5);\n        vec2 param_8 = _6699 + vec2(1.5, 10.5);\n        vec2 param_9 = _6699 + vec2(2.5, 10.5);\n        vec2 param_10 = _6699 + vec2(3.5, 10.5);\n        vec2 param_11 = _6699 + vec2(4.5, 10.5);\n        vec2 param_12 = _6699 + vec2(5.5, 10.5);\n        vec2 param_13 = _6699 + vec2(6.5, 10.5);\n        vec2 param_14 = _6699 + vec2(7.5, 10.5);\n        vec2 param_15 = _6699 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6529)) + (fa_gi_fetch(param_9).xyz * _6533)) + (fa_gi_fetch(param_10).xyz * _6537)) + (fa_gi_fetch(param_11).xyz * _6544)) + (fa_gi_fetch(param_12).xyz * _6551)) + (fa_gi_fetch(param_13).xyz * _6560)) + (fa_gi_fetch(param_14).xyz * _6567)) + (fa_gi_fetch(param_15).xyz * _6580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6480 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6932;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6932 = _6433.x;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6428.w * _6932);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6956 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6961 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6966 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6966) && (k < 8); k++)\n    {\n        int param = _6961 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6956;\n        vec3 _6991 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6996 = param_3 * left;\n        acc += (_6991 * _6996);\n        left -= _6996;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7025 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7025;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7067 = vec4(fa_world_pos, 1.0);\n        vec2 _7086 = vec2(dot(fa_mesh_fs_params[26], _7067), dot(fa_mesh_fs_params[27], _7067)) / vec2(max(dot(fa_mesh_fs_params[28], _7067), 9.9999997473787516355514526367188e-05));\n        float _7095;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7095 = (_7086.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7095 = 0.5 - (_7086.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7086.x * 0.5) + 0.5, _7095) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4685 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4693 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4696 = int(_4685);\n    int _4699 = int(_4693);\n    float _4709 = _4693 - float(_4699);\n    int _4764 = (_4696 * 9) + _4699;\n    int _4784 = ((_4696 + 1) * 9) + _4699;\n    return mix(mix(_4760[_4764], _4760[_4764 + 1], _4709), mix(_4760[_4784], _4760[_4784 + 1], _4709), _4685 - float(_4696));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7842 = false;\n    float _7843 = 1.0;\n    float _7844 = 1.0;\n    float _7845 = 1.0;\n    float _7846 = 0.0;\n    float _7847 = 0.0;\n    float _7848 = 0.0;\n    float _7849 = 0.0;\n    float _7851 = 1.0;\n    bool _7852 = false;\n    vec3 _7853 = vec3(0.0);\n    float _7854 = 1.0;\n    float _7855 = 1.0;\n    float _7856 = 1.0;\n    float _7857 = 0.0;\n    float _7858 = 0.0;\n    vec3 _7859 = vec3(1.0, 0.0, 0.0);\n    vec3 _7860 = vec3(0.0, 0.0, 1.0);\n    float _7861 = 1.0;\n    float _7862 = 1.0;\n    bool _7863 = false;\n    float _7864 = 0.0;\n    vec3 _7865 = vec3(1.0, 0.0, 0.0);\n    float _7866 = 0.0;\n    float _7867 = 0.0;\n    vec3 _7868 = vec3(1.0);\n    float _7869 = 0.0;\n    float _4844 = clamp(s.specular, 0.0, 1.0);\n    float _4848 = clamp(s.ior, 1.0, 3.0);\n    bool _4853 = (_4844 != 1.0) || (_4848 != 1.5);\n    bool _4862;\n    if (!_4853)\n    {\n        _4862 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4862 = _4853;\n    }\n    if (_4862)\n    {\n        float _4870 = (_4848 - 1.0) / (_4848 + 1.0);\n        f0 = mix(min(vec3(_4870 * _4870) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4844, s.albedo, vec3(metallic));\n        _7843 = mix(_4844, 1.0, metallic);\n        _7842 = true;\n    }\n    float _4897 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4897 > 0.0)\n    {\n        float _4905 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7846 = _4897;\n        _7847 = _4905;\n        float _4912 = _4905 * _4905;\n        _7848 = _4912;\n        _7849 = _4912 * _4912;\n        float _4924 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7851 = _4924;\n        _7844 = 1.0 - (_4897 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4924, 0.0, 1.0), 5.0))));\n        _7842 = true;\n    }\n    vec3 _4943 = max(s.sheen_color, vec3(0.0));\n    float _4952 = max(_4943.x, max(_4943.y, _4943.z));\n    if (_4952 > 0.0)\n    {\n        float _4960 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7852 = true;\n        _7853 = _4943;\n        _7854 = _4960;\n        _7855 = _4960 * _4960;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4960;\n        float _4977 = fa_sheen_albedo(param, param_1);\n        _7857 = _4977;\n        _7856 = 1.0 - min(_4952 * _4977, 1.0);\n        _7842 = true;\n    }\n    _7845 = _7844 * _7856;\n    float _4996 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4996 != 0.0)\n    {\n        vec3 _5011 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5011;\n        if (dot(_5011, _5011) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5023 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5023.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5023.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5023.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5027 = t;\n        vec3 _5028 = normalize(_5027);\n        t = _5028;\n        vec3 _5053 = normalize((_5028 * cos(s.anisotropy_rotation)) + ((cross(n, _5028) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7859 = _5053;\n        _7860 = cross(n, _5053);\n        float _5063 = roughness * roughness;\n        float _5069 = mix(_5063, 1.0, _4996 * _4996);\n        bool _5071 = _4996 > 0.0;\n        _7861 = _5071 ? _5069 : _5063;\n        _7862 = _5071 ? _5063 : _5069;\n        _7858 = _4996;\n        _7842 = true;\n    }\n    float _5088 = clamp(s.hair, 0.0, 1.0);\n    if (_5088 > 0.0)\n    {\n        vec3 _5103 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5103;\n        if (dot(_5103, _5103) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5114 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5114.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5114.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5114.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5118 = t_1;\n        vec3 _5119 = normalize(_5118);\n        t_1 = _5119;\n        vec3 _5128 = cross(n, _5119) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7865 = normalize((t_1 * s.hair_flow.x) + (_5128 * s.hair_flow.y));\n        }\n        else\n        {\n            _7865 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5128 * sin(s.anisotropy_rotation)));\n        }\n        _7863 = true;\n        _7864 = _5088;\n        _7866 = clamp(s.hair_shift, -1.0, 1.0);\n        _7867 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7868 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _7869 = clamp(s.hair_wrap, 0.0, 1.0) * _5088;\n        _7842 = true;\n    }\n    return FaLayers(_7842, _7843, _7844, _7845, _7846, _7847, _7848, _7849, i.world_normal, _7851, _7852, _7853, _7854, _7855, _7856, _7857, _7858, _7859, _7860, _7861, _7862, _7863, _7864, _7865, _7866, _7867, _7868, _7869);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4649 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4652 = _4649.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4652 * _4652, exp2((-9.27999973297119140625) * ndv)) * _4652) + _4649.y)) + _4649.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4092 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4099 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4106 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4112 = dot(bx.xyz, d);\n    float _4116 = dot(by.xyz, d);\n    float _4120 = dot(bz.xyz, d);\n    float _4126;\n    if (_4112 > 9.9999999747524270787835121154785e-07)\n    {\n        _4126 = (1.0 - _4092) / _4112;\n    }\n    else\n    {\n        float _4140;\n        if (_4112 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4140 = ((-1.0) - _4092) / _4112;\n        }\n        else\n        {\n            _4140 = 1000000015047466219876688855040.0;\n        }\n        _4126 = _4140;\n    }\n    float tx = _4126;\n    float _4157;\n    if (_4116 > 9.9999999747524270787835121154785e-07)\n    {\n        _4157 = (1.0 - _4099) / _4116;\n    }\n    else\n    {\n        float _4170;\n        if (_4116 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4170 = ((-1.0) - _4099) / _4116;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0;\n        }\n        _4157 = _4170;\n    }\n    float ty = _4157;\n    float _4186;\n    if (_4120 > 9.9999999747524270787835121154785e-07)\n    {\n        _4186 = (1.0 - _4106) / _4120;\n    }\n    else\n    {\n        float _4199;\n        if (_4120 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4199 = ((-1.0) - _4106) / _4120;\n        }\n        else\n        {\n            _4199 = 1000000015047466219876688855040.0;\n        }\n        _4186 = _4199;\n    }\n    float _4211 = tx;\n    float _4214 = (_4211 > 0.0) ? _4211 : 1000000015047466219876688855040.0;\n    tx = _4214;\n    float _4215 = ty;\n    float _4218 = (_4215 > 0.0) ? _4215 : 1000000015047466219876688855040.0;\n    ty = _4218;\n    float _4228 = min(_4214, min(_4218, (_4186 > 0.0) ? _4186 : 1000000015047466219876688855040.0));\n    if (_4228 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4244 = (fa_world_pos + (d * _4228)) - posw.xyz;\n    vec3 _4249;\n    if (dot(_4244, _4244) > 1.0000000133514319600180897396058e-10)\n    {\n        _4249 = normalize(_4244);\n    }\n    else\n    {\n        _4249 = d;\n    }\n    return _4249;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = res + 2.0;\n    }\n    float _3934;\n    if (lv == 0)\n    {\n        _3934 = 0.0;\n    }\n    else\n    {\n        _3934 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3924, _3934)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3980;\n    if (res > 64.5)\n    {\n        _3980 = 5.0;\n    }\n    else\n    {\n        _3980 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3995 = clamp(rough, 0.0, 1.0) * (_3980 - 1.0);\n    int _4002 = int(min(floor(_3995), _3980 - 2.0));\n    float _4007 = _3995 - float(_4002);\n    vec3 param = d;\n    vec2 _4011 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4002;\n    vec2 param_4 = _4011;\n    vec3 _4021 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4007 < 0.00200000009499490261077880859375)\n    {\n        return _4021;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4002 + 1;\n    vec2 param_8 = _4011;\n    return mix(_4021, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4007));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4267 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4271 = _4267 > 0.0005000000237487256526947021484375;\n    bool _4278;\n    if (_4271)\n    {\n        _4278 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float _4284 = rough * rough;\n        float _4315 = 0.60000002384185791015625 * _4284;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4284)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4315, 0.0500000007450580596923828125 + _4315, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4284 * 0.60000002384185791015625)) * _4267;\n    }\n    vec4 _4379;\n    vec4 _4400;\n    vec4 _4414;\n    vec4 _4428;\n    vec4 _4442;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4267;\n        bool _4369;\n        if (_4271)\n        {\n            _4369 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4369 = _4271;\n        }\n        bool run = _4369;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4379 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4379 = fa_mesh_fs_params[47];\n            }\n            origin = _4379.xy;\n            res = _4379.z;\n            wgt = _4379.w;\n            run = _4379.w > 0.0;\n            if (t == 1)\n            {\n                _4400 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4400 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4414 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4414 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4428 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4428 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4442 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4442 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4400;\n                vec4 param_2 = _4414;\n                vec4 param_3 = _4428;\n                vec4 param_4 = _4442;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5207 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5207, _5207) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5207), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5235;\n            if (L.aniso >= 0.0)\n            {\n                _5235 = L.b;\n            }\n            else\n            {\n                _5235 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5235, v), _5235), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5266 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5266.x) + (vec3(L.f90) * _5266.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5336 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5336.x) + _5336.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5387 = clamp(s.metallic, 0.0, 1.0);\n    float _5391 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5402 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5402;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5387;\n    float param_5 = _5391;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5387));\n    FaLayers _5419 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5419;\n    vec3 param_8 = _5402;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5391;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5696;\n    if (fa_lm.z > 0.5)\n    {\n        _5696 = 0.0;\n    }\n    else\n    {\n        _5696 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5707 = _5696 < 1.0;\n    bool _5713;\n    if (_5707)\n    {\n        int param = li;\n        _5713 = fa_light_baked(param);\n    }\n    else\n    {\n        _5713 = _5707;\n    }\n    return _5713 ? _5696 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _688 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _701 = (c - (ru * hx)) - p;\n        vec3 _707 = ru * (2.0 * hx);\n        float _713 = max(dot(_707, _707), 9.9999999392252902907785028219223e-09);\n        float _717 = dot(_701, _707);\n        float t = clamp((-_717) / _713, 0.0, 1.0);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06 * _713))\n            {\n                t = clamp(((dot(r, _701) * _732) - _717) / _738, 0.0, 1.0);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    vec3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0)\n        {\n            q = p + (r * _788);\n        }\n    }\n    vec3 _801 = q - c;\n    vec2 xy = vec2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10)\n    {\n        _623 = atan(_612, _608) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _623 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_623 - floor(_623)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _459 = abs(d);\n    float _461 = _459.x;\n    float _463 = _459.y;\n    bool _464 = _461 >= _463;\n    bool _472;\n    if (_464)\n    {\n        _472 = _461 >= _459.z;\n    }\n    else\n    {\n        _472 = _464;\n    }\n    int _473;\n    if (_472)\n    {\n        _473 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _487;\n        if (_463 >= _459.z)\n        {\n            _487 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _487 = (d.z > 0.0) ? 4 : 5;\n        }\n        _473 = _487;\n    }\n    return _473;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _854 = fa_light_base(param);\n    bool _858 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _854;\n    vec4 _862 = fa_light_texel(param_1);\n    int param_2 = _854 + 1;\n    vec4 _867 = fa_light_texel(param_2);\n    float _870 = _867.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _882 = _858 && (_870 > 2.5);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5;\n    vec3 l;\n    if (_884)\n    {\n        l = normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            vec4 _898 = fa_light_texel(param_3);\n            if (_898.z > 0.5)\n            {\n                int param_4 = _854 + 4;\n                vec4 _908 = fa_light_texel(param_4);\n                int param_5 = _854 + 5;\n                vec4 _913 = fa_light_texel(param_5);\n                vec2 param_6 = _898.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _943 = _862.xyz;\n        vec3 _945 = _943 - world_pos;\n        vec3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = max(_948 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _854 + 4;\n            vec4 _972 = fa_light_texel(param_9);\n            int param_10 = _854 + 5;\n            vec4 _977 = fa_light_texel(param_10);\n            int param_11 = _854 + 6;\n            vec4 _982 = fa_light_texel(param_11);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            vec3 _990 = normalize(fa_light_texel(param_12).xyz);\n            bool _992 = _983 > 1.5;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            vec3 r = vec3(0.0);\n            vec3 _1009 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-normalize(_1009), normalize(n));\n            }\n            vec3 param_13 = _943;\n            vec3 param_14 = _990;\n            vec3 param_15 = _972.xyz;\n            vec3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / vec3(max(_1057, 9.9999997473787516355514526367188e-05));\n        float _1071 = reach / max(_862.w, 0.001000000047497451305389404296875);\n        float _1077 = clamp(1.0 - (_1071 * _1071), 0.0, 1.0);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5;\n        if ((_870 > 1.5) && _1090)\n        {\n            int param_22 = _854 + 2;\n            vec4 _1098 = fa_light_texel(param_22);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            vec4 _1113 = fa_light_texel(param_23);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5)\n            {\n                cos_inner = mix(_1108, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5))\n        {\n            int param_24 = _854 + 6;\n            vec4 _1138 = fa_light_texel(param_24);\n            if (_1138.z > 0.5)\n            {\n                vec3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                vec3 _1160 = fa_light_texel(param_25).xyz;\n                vec3 _1164 = fa_light_texel(param_26).xyz;\n                vec3 _1173 = vec3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                vec3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1204 = vec2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / vec2(max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05));\n                int _1208 = _1177 / 3;\n                vec2 param_31 = _1138.xy + (vec2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1204.x), 0.5 - (0.5 * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _854 + 7;\n            vec4 _1238 = fa_light_texel(param_33);\n            if (_1238.z > 0.5)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                vec2 param_37 = _1238.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                vec4 _1285 = fa_light_texel(param_42);\n                int param_43 = _854 + 7;\n                vec4 _1290 = fa_light_texel(param_43);\n                bool _1293 = _1285.z > 0.5;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    vec4 _1307 = fa_light_texel(param_44);\n                    vec3 _1311 = normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    vec4 _1316 = fa_light_texel(param_45);\n                    int param_46 = _854 + 5;\n                    vec4 _1321 = fa_light_texel(param_46);\n                    if (_1293)\n                    {\n                        vec3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5 / max(dot(_1329, _1311) * (sqrt(max(1.0 - (_1336 * _1336), 0.0)) / max(_1336, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1285.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1329, _1316.xyz) * _1352), 0.5 - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1290.z > 0.5)\n                    {\n                        vec2 param_49 = _1290.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1311;\n                        vec3 param_52 = _1316.xyz;\n                        vec3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7830 = _867.xyz * atten;\n    if (_858)\n    {\n        _7830 *= fa_light_tint;\n    }\n    int _1420;\n    if (_884)\n    {\n        _1420 = 0;\n    }\n    else\n    {\n        _1420 = ((_870 > 1.5) && (_870 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7830, atten, 1.0, dist, _1420);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3394 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3397 = _3394.w > 0.5;\n    bool _3407;\n    if (_3397)\n    {\n        _3407 = abs(d - _3394.x) <= tol;\n    }\n    else\n    {\n        _3407 = _3397;\n    }\n    if (_3407)\n    {\n        best = min(best, mod(floor(_3394.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2209 = fa_shadow_depth(param, param_1);\n    float _2213;\n    if (conv.x < 0.5)\n    {\n        _2213 = _2209;\n    }\n    else\n    {\n        _2213 = (conv.y * conv.z) / (conv.z - (_2209 * (conv.z - conv.y)));\n    }\n    return _2213;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2259 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2265 = vec2(cos(_2259), sin(_2259));\n    vec2 dir = _2265;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2274;\n        if (k < 0.0)\n        {\n            _2274 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2274 = k;\n        }\n        float _2293 = clamp((_2274 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2312 = sqrt((float(i) + 0.5) * 0.0625) * _2293;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2312));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2326 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2326 < (zr - (_2312 * plane)))\n            {\n                sum += _2326;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2354 = sum / cnt;\n        float _2364;\n        if (k < 0.0)\n        {\n            _2364 = (-k) / max(_2354, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2364 = k;\n        }\n        radius = clamp(((max(zr - _2354, 0.0) * unit) * _2364) / texel_m, 1.5, 16.0);\n        dir = _2265;\n    }\n    float lit = 0.0;\n    int _2390 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2390; i_1++)\n    {\n        float _2409 = sqrt((float(i_1) + 0.5) / float(_2390)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2409));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2409 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2390);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2614 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2634 = fa_light_texel(param);\n    float _2635 = _2634.x;\n    if (_2635 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2644 = int(_2635 + 0.5);\n    int param_1 = _2644;\n    vec4 _2648 = fa_light_texel(param_1);\n    int param_2 = _2644 + 1;\n    vec4 _2653 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2656 = _2648.y;\n    if (_2656 > 0.0)\n    {\n        float _2673 = 1.0 - smoothstep(0.75 * _2656, _2656, length(world - fa_shadows[27].xyz));\n        fade = _2673;\n        if (_2673 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2648.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2697 = (_2644 + 2) + (face * 6);\n    int param_4 = _2697;\n    int param_5 = _2697 + 1;\n    int param_6 = _2697 + 3;\n    vec4 _2711 = fa_light_texel(param_6);\n    int param_7 = _2697 + 4;\n    vec4 _2716 = fa_light_texel(param_7);\n    int param_8 = _2697 + 5;\n    vec4 _2721 = fa_light_texel(param_8);\n    float _2733 = _2721.x * max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2738 = clamp(dot(n, l), 0.0, 1.0);\n    float _2761 = clamp(dot(n, _2711.xyz), -1.0, 1.0);\n    float _2780 = min(sqrt(1.0 - (_2761 * _2761)) / max(abs(dot(n, world - lpos)) / max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2783 = _2653.y;\n    float _2785;\n    if (_2783 > 0.0)\n    {\n        _2785 = _2783;\n    }\n    else\n    {\n        _2785 = 1.5 * _2733;\n    }\n    vec4 _2805 = vec4(world + (n * (_2785 * sqrt(1.0 - (_2738 * _2738)))), 1.0);\n    float _2809 = dot(_2711, _2805);\n    float _2812 = _2721.y;\n    if (_2809 < _2812)\n    {\n        return 1.0;\n    }\n    vec2 _2827 = vec2(dot(fa_light_texel(param_4), _2805), dot(fa_light_texel(param_5), _2805)) / vec2(_2809);\n    float _2829 = _2827.x;\n    bool _2832 = _2829 < _2716.x;\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2829 > _2716.z;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2827.y < _2716.y;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2859;\n    if (!_2850)\n    {\n        _2859 = _2827.y > _2716.w;\n    }\n    else\n    {\n        _2859 = _2850;\n    }\n    if (_2859)\n    {\n        return 1.0;\n    }\n    float _2865 = _2653.x;\n    float _2867;\n    if (_2865 > 0.0)\n    {\n        _2867 = _2865;\n    }\n    else\n    {\n        _2867 = 1.5 * _2733;\n    }\n    vec2 param_9 = _2827;\n    vec4 param_10 = _2716;\n    float param_11 = _2809 - (_2867 * (1.0 + (0.5 * _2780)));\n    float param_12 = _2733;\n    float param_13 = 1.0;\n    float param_14 = _2721.z * 0.25;\n    float param_15 = (_2733 * min(_2780, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2812, _2721.z);\n    int param_17 = int(_2648.z + 0.5);\n    float param_18 = _2648.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3427 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3433;\n    if (_3427)\n    {\n        _3433 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3433 = _3427;\n    }\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    if (_3439)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3451 = fa_light_texel(param);\n        float _3452 = _3451.z;\n        if (_3452 > 0.5)\n        {\n            traced = true;\n            float _3465 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3471 = ((0.00200000009499490261077880859375 * _3465) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3477 = vec4(world, 1.0);\n            float _3482 = dot(fa_mesh_fs_params[28], _3477);\n            if (_3482 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3499 = vec2(dot(fa_mesh_fs_params[26], _3477), dot(fa_mesh_fs_params[27], _3477)) / vec2(_3482);\n                float _3504 = (_3499.x * 0.5) + 0.5;\n                float _3508;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3508 = (_3499.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3508 = 0.5 - (_3499.y * 0.5);\n                }\n                bool _3524 = _3504 >= 0.0;\n                bool _3530;\n                if (_3524)\n                {\n                    _3530 = _3504 < 1.0;\n                }\n                else\n                {\n                    _3530 = _3524;\n                }\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3508 >= 0.0;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3508 < 1.0;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                if (_3542)\n                {\n                    ivec2 _3549 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3560 = clamp(ivec2(vec2(_3504, _3508) * fa_mesh_fs_params[24].zw), ivec2(0), _3549 - ivec2(1));\n                    float _3564;\n                    if (_3452 < 1.5)\n                    {\n                        _3564 = 1.0;\n                    }\n                    else\n                    {\n                        _3564 = (_3452 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3579 = texelFetch(fa_screen_tex_fa_shadow_smp, _3560, 0);\n                    bool _3582 = _3579.w > 0.5;\n                    bool _3592;\n                    if (_3582)\n                    {\n                        _3592 = abs(_3465 - _3579.x) <= _3471;\n                    }\n                    else\n                    {\n                        _3592 = _3582;\n                    }\n                    if (_3592)\n                    {\n                        best = mod(floor(_3579.z / _3564), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3560 + ivec2(-1);\n                        ivec2 param_2 = _3549;\n                        float param_3 = _3465;\n                        float param_4 = _3471;\n                        float param_5 = _3564;\n                        float param_6 = best;\n                        float _3618 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3618;\n                        ivec2 param_7 = _3560 + ivec2(0, -1);\n                        ivec2 param_8 = _3549;\n                        float param_9 = _3465;\n                        float param_10 = _3471;\n                        float param_11 = _3564;\n                        float param_12 = _3618;\n                        float _3633 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3633;\n                        ivec2 param_13 = _3560 + ivec2(1, -1);\n                        ivec2 param_14 = _3549;\n                        float param_15 = _3465;\n                        float param_16 = _3471;\n                        float param_17 = _3564;\n                        float param_18 = _3633;\n                        float _3648 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3648;\n                        ivec2 param_19 = _3560 + ivec2(-1, 0);\n                        ivec2 param_20 = _3549;\n                        float param_21 = _3465;\n                        float param_22 = _3471;\n                        float param_23 = _3564;\n                        float param_24 = _3648;\n                        float _3663 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3663;\n                        ivec2 param_25 = _3560 + ivec2(1, 0);\n                        ivec2 param_26 = _3549;\n                        float param_27 = _3465;\n                        float param_28 = _3471;\n                        float param_29 = _3564;\n                        float param_30 = _3663;\n                        float _3678 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3678;\n                        ivec2 param_31 = _3560 + ivec2(-1, 1);\n                        ivec2 param_32 = _3549;\n                        float param_33 = _3465;\n                        float param_34 = _3471;\n                        float param_35 = _3564;\n                        float param_36 = _3678;\n                        float _3693 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3693;\n                        ivec2 param_37 = _3560 + ivec2(0, 1);\n                        ivec2 param_38 = _3549;\n                        float param_39 = _3465;\n                        float param_40 = _3471;\n                        float param_41 = _3564;\n                        float param_42 = _3693;\n                        float _3708 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3708;\n                        ivec2 param_43 = _3560 + ivec2(1);\n                        ivec2 param_44 = _3549;\n                        float param_45 = _3465;\n                        float param_46 = _3471;\n                        float param_47 = _3564;\n                        float param_48 = _3708;\n                        float _3723 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3723;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3726 = !traced;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2152;\n    if (i == 0)\n    {\n        _2152 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2168;\n        if (i == 1)\n        {\n            _2168 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2176;\n            if (i == 2)\n            {\n                _2176 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2176 = fa_shadows[24].w;\n            }\n            _2168 = _2176;\n        }\n        _2152 = _2168;\n    }\n    return _2152;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2455 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2460 = clamp(dot(n, l), 0.0, 1.0);\n    float _2466 = sqrt(1.0 - (_2460 * _2460));\n    float _2474 = min(_2466 / max(_2460, 0.20000000298023223876953125), 4.0);\n    float _2479;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2479 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2504 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2479 * _2466)), 1.0);\n    float _2511 = _2504.x;\n    bool _2514 = _2511 < fa_shadows[ci * 1 + 16].x;\n    bool _2523;\n    if (!_2514)\n    {\n        _2523 = _2511 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2523 = _2514;\n    }\n    bool _2532;\n    if (!_2523)\n    {\n        _2532 = _2504.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2532 = _2523;\n    }\n    bool _2541;\n    if (!_2532)\n    {\n        _2541 = _2504.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2541 = _2532;\n    }\n    bool _2548;\n    if (!_2541)\n    {\n        _2548 = _2504.z > 1.0;\n    }\n    else\n    {\n        _2548 = _2541;\n    }\n    if (_2548)\n    {\n        return -1.0;\n    }\n    float _2556;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2556 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2556 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2504.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2504.z - ((_2556 * (1.0 + (0.5 * _2474))) / _2455);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2455;\n    float param_5 = _2455 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2474, 3.0)) * 0.5) / _2455;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2934 = int(fa_shadows[25].x + 0.5);\n    if (_2934 < 1)\n    {\n        return 1.0;\n    }\n    float _2949 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2934 - 1;\n    if (_2949 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2961 = _2934 > 1;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2949 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 1;\n    }\n    bool _2972 = _2934 > 2;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2949 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 2;\n    }\n    bool _2983 = _2934 > 3;\n    bool _2990;\n    if (_2983)\n    {\n        _2990 = _2949 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3001 = min(_2934, 4);\n    float _3042;\n    for (int c = ci; c < _3001; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3021 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3021;\n            break;\n        }\n        if (_3021 < 0.0)\n        {\n            continue;\n        }\n        s = _3021;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3042 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3042 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3061 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3042, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2949 - (fa_shadow_split_at(param_7) - _3061)) / _3061, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3093;\n        if ((ci + 1) < _2934)\n        {\n            _3093 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3093 = 1.0;\n        }\n        s = mix(s, _3093, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3201 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    if (_3207)\n    {\n        float _3221 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3229 = vec4(fa_world_pos, 1.0);\n        float _3235 = dot(fa_mesh_fs_params[28], _3229);\n        if (_3235 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3254 = vec2(dot(fa_mesh_fs_params[26], _3229), dot(fa_mesh_fs_params[27], _3229)) / vec2(_3235);\n            float _3259 = (_3254.x * 0.5) + 0.5;\n            float _3263;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3263 = (_3254.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3263 = 0.5 - (_3254.y * 0.5);\n            }\n            bool _3279 = _3259 >= 0.0;\n            bool _3285;\n            if (_3279)\n            {\n                _3285 = _3259 < 1.0;\n            }\n            else\n            {\n                _3285 = _3279;\n            }\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3263 >= 0.0;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3263 < 1.0;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            if (_3297)\n            {\n                vec4 _3322 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3259, _3263) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3325 = _3322.w > 0.5;\n                bool _3341;\n                if (_3325)\n                {\n                    _3341 = abs(_3221 - _3322.x) <= (((0.00200000009499490261077880859375 * _3221) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3341 = _3325;\n                }\n                if (_3341)\n                {\n                    rt_hit = true;\n                    rt_vis = _3322.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3348 = !rt_hit;\n    bool _3355;\n    if (!_3348)\n    {\n        _3355 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3355 = _3348;\n    }\n    if (_3355)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3371;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3371 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3371 = rt_vis;\n        }\n        return _3371;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5440 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5447;\n    if (!_5440)\n    {\n        _5447 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5447 = _5440;\n    }\n    if (_5447)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5460 = fa_light_texel(param);\n    float _5461 = _5460.y;\n    float len = _5461;\n    if (_5461 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5473 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5482 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5473);\n    if (_5482 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5488 = len;\n    float _5491 = min(_5488, 0.89999997615814208984375 * dist);\n    len = _5491;\n    float _5496 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5473);\n    float _5501 = _5496 + (0.5 * _5491);\n    vec3 _5507 = world + (gn * _5496);\n    float _5509 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5570;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5524 = (float(k) + _5509) * 0.083333335816860198974609375;\n        vec3 _5532 = _5507 + (l * (_5524 * len));\n        vec4 _5538 = vec4(_5532, 1.0);\n        float _5543 = dot(fa_mesh_fs_params[28], _5538);\n        if (_5543 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5561 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(_5543);\n        float _5565 = _5561.x * 0.5;\n        float _5566 = _5565 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5570 = (_5561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5570 = 0.5 - (_5561.y * 0.5);\n        }\n        bool _5586 = _5566 < 0.0;\n        bool _5593;\n        if (!_5586)\n        {\n            _5593 = _5566 >= 1.0;\n        }\n        else\n        {\n            _5593 = _5586;\n        }\n        bool _5600;\n        if (!_5593)\n        {\n            _5600 = _5570 < 0.0;\n        }\n        else\n        {\n            _5600 = _5593;\n        }\n        bool _5607;\n        if (!_5600)\n        {\n            _5607 = _5570 >= 1.0;\n        }\n        else\n        {\n            _5607 = _5600;\n        }\n        if (_5607)\n        {\n            break;\n        }\n        vec4 _5631 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5566, _5570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5631.w < 0.5)\n        {\n            continue;\n        }\n        float _5649 = (dot(fa_mesh_fs_params[29].xyz, _5532) + fa_mesh_fs_params[29].w) - _5631.x;\n        if ((_5649 > _5496) && (_5649 < _5501))\n        {\n            occ = max(occ, (1.0 - (_5524 * _5524)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5566, 0.5 - _5565), min(_5570, 1.0 - _5570))));\n        }\n    }\n    return 1.0 - (occ * _5482);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5781 = fa_baked_keep(param);\n    if (_5781 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5807 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7998 = _5807.color;\n    float _7999 = _5807.attenuation;\n    float _8000 = _5807.shadow;\n    bool _5810 = _5807.type == 0;\n    if (_5810 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5807.direction;\n        float _5821 = fa_shadow_factor(param_5, param_6);\n        _8000 = _5821;\n        _7998 *= _5821;\n    }\n    else\n    {\n        bool _5832 = _5807.type != 0;\n        bool _5838;\n        if (_5832)\n        {\n            _5838 = _7999 > 0.0;\n        }\n        else\n        {\n            _5838 = _5832;\n        }\n        if (_5838)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5807.direction;\n            float _5857 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8000 = _5857;\n            _7998 *= _5857;\n        }\n    }\n    bool _5867 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5873;\n    if (_5867)\n    {\n        _5873 = _7999 > 0.0;\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    if (_5873)\n    {\n        float _5880;\n        if (_5810)\n        {\n            _5880 = 1000000000.0;\n        }\n        else\n        {\n            _5880 = _5807._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5807.direction;\n        float param_18 = _5880;\n        float _5898 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8000 *= _5898;\n        _7998 *= _5898;\n    }\n    float _5911 = _7999;\n    float _5912 = _5911 * _5781;\n    _7999 = _5912;\n    vec3 _5916 = _7998;\n    vec3 _5917 = _5916 * _5781;\n    _7998 = _5917;\n    return LightSample(_5807.direction, _5917, _5912, _8000, _5807._distance, _5807.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3121 = int(fa_shadows[25].x + 0.5);\n    float _3131 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3136 = _3121 > 0;\n    bool _3145;\n    if (_3136)\n    {\n        int param = _3121 - 1;\n        _3145 = _3131 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3145 = _3136;\n    }\n    if (_3145)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3151 = _3121 > 1;\n        bool _3158;\n        if (_3151)\n        {\n            _3158 = _3131 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3158 = _3151;\n        }\n        if (_3158)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3164 = _3121 > 2;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3131 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3177 = _3121 > 3;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3131 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5999 = ivec2(frag) & ivec2(3);\n    int _6002 = _5999.x;\n    int _6005 = _5999.y;\n    int _6006 = _6005 & 1;\n    int _6019 = _6005 >> 1;\n    return (float((4 * ((2 * ((_6002 & 1) ^ _6006)) + _6006)) + ((2 * ((_6002 >> 1) ^ _6019)) + _6019)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6042 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6042)\n    {\n        vec3 param = c;\n        vec3 _6047 = fa_linear_to_srgb(param);\n        c = _6047;\n    }\n    float _6052 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6057;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _6057 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6057 = 0.5;\n    }\n    c = floor((c * _6052) + vec3(_6057)) / vec3(_6052);\n    if (_6042)\n    {\n        vec3 param_2 = c;\n        vec3 _6083 = fa_srgb_to_linear(param_2);\n        c = _6083;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7612 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7612 = -_7612;\n    }\n    vec2 param = fa_uv;\n    vec2 _7200 = fa_retro_uv(param);\n    vec3 _7210 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface _7218 = fa_standard_surface(param_2);\n    vec3 _7651 = _7218.albedo;\n    float _7652 = _7218.alpha;\n    vec3 _7653 = _7218.normal;\n    float _7654 = _7218.metallic;\n    float _7655 = _7218.roughness;\n    float _7656 = _7218.occlusion;\n    vec3 _7657 = _7218.emission;\n    float _7658 = _7218.clearcoat;\n    float _7659 = _7218.clearcoat_roughness;\n    vec3 _7660 = _7218.sheen_color;\n    float _7661 = _7218.sheen_roughness;\n    float _7662 = _7218.anisotropy;\n    float _7663 = _7218.anisotropy_rotation;\n    float _7664 = _7218.specular;\n    float _7665 = _7218.ior;\n    vec3 _7666 = _7218.specular_color;\n    float _7667 = _7218.transmission;\n    float _7668 = _7218.thickness;\n    vec3 _7669 = _7218.attenuation_color;\n    float _7670 = _7218.attenuation_distance;\n    float _7671 = _7218.hair;\n    float _7672 = _7218.hair_shift;\n    float _7673 = _7218.hair_secondary_shift;\n    vec3 _7674 = _7218.hair_secondary_color;\n    float _7675 = _7218.hair_wrap;\n    vec2 _7676 = _7218.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface param_4 = _7218;\n    surface(param_3, param_4);\n    _7651 = param_4.albedo;\n    _7652 = param_4.alpha;\n    _7653 = param_4.normal;\n    _7654 = param_4.metallic;\n    _7655 = param_4.roughness;\n    _7656 = param_4.occlusion;\n    _7657 = param_4.emission;\n    _7658 = param_4.clearcoat;\n    _7659 = param_4.clearcoat_roughness;\n    _7660 = param_4.sheen_color;\n    _7661 = param_4.sheen_roughness;\n    _7662 = param_4.anisotropy;\n    _7663 = param_4.anisotropy_rotation;\n    _7664 = param_4.specular;\n    _7665 = param_4.ior;\n    _7666 = param_4.specular_color;\n    _7667 = param_4.transmission;\n    _7668 = param_4.thickness;\n    _7669 = param_4.attenuation_color;\n    _7670 = param_4.attenuation_distance;\n    _7671 = param_4.hair;\n    _7672 = param_4.hair_shift;\n    _7673 = param_4.hair_secondary_shift;\n    _7674 = param_4.hair_secondary_color;\n    _7675 = param_4.hair_wrap;\n    _7676 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _7612;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7651 = param_7;\n    _7653 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7651;\n    }\n    else\n    {\n        vec3 _7257 = _7653;\n        vec3 _7258 = normalize(_7257);\n        _7653 = _7258;\n        vec3 param_9 = _7258;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n        Surface param_11 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _7277 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7277; ln++)\n        {\n            int param_13 = ln;\n            int _7290 = fa_cl_light(param_13);\n            int param_14 = _7290;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _7290;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _7612;\n            LightSample _7306 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n            Surface param_19 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n            LightSample param_20 = _7306;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _7321 = result;\n    vec3 _7322 = _7321 + _7657;\n    result = _7322;\n    vec3 param_21 = _7322;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _7331 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7338;\n    if (!_7331)\n    {\n        _7338 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7338 = _7331;\n    }\n    if (_7338)\n    {\n        vec3 _7347 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7353 = dot(_7347, fa_mesh_fs_params[9].xyz);\n        bool _7357 = fa_mesh_fs_params[9].w > 0.5;\n        float _7358;\n        if (_7357)\n        {\n            _7358 = _7353;\n        }\n        else\n        {\n            _7358 = length(_7347);\n        }\n        float _7370 = _7358 - fa_mesh_fs_params[8].x;\n        if (_7370 > 0.0)\n        {\n            float _7379 = fa_mesh_fs_params[7].w * _7370;\n            float tau = _7379 * _7379;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7395;\n                if (_7357)\n                {\n                    _7395 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7353);\n                }\n                else\n                {\n                    _7395 = fa_mesh_fs_params[0].y;\n                }\n                float _7416 = mix(_7395, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7358, 0.0, 1.0));\n                float _7420 = fa_world_pos.y - _7416;\n                float _7425 = _7416 - fa_mesh_fs_params[8].z;\n                float _7430 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7433 = _7425 <= 0.0;\n                bool _7434 = !_7433;\n                bool _7440;\n                if (_7434)\n                {\n                    _7440 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7440 = _7433;\n                }\n                float _7441;\n                if (_7440)\n                {\n                    _7441 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7441 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0));\n                }\n                bool _7468;\n                if (_7434)\n                {\n                    _7468 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7468 = _7433;\n                }\n                float _7469;\n                if (_7468)\n                {\n                    _7469 = fa_mesh_fs_params[8].y * _7425;\n                }\n                else\n                {\n                    _7469 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7494 = _7430 <= 0.0;\n                bool _7501;\n                if (!_7494)\n                {\n                    _7501 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7501 = _7494;\n                }\n                float _7502;\n                if (_7501)\n                {\n                    _7502 = fa_mesh_fs_params[8].y * _7430;\n                }\n                else\n                {\n                    _7502 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7430, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7529;\n                if (abs(_7420) < 0.001000000047497451305389404296875)\n                {\n                    _7529 = _7441;\n                }\n                else\n                {\n                    _7529 = (_7502 - _7469) / _7420;\n                }\n                tau += (_7370 * max(_7529, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7358 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _7599 = fa_retro_depth(param_23);\n        result = _7599;\n    }\n    fa_frag_color = vec4(result, _7652);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_73",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_281",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2162",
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _507 = _384.world_pos;\n    fa_world_pos = _507;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_507, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4760[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5983;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5983 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5983 = uv;\n    }\n    return _5983;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1438 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1453;\n    if (!_1445)\n    {\n        _1453 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1453 = _1445;\n    }\n    bool _1460;\n    if (!_1453)\n    {\n        _1460 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1460 = _1453;\n    }\n    bool _1467;\n    if (!_1460)\n    {\n        _1467 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1467 = _1460;\n    }\n    if (_1467)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1477 = vec4(world_pos, 1.0);\n    float _1483 = dot(fa_mesh_fs_params[16], _1477);\n    if (!(_1483 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1505 = vec2(dot(fa_mesh_fs_params[14], _1477), dot(fa_mesh_fs_params[15], _1477)) / vec2(_1483);\n    int _1509 = int(fa_mesh_fs_params[18].x);\n    int _1513 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1513) + clamp(int(floor(((_1505.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1513 - 1)) * _1509)) + clamp(int(floor(((_1505.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1509 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1589 = fa_cluster_texel(param);\n    return ivec2(int(_1589.x), int(_1589.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5726 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5729 = fwidth(_5726);\n    bool _5732 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5739;\n    if (!_5732)\n    {\n        _5739 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5739 = _5732;\n    }\n    if (_5739)\n    {\n        fa_rt_slope = min(1.5 * _5729, 0.100000001490116119384765625 * _5726);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5755 = fa_cluster_lookup(param);\n    fa_cl_slot = _5755.x;\n    fa_cl_local = _5755.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5967 = fa_linear_to_srgb(param);\n        c = _5967;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5975 = fa_srgb_to_linear(param_1);\n            c = _5975;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    vec3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    vec3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    vec3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6115 = fa_tex_fix(param_2, param_3);\n    vec4 _8256 = base_t;\n    _8256.x = _6115.x;\n    _8256.y = _6115.y;\n    _8256.z = _6115.z;\n    base_t = _8256;\n    vec4 _6129 = (_8256 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8018 = i.world_normal;\n    vec2 _8041 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6165 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6165 * 2.0) - vec3(1.0);\n        bool _6172 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6179;\n        if (_6172)\n        {\n            _6179 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6179 = _6172;\n        }\n        if (_6179)\n        {\n            _8041 = m.xy;\n        }\n        else\n        {\n            vec3 _6188 = m;\n            vec2 _6190 = _6188.xy * fa_mesh_fs_params[6].x;\n            vec3 _8264 = _6188;\n            _8264.x = _6190.x;\n            _8264.y = _6190.y;\n            m = _8264;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8264;\n            _8018 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6220 = fa_tex_fix(param_12, param_13);\n    vec4 _8267 = mrt;\n    _8267.x = _6220.x;\n    _8267.y = _6220.y;\n    _8267.z = _6220.z;\n    mrt = _8267;\n    vec4 _6250 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6250.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6261 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6293 = fa_tex_fix(param_20, param_21);\n    float _8023 = fa_mesh_fs_params[20].x;\n    float _8024 = fa_mesh_fs_params[20].y;\n    float _8027 = fa_mesh_fs_params[20].z;\n    float _8026 = fa_mesh_fs_params[21].w;\n    float _8029 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8023 *= _6261.y;\n            _8024 *= _6261.z;\n            _8026 *= _6250.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8027 *= mrt.x;\n            _8029 *= mrt.w;\n        }\n    }\n    return Surface(_6129.xyz, _6129.w, _8018, clamp(fa_mesh_fs_params[5].x * _6220.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6220.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6261.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6293), _8023, _8024, fa_mesh_fs_params[21].xyz, _8026, _8027, fa_mesh_fs_params[20].w, _8029, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8041);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1669 = rect.zw - rect.xy;\n    vec2 _1673 = _1669 * atlas;\n    vec2 _1677 = ddx * _1673;\n    vec2 _1681 = ddy * _1673;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1669), clamp(0.5 * log2(max(max(dot(_1677, _1677), dot(_1681, _1681)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1714 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    if (_1721)\n    {\n        return;\n    }\n    vec3 _1727 = dFdx(world_pos);\n    vec3 _1730 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1734 = fa_cluster_texel(param);\n    int _1738 = int(_1734.w);\n    if (_1738 < 1)\n    {\n        return;\n    }\n    int _1748 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1748;\n    vec4 _1752 = fa_light_texel(param_1);\n    vec2 _1755 = _1752.yz;\n    int _1759 = int(_1752.w);\n    int param_2 = _1748 + 1;\n    vec4 _1764 = fa_light_texel(param_2);\n    float _1765 = _1764.x;\n    int _1771 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1775 = int(_1734.z);\n    vec3 _2040;\n    for (int k = 0; k < _1738; k++)\n    {\n        int _1788 = _1775 + k;\n        int param_3 = _1759 + (_1788 >> 2);\n        int _1805 = (_1748 + 2) + (int(fa_light_texel(param_3)[_1788 & 3]) * 7);\n        int param_4 = _1805 + 6;\n        vec4 _1810 = fa_light_texel(param_4);\n        if (((int(_1810.w + 0.5) >> _1771) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1805;\n        vec4 _1825 = fa_light_texel(param_5);\n        int param_6 = _1805 + 1;\n        vec4 _1830 = fa_light_texel(param_6);\n        int param_7 = _1805 + 2;\n        vec4 _1835 = fa_light_texel(param_7);\n        vec3 _1838 = _1825.xyz;\n        float _1843 = dot(_1838, world_pos) + _1825.w;\n        vec3 _1845 = _1830.xyz;\n        float _1850 = dot(_1845, world_pos) + _1830.w;\n        vec3 _1852 = _1835.xyz;\n        float _1857 = dot(_1852, world_pos) + _1835.w;\n        bool _1862 = abs(_1843) > 0.5;\n        bool _1870;\n        if (!_1862)\n        {\n            _1870 = abs(_1850) > 0.5;\n        }\n        else\n        {\n            _1870 = _1862;\n        }\n        bool _1878;\n        if (!_1870)\n        {\n            _1878 = abs(_1857) > 0.5;\n        }\n        else\n        {\n            _1878 = _1870;\n        }\n        if (_1878)\n        {\n            continue;\n        }\n        float _1893 = clamp(dot(geo_normal, normalize(_1852)) * _1810.z, 0.0, 1.0);\n        if (_1893 <= 0.0)\n        {\n            continue;\n        }\n        float _1913 = (clamp((0.5 - abs(_1857)) * 10.0, 0.0, 1.0) * _1893) * _1810.x;\n        vec2 _1921 = vec2(_1843 + 0.5, 0.5 - _1850);\n        vec2 _1931 = vec2(dot(_1838, _1727), dot(_1845, _1727));\n        vec2 _1941 = vec2(dot(_1838, _1730), dot(_1845, _1730));\n        int param_8 = _1805 + 5;\n        vec4 _1946 = fa_light_texel(param_8);\n        int param_9 = _1805 + 3;\n        vec4 _1951 = fa_light_texel(param_9);\n        int param_10 = _1805 + 4;\n        vec4 _1956 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1946.xyz;\n        bool _1966 = _1951.z > _1951.x;\n        if (_1966)\n        {\n            vec4 param_11 = _1951;\n            vec2 param_12 = _1921;\n            vec2 param_13 = _1755;\n            vec2 param_14 = _1931;\n            vec2 param_15 = _1941;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1765 > 0.5) && (_1765 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1992 = fa_dc_to_linear(param_16);\n                vec4 _8118 = tx;\n                _8118.x = _1992.x;\n                _8118.y = _1992.y;\n                _8118.z = _1992.z;\n                tx = _8118;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1913 * tex_a) * _1946.w, 0.0, 1.0)));\n        if (_1956.z > _1956.x)\n        {\n            vec4 param_17 = _1956;\n            vec2 param_18 = _1921;\n            vec2 param_19 = _1755;\n            vec2 param_20 = _1931;\n            vec2 param_21 = _1941;\n            vec4 _2036 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1765 > 1.5)\n            {\n                vec3 param_22 = _2036.xyz;\n                vec3 _2046 = fa_dc_to_srgb(param_22);\n                _2040 = _2046;\n            }\n            else\n            {\n                _2040 = _2036.xyz;\n            }\n            vec3 _2055 = (_2040 * 2.0) - vec3(1.0);\n            vec2 _2060 = _2055.xy * _1810.y;\n            vec3 _2082 = (normalize(_1838) * _2060.x) + (normalize(_1845) * _2060.y);\n            vec3 _2085 = normalize(normal);\n            normal = normalize(mix(_2085, normalize((_2085 * max(_2055.z, 0.0500000007450580596923828125)) + (_2082 - (_2085 * dot(_2085, _2082)))), vec3(clamp(_1913 * (_1966 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3852 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3852;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4498 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4503 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4498 > 0.0005000000237487256526947021484375)\n    {\n        if (_4503)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4498;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4498;\n        }\n    }\n    bool _4554 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4554)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4585 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4585)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4503 || _4554) || _4585)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3872 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3875 = _3872.x;\n    float _3877 = _3872.z;\n    vec2 e = vec2(_3875, _3877);\n    if (_3872.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3877)) * ((_3875 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3875)) * ((_3877 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6433 = fa_light_texel(param_3);\n    bool _6436 = _6433.z < 0.5;\n    bool _6444;\n    if (!_6436)\n    {\n        _6444 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6444 = _6436;\n    }\n    if (_6444)\n    {\n        return vec3(0.0);\n    }\n    float _6451 = max(_6418.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6454 = _6423.xyz;\n    vec3 _6458 = _6418.xyz;\n    vec3 _6462 = (fa_world_pos - _6458) / vec3(_6451);\n    vec3 _6471 = min(_6462 + vec3(0.5), (_6454 - vec3(0.5)) - _6462);\n    float _6480 = min(_6471.x, min(_6471.y, _6471.z));\n    if (!(_6480 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6495 = _6454 - vec3(1.0);\n    vec3 _6496 = clamp(_6462, vec3(0.0), _6495);\n    vec3 _6504 = min(floor(_6496), max(_6454 - vec3(2.0), vec3(0.0)));\n    vec3 _6508 = _6496 - _6504;\n    vec3 _6519 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6451));\n    int _6524 = int(_6428.y + 0.5);\n    float _6529 = 0.3257350027561187744140625 * n.y;\n    float _6533 = 0.3257350027561187744140625 * n.z;\n    float _6537 = 0.3257350027561187744140625 * n.x;\n    float _6544 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6551 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6560 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6567 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6580 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6587 = 8 + int(_6433.w);\n    float _6614;\n    float _6627;\n    float _6641;\n    for (int k = 0; k < _6587; k++)\n    {\n        float _6600 = float(k & 1);\n        float _6604 = float((k >> 1) & 1);\n        float _6608 = float((k >> 2) & 1);\n        if (_6600 > 0.5)\n        {\n            _6614 = _6508.x;\n        }\n        else\n        {\n            _6614 = 1.0 - _6508.x;\n        }\n        if (_6604 > 0.5)\n        {\n            _6627 = _6508.y;\n        }\n        else\n        {\n            _6627 = 1.0 - _6508.y;\n        }\n        if (_6608 > 0.5)\n        {\n            _6641 = _6508.z;\n        }\n        else\n        {\n            _6641 = 1.0 - _6508.z;\n        }\n        float _6651 = (_6614 * _6627) * _6641;\n        if (!(_6651 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6664 = min(_6504 + vec3(_6600, _6604, _6608), _6495);\n        int _6684 = int(((_6428.x + _6664.x) + (_6423.x * (_6664.y + (_6423.y * _6664.z)))) + 0.5);\n        vec2 _6699 = vec2(float(_6684 % _6524) * 10.0, 1024.0 + (float(_6684 / _6524) * 11.0));\n        vec2 param_4 = _6699 + vec2(9.5, 10.5);\n        vec4 _6707 = fa_gi_fetch(param_4);\n        bool _6710 = _6707.y < 0.5;\n        bool _6719;\n        if (!_6710)\n        {\n            _6719 = _6707.x > _6433.y;\n        }\n        else\n        {\n            _6719 = _6710;\n        }\n        if (_6719)\n        {\n            continue;\n        }\n        vec3 _6731 = _6519 - (_6458 + (_6664 * _6451));\n        float _6734 = length(_6731);\n        vec3 _6740 = _6731 / vec3(max(_6734, 9.9999997473787516355514526367188e-05));\n        float _6750 = max(9.9999997473787516355514526367188e-05, (dot(-_6740, n) + 1.0) * 0.5);\n        float w = _6651 * (_6750 * _6750);\n        vec3 param_5 = _6740;\n        vec2 param_6 = (_6699 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6769 = fa_gi_fetch(param_6);\n        float _6776 = _6734 / max(_6428.z, 9.9999997473787516355514526367188e-05);\n        float _6779 = _6769.x;\n        if (_6776 > _6779)\n        {\n            float _6792 = max(_6769.y - (_6779 * _6779), 0.0);\n            float _6797 = _6776 - _6779;\n            float _6806 = _6792 / max(_6792 + (_6797 * _6797), 9.9999999600419720025001879548654e-13);\n            w *= ((_6806 * _6806) * _6806);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6699 + vec2(0.5, 10.5);\n        vec2 param_8 = _6699 + vec2(1.5, 10.5);\n        vec2 param_9 = _6699 + vec2(2.5, 10.5);\n        vec2 param_10 = _6699 + vec2(3.5, 10.5);\n        vec2 param_11 = _6699 + vec2(4.5, 10.5);\n        vec2 param_12 = _6699 + vec2(5.5, 10.5);\n        vec2 param_13 = _6699 + vec2(6.5, 10.5);\n        vec2 param_14 = _6699 + vec2(7.5, 10.5);\n        vec2 param_15 = _6699 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6529)) + (fa_gi_fetch(param_9).xyz * _6533)) + (fa_gi_fetch(param_10).xyz * _6537)) + (fa_gi_fetch(param_11).xyz * _6544)) + (fa_gi_fetch(param_12).xyz * _6551)) + (fa_gi_fetch(param_13).xyz * _6560)) + (fa_gi_fetch(param_14).xyz * _6567)) + (fa_gi_fetch(param_15).xyz * _6580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6480 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6932;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6932 = _6433.x;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6428.w * _6932);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6956 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6961 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6966 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6966) && (k < 8); k++)\n    {\n        int param = _6961 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6956;\n        vec3 _6991 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6996 = param_3 * left;\n        acc += (_6991 * _6996);\n        left -= _6996;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7025 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7025;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7067 = vec4(fa_world_pos, 1.0);\n        vec2 _7086 = vec2(dot(fa_mesh_fs_params[26], _7067), dot(fa_mesh_fs_params[27], _7067)) / vec2(max(dot(fa_mesh_fs_params[28], _7067), 9.9999997473787516355514526367188e-05));\n        float _7095;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7095 = (_7086.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7095 = 0.5 - (_7086.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7086.x * 0.5) + 0.5, _7095) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4685 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4693 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4696 = int(_4685);\n    int _4699 = int(_4693);\n    float _4709 = _4693 - float(_4699);\n    int _4764 = (_4696 * 9) + _4699;\n    int _4784 = ((_4696 + 1) * 9) + _4699;\n    return mix(mix(_4760[_4764], _4760[_4764 + 1], _4709), mix(_4760[_4784], _4760[_4784 + 1], _4709), _4685 - float(_4696));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7842 = false;\n    float _7843 = 1.0;\n    float _7844 = 1.0;\n    float _7845 = 1.0;\n    float _7846 = 0.0;\n    float _7847 = 0.0;\n    float _7848 = 0.0;\n    float _7849 = 0.0;\n    float _7851 = 1.0;\n    bool _7852 = false;\n    vec3 _7853 = vec3(0.0);\n    float _7854 = 1.0;\n    float _7855 = 1.0;\n    float _7856 = 1.0;\n    float _7857 = 0.0;\n    float _7858 = 0.0;\n    vec3 _7859 = vec3(1.0, 0.0, 0.0);\n    vec3 _7860 = vec3(0.0, 0.0, 1.0);\n    float _7861 = 1.0;\n    float _7862 = 1.0;\n    bool _7863 = false;\n    float _7864 = 0.0;\n    vec3 _7865 = vec3(1.0, 0.0, 0.0);\n    float _7866 = 0.0;\n    float _7867 = 0.0;\n    vec3 _7868 = vec3(1.0);\n    float _7869 = 0.0;\n    float _4844 = clamp(s.specular, 0.0, 1.0);\n    float _4848 = clamp(s.ior, 1.0, 3.0);\n    bool _4853 = (_4844 != 1.0) || (_4848 != 1.5);\n    bool _4862;\n    if (!_4853)\n    {\n        _4862 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4862 = _4853;\n    }\n    if (_4862)\n    {\n        float _4870 = (_4848 - 1.0) / (_4848 + 1.0);\n        f0 = mix(min(vec3(_4870 * _4870) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4844, s.albedo, vec3(metallic));\n        _7843 = mix(_4844, 1.0, metallic);\n        _7842 = true;\n    }\n    float _4897 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4897 > 0.0)\n    {\n        float _4905 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7846 = _4897;\n        _7847 = _4905;\n        float _4912 = _4905 * _4905;\n        _7848 = _4912;\n        _7849 = _4912 * _4912;\n        float _4924 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7851 = _4924;\n        _7844 = 1.0 - (_4897 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4924, 0.0, 1.0), 5.0))));\n        _7842 = true;\n    }\n    vec3 _4943 = max(s.sheen_color, vec3(0.0));\n    float _4952 = max(_4943.x, max(_4943.y, _4943.z));\n    if (_4952 > 0.0)\n    {\n        float _4960 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7852 = true;\n        _7853 = _4943;\n        _7854 = _4960;\n        _7855 = _4960 * _4960;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4960;\n        float _4977 = fa_sheen_albedo(param, param_1);\n        _7857 = _4977;\n        _7856 = 1.0 - min(_4952 * _4977, 1.0);\n        _7842 = true;\n    }\n    _7845 = _7844 * _7856;\n    float _4996 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4996 != 0.0)\n    {\n        vec3 _5011 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5011;\n        if (dot(_5011, _5011) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5023 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5023.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5023.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5023.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5027 = t;\n        vec3 _5028 = normalize(_5027);\n        t = _5028;\n        vec3 _5053 = normalize((_5028 * cos(s.anisotropy_rotation)) + ((cross(n, _5028) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7859 = _5053;\n        _7860 = cross(n, _5053);\n        float _5063 = roughness * roughness;\n        float _5069 = mix(_5063, 1.0, _4996 * _4996);\n        bool _5071 = _4996 > 0.0;\n        _7861 = _5071 ? _5069 : _5063;\n        _7862 = _5071 ? _5063 : _5069;\n        _7858 = _4996;\n        _7842 = true;\n    }\n    float _5088 = clamp(s.hair, 0.0, 1.0);\n    if (_5088 > 0.0)\n    {\n        vec3 _5103 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5103;\n        if (dot(_5103, _5103) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5114 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5114.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5114.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5114.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5118 = t_1;\n        vec3 _5119 = normalize(_5118);\n        t_1 = _5119;\n        vec3 _5128 = cross(n, _5119) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7865 = normalize((t_1 * s.hair_flow.x) + (_5128 * s.hair_flow.y));\n        }\n        else\n        {\n            _7865 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5128 * sin(s.anisotropy_rotation)));\n        }\n        _7863 = true;\n        _7864 = _5088;\n        _7866 = clamp(s.hair_shift, -1.0, 1.0);\n        _7867 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7868 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _7869 = clamp(s.hair_wrap, 0.0, 1.0) * _5088;\n        _7842 = true;\n    }\n    return FaLayers(_7842, _7843, _7844, _7845, _7846, _7847, _7848, _7849, i.world_normal, _7851, _7852, _7853, _7854, _7855, _7856, _7857, _7858, _7859, _7860, _7861, _7862, _7863, _7864, _7865, _7866, _7867, _7868, _7869);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4649 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4652 = _4649.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4652 * _4652, exp2((-9.27999973297119140625) * ndv)) * _4652) + _4649.y)) + _4649.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4092 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4099 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4106 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4112 = dot(bx.xyz, d);\n    float _4116 = dot(by.xyz, d);\n    float _4120 = dot(bz.xyz, d);\n    float _4126;\n    if (_4112 > 9.9999999747524270787835121154785e-07)\n    {\n        _4126 = (1.0 - _4092) / _4112;\n    }\n    else\n    {\n        float _4140;\n        if (_4112 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4140 = ((-1.0) - _4092) / _4112;\n        }\n        else\n        {\n            _4140 = 1000000015047466219876688855040.0;\n        }\n        _4126 = _4140;\n    }\n    float tx = _4126;\n    float _4157;\n    if (_4116 > 9.9999999747524270787835121154785e-07)\n    {\n        _4157 = (1.0 - _4099) / _4116;\n    }\n    else\n    {\n        float _4170;\n        if (_4116 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4170 = ((-1.0) - _4099) / _4116;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0;\n        }\n        _4157 = _4170;\n    }\n    float ty = _4157;\n    float _4186;\n    if (_4120 > 9.9999999747524270787835121154785e-07)\n    {\n        _4186 = (1.0 - _4106) / _4120;\n    }\n    else\n    {\n        float _4199;\n        if (_4120 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4199 = ((-1.0) - _4106) / _4120;\n        }\n        else\n        {\n            _4199 = 1000000015047466219876688855040.0;\n        }\n        _4186 = _4199;\n    }\n    float _4211 = tx;\n    float _4214 = (_4211 > 0.0) ? _4211 : 1000000015047466219876688855040.0;\n    tx = _4214;\n    float _4215 = ty;\n    float _4218 = (_4215 > 0.0) ? _4215 : 1000000015047466219876688855040.0;\n    ty = _4218;\n    float _4228 = min(_4214, min(_4218, (_4186 > 0.0) ? _4186 : 1000000015047466219876688855040.0));\n    if (_4228 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4244 = (fa_world_pos + (d * _4228)) - posw.xyz;\n    vec3 _4249;\n    if (dot(_4244, _4244) > 1.0000000133514319600180897396058e-10)\n    {\n        _4249 = normalize(_4244);\n    }\n    else\n    {\n        _4249 = d;\n    }\n    return _4249;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = res + 2.0;\n    }\n    float _3934;\n    if (lv == 0)\n    {\n        _3934 = 0.0;\n    }\n    else\n    {\n        _3934 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3924, _3934)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3980;\n    if (res > 64.5)\n    {\n        _3980 = 5.0;\n    }\n    else\n    {\n        _3980 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3995 = clamp(rough, 0.0, 1.0) * (_3980 - 1.0);\n    int _4002 = int(min(floor(_3995), _3980 - 2.0));\n    float _4007 = _3995 - float(_4002);\n    vec3 param = d;\n    vec2 _4011 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4002;\n    vec2 param_4 = _4011;\n    vec3 _4021 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4007 < 0.00200000009499490261077880859375)\n    {\n        return _4021;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4002 + 1;\n    vec2 param_8 = _4011;\n    return mix(_4021, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4007));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4267 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4271 = _4267 > 0.0005000000237487256526947021484375;\n    bool _4278;\n    if (_4271)\n    {\n        _4278 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float _4284 = rough * rough;\n        float _4315 = 0.60000002384185791015625 * _4284;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4284)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4315, 0.0500000007450580596923828125 + _4315, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4284 * 0.60000002384185791015625)) * _4267;\n    }\n    vec4 _4379;\n    vec4 _4400;\n    vec4 _4414;\n    vec4 _4428;\n    vec4 _4442;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4267;\n        bool _4369;\n        if (_4271)\n        {\n            _4369 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4369 = _4271;\n        }\n        bool run = _4369;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4379 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4379 = fa_mesh_fs_params[47];\n            }\n            origin = _4379.xy;\n            res = _4379.z;\n            wgt = _4379.w;\n            run = _4379.w > 0.0;\n            if (t == 1)\n            {\n                _4400 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4400 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4414 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4414 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4428 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4428 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4442 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4442 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4400;\n                vec4 param_2 = _4414;\n                vec4 param_3 = _4428;\n                vec4 param_4 = _4442;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5207 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5207, _5207) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5207), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5235;\n            if (L.aniso >= 0.0)\n            {\n                _5235 = L.b;\n            }\n            else\n            {\n                _5235 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5235, v), _5235), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5266 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5266.x) + (vec3(L.f90) * _5266.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5336 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5336.x) + _5336.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5387 = clamp(s.metallic, 0.0, 1.0);\n    float _5391 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5402 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5402;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5387;\n    float param_5 = _5391;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5387));\n    FaLayers _5419 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5419;\n    vec3 param_8 = _5402;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5391;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5696;\n    if (fa_lm.z > 0.5)\n    {\n        _5696 = 0.0;\n    }\n    else\n    {\n        _5696 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5707 = _5696 < 1.0;\n    bool _5713;\n    if (_5707)\n    {\n        int param = li;\n        _5713 = fa_light_baked(param);\n    }\n    else\n    {\n        _5713 = _5707;\n    }\n    return _5713 ? _5696 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _688 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _701 = (c - (ru * hx)) - p;\n        vec3 _707 = ru * (2.0 * hx);\n        float _713 = max(dot(_707, _707), 9.9999999392252902907785028219223e-09);\n        float _717 = dot(_701, _707);\n        float t = clamp((-_717) / _713, 0.0, 1.0);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06 * _713))\n            {\n                t = clamp(((dot(r, _701) * _732) - _717) / _738, 0.0, 1.0);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    vec3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0)\n        {\n            q = p + (r * _788);\n        }\n    }\n    vec3 _801 = q - c;\n    vec2 xy = vec2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10)\n    {\n        _623 = atan(_612, _608) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _623 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_623 - floor(_623)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _459 = abs(d);\n    float _461 = _459.x;\n    float _463 = _459.y;\n    bool _464 = _461 >= _463;\n    bool _472;\n    if (_464)\n    {\n        _472 = _461 >= _459.z;\n    }\n    else\n    {\n        _472 = _464;\n    }\n    int _473;\n    if (_472)\n    {\n        _473 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _487;\n        if (_463 >= _459.z)\n        {\n            _487 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _487 = (d.z > 0.0) ? 4 : 5;\n        }\n        _473 = _487;\n    }\n    return _473;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _854 = fa_light_base(param);\n    bool _858 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _854;\n    vec4 _862 = fa_light_texel(param_1);\n    int param_2 = _854 + 1;\n    vec4 _867 = fa_light_texel(param_2);\n    float _870 = _867.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _882 = _858 && (_870 > 2.5);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5;\n    vec3 l;\n    if (_884)\n    {\n        l = normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            vec4 _898 = fa_light_texel(param_3);\n            if (_898.z > 0.5)\n            {\n                int param_4 = _854 + 4;\n                vec4 _908 = fa_light_texel(param_4);\n                int param_5 = _854 + 5;\n                vec4 _913 = fa_light_texel(param_5);\n                vec2 param_6 = _898.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _943 = _862.xyz;\n        vec3 _945 = _943 - world_pos;\n        vec3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = max(_948 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _854 + 4;\n            vec4 _972 = fa_light_texel(param_9);\n            int param_10 = _854 + 5;\n            vec4 _977 = fa_light_texel(param_10);\n            int param_11 = _854 + 6;\n            vec4 _982 = fa_light_texel(param_11);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            vec3 _990 = normalize(fa_light_texel(param_12).xyz);\n            bool _992 = _983 > 1.5;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            vec3 r = vec3(0.0);\n            vec3 _1009 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-normalize(_1009), normalize(n));\n            }\n            vec3 param_13 = _943;\n            vec3 param_14 = _990;\n            vec3 param_15 = _972.xyz;\n            vec3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / vec3(max(_1057, 9.9999997473787516355514526367188e-05));\n        float _1071 = reach / max(_862.w, 0.001000000047497451305389404296875);\n        float _1077 = clamp(1.0 - (_1071 * _1071), 0.0, 1.0);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5;\n        if ((_870 > 1.5) && _1090)\n        {\n            int param_22 = _854 + 2;\n            vec4 _1098 = fa_light_texel(param_22);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            vec4 _1113 = fa_light_texel(param_23);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5)\n            {\n                cos_inner = mix(_1108, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5))\n        {\n            int param_24 = _854 + 6;\n            vec4 _1138 = fa_light_texel(param_24);\n            if (_1138.z > 0.5)\n            {\n                vec3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                vec3 _1160 = fa_light_texel(param_25).xyz;\n                vec3 _1164 = fa_light_texel(param_26).xyz;\n                vec3 _1173 = vec3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                vec3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1204 = vec2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / vec2(max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05));\n                int _1208 = _1177 / 3;\n                vec2 param_31 = _1138.xy + (vec2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1204.x), 0.5 - (0.5 * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _854 + 7;\n            vec4 _1238 = fa_light_texel(param_33);\n            if (_1238.z > 0.5)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                vec2 param_37 = _1238.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                vec4 _1285 = fa_light_texel(param_42);\n                int param_43 = _854 + 7;\n                vec4 _1290 = fa_light_texel(param_43);\n                bool _1293 = _1285.z > 0.5;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    vec4 _1307 = fa_light_texel(param_44);\n                    vec3 _1311 = normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    vec4 _1316 = fa_light_texel(param_45);\n                    int param_46 = _854 + 5;\n                    vec4 _1321 = fa_light_texel(param_46);\n                    if (_1293)\n                    {\n                        vec3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5 / max(dot(_1329, _1311) * (sqrt(max(1.0 - (_1336 * _1336), 0.0)) / max(_1336, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1285.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1329, _1316.xyz) * _1352), 0.5 - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1290.z > 0.5)\n                    {\n                        vec2 param_49 = _1290.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1311;\n                        vec3 param_52 = _1316.xyz;\n                        vec3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7830 = _867.xyz * atten;\n    if (_858)\n    {\n        _7830 *= fa_light_tint;\n    }\n    int _1420;\n    if (_884)\n    {\n        _1420 = 0;\n    }\n    else\n    {\n        _1420 = ((_870 > 1.5) && (_870 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7830, atten, 1.0, dist, _1420);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3394 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3397 = _3394.w > 0.5;\n    bool _3407;\n    if (_3397)\n    {\n        _3407 = abs(d - _3394.x) <= tol;\n    }\n    else\n    {\n        _3407 = _3397;\n    }\n    if (_3407)\n    {\n        best = min(best, mod(floor(_3394.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2209 = fa_shadow_depth(param, param_1);\n    float _2213;\n    if (conv.x < 0.5)\n    {\n        _2213 = _2209;\n    }\n    else\n    {\n        _2213 = (conv.y * conv.z) / (conv.z - (_2209 * (conv.z - conv.y)));\n    }\n    return _2213;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2259 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2265 = vec2(cos(_2259), sin(_2259));\n    vec2 dir = _2265;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2274;\n        if (k < 0.0)\n        {\n            _2274 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2274 = k;\n        }\n        float _2293 = clamp((_2274 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2312 = sqrt((float(i) + 0.5) * 0.0625) * _2293;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2312));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2326 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2326 < (zr - (_2312 * plane)))\n            {\n                sum += _2326;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2354 = sum / cnt;\n        float _2364;\n        if (k < 0.0)\n        {\n            _2364 = (-k) / max(_2354, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2364 = k;\n        }\n        radius = clamp(((max(zr - _2354, 0.0) * unit) * _2364) / texel_m, 1.5, 16.0);\n        dir = _2265;\n    }\n    float lit = 0.0;\n    int _2390 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2390; i_1++)\n    {\n        float _2409 = sqrt((float(i_1) + 0.5) / float(_2390)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2409));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2409 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2390);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2614 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2634 = fa_light_texel(param);\n    float _2635 = _2634.x;\n    if (_2635 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2644 = int(_2635 + 0.5);\n    int param_1 = _2644;\n    vec4 _2648 = fa_light_texel(param_1);\n    int param_2 = _2644 + 1;\n    vec4 _2653 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2656 = _2648.y;\n    if (_2656 > 0.0)\n    {\n        float _2673 = 1.0 - smoothstep(0.75 * _2656, _2656, length(world - fa_shadows[27].xyz));\n        fade = _2673;\n        if (_2673 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2648.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2697 = (_2644 + 2) + (face * 6);\n    int param_4 = _2697;\n    int param_5 = _2697 + 1;\n    int param_6 = _2697 + 3;\n    vec4 _2711 = fa_light_texel(param_6);\n    int param_7 = _2697 + 4;\n    vec4 _2716 = fa_light_texel(param_7);\n    int param_8 = _2697 + 5;\n    vec4 _2721 = fa_light_texel(param_8);\n    float _2733 = _2721.x * max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2738 = clamp(dot(n, l), 0.0, 1.0);\n    float _2761 = clamp(dot(n, _2711.xyz), -1.0, 1.0);\n    float _2780 = min(sqrt(1.0 - (_2761 * _2761)) / max(abs(dot(n, world - lpos)) / max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2783 = _2653.y;\n    float _2785;\n    if (_2783 > 0.0)\n    {\n        _2785 = _2783;\n    }\n    else\n    {\n        _2785 = 1.5 * _2733;\n    }\n    vec4 _2805 = vec4(world + (n * (_2785 * sqrt(1.0 - (_2738 * _2738)))), 1.0);\n    float _2809 = dot(_2711, _2805);\n    float _2812 = _2721.y;\n    if (_2809 < _2812)\n    {\n        return 1.0;\n    }\n    vec2 _2827 = vec2(dot(fa_light_texel(param_4), _2805), dot(fa_light_texel(param_5), _2805)) / vec2(_2809);\n    float _2829 = _2827.x;\n    bool _2832 = _2829 < _2716.x;\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2829 > _2716.z;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2827.y < _2716.y;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2859;\n    if (!_2850)\n    {\n        _2859 = _2827.y > _2716.w;\n    }\n    else\n    {\n        _2859 = _2850;\n    }\n    if (_2859)\n    {\n        return 1.0;\n    }\n    float _2865 = _2653.x;\n    float _2867;\n    if (_2865 > 0.0)\n    {\n        _2867 = _2865;\n    }\n    else\n    {\n        _2867 = 1.5 * _2733;\n    }\n    vec2 param_9 = _2827;\n    vec4 param_10 = _2716;\n    float param_11 = _2809 - (_2867 * (1.0 + (0.5 * _2780)));\n    float param_12 = _2733;\n    float param_13 = 1.0;\n    float param_14 = _2721.z * 0.25;\n    float param_15 = (_2733 * min(_2780, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2812, _2721.z);\n    int param_17 = int(_2648.z + 0.5);\n    float param_18 = _2648.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3427 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3433;\n    if (_3427)\n    {\n        _3433 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3433 = _3427;\n    }\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    if (_3439)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3451 = fa_light_texel(param);\n        float _3452 = _3451.z;\n        if (_3452 > 0.5)\n        {\n            traced = true;\n            float _3465 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3471 = ((0.00200000009499490261077880859375 * _3465) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3477 = vec4(world, 1.0);\n            float _3482 = dot(fa_mesh_fs_params[28], _3477);\n            if (_3482 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3499 = vec2(dot(fa_mesh_fs_params[26], _3477), dot(fa_mesh_fs_params[27], _3477)) / vec2(_3482);\n                float _3504 = (_3499.x * 0.5) + 0.5;\n                float _3508;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3508 = (_3499.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3508 = 0.5 - (_3499.y * 0.5);\n                }\n                bool _3524 = _3504 >= 0.0;\n                bool _3530;\n                if (_3524)\n                {\n                    _3530 = _3504 < 1.0;\n                }\n                else\n                {\n                    _3530 = _3524;\n                }\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3508 >= 0.0;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3508 < 1.0;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                if (_3542)\n                {\n                    ivec2 _3549 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3560 = clamp(ivec2(vec2(_3504, _3508) * fa_mesh_fs_params[24].zw), ivec2(0), _3549 - ivec2(1));\n                    float _3564;\n                    if (_3452 < 1.5)\n                    {\n                        _3564 = 1.0;\n                    }\n                    else\n                    {\n                        _3564 = (_3452 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3579 = texelFetch(fa_screen_tex_fa_shadow_smp, _3560, 0);\n                    bool _3582 = _3579.w > 0.5;\n                    bool _3592;\n                    if (_3582)\n                    {\n                        _3592 = abs(_3465 - _3579.x) <= _3471;\n                    }\n                    else\n                    {\n                        _3592 = _3582;\n                    }\n                    if (_3592)\n                    {\n                        best = mod(floor(_3579.z / _3564), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3560 + ivec2(-1);\n                        ivec2 param_2 = _3549;\n                        float param_3 = _3465;\n                        float param_4 = _3471;\n                        float param_5 = _3564;\n                        float param_6 = best;\n                        float _3618 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3618;\n                        ivec2 param_7 = _3560 + ivec2(0, -1);\n                        ivec2 param_8 = _3549;\n                        float param_9 = _3465;\n                        float param_10 = _3471;\n                        float param_11 = _3564;\n                        float param_12 = _3618;\n                        float _3633 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3633;\n                        ivec2 param_13 = _3560 + ivec2(1, -1);\n                        ivec2 param_14 = _3549;\n                        float param_15 = _3465;\n                        float param_16 = _3471;\n                        float param_17 = _3564;\n                        float param_18 = _3633;\n                        float _3648 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3648;\n                        ivec2 param_19 = _3560 + ivec2(-1, 0);\n                        ivec2 param_20 = _3549;\n                        float param_21 = _3465;\n                        float param_22 = _3471;\n                        float param_23 = _3564;\n                        float param_24 = _3648;\n                        float _3663 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3663;\n                        ivec2 param_25 = _3560 + ivec2(1, 0);\n                        ivec2 param_26 = _3549;\n                        float param_27 = _3465;\n                        float param_28 = _3471;\n                        float param_29 = _3564;\n                        float param_30 = _3663;\n                        float _3678 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3678;\n                        ivec2 param_31 = _3560 + ivec2(-1, 1);\n                        ivec2 param_32 = _3549;\n                        float param_33 = _3465;\n                        float param_34 = _3471;\n                        float param_35 = _3564;\n                        float param_36 = _3678;\n                        float _3693 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3693;\n                        ivec2 param_37 = _3560 + ivec2(0, 1);\n                        ivec2 param_38 = _3549;\n                        float param_39 = _3465;\n                        float param_40 = _3471;\n                        float param_41 = _3564;\n                        float param_42 = _3693;\n                        float _3708 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3708;\n                        ivec2 param_43 = _3560 + ivec2(1);\n                        ivec2 param_44 = _3549;\n                        float param_45 = _3465;\n                        float param_46 = _3471;\n                        float param_47 = _3564;\n                        float param_48 = _3708;\n                        float _3723 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3723;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3726 = !traced;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2152;\n    if (i == 0)\n    {\n        _2152 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2168;\n        if (i == 1)\n        {\n            _2168 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2176;\n            if (i == 2)\n            {\n                _2176 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2176 = fa_shadows[24].w;\n            }\n            _2168 = _2176;\n        }\n        _2152 = _2168;\n    }\n    return _2152;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2455 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2460 = clamp(dot(n, l), 0.0, 1.0);\n    float _2466 = sqrt(1.0 - (_2460 * _2460));\n    float _2474 = min(_2466 / max(_2460, 0.20000000298023223876953125), 4.0);\n    float _2479;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2479 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2504 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2479 * _2466)), 1.0);\n    float _2511 = _2504.x;\n    bool _2514 = _2511 < fa_shadows[ci * 1 + 16].x;\n    bool _2523;\n    if (!_2514)\n    {\n        _2523 = _2511 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2523 = _2514;\n    }\n    bool _2532;\n    if (!_2523)\n    {\n        _2532 = _2504.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2532 = _2523;\n    }\n    bool _2541;\n    if (!_2532)\n    {\n        _2541 = _2504.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2541 = _2532;\n    }\n    bool _2548;\n    if (!_2541)\n    {\n        _2548 = _2504.z > 1.0;\n    }\n    else\n    {\n        _2548 = _2541;\n    }\n    if (_2548)\n    {\n        return -1.0;\n    }\n    float _2556;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2556 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2556 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2504.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2504.z - ((_2556 * (1.0 + (0.5 * _2474))) / _2455);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2455;\n    float param_5 = _2455 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2474, 3.0)) * 0.5) / _2455;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2934 = int(fa_shadows[25].x + 0.5);\n    if (_2934 < 1)\n    {\n        return 1.0;\n    }\n    float _2949 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2934 - 1;\n    if (_2949 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2961 = _2934 > 1;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2949 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 1;\n    }\n    bool _2972 = _2934 > 2;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2949 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 2;\n    }\n    bool _2983 = _2934 > 3;\n    bool _2990;\n    if (_2983)\n    {\n        _2990 = _2949 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3001 = min(_2934, 4);\n    float _3042;\n    for (int c = ci; c < _3001; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3021 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3021;\n            break;\n        }\n        if (_3021 < 0.0)\n        {\n            continue;\n        }\n        s = _3021;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3042 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3042 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3061 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3042, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2949 - (fa_shadow_split_at(param_7) - _3061)) / _3061, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3093;\n        if ((ci + 1) < _2934)\n        {\n            _3093 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3093 = 1.0;\n        }\n        s = mix(s, _3093, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3201 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    if (_3207)\n    {\n        float _3221 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3229 = vec4(fa_world_pos, 1.0);\n        float _3235 = dot(fa_mesh_fs_params[28], _3229);\n        if (_3235 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3254 = vec2(dot(fa_mesh_fs_params[26], _3229), dot(fa_mesh_fs_params[27], _3229)) / vec2(_3235);\n            float _3259 = (_3254.x * 0.5) + 0.5;\n            float _3263;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3263 = (_3254.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3263 = 0.5 - (_3254.y * 0.5);\n            }\n            bool _3279 = _3259 >= 0.0;\n            bool _3285;\n            if (_3279)\n            {\n                _3285 = _3259 < 1.0;\n            }\n            else\n            {\n                _3285 = _3279;\n            }\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3263 >= 0.0;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3263 < 1.0;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            if (_3297)\n            {\n                vec4 _3322 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3259, _3263) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3325 = _3322.w > 0.5;\n                bool _3341;\n                if (_3325)\n                {\n                    _3341 = abs(_3221 - _3322.x) <= (((0.00200000009499490261077880859375 * _3221) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3341 = _3325;\n                }\n                if (_3341)\n                {\n                    rt_hit = true;\n                    rt_vis = _3322.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3348 = !rt_hit;\n    bool _3355;\n    if (!_3348)\n    {\n        _3355 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3355 = _3348;\n    }\n    if (_3355)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3371;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3371 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3371 = rt_vis;\n        }\n        return _3371;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5440 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5447;\n    if (!_5440)\n    {\n        _5447 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5447 = _5440;\n    }\n    if (_5447)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5460 = fa_light_texel(param);\n    float _5461 = _5460.y;\n    float len = _5461;\n    if (_5461 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5473 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5482 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5473);\n    if (_5482 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5488 = len;\n    float _5491 = min(_5488, 0.89999997615814208984375 * dist);\n    len = _5491;\n    float _5496 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5473);\n    float _5501 = _5496 + (0.5 * _5491);\n    vec3 _5507 = world + (gn * _5496);\n    float _5509 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5570;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5524 = (float(k) + _5509) * 0.083333335816860198974609375;\n        vec3 _5532 = _5507 + (l * (_5524 * len));\n        vec4 _5538 = vec4(_5532, 1.0);\n        float _5543 = dot(fa_mesh_fs_params[28], _5538);\n        if (_5543 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5561 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(_5543);\n        float _5565 = _5561.x * 0.5;\n        float _5566 = _5565 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5570 = (_5561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5570 = 0.5 - (_5561.y * 0.5);\n        }\n        bool _5586 = _5566 < 0.0;\n        bool _5593;\n        if (!_5586)\n        {\n            _5593 = _5566 >= 1.0;\n        }\n        else\n        {\n            _5593 = _5586;\n        }\n        bool _5600;\n        if (!_5593)\n        {\n            _5600 = _5570 < 0.0;\n        }\n        else\n        {\n            _5600 = _5593;\n        }\n        bool _5607;\n        if (!_5600)\n        {\n            _5607 = _5570 >= 1.0;\n        }\n        else\n        {\n            _5607 = _5600;\n        }\n        if (_5607)\n        {\n            break;\n        }\n        vec4 _5631 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5566, _5570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5631.w < 0.5)\n        {\n            continue;\n        }\n        float _5649 = (dot(fa_mesh_fs_params[29].xyz, _5532) + fa_mesh_fs_params[29].w) - _5631.x;\n        if ((_5649 > _5496) && (_5649 < _5501))\n        {\n            occ = max(occ, (1.0 - (_5524 * _5524)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5566, 0.5 - _5565), min(_5570, 1.0 - _5570))));\n        }\n    }\n    return 1.0 - (occ * _5482);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5781 = fa_baked_keep(param);\n    if (_5781 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5807 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7998 = _5807.color;\n    float _7999 = _5807.attenuation;\n    float _8000 = _5807.shadow;\n    bool _5810 = _5807.type == 0;\n    if (_5810 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5807.direction;\n        float _5821 = fa_shadow_factor(param_5, param_6);\n        _8000 = _5821;\n        _7998 *= _5821;\n    }\n    else\n    {\n        bool _5832 = _5807.type != 0;\n        bool _5838;\n        if (_5832)\n        {\n            _5838 = _7999 > 0.0;\n        }\n        else\n        {\n            _5838 = _5832;\n        }\n        if (_5838)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5807.direction;\n            float _5857 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8000 = _5857;\n            _7998 *= _5857;\n        }\n    }\n    bool _5867 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5873;\n    if (_5867)\n    {\n        _5873 = _7999 > 0.0;\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    if (_5873)\n    {\n        float _5880;\n        if (_5810)\n        {\n            _5880 = 1000000000.0;\n        }\n        else\n        {\n            _5880 = _5807._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5807.direction;\n        float param_18 = _5880;\n        float _5898 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8000 *= _5898;\n        _7998 *= _5898;\n    }\n    float _5911 = _7999;\n    float _5912 = _5911 * _5781;\n    _7999 = _5912;\n    vec3 _5916 = _7998;\n    vec3 _5917 = _5916 * _5781;\n    _7998 = _5917;\n    return LightSample(_5807.direction, _5917, _5912, _8000, _5807._distance, _5807.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3121 = int(fa_shadows[25].x + 0.5);\n    float _3131 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3136 = _3121 > 0;\n    bool _3145;\n    if (_3136)\n    {\n        int param = _3121 - 1;\n        _3145 = _3131 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3145 = _3136;\n    }\n    if (_3145)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3151 = _3121 > 1;\n        bool _3158;\n        if (_3151)\n        {\n            _3158 = _3131 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3158 = _3151;\n        }\n        if (_3158)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3164 = _3121 > 2;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3131 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3177 = _3121 > 3;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3131 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5999 = ivec2(frag) & ivec2(3);\n    int _6002 = _5999.x;\n    int _6005 = _5999.y;\n    int _6006 = _6005 & 1;\n    int _6019 = _6005 >> 1;\n    return (float((4 * ((2 * ((_6002 & 1) ^ _6006)) + _6006)) + ((2 * ((_6002 >> 1) ^ _6019)) + _6019)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6042 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6042)\n    {\n        vec3 param = c;\n        vec3 _6047 = fa_linear_to_srgb(param);\n        c = _6047;\n    }\n    float _6052 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6057;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _6057 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6057 = 0.5;\n    }\n    c = floor((c * _6052) + vec3(_6057)) / vec3(_6052);\n    if (_6042)\n    {\n        vec3 param_2 = c;\n        vec3 _6083 = fa_srgb_to_linear(param_2);\n        c = _6083;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7612 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7612 = -_7612;\n    }\n    vec2 param = fa_uv;\n    vec2 _7200 = fa_retro_uv(param);\n    vec3 _7210 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface _7218 = fa_standard_surface(param_2);\n    vec3 _7651 = _7218.albedo;\n    float _7652 = _7218.alpha;\n    vec3 _7653 = _7218.normal;\n    float _7654 = _7218.metallic;\n    float _7655 = _7218.roughness;\n    float _7656 = _7218.occlusion;\n    vec3 _7657 = _7218.emission;\n    float _7658 = _7218.clearcoat;\n    float _7659 = _7218.clearcoat_roughness;\n    vec3 _7660 = _7218.sheen_color;\n    float _7661 = _7218.sheen_roughness;\n    float _7662 = _7218.anisotropy;\n    float _7663 = _7218.anisotropy_rotation;\n    float _7664 = _7218.specular;\n    float _7665 = _7218.ior;\n    vec3 _7666 = _7218.specular_color;\n    float _7667 = _7218.transmission;\n    float _7668 = _7218.thickness;\n    vec3 _7669 = _7218.attenuation_color;\n    float _7670 = _7218.attenuation_distance;\n    float _7671 = _7218.hair;\n    float _7672 = _7218.hair_shift;\n    float _7673 = _7218.hair_secondary_shift;\n    vec3 _7674 = _7218.hair_secondary_color;\n    float _7675 = _7218.hair_wrap;\n    vec2 _7676 = _7218.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface param_4 = _7218;\n    surface(param_3, param_4);\n    _7651 = param_4.albedo;\n    _7652 = param_4.alpha;\n    _7653 = param_4.normal;\n    _7654 = param_4.metallic;\n    _7655 = param_4.roughness;\n    _7656 = param_4.occlusion;\n    _7657 = param_4.emission;\n    _7658 = param_4.clearcoat;\n    _7659 = param_4.clearcoat_roughness;\n    _7660 = param_4.sheen_color;\n    _7661 = param_4.sheen_roughness;\n    _7662 = param_4.anisotropy;\n    _7663 = param_4.anisotropy_rotation;\n    _7664 = param_4.specular;\n    _7665 = param_4.ior;\n    _7666 = param_4.specular_color;\n    _7667 = param_4.transmission;\n    _7668 = param_4.thickness;\n    _7669 = param_4.attenuation_color;\n    _7670 = param_4.attenuation_distance;\n    _7671 = param_4.hair;\n    _7672 = param_4.hair_shift;\n    _7673 = param_4.hair_secondary_shift;\n    _7674 = param_4.hair_secondary_color;\n    _7675 = param_4.hair_wrap;\n    _7676 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _7612;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7651 = param_7;\n    _7653 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7651;\n    }\n    else\n    {\n        vec3 _7257 = _7653;\n        vec3 _7258 = normalize(_7257);\n        _7653 = _7258;\n        vec3 param_9 = _7258;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n        Surface param_11 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _7277 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7277; ln++)\n        {\n            int param_13 = ln;\n            int _7290 = fa_cl_light(param_13);\n            int param_14 = _7290;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _7290;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _7612;\n            LightSample _7306 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n            Surface param_19 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n            LightSample param_20 = _7306;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _7321 = result;\n    vec3 _7322 = _7321 + _7657;\n    result = _7322;\n    vec3 param_21 = _7322;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _7331 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7338;\n    if (!_7331)\n    {\n        _7338 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7338 = _7331;\n    }\n    if (_7338)\n    {\n        vec3 _7347 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7353 = dot(_7347, fa_mesh_fs_params[9].xyz);\n        bool _7357 = fa_mesh_fs_params[9].w > 0.5;\n        float _7358;\n        if (_7357)\n        {\n            _7358 = _7353;\n        }\n        else\n        {\n            _7358 = length(_7347);\n        }\n        float _7370 = _7358 - fa_mesh_fs_params[8].x;\n        if (_7370 > 0.0)\n        {\n            float _7379 = fa_mesh_fs_params[7].w * _7370;\n            float tau = _7379 * _7379;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7395;\n                if (_7357)\n                {\n                    _7395 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7353);\n                }\n                else\n                {\n                    _7395 = fa_mesh_fs_params[0].y;\n                }\n                float _7416 = mix(_7395, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7358, 0.0, 1.0));\n                float _7420 = fa_world_pos.y - _7416;\n                float _7425 = _7416 - fa_mesh_fs_params[8].z;\n                float _7430 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7433 = _7425 <= 0.0;\n                bool _7434 = !_7433;\n                bool _7440;\n                if (_7434)\n                {\n                    _7440 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7440 = _7433;\n                }\n                float _7441;\n                if (_7440)\n                {\n                    _7441 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7441 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0));\n                }\n                bool _7468;\n                if (_7434)\n                {\n                    _7468 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7468 = _7433;\n                }\n                float _7469;\n                if (_7468)\n                {\n                    _7469 = fa_mesh_fs_params[8].y * _7425;\n                }\n                else\n                {\n                    _7469 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7494 = _7430 <= 0.0;\n                bool _7501;\n                if (!_7494)\n                {\n                    _7501 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7501 = _7494;\n                }\n                float _7502;\n                if (_7501)\n                {\n                    _7502 = fa_mesh_fs_params[8].y * _7430;\n                }\n                else\n                {\n                    _7502 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7430, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7529;\n                if (abs(_7420) < 0.001000000047497451305389404296875)\n                {\n                    _7529 = _7441;\n                }\n                else\n                {\n                    _7529 = (_7502 - _7469) / _7420;\n                }\n                tau += (_7370 * max(_7529, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7358 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _7599 = fa_retro_depth(param_23);\n        result = _7599;\n    }\n    fa_frag_color = vec4(result, _7652);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_59",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_252",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2162",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _408 = int(fa_skin[0].y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    vec4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexID >= _427)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        vec4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexID) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _561 = tangent;\n    vec3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _274 = int(fa_skin[0].x);\n    if (_274 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _595.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 _624 = fa_retro_snap(param_6);\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4760[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5983;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5983 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5983 = uv;\n    }\n    return _5983;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1438 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1453;\n    if (!_1445)\n    {\n        _1453 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1453 = _1445;\n    }\n    bool _1460;\n    if (!_1453)\n    {\n        _1460 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1460 = _1453;\n    }\n    bool _1467;\n    if (!_1460)\n    {\n        _1467 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1467 = _1460;\n    }\n    if (_1467)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1477 = vec4(world_pos, 1.0);\n    float _1483 = dot(fa_mesh_fs_params[16], _1477);\n    if (!(_1483 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1505 = vec2(dot(fa_mesh_fs_params[14], _1477), dot(fa_mesh_fs_params[15], _1477)) / vec2(_1483);\n    int _1509 = int(fa_mesh_fs_params[18].x);\n    int _1513 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1513) + clamp(int(floor(((_1505.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1513 - 1)) * _1509)) + clamp(int(floor(((_1505.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1509 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1589 = fa_cluster_texel(param);\n    return ivec2(int(_1589.x), int(_1589.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5726 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5729 = fwidth(_5726);\n    bool _5732 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5739;\n    if (!_5732)\n    {\n        _5739 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5739 = _5732;\n    }\n    if (_5739)\n    {\n        fa_rt_slope = min(1.5 * _5729, 0.100000001490116119384765625 * _5726);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5755 = fa_cluster_lookup(param);\n    fa_cl_slot = _5755.x;\n    fa_cl_local = _5755.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5967 = fa_linear_to_srgb(param);\n        c = _5967;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5975 = fa_srgb_to_linear(param_1);\n            c = _5975;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    vec3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    vec3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    vec3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6115 = fa_tex_fix(param_2, param_3);\n    vec4 _8256 = base_t;\n    _8256.x = _6115.x;\n    _8256.y = _6115.y;\n    _8256.z = _6115.z;\n    base_t = _8256;\n    vec4 _6129 = (_8256 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _8018 = i.world_normal;\n    vec2 _8041 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6165 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6165 * 2.0) - vec3(1.0);\n        bool _6172 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6179;\n        if (_6172)\n        {\n            _6179 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6179 = _6172;\n        }\n        if (_6179)\n        {\n            _8041 = m.xy;\n        }\n        else\n        {\n            vec3 _6188 = m;\n            vec2 _6190 = _6188.xy * fa_mesh_fs_params[6].x;\n            vec3 _8264 = _6188;\n            _8264.x = _6190.x;\n            _8264.y = _6190.y;\n            m = _8264;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _8264;\n            _8018 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6220 = fa_tex_fix(param_12, param_13);\n    vec4 _8267 = mrt;\n    _8267.x = _6220.x;\n    _8267.y = _6220.y;\n    _8267.z = _6220.z;\n    mrt = _8267;\n    vec4 _6250 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6250.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6261 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6293 = fa_tex_fix(param_20, param_21);\n    float _8023 = fa_mesh_fs_params[20].x;\n    float _8024 = fa_mesh_fs_params[20].y;\n    float _8027 = fa_mesh_fs_params[20].z;\n    float _8026 = fa_mesh_fs_params[21].w;\n    float _8029 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _8023 *= _6261.y;\n            _8024 *= _6261.z;\n            _8026 *= _6250.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _8027 *= mrt.x;\n            _8029 *= mrt.w;\n        }\n    }\n    return Surface(_6129.xyz, _6129.w, _8018, clamp(fa_mesh_fs_params[5].x * _6220.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6220.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6261.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6293), _8023, _8024, fa_mesh_fs_params[21].xyz, _8026, _8027, fa_mesh_fs_params[20].w, _8029, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _8041);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1669 = rect.zw - rect.xy;\n    vec2 _1673 = _1669 * atlas;\n    vec2 _1677 = ddx * _1673;\n    vec2 _1681 = ddy * _1673;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1669), clamp(0.5 * log2(max(max(dot(_1677, _1677), dot(_1681, _1681)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1714 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    if (_1721)\n    {\n        return;\n    }\n    vec3 _1727 = dFdx(world_pos);\n    vec3 _1730 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1734 = fa_cluster_texel(param);\n    int _1738 = int(_1734.w);\n    if (_1738 < 1)\n    {\n        return;\n    }\n    int _1748 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1748;\n    vec4 _1752 = fa_light_texel(param_1);\n    vec2 _1755 = _1752.yz;\n    int _1759 = int(_1752.w);\n    int param_2 = _1748 + 1;\n    vec4 _1764 = fa_light_texel(param_2);\n    float _1765 = _1764.x;\n    int _1771 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1775 = int(_1734.z);\n    vec3 _2040;\n    for (int k = 0; k < _1738; k++)\n    {\n        int _1788 = _1775 + k;\n        int param_3 = _1759 + (_1788 >> 2);\n        int _1805 = (_1748 + 2) + (int(fa_light_texel(param_3)[_1788 & 3]) * 7);\n        int param_4 = _1805 + 6;\n        vec4 _1810 = fa_light_texel(param_4);\n        if (((int(_1810.w + 0.5) >> _1771) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1805;\n        vec4 _1825 = fa_light_texel(param_5);\n        int param_6 = _1805 + 1;\n        vec4 _1830 = fa_light_texel(param_6);\n        int param_7 = _1805 + 2;\n        vec4 _1835 = fa_light_texel(param_7);\n        vec3 _1838 = _1825.xyz;\n        float _1843 = dot(_1838, world_pos) + _1825.w;\n        vec3 _1845 = _1830.xyz;\n        float _1850 = dot(_1845, world_pos) + _1830.w;\n        vec3 _1852 = _1835.xyz;\n        float _1857 = dot(_1852, world_pos) + _1835.w;\n        bool _1862 = abs(_1843) > 0.5;\n        bool _1870;\n        if (!_1862)\n        {\n            _1870 = abs(_1850) > 0.5;\n        }\n        else\n        {\n            _1870 = _1862;\n        }\n        bool _1878;\n        if (!_1870)\n        {\n            _1878 = abs(_1857) > 0.5;\n        }\n        else\n        {\n            _1878 = _1870;\n        }\n        if (_1878)\n        {\n            continue;\n        }\n        float _1893 = clamp(dot(geo_normal, normalize(_1852)) * _1810.z, 0.0, 1.0);\n        if (_1893 <= 0.0)\n        {\n            continue;\n        }\n        float _1913 = (clamp((0.5 - abs(_1857)) * 10.0, 0.0, 1.0) * _1893) * _1810.x;\n        vec2 _1921 = vec2(_1843 + 0.5, 0.5 - _1850);\n        vec2 _1931 = vec2(dot(_1838, _1727), dot(_1845, _1727));\n        vec2 _1941 = vec2(dot(_1838, _1730), dot(_1845, _1730));\n        int param_8 = _1805 + 5;\n        vec4 _1946 = fa_light_texel(param_8);\n        int param_9 = _1805 + 3;\n        vec4 _1951 = fa_light_texel(param_9);\n        int param_10 = _1805 + 4;\n        vec4 _1956 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1946.xyz;\n        bool _1966 = _1951.z > _1951.x;\n        if (_1966)\n        {\n            vec4 param_11 = _1951;\n            vec2 param_12 = _1921;\n            vec2 param_13 = _1755;\n            vec2 param_14 = _1931;\n            vec2 param_15 = _1941;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1765 > 0.5) && (_1765 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1992 = fa_dc_to_linear(param_16);\n                vec4 _8118 = tx;\n                _8118.x = _1992.x;\n                _8118.y = _1992.y;\n                _8118.z = _1992.z;\n                tx = _8118;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1913 * tex_a) * _1946.w, 0.0, 1.0)));\n        if (_1956.z > _1956.x)\n        {\n            vec4 param_17 = _1956;\n            vec2 param_18 = _1921;\n            vec2 param_19 = _1755;\n            vec2 param_20 = _1931;\n            vec2 param_21 = _1941;\n            vec4 _2036 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1765 > 1.5)\n            {\n                vec3 param_22 = _2036.xyz;\n                vec3 _2046 = fa_dc_to_srgb(param_22);\n                _2040 = _2046;\n            }\n            else\n            {\n                _2040 = _2036.xyz;\n            }\n            vec3 _2055 = (_2040 * 2.0) - vec3(1.0);\n            vec2 _2060 = _2055.xy * _1810.y;\n            vec3 _2082 = (normalize(_1838) * _2060.x) + (normalize(_1845) * _2060.y);\n            vec3 _2085 = normalize(normal);\n            normal = normalize(mix(_2085, normalize((_2085 * max(_2055.z, 0.0500000007450580596923828125)) + (_2082 - (_2085 * dot(_2085, _2082)))), vec3(clamp(_1913 * (_1966 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3852 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3852;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4498 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4503 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4498 > 0.0005000000237487256526947021484375)\n    {\n        if (_4503)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4498;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4498;\n        }\n    }\n    bool _4554 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4554)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4585 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4585)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4503 || _4554) || _4585)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3872 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3875 = _3872.x;\n    float _3877 = _3872.z;\n    vec2 e = vec2(_3875, _3877);\n    if (_3872.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3877)) * ((_3875 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3875)) * ((_3877 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _6418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _6423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _6428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _6433 = fa_light_texel(param_3);\n    bool _6436 = _6433.z < 0.5;\n    bool _6444;\n    if (!_6436)\n    {\n        _6444 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _6444 = _6436;\n    }\n    if (_6444)\n    {\n        return vec3(0.0);\n    }\n    float _6451 = max(_6418.w, 9.9999997473787516355514526367188e-05);\n    vec3 _6454 = _6423.xyz;\n    vec3 _6458 = _6418.xyz;\n    vec3 _6462 = (fa_world_pos - _6458) / vec3(_6451);\n    vec3 _6471 = min(_6462 + vec3(0.5), (_6454 - vec3(0.5)) - _6462);\n    float _6480 = min(_6471.x, min(_6471.y, _6471.z));\n    if (!(_6480 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _6495 = _6454 - vec3(1.0);\n    vec3 _6496 = clamp(_6462, vec3(0.0), _6495);\n    vec3 _6504 = min(floor(_6496), max(_6454 - vec3(2.0), vec3(0.0)));\n    vec3 _6508 = _6496 - _6504;\n    vec3 _6519 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _6451));\n    int _6524 = int(_6428.y + 0.5);\n    float _6529 = 0.3257350027561187744140625 * n.y;\n    float _6533 = 0.3257350027561187744140625 * n.z;\n    float _6537 = 0.3257350027561187744140625 * n.x;\n    float _6544 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _6551 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _6560 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _6567 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _6580 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _6587 = 8 + int(_6433.w);\n    float _6614;\n    float _6627;\n    float _6641;\n    for (int k = 0; k < _6587; k++)\n    {\n        float _6600 = float(k & 1);\n        float _6604 = float((k >> 1) & 1);\n        float _6608 = float((k >> 2) & 1);\n        if (_6600 > 0.5)\n        {\n            _6614 = _6508.x;\n        }\n        else\n        {\n            _6614 = 1.0 - _6508.x;\n        }\n        if (_6604 > 0.5)\n        {\n            _6627 = _6508.y;\n        }\n        else\n        {\n            _6627 = 1.0 - _6508.y;\n        }\n        if (_6608 > 0.5)\n        {\n            _6641 = _6508.z;\n        }\n        else\n        {\n            _6641 = 1.0 - _6508.z;\n        }\n        float _6651 = (_6614 * _6627) * _6641;\n        if (!(_6651 > 0.0))\n        {\n            continue;\n        }\n        vec3 _6664 = min(_6504 + vec3(_6600, _6604, _6608), _6495);\n        int _6684 = int(((_6428.x + _6664.x) + (_6423.x * (_6664.y + (_6423.y * _6664.z)))) + 0.5);\n        vec2 _6699 = vec2(float(_6684 % _6524) * 10.0, 1024.0 + (float(_6684 / _6524) * 11.0));\n        vec2 param_4 = _6699 + vec2(9.5, 10.5);\n        vec4 _6707 = fa_gi_fetch(param_4);\n        bool _6710 = _6707.y < 0.5;\n        bool _6719;\n        if (!_6710)\n        {\n            _6719 = _6707.x > _6433.y;\n        }\n        else\n        {\n            _6719 = _6710;\n        }\n        if (_6719)\n        {\n            continue;\n        }\n        vec3 _6731 = _6519 - (_6458 + (_6664 * _6451));\n        float _6734 = length(_6731);\n        vec3 _6740 = _6731 / vec3(max(_6734, 9.9999997473787516355514526367188e-05));\n        float _6750 = max(9.9999997473787516355514526367188e-05, (dot(-_6740, n) + 1.0) * 0.5);\n        float w = _6651 * (_6750 * _6750);\n        vec3 param_5 = _6740;\n        vec2 param_6 = (_6699 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _6769 = fa_gi_fetch(param_6);\n        float _6776 = _6734 / max(_6428.z, 9.9999997473787516355514526367188e-05);\n        float _6779 = _6769.x;\n        if (_6776 > _6779)\n        {\n            float _6792 = max(_6769.y - (_6779 * _6779), 0.0);\n            float _6797 = _6776 - _6779;\n            float _6806 = _6792 / max(_6792 + (_6797 * _6797), 9.9999999600419720025001879548654e-13);\n            w *= ((_6806 * _6806) * _6806);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _6699 + vec2(0.5, 10.5);\n        vec2 param_8 = _6699 + vec2(1.5, 10.5);\n        vec2 param_9 = _6699 + vec2(2.5, 10.5);\n        vec2 param_10 = _6699 + vec2(3.5, 10.5);\n        vec2 param_11 = _6699 + vec2(4.5, 10.5);\n        vec2 param_12 = _6699 + vec2(5.5, 10.5);\n        vec2 param_13 = _6699 + vec2(6.5, 10.5);\n        vec2 param_14 = _6699 + vec2(7.5, 10.5);\n        vec2 param_15 = _6699 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _6529)) + (fa_gi_fetch(param_9).xyz * _6533)) + (fa_gi_fetch(param_10).xyz * _6537)) + (fa_gi_fetch(param_11).xyz * _6544)) + (fa_gi_fetch(param_12).xyz * _6551)) + (fa_gi_fetch(param_13).xyz * _6560)) + (fa_gi_fetch(param_14).xyz * _6567)) + (fa_gi_fetch(param_15).xyz * _6580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_6480 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _6932;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _6932 = _6433.x;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_6428.w * _6932);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _6956 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _6961 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _6966 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _6966) && (k < 8); k++)\n    {\n        int param = _6961 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _6956;\n        vec3 _6991 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6996 = param_3 * left;\n        acc += (_6991 * _6996);\n        left -= _6996;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _7025 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7025;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _7067 = vec4(fa_world_pos, 1.0);\n        vec2 _7086 = vec2(dot(fa_mesh_fs_params[26], _7067), dot(fa_mesh_fs_params[27], _7067)) / vec2(max(dot(fa_mesh_fs_params[28], _7067), 9.9999997473787516355514526367188e-05));\n        float _7095;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7095 = (_7086.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7095 = 0.5 - (_7086.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_7086.x * 0.5) + 0.5, _7095) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4685 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4693 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4696 = int(_4685);\n    int _4699 = int(_4693);\n    float _4709 = _4693 - float(_4699);\n    int _4764 = (_4696 * 9) + _4699;\n    int _4784 = ((_4696 + 1) * 9) + _4699;\n    return mix(mix(_4760[_4764], _4760[_4764 + 1], _4709), mix(_4760[_4784], _4760[_4784 + 1], _4709), _4685 - float(_4696));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _7842 = false;\n    float _7843 = 1.0;\n    float _7844 = 1.0;\n    float _7845 = 1.0;\n    float _7846 = 0.0;\n    float _7847 = 0.0;\n    float _7848 = 0.0;\n    float _7849 = 0.0;\n    float _7851 = 1.0;\n    bool _7852 = false;\n    vec3 _7853 = vec3(0.0);\n    float _7854 = 1.0;\n    float _7855 = 1.0;\n    float _7856 = 1.0;\n    float _7857 = 0.0;\n    float _7858 = 0.0;\n    vec3 _7859 = vec3(1.0, 0.0, 0.0);\n    vec3 _7860 = vec3(0.0, 0.0, 1.0);\n    float _7861 = 1.0;\n    float _7862 = 1.0;\n    bool _7863 = false;\n    float _7864 = 0.0;\n    vec3 _7865 = vec3(1.0, 0.0, 0.0);\n    float _7866 = 0.0;\n    float _7867 = 0.0;\n    vec3 _7868 = vec3(1.0);\n    float _7869 = 0.0;\n    float _4844 = clamp(s.specular, 0.0, 1.0);\n    float _4848 = clamp(s.ior, 1.0, 3.0);\n    bool _4853 = (_4844 != 1.0) || (_4848 != 1.5);\n    bool _4862;\n    if (!_4853)\n    {\n        _4862 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4862 = _4853;\n    }\n    if (_4862)\n    {\n        float _4870 = (_4848 - 1.0) / (_4848 + 1.0);\n        f0 = mix(min(vec3(_4870 * _4870) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4844, s.albedo, vec3(metallic));\n        _7843 = mix(_4844, 1.0, metallic);\n        _7842 = true;\n    }\n    float _4897 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4897 > 0.0)\n    {\n        float _4905 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7846 = _4897;\n        _7847 = _4905;\n        float _4912 = _4905 * _4905;\n        _7848 = _4912;\n        _7849 = _4912 * _4912;\n        float _4924 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7851 = _4924;\n        _7844 = 1.0 - (_4897 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4924, 0.0, 1.0), 5.0))));\n        _7842 = true;\n    }\n    vec3 _4943 = max(s.sheen_color, vec3(0.0));\n    float _4952 = max(_4943.x, max(_4943.y, _4943.z));\n    if (_4952 > 0.0)\n    {\n        float _4960 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7852 = true;\n        _7853 = _4943;\n        _7854 = _4960;\n        _7855 = _4960 * _4960;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4960;\n        float _4977 = fa_sheen_albedo(param, param_1);\n        _7857 = _4977;\n        _7856 = 1.0 - min(_4952 * _4977, 1.0);\n        _7842 = true;\n    }\n    _7845 = _7844 * _7856;\n    float _4996 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4996 != 0.0)\n    {\n        vec3 _5011 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5011;\n        if (dot(_5011, _5011) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5023 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5023.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5023.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5023.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5027 = t;\n        vec3 _5028 = normalize(_5027);\n        t = _5028;\n        vec3 _5053 = normalize((_5028 * cos(s.anisotropy_rotation)) + ((cross(n, _5028) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7859 = _5053;\n        _7860 = cross(n, _5053);\n        float _5063 = roughness * roughness;\n        float _5069 = mix(_5063, 1.0, _4996 * _4996);\n        bool _5071 = _4996 > 0.0;\n        _7861 = _5071 ? _5069 : _5063;\n        _7862 = _5071 ? _5063 : _5069;\n        _7858 = _4996;\n        _7842 = true;\n    }\n    float _5088 = clamp(s.hair, 0.0, 1.0);\n    if (_5088 > 0.0)\n    {\n        vec3 _5103 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5103;\n        if (dot(_5103, _5103) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5114 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5114.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5114.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5114.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5118 = t_1;\n        vec3 _5119 = normalize(_5118);\n        t_1 = _5119;\n        vec3 _5128 = cross(n, _5119) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7865 = normalize((t_1 * s.hair_flow.x) + (_5128 * s.hair_flow.y));\n        }\n        else\n        {\n            _7865 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5128 * sin(s.anisotropy_rotation)));\n        }\n        _7863 = true;\n        _7864 = _5088;\n        _7866 = clamp(s.hair_shift, -1.0, 1.0);\n        _7867 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7868 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _7869 = clamp(s.hair_wrap, 0.0, 1.0) * _5088;\n        _7842 = true;\n    }\n    return FaLayers(_7842, _7843, _7844, _7845, _7846, _7847, _7848, _7849, i.world_normal, _7851, _7852, _7853, _7854, _7855, _7856, _7857, _7858, _7859, _7860, _7861, _7862, _7863, _7864, _7865, _7866, _7867, _7868, _7869);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4649 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4652 = _4649.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4652 * _4652, exp2((-9.27999973297119140625) * ndv)) * _4652) + _4649.y)) + _4649.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4092 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4099 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4106 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4112 = dot(bx.xyz, d);\n    float _4116 = dot(by.xyz, d);\n    float _4120 = dot(bz.xyz, d);\n    float _4126;\n    if (_4112 > 9.9999999747524270787835121154785e-07)\n    {\n        _4126 = (1.0 - _4092) / _4112;\n    }\n    else\n    {\n        float _4140;\n        if (_4112 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4140 = ((-1.0) - _4092) / _4112;\n        }\n        else\n        {\n            _4140 = 1000000015047466219876688855040.0;\n        }\n        _4126 = _4140;\n    }\n    float tx = _4126;\n    float _4157;\n    if (_4116 > 9.9999999747524270787835121154785e-07)\n    {\n        _4157 = (1.0 - _4099) / _4116;\n    }\n    else\n    {\n        float _4170;\n        if (_4116 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4170 = ((-1.0) - _4099) / _4116;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0;\n        }\n        _4157 = _4170;\n    }\n    float ty = _4157;\n    float _4186;\n    if (_4120 > 9.9999999747524270787835121154785e-07)\n    {\n        _4186 = (1.0 - _4106) / _4120;\n    }\n    else\n    {\n        float _4199;\n        if (_4120 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4199 = ((-1.0) - _4106) / _4120;\n        }\n        else\n        {\n            _4199 = 1000000015047466219876688855040.0;\n        }\n        _4186 = _4199;\n    }\n    float _4211 = tx;\n    float _4214 = (_4211 > 0.0) ? _4211 : 1000000015047466219876688855040.0;\n    tx = _4214;\n    float _4215 = ty;\n    float _4218 = (_4215 > 0.0) ? _4215 : 1000000015047466219876688855040.0;\n    ty = _4218;\n    float _4228 = min(_4214, min(_4218, (_4186 > 0.0) ? _4186 : 1000000015047466219876688855040.0));\n    if (_4228 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4244 = (fa_world_pos + (d * _4228)) - posw.xyz;\n    vec3 _4249;\n    if (dot(_4244, _4244) > 1.0000000133514319600180897396058e-10)\n    {\n        _4249 = normalize(_4244);\n    }\n    else\n    {\n        _4249 = d;\n    }\n    return _4249;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0;\n    }\n    else\n    {\n        _3924 = res + 2.0;\n    }\n    float _3934;\n    if (lv == 0)\n    {\n        _3934 = 0.0;\n    }\n    else\n    {\n        _3934 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3924, _3934)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3980;\n    if (res > 64.5)\n    {\n        _3980 = 5.0;\n    }\n    else\n    {\n        _3980 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3995 = clamp(rough, 0.0, 1.0) * (_3980 - 1.0);\n    int _4002 = int(min(floor(_3995), _3980 - 2.0));\n    float _4007 = _3995 - float(_4002);\n    vec3 param = d;\n    vec2 _4011 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4002;\n    vec2 param_4 = _4011;\n    vec3 _4021 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4007 < 0.00200000009499490261077880859375)\n    {\n        return _4021;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4002 + 1;\n    vec2 param_8 = _4011;\n    return mix(_4021, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4007));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4267 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4271 = _4267 > 0.0005000000237487256526947021484375;\n    bool _4278;\n    if (_4271)\n    {\n        _4278 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float _4284 = rough * rough;\n        float _4315 = 0.60000002384185791015625 * _4284;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4284)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4315, 0.0500000007450580596923828125 + _4315, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4284 * 0.60000002384185791015625)) * _4267;\n    }\n    vec4 _4379;\n    vec4 _4400;\n    vec4 _4414;\n    vec4 _4428;\n    vec4 _4442;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4267;\n        bool _4369;\n        if (_4271)\n        {\n            _4369 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4369 = _4271;\n        }\n        bool run = _4369;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4379 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4379 = fa_mesh_fs_params[47];\n            }\n            origin = _4379.xy;\n            res = _4379.z;\n            wgt = _4379.w;\n            run = _4379.w > 0.0;\n            if (t == 1)\n            {\n                _4400 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4400 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4414 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4414 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4428 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4428 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4442 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4442 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4400;\n                vec4 param_2 = _4414;\n                vec4 param_3 = _4428;\n                vec4 param_4 = _4442;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5207 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5207, _5207) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5207), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5235;\n            if (L.aniso >= 0.0)\n            {\n                _5235 = L.b;\n            }\n            else\n            {\n                _5235 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5235, v), _5235), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5266 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5266.x) + (vec3(L.f90) * _5266.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5336 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5336.x) + _5336.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5387 = clamp(s.metallic, 0.0, 1.0);\n    float _5391 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5402 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5402;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5387;\n    float param_5 = _5391;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5387));\n    FaLayers _5419 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5419;\n    vec3 param_8 = _5402;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5391;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5696;\n    if (fa_lm.z > 0.5)\n    {\n        _5696 = 0.0;\n    }\n    else\n    {\n        _5696 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5707 = _5696 < 1.0;\n    bool _5713;\n    if (_5707)\n    {\n        int param = li;\n        _5713 = fa_light_baked(param);\n    }\n    else\n    {\n        _5713 = _5707;\n    }\n    return _5713 ? _5696 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _688 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _701 = (c - (ru * hx)) - p;\n        vec3 _707 = ru * (2.0 * hx);\n        float _713 = max(dot(_707, _707), 9.9999999392252902907785028219223e-09);\n        float _717 = dot(_701, _707);\n        float t = clamp((-_717) / _713, 0.0, 1.0);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06 * _713))\n            {\n                t = clamp(((dot(r, _701) * _732) - _717) / _738, 0.0, 1.0);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    vec3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0)\n        {\n            q = p + (r * _788);\n        }\n    }\n    vec3 _801 = q - c;\n    vec2 xy = vec2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10)\n    {\n        _623 = atan(_612, _608) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _623 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_623 - floor(_623)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _459 = abs(d);\n    float _461 = _459.x;\n    float _463 = _459.y;\n    bool _464 = _461 >= _463;\n    bool _472;\n    if (_464)\n    {\n        _472 = _461 >= _459.z;\n    }\n    else\n    {\n        _472 = _464;\n    }\n    int _473;\n    if (_472)\n    {\n        _473 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _487;\n        if (_463 >= _459.z)\n        {\n            _487 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _487 = (d.z > 0.0) ? 4 : 5;\n        }\n        _473 = _487;\n    }\n    return _473;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _854 = fa_light_base(param);\n    bool _858 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _854;\n    vec4 _862 = fa_light_texel(param_1);\n    int param_2 = _854 + 1;\n    vec4 _867 = fa_light_texel(param_2);\n    float _870 = _867.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _882 = _858 && (_870 > 2.5);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5;\n    vec3 l;\n    if (_884)\n    {\n        l = normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            vec4 _898 = fa_light_texel(param_3);\n            if (_898.z > 0.5)\n            {\n                int param_4 = _854 + 4;\n                vec4 _908 = fa_light_texel(param_4);\n                int param_5 = _854 + 5;\n                vec4 _913 = fa_light_texel(param_5);\n                vec2 param_6 = _898.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _943 = _862.xyz;\n        vec3 _945 = _943 - world_pos;\n        vec3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = max(_948 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _854 + 4;\n            vec4 _972 = fa_light_texel(param_9);\n            int param_10 = _854 + 5;\n            vec4 _977 = fa_light_texel(param_10);\n            int param_11 = _854 + 6;\n            vec4 _982 = fa_light_texel(param_11);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            vec3 _990 = normalize(fa_light_texel(param_12).xyz);\n            bool _992 = _983 > 1.5;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            vec3 r = vec3(0.0);\n            vec3 _1009 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-normalize(_1009), normalize(n));\n            }\n            vec3 param_13 = _943;\n            vec3 param_14 = _990;\n            vec3 param_15 = _972.xyz;\n            vec3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / vec3(max(_1057, 9.9999997473787516355514526367188e-05));\n        float _1071 = reach / max(_862.w, 0.001000000047497451305389404296875);\n        float _1077 = clamp(1.0 - (_1071 * _1071), 0.0, 1.0);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5;\n        if ((_870 > 1.5) && _1090)\n        {\n            int param_22 = _854 + 2;\n            vec4 _1098 = fa_light_texel(param_22);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            vec4 _1113 = fa_light_texel(param_23);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5)\n            {\n                cos_inner = mix(_1108, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5))\n        {\n            int param_24 = _854 + 6;\n            vec4 _1138 = fa_light_texel(param_24);\n            if (_1138.z > 0.5)\n            {\n                vec3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                vec3 _1160 = fa_light_texel(param_25).xyz;\n                vec3 _1164 = fa_light_texel(param_26).xyz;\n                vec3 _1173 = vec3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                vec3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1204 = vec2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / vec2(max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05));\n                int _1208 = _1177 / 3;\n                vec2 param_31 = _1138.xy + (vec2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1204.x), 0.5 - (0.5 * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _854 + 7;\n            vec4 _1238 = fa_light_texel(param_33);\n            if (_1238.z > 0.5)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                vec2 param_37 = _1238.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                vec4 _1285 = fa_light_texel(param_42);\n                int param_43 = _854 + 7;\n                vec4 _1290 = fa_light_texel(param_43);\n                bool _1293 = _1285.z > 0.5;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    vec4 _1307 = fa_light_texel(param_44);\n                    vec3 _1311 = normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    vec4 _1316 = fa_light_texel(param_45);\n                    int param_46 = _854 + 5;\n                    vec4 _1321 = fa_light_texel(param_46);\n                    if (_1293)\n                    {\n                        vec3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5 / max(dot(_1329, _1311) * (sqrt(max(1.0 - (_1336 * _1336), 0.0)) / max(_1336, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1285.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1329, _1316.xyz) * _1352), 0.5 - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1290.z > 0.5)\n                    {\n                        vec2 param_49 = _1290.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1311;\n                        vec3 param_52 = _1316.xyz;\n                        vec3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _7830 = _867.xyz * atten;\n    if (_858)\n    {\n        _7830 *= fa_light_tint;\n    }\n    int _1420;\n    if (_884)\n    {\n        _1420 = 0;\n    }\n    else\n    {\n        _1420 = ((_870 > 1.5) && (_870 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _7830, atten, 1.0, dist, _1420);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3394 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3397 = _3394.w > 0.5;\n    bool _3407;\n    if (_3397)\n    {\n        _3407 = abs(d - _3394.x) <= tol;\n    }\n    else\n    {\n        _3407 = _3397;\n    }\n    if (_3407)\n    {\n        best = min(best, mod(floor(_3394.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2209 = fa_shadow_depth(param, param_1);\n    float _2213;\n    if (conv.x < 0.5)\n    {\n        _2213 = _2209;\n    }\n    else\n    {\n        _2213 = (conv.y * conv.z) / (conv.z - (_2209 * (conv.z - conv.y)));\n    }\n    return _2213;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2259 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2265 = vec2(cos(_2259), sin(_2259));\n    vec2 dir = _2265;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2274;\n        if (k < 0.0)\n        {\n            _2274 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2274 = k;\n        }\n        float _2293 = clamp((_2274 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2312 = sqrt((float(i) + 0.5) * 0.0625) * _2293;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2312));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2326 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2326 < (zr - (_2312 * plane)))\n            {\n                sum += _2326;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2354 = sum / cnt;\n        float _2364;\n        if (k < 0.0)\n        {\n            _2364 = (-k) / max(_2354, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2364 = k;\n        }\n        radius = clamp(((max(zr - _2354, 0.0) * unit) * _2364) / texel_m, 1.5, 16.0);\n        dir = _2265;\n    }\n    float lit = 0.0;\n    int _2390 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2390; i_1++)\n    {\n        float _2409 = sqrt((float(i_1) + 0.5) / float(_2390)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2409));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2409 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2390);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2614 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2634 = fa_light_texel(param);\n    float _2635 = _2634.x;\n    if (_2635 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2644 = int(_2635 + 0.5);\n    int param_1 = _2644;\n    vec4 _2648 = fa_light_texel(param_1);\n    int param_2 = _2644 + 1;\n    vec4 _2653 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2656 = _2648.y;\n    if (_2656 > 0.0)\n    {\n        float _2673 = 1.0 - smoothstep(0.75 * _2656, _2656, length(world - fa_shadows[27].xyz));\n        fade = _2673;\n        if (_2673 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2648.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2697 = (_2644 + 2) + (face * 6);\n    int param_4 = _2697;\n    int param_5 = _2697 + 1;\n    int param_6 = _2697 + 3;\n    vec4 _2711 = fa_light_texel(param_6);\n    int param_7 = _2697 + 4;\n    vec4 _2716 = fa_light_texel(param_7);\n    int param_8 = _2697 + 5;\n    vec4 _2721 = fa_light_texel(param_8);\n    float _2733 = _2721.x * max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2738 = clamp(dot(n, l), 0.0, 1.0);\n    float _2761 = clamp(dot(n, _2711.xyz), -1.0, 1.0);\n    float _2780 = min(sqrt(1.0 - (_2761 * _2761)) / max(abs(dot(n, world - lpos)) / max(dot(_2711, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2783 = _2653.y;\n    float _2785;\n    if (_2783 > 0.0)\n    {\n        _2785 = _2783;\n    }\n    else\n    {\n        _2785 = 1.5 * _2733;\n    }\n    vec4 _2805 = vec4(world + (n * (_2785 * sqrt(1.0 - (_2738 * _2738)))), 1.0);\n    float _2809 = dot(_2711, _2805);\n    float _2812 = _2721.y;\n    if (_2809 < _2812)\n    {\n        return 1.0;\n    }\n    vec2 _2827 = vec2(dot(fa_light_texel(param_4), _2805), dot(fa_light_texel(param_5), _2805)) / vec2(_2809);\n    float _2829 = _2827.x;\n    bool _2832 = _2829 < _2716.x;\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2829 > _2716.z;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2827.y < _2716.y;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2859;\n    if (!_2850)\n    {\n        _2859 = _2827.y > _2716.w;\n    }\n    else\n    {\n        _2859 = _2850;\n    }\n    if (_2859)\n    {\n        return 1.0;\n    }\n    float _2865 = _2653.x;\n    float _2867;\n    if (_2865 > 0.0)\n    {\n        _2867 = _2865;\n    }\n    else\n    {\n        _2867 = 1.5 * _2733;\n    }\n    vec2 param_9 = _2827;\n    vec4 param_10 = _2716;\n    float param_11 = _2809 - (_2867 * (1.0 + (0.5 * _2780)));\n    float param_12 = _2733;\n    float param_13 = 1.0;\n    float param_14 = _2721.z * 0.25;\n    float param_15 = (_2733 * min(_2780, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2812, _2721.z);\n    int param_17 = int(_2648.z + 0.5);\n    float param_18 = _2648.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3427 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3433;\n    if (_3427)\n    {\n        _3433 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3433 = _3427;\n    }\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    if (_3439)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3451 = fa_light_texel(param);\n        float _3452 = _3451.z;\n        if (_3452 > 0.5)\n        {\n            traced = true;\n            float _3465 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3471 = ((0.00200000009499490261077880859375 * _3465) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3477 = vec4(world, 1.0);\n            float _3482 = dot(fa_mesh_fs_params[28], _3477);\n            if (_3482 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3499 = vec2(dot(fa_mesh_fs_params[26], _3477), dot(fa_mesh_fs_params[27], _3477)) / vec2(_3482);\n                float _3504 = (_3499.x * 0.5) + 0.5;\n                float _3508;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3508 = (_3499.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3508 = 0.5 - (_3499.y * 0.5);\n                }\n                bool _3524 = _3504 >= 0.0;\n                bool _3530;\n                if (_3524)\n                {\n                    _3530 = _3504 < 1.0;\n                }\n                else\n                {\n                    _3530 = _3524;\n                }\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3508 >= 0.0;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3508 < 1.0;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                if (_3542)\n                {\n                    ivec2 _3549 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3560 = clamp(ivec2(vec2(_3504, _3508) * fa_mesh_fs_params[24].zw), ivec2(0), _3549 - ivec2(1));\n                    float _3564;\n                    if (_3452 < 1.5)\n                    {\n                        _3564 = 1.0;\n                    }\n                    else\n                    {\n                        _3564 = (_3452 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3579 = texelFetch(fa_screen_tex_fa_shadow_smp, _3560, 0);\n                    bool _3582 = _3579.w > 0.5;\n                    bool _3592;\n                    if (_3582)\n                    {\n                        _3592 = abs(_3465 - _3579.x) <= _3471;\n                    }\n                    else\n                    {\n                        _3592 = _3582;\n                    }\n                    if (_3592)\n                    {\n                        best = mod(floor(_3579.z / _3564), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3560 + ivec2(-1);\n                        ivec2 param_2 = _3549;\n                        float param_3 = _3465;\n                        float param_4 = _3471;\n                        float param_5 = _3564;\n                        float param_6 = best;\n                        float _3618 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3618;\n                        ivec2 param_7 = _3560 + ivec2(0, -1);\n                        ivec2 param_8 = _3549;\n                        float param_9 = _3465;\n                        float param_10 = _3471;\n                        float param_11 = _3564;\n                        float param_12 = _3618;\n                        float _3633 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3633;\n                        ivec2 param_13 = _3560 + ivec2(1, -1);\n                        ivec2 param_14 = _3549;\n                        float param_15 = _3465;\n                        float param_16 = _3471;\n                        float param_17 = _3564;\n                        float param_18 = _3633;\n                        float _3648 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3648;\n                        ivec2 param_19 = _3560 + ivec2(-1, 0);\n                        ivec2 param_20 = _3549;\n                        float param_21 = _3465;\n                        float param_22 = _3471;\n                        float param_23 = _3564;\n                        float param_24 = _3648;\n                        float _3663 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3663;\n                        ivec2 param_25 = _3560 + ivec2(1, 0);\n                        ivec2 param_26 = _3549;\n                        float param_27 = _3465;\n                        float param_28 = _3471;\n                        float param_29 = _3564;\n                        float param_30 = _3663;\n                        float _3678 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3678;\n                        ivec2 param_31 = _3560 + ivec2(-1, 1);\n                        ivec2 param_32 = _3549;\n                        float param_33 = _3465;\n                        float param_34 = _3471;\n                        float param_35 = _3564;\n                        float param_36 = _3678;\n                        float _3693 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3693;\n                        ivec2 param_37 = _3560 + ivec2(0, 1);\n                        ivec2 param_38 = _3549;\n                        float param_39 = _3465;\n                        float param_40 = _3471;\n                        float param_41 = _3564;\n                        float param_42 = _3693;\n                        float _3708 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3708;\n                        ivec2 param_43 = _3560 + ivec2(1);\n                        ivec2 param_44 = _3549;\n                        float param_45 = _3465;\n                        float param_46 = _3471;\n                        float param_47 = _3564;\n                        float param_48 = _3708;\n                        float _3723 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3723;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3726 = !traced;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2152;\n    if (i == 0)\n    {\n        _2152 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2168;\n        if (i == 1)\n        {\n            _2168 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2176;\n            if (i == 2)\n            {\n                _2176 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2176 = fa_shadows[24].w;\n            }\n            _2168 = _2176;\n        }\n        _2152 = _2168;\n    }\n    return _2152;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2455 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2460 = clamp(dot(n, l), 0.0, 1.0);\n    float _2466 = sqrt(1.0 - (_2460 * _2460));\n    float _2474 = min(_2466 / max(_2460, 0.20000000298023223876953125), 4.0);\n    float _2479;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2479 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2479 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2504 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2479 * _2466)), 1.0);\n    float _2511 = _2504.x;\n    bool _2514 = _2511 < fa_shadows[ci * 1 + 16].x;\n    bool _2523;\n    if (!_2514)\n    {\n        _2523 = _2511 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2523 = _2514;\n    }\n    bool _2532;\n    if (!_2523)\n    {\n        _2532 = _2504.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2532 = _2523;\n    }\n    bool _2541;\n    if (!_2532)\n    {\n        _2541 = _2504.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2541 = _2532;\n    }\n    bool _2548;\n    if (!_2541)\n    {\n        _2548 = _2504.z > 1.0;\n    }\n    else\n    {\n        _2548 = _2541;\n    }\n    if (_2548)\n    {\n        return -1.0;\n    }\n    float _2556;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2556 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2556 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2504.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2504.z - ((_2556 * (1.0 + (0.5 * _2474))) / _2455);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2455;\n    float param_5 = _2455 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2474, 3.0)) * 0.5) / _2455;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2934 = int(fa_shadows[25].x + 0.5);\n    if (_2934 < 1)\n    {\n        return 1.0;\n    }\n    float _2949 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2934 - 1;\n    if (_2949 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2961 = _2934 > 1;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2949 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 1;\n    }\n    bool _2972 = _2934 > 2;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2949 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 2;\n    }\n    bool _2983 = _2934 > 3;\n    bool _2990;\n    if (_2983)\n    {\n        _2990 = _2949 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3001 = min(_2934, 4);\n    float _3042;\n    for (int c = ci; c < _3001; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3021 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3021;\n            break;\n        }\n        if (_3021 < 0.0)\n        {\n            continue;\n        }\n        s = _3021;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3042 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3042 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3061 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3042, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2949 - (fa_shadow_split_at(param_7) - _3061)) / _3061, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3093;\n        if ((ci + 1) < _2934)\n        {\n            _3093 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3093 = 1.0;\n        }\n        s = mix(s, _3093, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3201 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    if (_3207)\n    {\n        float _3221 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3229 = vec4(fa_world_pos, 1.0);\n        float _3235 = dot(fa_mesh_fs_params[28], _3229);\n        if (_3235 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3254 = vec2(dot(fa_mesh_fs_params[26], _3229), dot(fa_mesh_fs_params[27], _3229)) / vec2(_3235);\n            float _3259 = (_3254.x * 0.5) + 0.5;\n            float _3263;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3263 = (_3254.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3263 = 0.5 - (_3254.y * 0.5);\n            }\n            bool _3279 = _3259 >= 0.0;\n            bool _3285;\n            if (_3279)\n            {\n                _3285 = _3259 < 1.0;\n            }\n            else\n            {\n                _3285 = _3279;\n            }\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3263 >= 0.0;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3263 < 1.0;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            if (_3297)\n            {\n                vec4 _3322 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3259, _3263) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3325 = _3322.w > 0.5;\n                bool _3341;\n                if (_3325)\n                {\n                    _3341 = abs(_3221 - _3322.x) <= (((0.00200000009499490261077880859375 * _3221) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3341 = _3325;\n                }\n                if (_3341)\n                {\n                    rt_hit = true;\n                    rt_vis = _3322.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3348 = !rt_hit;\n    bool _3355;\n    if (!_3348)\n    {\n        _3355 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3355 = _3348;\n    }\n    if (_3355)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3371;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3371 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3371 = rt_vis;\n        }\n        return _3371;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5440 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5447;\n    if (!_5440)\n    {\n        _5447 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5447 = _5440;\n    }\n    if (_5447)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5460 = fa_light_texel(param);\n    float _5461 = _5460.y;\n    float len = _5461;\n    if (_5461 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5473 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5482 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5473);\n    if (_5482 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5488 = len;\n    float _5491 = min(_5488, 0.89999997615814208984375 * dist);\n    len = _5491;\n    float _5496 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5473);\n    float _5501 = _5496 + (0.5 * _5491);\n    vec3 _5507 = world + (gn * _5496);\n    float _5509 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5570;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5524 = (float(k) + _5509) * 0.083333335816860198974609375;\n        vec3 _5532 = _5507 + (l * (_5524 * len));\n        vec4 _5538 = vec4(_5532, 1.0);\n        float _5543 = dot(fa_mesh_fs_params[28], _5538);\n        if (_5543 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5561 = vec2(dot(fa_mesh_fs_params[26], _5538), dot(fa_mesh_fs_params[27], _5538)) / vec2(_5543);\n        float _5565 = _5561.x * 0.5;\n        float _5566 = _5565 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5570 = (_5561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5570 = 0.5 - (_5561.y * 0.5);\n        }\n        bool _5586 = _5566 < 0.0;\n        bool _5593;\n        if (!_5586)\n        {\n            _5593 = _5566 >= 1.0;\n        }\n        else\n        {\n            _5593 = _5586;\n        }\n        bool _5600;\n        if (!_5593)\n        {\n            _5600 = _5570 < 0.0;\n        }\n        else\n        {\n            _5600 = _5593;\n        }\n        bool _5607;\n        if (!_5600)\n        {\n            _5607 = _5570 >= 1.0;\n        }\n        else\n        {\n            _5607 = _5600;\n        }\n        if (_5607)\n        {\n            break;\n        }\n        vec4 _5631 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5566, _5570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5631.w < 0.5)\n        {\n            continue;\n        }\n        float _5649 = (dot(fa_mesh_fs_params[29].xyz, _5532) + fa_mesh_fs_params[29].w) - _5631.x;\n        if ((_5649 > _5496) && (_5649 < _5501))\n        {\n            occ = max(occ, (1.0 - (_5524 * _5524)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5566, 0.5 - _5565), min(_5570, 1.0 - _5570))));\n        }\n    }\n    return 1.0 - (occ * _5482);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5781 = fa_baked_keep(param);\n    if (_5781 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5807 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7998 = _5807.color;\n    float _7999 = _5807.attenuation;\n    float _8000 = _5807.shadow;\n    bool _5810 = _5807.type == 0;\n    if (_5810 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5807.direction;\n        float _5821 = fa_shadow_factor(param_5, param_6);\n        _8000 = _5821;\n        _7998 *= _5821;\n    }\n    else\n    {\n        bool _5832 = _5807.type != 0;\n        bool _5838;\n        if (_5832)\n        {\n            _5838 = _7999 > 0.0;\n        }\n        else\n        {\n            _5838 = _5832;\n        }\n        if (_5838)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5807.direction;\n            float _5857 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8000 = _5857;\n            _7998 *= _5857;\n        }\n    }\n    bool _5867 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5873;\n    if (_5867)\n    {\n        _5873 = _7999 > 0.0;\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    if (_5873)\n    {\n        float _5880;\n        if (_5810)\n        {\n            _5880 = 1000000000.0;\n        }\n        else\n        {\n            _5880 = _5807._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5807.direction;\n        float param_18 = _5880;\n        float _5898 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8000 *= _5898;\n        _7998 *= _5898;\n    }\n    float _5911 = _7999;\n    float _5912 = _5911 * _5781;\n    _7999 = _5912;\n    vec3 _5916 = _7998;\n    vec3 _5917 = _5916 * _5781;\n    _7998 = _5917;\n    return LightSample(_5807.direction, _5917, _5912, _8000, _5807._distance, _5807.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3121 = int(fa_shadows[25].x + 0.5);\n    float _3131 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3136 = _3121 > 0;\n    bool _3145;\n    if (_3136)\n    {\n        int param = _3121 - 1;\n        _3145 = _3131 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3145 = _3136;\n    }\n    if (_3145)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3151 = _3121 > 1;\n        bool _3158;\n        if (_3151)\n        {\n            _3158 = _3131 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3158 = _3151;\n        }\n        if (_3158)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3164 = _3121 > 2;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3131 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3177 = _3121 > 3;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3131 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5999 = ivec2(frag) & ivec2(3);\n    int _6002 = _5999.x;\n    int _6005 = _5999.y;\n    int _6006 = _6005 & 1;\n    int _6019 = _6005 >> 1;\n    return (float((4 * ((2 * ((_6002 & 1) ^ _6006)) + _6006)) + ((2 * ((_6002 >> 1) ^ _6019)) + _6019)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6042 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6042)\n    {\n        vec3 param = c;\n        vec3 _6047 = fa_linear_to_srgb(param);\n        c = _6047;\n    }\n    float _6052 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6057;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _6057 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6057 = 0.5;\n    }\n    c = floor((c * _6052) + vec3(_6057)) / vec3(_6052);\n    if (_6042)\n    {\n        vec3 param_2 = c;\n        vec3 _6083 = fa_srgb_to_linear(param_2);\n        c = _6083;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _7612 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7612 = -_7612;\n    }\n    vec2 param = fa_uv;\n    vec2 _7200 = fa_retro_uv(param);\n    vec3 _7210 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface _7218 = fa_standard_surface(param_2);\n    vec3 _7651 = _7218.albedo;\n    float _7652 = _7218.alpha;\n    vec3 _7653 = _7218.normal;\n    float _7654 = _7218.metallic;\n    float _7655 = _7218.roughness;\n    float _7656 = _7218.occlusion;\n    vec3 _7657 = _7218.emission;\n    float _7658 = _7218.clearcoat;\n    float _7659 = _7218.clearcoat_roughness;\n    vec3 _7660 = _7218.sheen_color;\n    float _7661 = _7218.sheen_roughness;\n    float _7662 = _7218.anisotropy;\n    float _7663 = _7218.anisotropy_rotation;\n    float _7664 = _7218.specular;\n    float _7665 = _7218.ior;\n    vec3 _7666 = _7218.specular_color;\n    float _7667 = _7218.transmission;\n    float _7668 = _7218.thickness;\n    vec3 _7669 = _7218.attenuation_color;\n    float _7670 = _7218.attenuation_distance;\n    float _7671 = _7218.hair;\n    float _7672 = _7218.hair_shift;\n    float _7673 = _7218.hair_secondary_shift;\n    vec3 _7674 = _7218.hair_secondary_color;\n    float _7675 = _7218.hair_wrap;\n    vec2 _7676 = _7218.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n    Surface param_4 = _7218;\n    surface(param_3, param_4);\n    _7651 = param_4.albedo;\n    _7652 = param_4.alpha;\n    _7653 = param_4.normal;\n    _7654 = param_4.metallic;\n    _7655 = param_4.roughness;\n    _7656 = param_4.occlusion;\n    _7657 = param_4.emission;\n    _7658 = param_4.clearcoat;\n    _7659 = param_4.clearcoat_roughness;\n    _7660 = param_4.sheen_color;\n    _7661 = param_4.sheen_roughness;\n    _7662 = param_4.anisotropy;\n    _7663 = param_4.anisotropy_rotation;\n    _7664 = param_4.specular;\n    _7665 = param_4.ior;\n    _7666 = param_4.specular_color;\n    _7667 = param_4.transmission;\n    _7668 = param_4.thickness;\n    _7669 = param_4.attenuation_color;\n    _7670 = param_4.attenuation_distance;\n    _7671 = param_4.hair;\n    _7672 = param_4.hair_shift;\n    _7673 = param_4.hair_secondary_shift;\n    _7674 = param_4.hair_secondary_color;\n    _7675 = param_4.hair_wrap;\n    _7676 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _7612;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7651 = param_7;\n    _7653 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _7651;\n    }\n    else\n    {\n        vec3 _7257 = _7653;\n        vec3 _7258 = normalize(_7257);\n        _7653 = _7258;\n        vec3 param_9 = _7258;\n        SurfaceInput param_10 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n        Surface param_11 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n        vec3 param_12 = fa_indirect_diffuse(param_9);\n        vec3 lit = ambient(param_10, param_11, param_12);\n        int _7277 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7277; ln++)\n        {\n            int param_13 = ln;\n            int _7290 = fa_cl_light(param_13);\n            int param_14 = _7290;\n            if (fa_baked_keep(param_14) <= 0.0)\n            {\n                continue;\n            }\n            int param_15 = _7290;\n            vec3 param_16 = fa_world_pos;\n            vec3 param_17 = _7612;\n            LightSample _7306 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput param_18 = SurfaceInput(fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing);\n            Surface param_19 = Surface(_7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676);\n            LightSample param_20 = _7306;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    vec3 _7321 = result;\n    vec3 _7322 = _7321 + _7657;\n    result = _7322;\n    vec3 param_21 = _7322;\n    vec3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _7331 = fa_mesh_fs_params[7].w > 0.0;\n    bool _7338;\n    if (!_7331)\n    {\n        _7338 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _7338 = _7331;\n    }\n    if (_7338)\n    {\n        vec3 _7347 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _7353 = dot(_7347, fa_mesh_fs_params[9].xyz);\n        bool _7357 = fa_mesh_fs_params[9].w > 0.5;\n        float _7358;\n        if (_7357)\n        {\n            _7358 = _7353;\n        }\n        else\n        {\n            _7358 = length(_7347);\n        }\n        float _7370 = _7358 - fa_mesh_fs_params[8].x;\n        if (_7370 > 0.0)\n        {\n            float _7379 = fa_mesh_fs_params[7].w * _7370;\n            float tau = _7379 * _7379;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _7395;\n                if (_7357)\n                {\n                    _7395 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _7353);\n                }\n                else\n                {\n                    _7395 = fa_mesh_fs_params[0].y;\n                }\n                float _7416 = mix(_7395, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _7358, 0.0, 1.0));\n                float _7420 = fa_world_pos.y - _7416;\n                float _7425 = _7416 - fa_mesh_fs_params[8].z;\n                float _7430 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _7433 = _7425 <= 0.0;\n                bool _7434 = !_7433;\n                bool _7440;\n                if (_7434)\n                {\n                    _7440 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7440 = _7433;\n                }\n                float _7441;\n                if (_7440)\n                {\n                    _7441 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _7441 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0));\n                }\n                bool _7468;\n                if (_7434)\n                {\n                    _7468 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7468 = _7433;\n                }\n                float _7469;\n                if (_7468)\n                {\n                    _7469 = fa_mesh_fs_params[8].y * _7425;\n                }\n                else\n                {\n                    _7469 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7425, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _7494 = _7430 <= 0.0;\n                bool _7501;\n                if (!_7494)\n                {\n                    _7501 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7501 = _7494;\n                }\n                float _7502;\n                if (_7501)\n                {\n                    _7502 = fa_mesh_fs_params[8].y * _7430;\n                }\n                else\n                {\n                    _7502 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _7430, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _7529;\n                if (abs(_7420) < 0.001000000047497451305389404296875)\n                {\n                    _7529 = _7441;\n                }\n                else\n                {\n                    _7529 = (_7502 - _7469) / _7420;\n                }\n                tau += (_7370 * max(_7529, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_7358 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_23 = result;\n        vec3 _7599 = fa_retro_depth(param_23);\n        result = _7599;\n    }\n    fa_frag_color = vec4(result, _7652);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_78",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_271",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
            "inst_name": "_2162",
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _531 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_531, 1.0);\n    fa_world_pos = _531;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_531 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_66",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_295",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _310 = int(fa_skin[0].y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    vec4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexID >= _329)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        vec4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexID) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _463 = tangent;\n    vec3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _103 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexID) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _585 = int(fa_skin[0].z);\n    if (_585 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _585;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _943 = _710.world_pos;\n    mat4 _714 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _721 = vec4(_943, 1.0);\n    fa_world_pos = _943;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _721;\n    vec4 _742 = fa_retro_snap(param_6);\n    vec2 param_7 = _710.uv;\n    vec4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_714 * _721).z;\n    fa_pre_r0 = vec3(_714[0].x, _714[1].x, _714[2].x);\n    fa_pre_r1 = vec3(_714[0].y, _714[1].y, _714[2].y);\n    fa_pre_r2 = vec3(_714[0].z, _714[1].z, _714[2].z);\n    gl_Position = _742;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_695)\n    {\n        vec4 _801 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _721).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_943 + (fa_prev_model() * _801).xyz) - (model * _801).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_96",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_307",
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
            "inst_name": "_691",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _829 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_829, 1.0);\n    fa_world_pos = _829;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_829 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_282",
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
            "inst_name": "_572",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _557 = int(fa_skin[0].y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    vec4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexID >= _576)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        vec4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexID) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _710 = tangent;\n    vec3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _309 = int(fa_skin[0].x);\n    if (_309 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexID >= _748)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexID) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _832 = int(fa_skin[0].z);\n    if (_832 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _832;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1207 = _952.world_pos;\n    mat4 _956 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _963 = vec4(_1207, 1.0);\n    fa_world_pos = _1207;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _963;\n    vec4 _984 = fa_retro_snap(param_6);\n    vec2 param_7 = _952.uv;\n    vec4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_956 * _963).z;\n    fa_pre_r0 = vec3(_956[0].x, _956[1].x, _956[2].x);\n    fa_pre_r1 = vec3(_956[0].y, _956[1].y, _956[2].y);\n    fa_pre_r2 = vec3(_956[0].z, _956[1].z, _956[2].z);\n    gl_Position = _984;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_937)\n    {\n        vec4 _1043 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _963).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1207 + (fa_prev_model() * _1043).xyz) - (model * _1043).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    vec4 _269 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _928, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_306",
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
            "inst_name": "_933",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    }
  }
}
