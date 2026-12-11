{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _348 = _230.world_pos;\n    fa_world_pos = _348;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_348, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4458[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5856;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5856 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5856 = uv;\n    }\n    return _5856;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1409 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1416;\n    if (!_1409)\n    {\n        _1416 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1416 = _1409;\n    }\n    bool _1424;\n    if (!_1416)\n    {\n        _1424 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1424 = _1416;\n    }\n    bool _1431;\n    if (!_1424)\n    {\n        _1431 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1431 = _1424;\n    }\n    bool _1438;\n    if (!_1431)\n    {\n        _1438 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1438 = _1431;\n    }\n    if (_1438)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1448 = vec4(world_pos, 1.0);\n    float _1454 = dot(fa_mesh_fs_params[16], _1448);\n    if (!(_1454 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1476 = vec2(dot(fa_mesh_fs_params[14], _1448), dot(fa_mesh_fs_params[15], _1448)) / vec2(_1454);\n    int _1480 = int(fa_mesh_fs_params[18].x);\n    int _1484 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1484) + clamp(int(floor(((_1476.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1484 - 1)) * _1480)) + clamp(int(floor(((_1476.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1480 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1560 = fa_cluster_texel(param);\n    return ivec2(int(_1560.x), int(_1560.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5438 = fwidth(_5435);\n    bool _5441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5448;\n    if (!_5441)\n    {\n        _5448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5448 = _5441;\n    }\n    if (_5448)\n    {\n        fa_rt_slope = min(1.5 * _5438, 0.100000001490116119384765625 * _5435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5464 = fa_cluster_lookup(param);\n    fa_cl_slot = _5464.x;\n    fa_cl_local = _5464.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5840 = fa_linear_to_srgb(param);\n        c = _5840;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5848 = fa_srgb_to_linear(param_1);\n            c = _5848;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _361;\n    if (i.front_facing)\n    {\n        _361 = i.world_normal;\n    }\n    else\n    {\n        _361 = -i.world_normal;\n    }\n    vec3 _385 = normalize(i.world_tangent.xyz - (_361 * dot(_361, i.world_tangent.xyz)));\n    vec3 _413 = normalize(((_385 * m.x) + ((cross(_361, _385) * i.world_tangent.w) * m.y)) + (_361 * m.z));\n    vec3 _416;\n    if (i.front_facing)\n    {\n        _416 = _413;\n    }\n    else\n    {\n        _416 = -_413;\n    }\n    return _416;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5988 = fa_tex_fix(param_2, param_3);\n    vec4 _7303 = base_t;\n    _7303.x = _5988.x;\n    _7303.y = _5988.y;\n    _7303.z = _5988.z;\n    base_t = _7303;\n    vec4 _6002 = (_7303 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7065 = i.world_normal;\n    vec2 _7088 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6038 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6038 * 2.0) - vec3(1.0);\n        bool _6045 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6052;\n        if (_6045)\n        {\n            _6052 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6052 = _6045;\n        }\n        if (_6052)\n        {\n            _7088 = m.xy;\n        }\n        else\n        {\n            vec3 _6061 = m;\n            vec2 _6063 = _6061.xy * fa_mesh_fs_params[6].x;\n            vec3 _7311 = _6061;\n            _7311.x = _6063.x;\n            _7311.y = _6063.y;\n            m = _7311;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _7311;\n            _7065 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6093 = fa_tex_fix(param_12, param_13);\n    vec4 _7314 = mrt;\n    _7314.x = _6093.x;\n    _7314.y = _6093.y;\n    _7314.z = _6093.z;\n    mrt = _7314;\n    vec4 _6123 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6123.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6134 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6166 = fa_tex_fix(param_20, param_21);\n    float _7070 = fa_mesh_fs_params[20].x;\n    float _7071 = fa_mesh_fs_params[20].y;\n    float _7074 = fa_mesh_fs_params[20].z;\n    float _7073 = fa_mesh_fs_params[21].w;\n    float _7076 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7070 *= _6134.y;\n            _7071 *= _6134.z;\n            _7073 *= _6123.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7074 *= mrt.x;\n            _7076 *= mrt.w;\n        }\n    }\n    return Surface(_6002.xyz, _6002.w, _7065, clamp(fa_mesh_fs_params[5].x * _6093.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6093.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6134.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6166), _7070, _7071, fa_mesh_fs_params[21].xyz, _7073, _7074, fa_mesh_fs_params[20].w, _7076, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _7088);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1640 = rect.zw - rect.xy;\n    vec2 _1644 = _1640 * atlas;\n    vec2 _1648 = ddx * _1644;\n    vec2 _1652 = ddy * _1644;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1640), clamp(0.5 * log2(max(max(dot(_1648, _1648), dot(_1652, _1652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1685 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    if (_1692)\n    {\n        return;\n    }\n    vec3 _1698 = dFdx(world_pos);\n    vec3 _1701 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1705 = fa_cluster_texel(param);\n    int _1709 = int(_1705.w);\n    if (_1709 < 1)\n    {\n        return;\n    }\n    int _1719 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1719;\n    vec4 _1723 = fa_light_texel(param_1);\n    vec2 _1726 = _1723.yz;\n    int _1730 = int(_1723.w);\n    int param_2 = _1719 + 1;\n    vec4 _1735 = fa_light_texel(param_2);\n    float _1736 = _1735.x;\n    int _1742 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1746 = int(_1705.z);\n    vec3 _2011;\n    for (int k = 0; k < _1709; k++)\n    {\n        int _1759 = _1746 + k;\n        int param_3 = _1730 + (_1759 >> 2);\n        int _1776 = (_1719 + 2) + (int(fa_light_texel(param_3)[_1759 & 3]) * 7);\n        int param_4 = _1776 + 6;\n        vec4 _1781 = fa_light_texel(param_4);\n        if (((int(_1781.w + 0.5) >> _1742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1776;\n        vec4 _1796 = fa_light_texel(param_5);\n        int param_6 = _1776 + 1;\n        vec4 _1801 = fa_light_texel(param_6);\n        int param_7 = _1776 + 2;\n        vec4 _1806 = fa_light_texel(param_7);\n        vec3 _1809 = _1796.xyz;\n        float _1814 = dot(_1809, world_pos) + _1796.w;\n        vec3 _1816 = _1801.xyz;\n        float _1821 = dot(_1816, world_pos) + _1801.w;\n        vec3 _1823 = _1806.xyz;\n        float _1828 = dot(_1823, world_pos) + _1806.w;\n        bool _1833 = abs(_1814) > 0.5;\n        bool _1841;\n        if (!_1833)\n        {\n            _1841 = abs(_1821) > 0.5;\n        }\n        else\n        {\n            _1841 = _1833;\n        }\n        bool _1849;\n        if (!_1841)\n        {\n            _1849 = abs(_1828) > 0.5;\n        }\n        else\n        {\n            _1849 = _1841;\n        }\n        if (_1849)\n        {\n            continue;\n        }\n        float _1864 = clamp(dot(geo_normal, normalize(_1823)) * _1781.z, 0.0, 1.0);\n        if (_1864 <= 0.0)\n        {\n            continue;\n        }\n        float _1884 = (clamp((0.5 - abs(_1828)) * 10.0, 0.0, 1.0) * _1864) * _1781.x;\n        vec2 _1892 = vec2(_1814 + 0.5, 0.5 - _1821);\n        vec2 _1902 = vec2(dot(_1809, _1698), dot(_1816, _1698));\n        vec2 _1912 = vec2(dot(_1809, _1701), dot(_1816, _1701));\n        int param_8 = _1776 + 5;\n        vec4 _1917 = fa_light_texel(param_8);\n        int param_9 = _1776 + 3;\n        vec4 _1922 = fa_light_texel(param_9);\n        int param_10 = _1776 + 4;\n        vec4 _1927 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1917.xyz;\n        bool _1937 = _1922.z > _1922.x;\n        if (_1937)\n        {\n            vec4 param_11 = _1922;\n            vec2 param_12 = _1892;\n            vec2 param_13 = _1726;\n            vec2 param_14 = _1902;\n            vec2 param_15 = _1912;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1736 > 0.5) && (_1736 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1963 = fa_dc_to_linear(param_16);\n                vec4 _7165 = tx;\n                _7165.x = _1963.x;\n                _7165.y = _1963.y;\n                _7165.z = _1963.z;\n                tx = _7165;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1884 * tex_a) * _1917.w, 0.0, 1.0)));\n        if (_1927.z > _1927.x)\n        {\n            vec4 param_17 = _1927;\n            vec2 param_18 = _1892;\n            vec2 param_19 = _1726;\n            vec2 param_20 = _1902;\n            vec2 param_21 = _1912;\n            vec4 _2007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1736 > 1.5)\n            {\n                vec3 param_22 = _2007.xyz;\n                vec3 _2017 = fa_dc_to_srgb(param_22);\n                _2011 = _2017;\n            }\n            else\n            {\n                _2011 = _2007.xyz;\n            }\n            vec3 _2026 = (_2011 * 2.0) - vec3(1.0);\n            vec2 _2031 = _2026.xy * _1781.y;\n            vec3 _2053 = (normalize(_1809) * _2031.x) + (normalize(_1816) * _2031.y);\n            vec3 _2056 = normalize(normal);\n            normal = normalize(mix(_2056, normalize((_2056 * max(_2026.z, 0.0500000007450580596923828125)) + (_2053 - (_2056 * dot(_2056, _2053)))), vec3(clamp(_1884 * (_1937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5405;\n    if (fa_lm.z > 0.5)\n    {\n        _5405 = 0.0;\n    }\n    else\n    {\n        _5405 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5416 = _5405 < 1.0;\n    bool _5422;\n    if (_5416)\n    {\n        int param = li;\n        _5422 = fa_light_baked(param);\n    }\n    else\n    {\n        _5422 = _5416;\n    }\n    return _5422 ? _5405 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _658 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _671 = (c - (ru * hx)) - p;\n        vec3 _677 = ru * (2.0 * hx);\n        float _683 = max(dot(_677, _677), 9.9999999392252902907785028219223e-09);\n        float _687 = dot(_671, _677);\n        float t = clamp((-_687) / _683, 0.0, 1.0);\n        if (_658)\n        {\n            float _702 = dot(r, _677);\n            float _708 = _683 - (_702 * _702);\n            if (abs(_708) > (9.9999997473787516355514526367188e-06 * _683))\n            {\n                t = clamp(((dot(r, _671) * _702) - _687) / _708, 0.0, 1.0);\n            }\n        }\n        return (p + _671) + (_677 * t);\n    }\n    vec3 q = p;\n    float _740 = dot(r, axis);\n    bool _748;\n    if (_658)\n    {\n        _748 = abs(_740) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _748 = _658;\n    }\n    if (_748)\n    {\n        float _758 = dot(c - p, axis) / _740;\n        if (_758 > 0.0)\n        {\n            q = p + (r * _758);\n        }\n    }\n    vec3 _771 = q - c;\n    vec2 xy = vec2(dot(_771, ru), dot(_771, uu));\n    if (shape > 0.5)\n    {\n        float _786 = length(xy);\n        if (_786 > hx)\n        {\n            xy *= (hx / _786);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _578 = dot(d, right);\n    float _582 = dot(d, up);\n    float _593;\n    if (((_578 * _578) + (_582 * _582)) > 1.0000000133514319600180897396058e-10)\n    {\n        _593 = atan(_582, _578) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _593 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_593 - floor(_593)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _428 = abs(d);\n    float _430 = _428.x;\n    float _432 = _428.y;\n    bool _433 = _430 >= _432;\n    bool _441;\n    if (_433)\n    {\n        _441 = _430 >= _428.z;\n    }\n    else\n    {\n        _441 = _433;\n    }\n    int _442;\n    if (_441)\n    {\n        _442 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _456;\n        if (_432 >= _428.z)\n        {\n            _456 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _456 = (d.z > 0.0) ? 4 : 5;\n        }\n        _442 = _456;\n    }\n    return _442;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _824 = fa_light_base(param);\n    bool _828 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _824;\n    vec4 _832 = fa_light_texel(param_1);\n    int param_2 = _824 + 1;\n    vec4 _837 = fa_light_texel(param_2);\n    float _840 = _837.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _852 = _828 && (_840 > 2.5);\n    fa_light_is_area = _852;\n    bool _854 = _840 < 0.5;\n    vec3 l;\n    if (_854)\n    {\n        l = normalize(_832.xyz);\n        if (_828)\n        {\n            int param_3 = _824 + 6;\n            vec4 _868 = fa_light_texel(param_3);\n            if (_868.z > 0.5)\n            {\n                int param_4 = _824 + 4;\n                vec4 _878 = fa_light_texel(param_4);\n                int param_5 = _824 + 5;\n                vec4 _883 = fa_light_texel(param_5);\n                vec2 param_6 = _868.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _878.xyz) * _878.w, (-dot(world_pos, _883.xyz)) * _883.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _913 = _832.xyz;\n        vec3 _915 = _913 - world_pos;\n        vec3 to_light = _915;\n        float _918 = length(_915);\n        float reach = _918;\n        bool front = true;\n        if (_852)\n        {\n            int param_8 = _824 + 7;\n            reach = max(_918 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _824 + 4;\n            vec4 _942 = fa_light_texel(param_9);\n            int param_10 = _824 + 5;\n            vec4 _947 = fa_light_texel(param_10);\n            int param_11 = _824 + 6;\n            vec4 _952 = fa_light_texel(param_11);\n            float _953 = _952.w;\n            int param_12 = _824 + 2;\n            vec3 _960 = normalize(fa_light_texel(param_12).xyz);\n            bool _962 = _953 > 1.5;\n            bool _970;\n            if (!_962)\n            {\n                _970 = dot(_960, to_light) < 0.0;\n            }\n            else\n            {\n                _970 = _962;\n            }\n            front = _970;\n            vec3 r = vec3(0.0);\n            vec3 _979 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _983 = dot(n, n) > 0.5;\n            bool _991;\n            if (_983)\n            {\n                _991 = dot(_979, _979) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _991 = _983;\n            }\n            if (_991)\n            {\n                r = reflect(-normalize(_979), normalize(n));\n            }\n            vec3 param_13 = _913;\n            vec3 param_14 = _960;\n            vec3 param_15 = _942.xyz;\n            vec3 param_16 = _947.xyz;\n            float param_17 = _942.w;\n            float param_18 = _947.w;\n            float param_19 = _953;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1027 = length(to_light);\n        dist = _1027;\n        l = to_light / vec3(max(_1027, 9.9999997473787516355514526367188e-05));\n        float _1041 = reach / max(_832.w, 0.001000000047497451305389404296875);\n        float _1047 = clamp(1.0 - (_1041 * _1041), 0.0, 1.0);\n        float _1049;\n        if (front)\n        {\n            _1049 = _1047 * _1047;\n        }\n        else\n        {\n            _1049 = 0.0;\n        }\n        atten = _1049;\n        bool _1060 = _840 < 2.5;\n        if ((_840 > 1.5) && _1060)\n        {\n            int param_22 = _824 + 2;\n            vec4 _1068 = fa_light_texel(param_22);\n            float _1078 = _1068.w;\n            int param_23 = _824 + 3;\n            vec4 _1083 = fa_light_texel(param_23);\n            float _1084 = _1083.x;\n            float cos_inner = _1084;\n            if (_1084 > 1.5)\n            {\n                cos_inner = mix(_1078, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1078, cos_inner, dot(-l, normalize(_1068.xyz)));\n        }\n        if (_828 && (_840 < 1.5))\n        {\n            int param_24 = _824 + 6;\n            vec4 _1108 = fa_light_texel(param_24);\n            if (_1108.z > 0.5)\n            {\n                vec3 _1116 = -to_light;\n                int param_25 = _824 + 4;\n                int param_26 = _824 + 5;\n                vec3 _1130 = fa_light_texel(param_25).xyz;\n                vec3 _1134 = fa_light_texel(param_26).xyz;\n                vec3 _1143 = vec3(dot(_1116, _1130), dot(_1116, _1134), dot(_1116, cross(_1130, _1134)));\n                vec3 param_27 = _1143;\n                int _1147 = fa_cube_face(param_27);\n                int param_28 = _1147;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1174 = vec2(dot(_1143, cross(param_29, param_30)), dot(_1143, param_30)) / vec2(max(dot(_1143, param_29), 9.9999997473787516355514526367188e-05));\n                int _1178 = _1147 / 3;\n                vec2 param_31 = _1108.xy + (vec2(float(_1147 - (_1178 * 3)), float(_1178)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1174.x), 0.5 - (0.5 * _1174.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _824 + 7;\n            vec4 _1208 = fa_light_texel(param_33);\n            if (_1208.z > 0.5)\n            {\n                int param_34 = _824 + 2;\n                int param_35 = _824 + 4;\n                int param_36 = _824 + 5;\n                vec2 param_37 = _1208.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_828 && _1060)\n            {\n                int param_42 = _824 + 6;\n                vec4 _1255 = fa_light_texel(param_42);\n                int param_43 = _824 + 7;\n                vec4 _1260 = fa_light_texel(param_43);\n                bool _1263 = _1255.z > 0.5;\n                bool _1270;\n                if (!_1263)\n                {\n                    _1270 = _1260.z > 0.5;\n                }\n                else\n                {\n                    _1270 = _1263;\n                }\n                if (_1270)\n                {\n                    int param_44 = _824 + 2;\n                    vec4 _1277 = fa_light_texel(param_44);\n                    vec3 _1281 = normalize(_1277.xyz);\n                    int param_45 = _824 + 4;\n                    vec4 _1286 = fa_light_texel(param_45);\n                    int param_46 = _824 + 5;\n                    vec4 _1291 = fa_light_texel(param_46);\n                    if (_1263)\n                    {\n                        vec3 _1299 = -to_light;\n                        float _1306 = _1277.w;\n                        float _1322 = 0.5 / max(dot(_1299, _1281) * (sqrt(max(1.0 - (_1306 * _1306), 0.0)) / max(_1306, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1255.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1299, _1286.xyz) * _1322), 0.5 - (dot(_1299, _1291.xyz) * _1322));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1260.z > 0.5)\n                    {\n                        vec2 param_49 = _1260.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1281;\n                        vec3 param_52 = _1286.xyz;\n                        vec3 param_53 = _1291.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6836 = _837.xyz * atten;\n    if (_828)\n    {\n        _6836 *= fa_light_tint;\n    }\n    int _1391;\n    if (_854)\n    {\n        _1391 = 0;\n    }\n    else\n    {\n        _1391 = ((_840 > 1.5) && (_840 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6836, atten, 1.0, dist, _1391);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5663 = n < 0;\n    bool _5670;\n    if (!_5663)\n    {\n        _5670 = n >= fa_light_count();\n    }\n    else\n    {\n        _5670 = _5663;\n    }\n    if (_5670)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5678 = fa_cl_light(param);\n    int param_1 = _5678;\n    float _5682 = fa_baked_keep(param_1);\n    if (_5682 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5678;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5698 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5698.direction, _5698.color * _5682, _5698.attenuation * _5682, _5698.shadow, _5698._distance, _5698.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3365 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3368 = _3365.w > 0.5;\n    bool _3378;\n    if (_3368)\n    {\n        _3378 = abs(d - _3365.x) <= tol;\n    }\n    else\n    {\n        _3378 = _3368;\n    }\n    if (_3378)\n    {\n        best = min(best, mod(floor(_3365.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2180 = fa_shadow_depth(param, param_1);\n    float _2184;\n    if (conv.x < 0.5)\n    {\n        _2184 = _2180;\n    }\n    else\n    {\n        _2184 = (conv.y * conv.z) / (conv.z - (_2180 * (conv.z - conv.y)));\n    }\n    return _2184;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2230 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2236 = vec2(cos(_2230), sin(_2230));\n    vec2 dir = _2236;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2245;\n        if (k < 0.0)\n        {\n            _2245 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2245 = k;\n        }\n        float _2264 = clamp((_2245 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2283 = sqrt((float(i) + 0.5) * 0.0625) * _2264;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2283));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2297 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2297 < (zr - (_2283 * plane)))\n            {\n                sum += _2297;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2325 = sum / cnt;\n        float _2335;\n        if (k < 0.0)\n        {\n            _2335 = (-k) / max(_2325, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2335 = k;\n        }\n        radius = clamp(((max(zr - _2325, 0.0) * unit) * _2335) / texel_m, 1.5, 16.0);\n        dir = _2236;\n    }\n    float lit = 0.0;\n    int _2361 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2361; i_1++)\n    {\n        float _2380 = sqrt((float(i_1) + 0.5) / float(_2361)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2380));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2380 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2361);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2585 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2592;\n    if (!_2585)\n    {\n        _2592 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2592 = _2585;\n    }\n    if (_2592)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2605 = fa_light_texel(param);\n    float _2606 = _2605.x;\n    if (_2606 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2615 = int(_2606 + 0.5);\n    int param_1 = _2615;\n    vec4 _2619 = fa_light_texel(param_1);\n    int param_2 = _2615 + 1;\n    vec4 _2624 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2627 = _2619.y;\n    if (_2627 > 0.0)\n    {\n        float _2644 = 1.0 - smoothstep(0.75 * _2627, _2627, length(world - fa_shadows[27].xyz));\n        fade = _2644;\n        if (_2644 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2619.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2668 = (_2615 + 2) + (face * 6);\n    int param_4 = _2668;\n    int param_5 = _2668 + 1;\n    int param_6 = _2668 + 3;\n    vec4 _2682 = fa_light_texel(param_6);\n    int param_7 = _2668 + 4;\n    vec4 _2687 = fa_light_texel(param_7);\n    int param_8 = _2668 + 5;\n    vec4 _2692 = fa_light_texel(param_8);\n    float _2704 = _2692.x * max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2732 = clamp(dot(n, _2682.xyz), -1.0, 1.0);\n    float _2751 = min(sqrt(1.0 - (_2732 * _2732)) / max(abs(dot(n, world - lpos)) / max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2754 = _2624.y;\n    float _2756;\n    if (_2754 > 0.0)\n    {\n        _2756 = _2754;\n    }\n    else\n    {\n        _2756 = 1.5 * _2704;\n    }\n    vec4 _2776 = vec4(world + (n * (_2756 * sqrt(1.0 - (_2709 * _2709)))), 1.0);\n    float _2780 = dot(_2682, _2776);\n    float _2783 = _2692.y;\n    if (_2780 < _2783)\n    {\n        return 1.0;\n    }\n    vec2 _2798 = vec2(dot(fa_light_texel(param_4), _2776), dot(fa_light_texel(param_5), _2776)) / vec2(_2780);\n    float _2800 = _2798.x;\n    bool _2803 = _2800 < _2687.x;\n    bool _2812;\n    if (!_2803)\n    {\n        _2812 = _2800 > _2687.z;\n    }\n    else\n    {\n        _2812 = _2803;\n    }\n    bool _2821;\n    if (!_2812)\n    {\n        _2821 = _2798.y < _2687.y;\n    }\n    else\n    {\n        _2821 = _2812;\n    }\n    bool _2830;\n    if (!_2821)\n    {\n        _2830 = _2798.y > _2687.w;\n    }\n    else\n    {\n        _2830 = _2821;\n    }\n    if (_2830)\n    {\n        return 1.0;\n    }\n    float _2836 = _2624.x;\n    float _2838;\n    if (_2836 > 0.0)\n    {\n        _2838 = _2836;\n    }\n    else\n    {\n        _2838 = 1.5 * _2704;\n    }\n    vec2 param_9 = _2798;\n    vec4 param_10 = _2687;\n    float param_11 = _2780 - (_2838 * (1.0 + (0.5 * _2751)));\n    float param_12 = _2704;\n    float param_13 = 1.0;\n    float param_14 = _2692.z * 0.25;\n    float param_15 = (_2704 * min(_2751, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2783, _2692.z);\n    int param_17 = int(_2619.z + 0.5);\n    float param_18 = _2619.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3398 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3404;\n    if (_3398)\n    {\n        _3404 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3404 = _3398;\n    }\n    bool _3410;\n    if (_3404)\n    {\n        _3410 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3410 = _3404;\n    }\n    if (_3410)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3422 = fa_light_texel(param);\n        float _3423 = _3422.z;\n        if (_3423 > 0.5)\n        {\n            traced = true;\n            float _3436 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3442 = ((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3448 = vec4(world, 1.0);\n            float _3453 = dot(fa_mesh_fs_params[28], _3448);\n            if (_3453 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3470 = vec2(dot(fa_mesh_fs_params[26], _3448), dot(fa_mesh_fs_params[27], _3448)) / vec2(_3453);\n                float _3475 = (_3470.x * 0.5) + 0.5;\n                float _3479;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3479 = (_3470.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3479 = 0.5 - (_3470.y * 0.5);\n                }\n                bool _3495 = _3475 >= 0.0;\n                bool _3501;\n                if (_3495)\n                {\n                    _3501 = _3475 < 1.0;\n                }\n                else\n                {\n                    _3501 = _3495;\n                }\n                bool _3507;\n                if (_3501)\n                {\n                    _3507 = _3479 >= 0.0;\n                }\n                else\n                {\n                    _3507 = _3501;\n                }\n                bool _3513;\n                if (_3507)\n                {\n                    _3513 = _3479 < 1.0;\n                }\n                else\n                {\n                    _3513 = _3507;\n                }\n                if (_3513)\n                {\n                    ivec2 _3520 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3531 = clamp(ivec2(vec2(_3475, _3479) * fa_mesh_fs_params[24].zw), ivec2(0), _3520 - ivec2(1));\n                    float _3535;\n                    if (_3423 < 1.5)\n                    {\n                        _3535 = 1.0;\n                    }\n                    else\n                    {\n                        _3535 = (_3423 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3550 = texelFetch(fa_screen_tex_fa_shadow_smp, _3531, 0);\n                    bool _3553 = _3550.w > 0.5;\n                    bool _3563;\n                    if (_3553)\n                    {\n                        _3563 = abs(_3436 - _3550.x) <= _3442;\n                    }\n                    else\n                    {\n                        _3563 = _3553;\n                    }\n                    if (_3563)\n                    {\n                        best = mod(floor(_3550.z / _3535), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3531 + ivec2(-1);\n                        ivec2 param_2 = _3520;\n                        float param_3 = _3436;\n                        float param_4 = _3442;\n                        float param_5 = _3535;\n                        float param_6 = best;\n                        float _3589 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3589;\n                        ivec2 param_7 = _3531 + ivec2(0, -1);\n                        ivec2 param_8 = _3520;\n                        float param_9 = _3436;\n                        float param_10 = _3442;\n                        float param_11 = _3535;\n                        float param_12 = _3589;\n                        float _3604 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3604;\n                        ivec2 param_13 = _3531 + ivec2(1, -1);\n                        ivec2 param_14 = _3520;\n                        float param_15 = _3436;\n                        float param_16 = _3442;\n                        float param_17 = _3535;\n                        float param_18 = _3604;\n                        float _3619 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3619;\n                        ivec2 param_19 = _3531 + ivec2(-1, 0);\n                        ivec2 param_20 = _3520;\n                        float param_21 = _3436;\n                        float param_22 = _3442;\n                        float param_23 = _3535;\n                        float param_24 = _3619;\n                        float _3634 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3634;\n                        ivec2 param_25 = _3531 + ivec2(1, 0);\n                        ivec2 param_26 = _3520;\n                        float param_27 = _3436;\n                        float param_28 = _3442;\n                        float param_29 = _3535;\n                        float param_30 = _3634;\n                        float _3649 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3649;\n                        ivec2 param_31 = _3531 + ivec2(-1, 1);\n                        ivec2 param_32 = _3520;\n                        float param_33 = _3436;\n                        float param_34 = _3442;\n                        float param_35 = _3535;\n                        float param_36 = _3649;\n                        float _3664 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3664;\n                        ivec2 param_37 = _3531 + ivec2(0, 1);\n                        ivec2 param_38 = _3520;\n                        float param_39 = _3436;\n                        float param_40 = _3442;\n                        float param_41 = _3535;\n                        float param_42 = _3664;\n                        float _3679 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3679;\n                        ivec2 param_43 = _3531 + ivec2(1);\n                        ivec2 param_44 = _3520;\n                        float param_45 = _3436;\n                        float param_46 = _3442;\n                        float param_47 = _3535;\n                        float param_48 = _3679;\n                        float _3694 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3694;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3697 = !traced;\n    bool _3704;\n    if (!_3697)\n    {\n        _3704 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3704 = _3697;\n    }\n    if (_3704)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2123;\n    if (i == 0)\n    {\n        _2123 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2139;\n        if (i == 1)\n        {\n            _2139 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2147;\n            if (i == 2)\n            {\n                _2147 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2147 = fa_shadows[24].w;\n            }\n            _2139 = _2147;\n        }\n        _2123 = _2139;\n    }\n    return _2123;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2426 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2431 = clamp(dot(n, l), 0.0, 1.0);\n    float _2437 = sqrt(1.0 - (_2431 * _2431));\n    float _2445 = min(_2437 / max(_2431, 0.20000000298023223876953125), 4.0);\n    float _2450;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2450 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2450 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2475 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2450 * _2437)), 1.0);\n    float _2482 = _2475.x;\n    bool _2485 = _2482 < fa_shadows[ci * 1 + 16].x;\n    bool _2494;\n    if (!_2485)\n    {\n        _2494 = _2482 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2494 = _2485;\n    }\n    bool _2503;\n    if (!_2494)\n    {\n        _2503 = _2475.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2503 = _2494;\n    }\n    bool _2512;\n    if (!_2503)\n    {\n        _2512 = _2475.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2512 = _2503;\n    }\n    bool _2519;\n    if (!_2512)\n    {\n        _2519 = _2475.z > 1.0;\n    }\n    else\n    {\n        _2519 = _2512;\n    }\n    if (_2519)\n    {\n        return -1.0;\n    }\n    float _2527;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2527 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2527 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2475.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2475.z - ((_2527 * (1.0 + (0.5 * _2445))) / _2426);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2426;\n    float param_5 = _2426 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2445, 3.0)) * 0.5) / _2426;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2905 = int(fa_shadows[25].x + 0.5);\n    if (_2905 < 1)\n    {\n        return 1.0;\n    }\n    float _2920 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2905 - 1;\n    if (_2920 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2932 = _2905 > 1;\n    bool _2939;\n    if (_2932)\n    {\n        _2939 = _2920 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2939 = _2932;\n    }\n    if (_2939)\n    {\n        ci = 1;\n    }\n    bool _2943 = _2905 > 2;\n    bool _2950;\n    if (_2943)\n    {\n        _2950 = _2920 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        ci = 2;\n    }\n    bool _2954 = _2905 > 3;\n    bool _2961;\n    if (_2954)\n    {\n        _2961 = _2920 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    if (_2961)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2972 = min(_2905, 4);\n    float _3013;\n    for (int c = ci; c < _2972; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2992 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2992;\n            break;\n        }\n        if (_2992 < 0.0)\n        {\n            continue;\n        }\n        s = _2992;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3013 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3013 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3032 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3013, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2920 - (fa_shadow_split_at(param_7) - _3032)) / _3032, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3064;\n        if ((ci + 1) < _2905)\n        {\n            _3064 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3064 = 1.0;\n        }\n        s = mix(s, _3064, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3172 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3178;\n    if (_3172)\n    {\n        _3178 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3178 = _3172;\n    }\n    if (_3178)\n    {\n        float _3192 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3200 = vec4(fa_world_pos, 1.0);\n        float _3206 = dot(fa_mesh_fs_params[28], _3200);\n        if (_3206 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3225 = vec2(dot(fa_mesh_fs_params[26], _3200), dot(fa_mesh_fs_params[27], _3200)) / vec2(_3206);\n            float _3230 = (_3225.x * 0.5) + 0.5;\n            float _3234;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3234 = (_3225.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3234 = 0.5 - (_3225.y * 0.5);\n            }\n            bool _3250 = _3230 >= 0.0;\n            bool _3256;\n            if (_3250)\n            {\n                _3256 = _3230 < 1.0;\n            }\n            else\n            {\n                _3256 = _3250;\n            }\n            bool _3262;\n            if (_3256)\n            {\n                _3262 = _3234 >= 0.0;\n            }\n            else\n            {\n                _3262 = _3256;\n            }\n            bool _3268;\n            if (_3262)\n            {\n                _3268 = _3234 < 1.0;\n            }\n            else\n            {\n                _3268 = _3262;\n            }\n            if (_3268)\n            {\n                vec4 _3293 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3230, _3234) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3296 = _3293.w > 0.5;\n                bool _3312;\n                if (_3296)\n                {\n                    _3312 = abs(_3192 - _3293.x) <= (((0.00200000009499490261077880859375 * _3192) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3312 = _3296;\n                }\n                if (_3312)\n                {\n                    rt_hit = true;\n                    rt_vis = _3293.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3319 = !rt_hit;\n    bool _3326;\n    if (!_3319)\n    {\n        _3326 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3326 = _3319;\n    }\n    if (_3326)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3342;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3342 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3342 = rt_vis;\n        }\n        return _3342;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5149 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5156;\n    if (!_5149)\n    {\n        _5156 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5156 = _5149;\n    }\n    if (_5156)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5169 = fa_light_texel(param);\n    float _5170 = _5169.y;\n    float len = _5170;\n    if (_5170 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5182 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5191 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5182);\n    if (_5191 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5197 = len;\n    float _5200 = min(_5197, 0.89999997615814208984375 * dist);\n    len = _5200;\n    float _5205 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5182);\n    float _5210 = _5205 + (0.5 * _5200);\n    vec3 _5216 = world + (gn * _5205);\n    float _5218 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5279;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5233 = (float(k) + _5218) * 0.083333335816860198974609375;\n        vec3 _5241 = _5216 + (l * (_5233 * len));\n        vec4 _5247 = vec4(_5241, 1.0);\n        float _5252 = dot(fa_mesh_fs_params[28], _5247);\n        if (_5252 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5270 = vec2(dot(fa_mesh_fs_params[26], _5247), dot(fa_mesh_fs_params[27], _5247)) / vec2(_5252);\n        float _5274 = _5270.x * 0.5;\n        float _5275 = _5274 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5279 = (_5270.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5279 = 0.5 - (_5270.y * 0.5);\n        }\n        bool _5295 = _5275 < 0.0;\n        bool _5302;\n        if (!_5295)\n        {\n            _5302 = _5275 >= 1.0;\n        }\n        else\n        {\n            _5302 = _5295;\n        }\n        bool _5309;\n        if (!_5302)\n        {\n            _5309 = _5279 < 0.0;\n        }\n        else\n        {\n            _5309 = _5302;\n        }\n        bool _5316;\n        if (!_5309)\n        {\n            _5316 = _5279 >= 1.0;\n        }\n        else\n        {\n            _5316 = _5309;\n        }\n        if (_5316)\n        {\n            break;\n        }\n        vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5275, _5279) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5340.w < 0.5)\n        {\n            continue;\n        }\n        float _5358 = (dot(fa_mesh_fs_params[29].xyz, _5241) + fa_mesh_fs_params[29].w) - _5340.x;\n        if ((_5358 > _5205) && (_5358 < _5210))\n        {\n            occ = max(occ, (1.0 - (_5233 * _5233)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5275, 0.5 - _5274), min(_5279, 1.0 - _5279))));\n        }\n    }\n    return 1.0 - (occ * _5191);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5490 = fa_baked_keep(param);\n    if (_5490 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5516 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7017 = _5516.color;\n    float _7018 = _5516.attenuation;\n    float _7019 = _5516.shadow;\n    bool _5519 = _5516.type == 0;\n    if (_5519 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5516.direction;\n        float _5530 = fa_shadow_factor(param_5, param_6);\n        _7019 = _5530;\n        _7017 *= _5530;\n    }\n    else\n    {\n        bool _5541 = _5516.type != 0;\n        bool _5547;\n        if (_5541)\n        {\n            _5547 = _7018 > 0.0;\n        }\n        else\n        {\n            _5547 = _5541;\n        }\n        if (_5547)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5516.direction;\n            float _5566 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7019 = _5566;\n            _7017 *= _5566;\n        }\n    }\n    bool _5576 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5582;\n    if (_5576)\n    {\n        _5582 = _7018 > 0.0;\n    }\n    else\n    {\n        _5582 = _5576;\n    }\n    if (_5582)\n    {\n        float _5589;\n        if (_5519)\n        {\n            _5589 = 1000000000.0;\n        }\n        else\n        {\n            _5589 = _5516._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5516.direction;\n        float param_18 = _5589;\n        float _5607 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7019 *= _5607;\n        _7017 *= _5607;\n    }\n    float _5620 = _7018;\n    float _5621 = _5620 * _5490;\n    _7018 = _5621;\n    vec3 _5625 = _7017;\n    vec3 _5626 = _5625 * _5490;\n    _7017 = _5626;\n    return LightSample(_5516.direction, _5626, _5621, _7019, _5516._distance, _5516.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5637 = n < 0;\n    bool _5644;\n    if (!_5637)\n    {\n        _5644 = n >= fa_light_count();\n    }\n    else\n    {\n        _5644 = _5637;\n    }\n    if (_5644)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5659 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5659;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4383 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4391 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4394 = int(_4383);\n    int _4397 = int(_4391);\n    float _4407 = _4391 - float(_4397);\n    int _4463 = (_4394 * 9) + _4397;\n    int _4483 = ((_4394 + 1) * 9) + _4397;\n    return mix(mix(_4458[_4463], _4458[_4463 + 1], _4407), mix(_4458[_4483], _4458[_4483 + 1], _4407), _4383 - float(_4394));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6848 = false;\n    float _6849 = 1.0;\n    float _6850 = 1.0;\n    float _6851 = 1.0;\n    float _6852 = 0.0;\n    float _6853 = 0.0;\n    float _6854 = 0.0;\n    float _6855 = 0.0;\n    float _6857 = 1.0;\n    bool _6858 = false;\n    vec3 _6859 = vec3(0.0);\n    float _6860 = 1.0;\n    float _6861 = 1.0;\n    float _6862 = 1.0;\n    float _6863 = 0.0;\n    float _6864 = 0.0;\n    vec3 _6865 = vec3(1.0, 0.0, 0.0);\n    vec3 _6866 = vec3(0.0, 0.0, 1.0);\n    float _6867 = 1.0;\n    float _6868 = 1.0;\n    bool _6869 = false;\n    float _6870 = 0.0;\n    vec3 _6871 = vec3(1.0, 0.0, 0.0);\n    float _6872 = 0.0;\n    float _6873 = 0.0;\n    vec3 _6874 = vec3(1.0);\n    float _6875 = 0.0;\n    float _4543 = clamp(s.specular, 0.0, 1.0);\n    float _4547 = clamp(s.ior, 1.0, 3.0);\n    bool _4552 = (_4543 != 1.0) || (_4547 != 1.5);\n    bool _4561;\n    if (!_4552)\n    {\n        _4561 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4561 = _4552;\n    }\n    if (_4561)\n    {\n        float _4569 = (_4547 - 1.0) / (_4547 + 1.0);\n        f0 = mix(min(vec3(_4569 * _4569) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4543, s.albedo, vec3(metallic));\n        _6849 = mix(_4543, 1.0, metallic);\n        _6848 = true;\n    }\n    float _4596 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4596 > 0.0)\n    {\n        float _4604 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6852 = _4596;\n        _6853 = _4604;\n        float _4611 = _4604 * _4604;\n        _6854 = _4611;\n        _6855 = _4611 * _4611;\n        float _4623 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6857 = _4623;\n        _6850 = 1.0 - (_4596 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4623, 0.0, 1.0), 5.0))));\n        _6848 = true;\n    }\n    vec3 _4642 = max(s.sheen_color, vec3(0.0));\n    float _4651 = max(_4642.x, max(_4642.y, _4642.z));\n    if (_4651 > 0.0)\n    {\n        float _4659 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6858 = true;\n        _6859 = _4642;\n        _6860 = _4659;\n        _6861 = _4659 * _4659;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4659;\n        float _4676 = fa_sheen_albedo(param, param_1);\n        _6863 = _4676;\n        _6862 = 1.0 - min(_4651 * _4676, 1.0);\n        _6848 = true;\n    }\n    _6851 = _6850 * _6862;\n    float _4695 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4695 != 0.0)\n    {\n        vec3 _4710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4710;\n        if (dot(_4710, _4710) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4722 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4722.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4722.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4722.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4726 = t;\n        vec3 _4727 = normalize(_4726);\n        t = _4727;\n        vec3 _4752 = normalize((_4727 * cos(s.anisotropy_rotation)) + ((cross(n, _4727) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6865 = _4752;\n        _6866 = cross(n, _4752);\n        float _4762 = roughness * roughness;\n        float _4768 = mix(_4762, 1.0, _4695 * _4695);\n        bool _4770 = _4695 > 0.0;\n        _6867 = _4770 ? _4768 : _4762;\n        _6868 = _4770 ? _4762 : _4768;\n        _6864 = _4695;\n        _6848 = true;\n    }\n    float _4787 = clamp(s.hair, 0.0, 1.0);\n    if (_4787 > 0.0)\n    {\n        vec3 _4802 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _4802;\n        if (dot(_4802, _4802) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_4813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4817 = t_1;\n        vec3 _4818 = normalize(_4817);\n        t_1 = _4818;\n        vec3 _4827 = cross(n, _4818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _6871 = normalize((t_1 * s.hair_flow.x) + (_4827 * s.hair_flow.y));\n        }\n        else\n        {\n            _6871 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_4827 * sin(s.anisotropy_rotation)));\n        }\n        _6869 = true;\n        _6870 = _4787;\n        _6872 = clamp(s.hair_shift, -1.0, 1.0);\n        _6873 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _6874 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _6875 = clamp(s.hair_wrap, 0.0, 1.0) * _4787;\n        _6848 = true;\n    }\n    return FaLayers(_6848, _6849, _6850, _6851, _6852, _6853, _6854, _6855, i.world_normal, _6857, _6858, _6859, _6860, _6861, _6862, _6863, _6864, _6865, _6866, _6867, _6868, _6869, _6870, _6871, _6872, _6873, _6874, _6875);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4347 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4350 = _4347.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4350 * _4350, exp2((-9.27999973297119140625) * ndv)) * _4350) + _4347.y)) + _4347.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3934 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3941 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3948 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3954 = dot(bx.xyz, d);\n    float _3958 = dot(by.xyz, d);\n    float _3962 = dot(bz.xyz, d);\n    float _3968;\n    if (_3954 > 9.9999999747524270787835121154785e-07)\n    {\n        _3968 = (1.0 - _3934) / _3954;\n    }\n    else\n    {\n        float _3982;\n        if (_3954 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3982 = ((-1.0) - _3934) / _3954;\n        }\n        else\n        {\n            _3982 = 1000000015047466219876688855040.0;\n        }\n        _3968 = _3982;\n    }\n    float tx = _3968;\n    float _3999;\n    if (_3958 > 9.9999999747524270787835121154785e-07)\n    {\n        _3999 = (1.0 - _3941) / _3958;\n    }\n    else\n    {\n        float _4012;\n        if (_3958 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4012 = ((-1.0) - _3941) / _3958;\n        }\n        else\n        {\n            _4012 = 1000000015047466219876688855040.0;\n        }\n        _3999 = _4012;\n    }\n    float ty = _3999;\n    float _4028;\n    if (_3962 > 9.9999999747524270787835121154785e-07)\n    {\n        _4028 = (1.0 - _3948) / _3962;\n    }\n    else\n    {\n        float _4041;\n        if (_3962 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4041 = ((-1.0) - _3948) / _3962;\n        }\n        else\n        {\n            _4041 = 1000000015047466219876688855040.0;\n        }\n        _4028 = _4041;\n    }\n    float _4053 = tx;\n    float _4056 = (_4053 > 0.0) ? _4053 : 1000000015047466219876688855040.0;\n    tx = _4056;\n    float _4057 = ty;\n    float _4060 = (_4057 > 0.0) ? _4057 : 1000000015047466219876688855040.0;\n    ty = _4060;\n    float _4070 = min(_4056, min(_4060, (_4028 > 0.0) ? _4028 : 1000000015047466219876688855040.0));\n    if (_4070 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4086 = (fa_world_pos + (d * _4070)) - posw.xyz;\n    vec3 _4091;\n    if (dot(_4086, _4086) > 1.0000000133514319600180897396058e-10)\n    {\n        _4091 = normalize(_4086);\n    }\n    else\n    {\n        _4091 = d;\n    }\n    return _4091;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3748 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3751 = _3748.x;\n    float _3753 = _3748.z;\n    vec2 e = vec2(_3751, _3753);\n    if (_3748.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3753)) * ((_3751 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3751)) * ((_3753 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = res + 2.0;\n    }\n    float _3810;\n    if (lv == 0)\n    {\n        _3810 = 0.0;\n    }\n    else\n    {\n        _3810 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3800, _3810)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3856;\n    if (res > 64.5)\n    {\n        _3856 = 5.0;\n    }\n    else\n    {\n        _3856 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3871 = clamp(rough, 0.0, 1.0) * (_3856 - 1.0);\n    int _3878 = int(min(floor(_3871), _3856 - 2.0));\n    float _3883 = _3871 - float(_3878);\n    vec3 param = d;\n    vec2 _3887 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3878;\n    vec2 param_4 = _3887;\n    vec3 _3897 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3883 < 0.00200000009499490261077880859375)\n    {\n        return _3897;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3878 + 1;\n    vec2 param_8 = _3887;\n    return mix(_3897, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3883));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4109 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4113 = _4109 > 0.0005000000237487256526947021484375;\n    bool _4120;\n    if (_4113)\n    {\n        _4120 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4120 = _4113;\n    }\n    if (_4120)\n    {\n        float _4126 = rough * rough;\n        float _4157 = 0.60000002384185791015625 * _4126;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4126)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4157, 0.0500000007450580596923828125 + _4157, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4126 * 0.60000002384185791015625)) * _4109;\n    }\n    vec4 _4223;\n    vec4 _4244;\n    vec4 _4258;\n    vec4 _4272;\n    vec4 _4286;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4109;\n        bool _4213;\n        if (_4113)\n        {\n            _4213 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4213 = _4113;\n        }\n        bool run = _4213;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4223 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4223 = fa_mesh_fs_params[47];\n            }\n            origin = _4223.xy;\n            res = _4223.z;\n            wgt = _4223.w;\n            run = _4223.w > 0.0;\n            if (t == 1)\n            {\n                _4244 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4244 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4258 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4258 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4272 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4272 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4286 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4286 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4244;\n                vec4 param_2 = _4258;\n                vec4 param_3 = _4272;\n                vec4 param_4 = _4286;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _4906 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4906, _4906) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_4906), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _4934;\n            if (L.aniso >= 0.0)\n            {\n                _4934 = L.b;\n            }\n            else\n            {\n                _4934 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_4934, v), _4934), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4965 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4965.x) + (vec3(L.f90) * _4965.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5035 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5035.x) + _5035.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5096 = clamp(s.metallic, 0.0, 1.0);\n    float _5100 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5111 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5111;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5096;\n    float param_5 = _5100;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5096));\n    FaLayers _5128 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5128;\n    vec3 param_8 = _5111;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5100;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5728 = fa_light_unshadowed(param, param_1);\n        float _5736 = dot(_5728.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5736 > bestPower)\n        {\n            bestPower = _5736;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5765 = fa_light(param_2, param_3);\n        float _5773;\n        if (dot(s.normal, _5765.direction) > 0.5)\n        {\n            _5773 = 1.0;\n        }\n        else\n        {\n            _5773 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5765.color) * _5773);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    float _3102 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3107 = _3092 > 0;\n    bool _3116;\n    if (_3107)\n    {\n        int param = _3092 - 1;\n        _3116 = _3102 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3122 = _3092 > 1;\n        bool _3129;\n        if (_3122)\n        {\n            _3129 = _3102 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3129 = _3122;\n        }\n        if (_3129)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3135 = _3092 > 2;\n        bool _3142;\n        if (_3135)\n        {\n            _3142 = _3102 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3142 = _3135;\n        }\n        if (_3142)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3148 = _3092 > 3;\n        bool _3155;\n        if (_3148)\n        {\n            _3155 = _3102 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3155 = _3148;\n        }\n        if (_3155)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5872 = ivec2(frag) & ivec2(3);\n    int _5875 = _5872.x;\n    int _5878 = _5872.y;\n    int _5879 = _5878 & 1;\n    int _5892 = _5878 >> 1;\n    return (float((4 * ((2 * ((_5875 & 1) ^ _5879)) + _5879)) + ((2 * ((_5875 >> 1) ^ _5892)) + _5892)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _5915 = fa_mesh_fs_params[54].z > 0.5;\n    if (_5915)\n    {\n        vec3 param = c;\n        vec3 _5920 = fa_linear_to_srgb(param);\n        c = _5920;\n    }\n    float _5925 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _5930;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _5930 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5930 = 0.5;\n    }\n    c = floor((c * _5925) + vec3(_5930)) / vec3(_5925);\n    if (_5915)\n    {\n        vec3 param_2 = c;\n        vec3 _5956 = fa_srgb_to_linear(param_2);\n        c = _5956;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6672 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6672 = -_6672;\n    }\n    vec2 param = fa_uv;\n    vec2 _6307 = fa_retro_uv(param);\n    vec3 _6317 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface _6325 = fa_standard_surface(param_2);\n    vec3 _6703 = _6325.albedo;\n    float _6704 = _6325.alpha;\n    vec3 _6705 = _6325.normal;\n    float _6706 = _6325.metallic;\n    float _6707 = _6325.roughness;\n    float _6708 = _6325.occlusion;\n    vec3 _6709 = _6325.emission;\n    float _6710 = _6325.clearcoat;\n    float _6711 = _6325.clearcoat_roughness;\n    vec3 _6712 = _6325.sheen_color;\n    float _6713 = _6325.sheen_roughness;\n    float _6714 = _6325.anisotropy;\n    float _6715 = _6325.anisotropy_rotation;\n    float _6716 = _6325.specular;\n    float _6717 = _6325.ior;\n    vec3 _6718 = _6325.specular_color;\n    float _6719 = _6325.transmission;\n    float _6720 = _6325.thickness;\n    vec3 _6721 = _6325.attenuation_color;\n    float _6722 = _6325.attenuation_distance;\n    float _6723 = _6325.hair;\n    float _6724 = _6325.hair_shift;\n    float _6725 = _6325.hair_secondary_shift;\n    vec3 _6726 = _6325.hair_secondary_color;\n    float _6727 = _6325.hair_wrap;\n    vec2 _6728 = _6325.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface param_4 = _6325;\n    surface(param_3, param_4);\n    _6703 = param_4.albedo;\n    _6704 = param_4.alpha;\n    _6705 = param_4.normal;\n    _6706 = param_4.metallic;\n    _6707 = param_4.roughness;\n    _6708 = param_4.occlusion;\n    _6709 = param_4.emission;\n    _6710 = param_4.clearcoat;\n    _6711 = param_4.clearcoat_roughness;\n    _6712 = param_4.sheen_color;\n    _6713 = param_4.sheen_roughness;\n    _6714 = param_4.anisotropy;\n    _6715 = param_4.anisotropy_rotation;\n    _6716 = param_4.specular;\n    _6717 = param_4.ior;\n    _6718 = param_4.specular_color;\n    _6719 = param_4.transmission;\n    _6720 = param_4.thickness;\n    _6721 = param_4.attenuation_color;\n    _6722 = param_4.attenuation_distance;\n    _6723 = param_4.hair;\n    _6724 = param_4.hair_shift;\n    _6725 = param_4.hair_secondary_shift;\n    _6726 = param_4.hair_secondary_color;\n    _6727 = param_4.hair_wrap;\n    _6728 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6672;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6703 = param_7;\n    _6705 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6703;\n    }\n    else\n    {\n        vec3 _6364 = _6705;\n        vec3 _6365 = normalize(_6364);\n        _6705 = _6365;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n        Surface param_10 = Surface(_6703, _6704, _6365, _6706, _6707, _6708, _6709, _6710, _6711, _6712, _6713, _6714, _6715, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728);\n        vec3 _6376 = lighting(param_9, param_10);\n        result = _6376;\n    }\n    vec3 _6380 = result;\n    vec3 _6381 = _6380 + _6709;\n    result = _6381;\n    vec3 param_11 = _6381;\n    vec3 param_12 = fa_world_pos;\n    result = fa_shadow_debug(param_11, param_12);\n    bool _6390 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6397;\n    if (!_6390)\n    {\n        _6397 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6397 = _6390;\n    }\n    if (_6397)\n    {\n        vec3 _6406 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6412 = dot(_6406, fa_mesh_fs_params[9].xyz);\n        bool _6416 = fa_mesh_fs_params[9].w > 0.5;\n        float _6417;\n        if (_6416)\n        {\n            _6417 = _6412;\n        }\n        else\n        {\n            _6417 = length(_6406);\n        }\n        float _6429 = _6417 - fa_mesh_fs_params[8].x;\n        if (_6429 > 0.0)\n        {\n            float _6438 = fa_mesh_fs_params[7].w * _6429;\n            float tau = _6438 * _6438;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6454;\n                if (_6416)\n                {\n                    _6454 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6412);\n                }\n                else\n                {\n                    _6454 = fa_mesh_fs_params[0].y;\n                }\n                float _6475 = mix(_6454, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6417, 0.0, 1.0));\n                float _6479 = fa_world_pos.y - _6475;\n                float _6484 = _6475 - fa_mesh_fs_params[8].z;\n                float _6489 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6492 = _6484 <= 0.0;\n                bool _6493 = !_6492;\n                bool _6499;\n                if (_6493)\n                {\n                    _6499 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6499 = _6492;\n                }\n                float _6500;\n                if (_6499)\n                {\n                    _6500 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6500 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0));\n                }\n                bool _6527;\n                if (_6493)\n                {\n                    _6527 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6527 = _6492;\n                }\n                float _6528;\n                if (_6527)\n                {\n                    _6528 = fa_mesh_fs_params[8].y * _6484;\n                }\n                else\n                {\n                    _6528 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6553 = _6489 <= 0.0;\n                bool _6560;\n                if (!_6553)\n                {\n                    _6560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6560 = _6553;\n                }\n                float _6561;\n                if (_6560)\n                {\n                    _6561 = fa_mesh_fs_params[8].y * _6489;\n                }\n                else\n                {\n                    _6561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6489, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6588;\n                if (abs(_6479) < 0.001000000047497451305389404296875)\n                {\n                    _6588 = _6500;\n                }\n                else\n                {\n                    _6588 = (_6561 - _6528) / _6479;\n                }\n                tau += (_6429 * max(_6588, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_6417 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_13 = result;\n        vec3 _6658 = fa_retro_depth(param_13);\n        result = _6658;\n    }\n    fa_frag_color = vec4(result, _6704);\n}\n\n",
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
            "inst_name": "_480",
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
            "inst_name": "_2133",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5779",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _284 = int(fa_skin[0].y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    vec4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexID >= _303)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        vec4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexID) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _437 = tangent;\n    vec3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _81 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _604 = _471.world_pos;\n    fa_world_pos = _604;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_604, 1.0);\n    vec4 _500 = fa_retro_snap(param_6);\n    vec2 param_7 = _471.uv;\n    vec4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4458[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5856;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5856 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5856 = uv;\n    }\n    return _5856;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1409 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1416;\n    if (!_1409)\n    {\n        _1416 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1416 = _1409;\n    }\n    bool _1424;\n    if (!_1416)\n    {\n        _1424 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1424 = _1416;\n    }\n    bool _1431;\n    if (!_1424)\n    {\n        _1431 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1431 = _1424;\n    }\n    bool _1438;\n    if (!_1431)\n    {\n        _1438 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1438 = _1431;\n    }\n    if (_1438)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1448 = vec4(world_pos, 1.0);\n    float _1454 = dot(fa_mesh_fs_params[16], _1448);\n    if (!(_1454 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1476 = vec2(dot(fa_mesh_fs_params[14], _1448), dot(fa_mesh_fs_params[15], _1448)) / vec2(_1454);\n    int _1480 = int(fa_mesh_fs_params[18].x);\n    int _1484 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1484) + clamp(int(floor(((_1476.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1484 - 1)) * _1480)) + clamp(int(floor(((_1476.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1480 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1560 = fa_cluster_texel(param);\n    return ivec2(int(_1560.x), int(_1560.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5438 = fwidth(_5435);\n    bool _5441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5448;\n    if (!_5441)\n    {\n        _5448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5448 = _5441;\n    }\n    if (_5448)\n    {\n        fa_rt_slope = min(1.5 * _5438, 0.100000001490116119384765625 * _5435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5464 = fa_cluster_lookup(param);\n    fa_cl_slot = _5464.x;\n    fa_cl_local = _5464.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5840 = fa_linear_to_srgb(param);\n        c = _5840;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5848 = fa_srgb_to_linear(param_1);\n            c = _5848;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _361;\n    if (i.front_facing)\n    {\n        _361 = i.world_normal;\n    }\n    else\n    {\n        _361 = -i.world_normal;\n    }\n    vec3 _385 = normalize(i.world_tangent.xyz - (_361 * dot(_361, i.world_tangent.xyz)));\n    vec3 _413 = normalize(((_385 * m.x) + ((cross(_361, _385) * i.world_tangent.w) * m.y)) + (_361 * m.z));\n    vec3 _416;\n    if (i.front_facing)\n    {\n        _416 = _413;\n    }\n    else\n    {\n        _416 = -_413;\n    }\n    return _416;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5988 = fa_tex_fix(param_2, param_3);\n    vec4 _7303 = base_t;\n    _7303.x = _5988.x;\n    _7303.y = _5988.y;\n    _7303.z = _5988.z;\n    base_t = _7303;\n    vec4 _6002 = (_7303 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7065 = i.world_normal;\n    vec2 _7088 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6038 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6038 * 2.0) - vec3(1.0);\n        bool _6045 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6052;\n        if (_6045)\n        {\n            _6052 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6052 = _6045;\n        }\n        if (_6052)\n        {\n            _7088 = m.xy;\n        }\n        else\n        {\n            vec3 _6061 = m;\n            vec2 _6063 = _6061.xy * fa_mesh_fs_params[6].x;\n            vec3 _7311 = _6061;\n            _7311.x = _6063.x;\n            _7311.y = _6063.y;\n            m = _7311;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _7311;\n            _7065 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6093 = fa_tex_fix(param_12, param_13);\n    vec4 _7314 = mrt;\n    _7314.x = _6093.x;\n    _7314.y = _6093.y;\n    _7314.z = _6093.z;\n    mrt = _7314;\n    vec4 _6123 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6123.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6134 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6166 = fa_tex_fix(param_20, param_21);\n    float _7070 = fa_mesh_fs_params[20].x;\n    float _7071 = fa_mesh_fs_params[20].y;\n    float _7074 = fa_mesh_fs_params[20].z;\n    float _7073 = fa_mesh_fs_params[21].w;\n    float _7076 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7070 *= _6134.y;\n            _7071 *= _6134.z;\n            _7073 *= _6123.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7074 *= mrt.x;\n            _7076 *= mrt.w;\n        }\n    }\n    return Surface(_6002.xyz, _6002.w, _7065, clamp(fa_mesh_fs_params[5].x * _6093.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6093.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6134.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6166), _7070, _7071, fa_mesh_fs_params[21].xyz, _7073, _7074, fa_mesh_fs_params[20].w, _7076, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _7088);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1640 = rect.zw - rect.xy;\n    vec2 _1644 = _1640 * atlas;\n    vec2 _1648 = ddx * _1644;\n    vec2 _1652 = ddy * _1644;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1640), clamp(0.5 * log2(max(max(dot(_1648, _1648), dot(_1652, _1652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1685 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    if (_1692)\n    {\n        return;\n    }\n    vec3 _1698 = dFdx(world_pos);\n    vec3 _1701 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1705 = fa_cluster_texel(param);\n    int _1709 = int(_1705.w);\n    if (_1709 < 1)\n    {\n        return;\n    }\n    int _1719 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1719;\n    vec4 _1723 = fa_light_texel(param_1);\n    vec2 _1726 = _1723.yz;\n    int _1730 = int(_1723.w);\n    int param_2 = _1719 + 1;\n    vec4 _1735 = fa_light_texel(param_2);\n    float _1736 = _1735.x;\n    int _1742 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1746 = int(_1705.z);\n    vec3 _2011;\n    for (int k = 0; k < _1709; k++)\n    {\n        int _1759 = _1746 + k;\n        int param_3 = _1730 + (_1759 >> 2);\n        int _1776 = (_1719 + 2) + (int(fa_light_texel(param_3)[_1759 & 3]) * 7);\n        int param_4 = _1776 + 6;\n        vec4 _1781 = fa_light_texel(param_4);\n        if (((int(_1781.w + 0.5) >> _1742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1776;\n        vec4 _1796 = fa_light_texel(param_5);\n        int param_6 = _1776 + 1;\n        vec4 _1801 = fa_light_texel(param_6);\n        int param_7 = _1776 + 2;\n        vec4 _1806 = fa_light_texel(param_7);\n        vec3 _1809 = _1796.xyz;\n        float _1814 = dot(_1809, world_pos) + _1796.w;\n        vec3 _1816 = _1801.xyz;\n        float _1821 = dot(_1816, world_pos) + _1801.w;\n        vec3 _1823 = _1806.xyz;\n        float _1828 = dot(_1823, world_pos) + _1806.w;\n        bool _1833 = abs(_1814) > 0.5;\n        bool _1841;\n        if (!_1833)\n        {\n            _1841 = abs(_1821) > 0.5;\n        }\n        else\n        {\n            _1841 = _1833;\n        }\n        bool _1849;\n        if (!_1841)\n        {\n            _1849 = abs(_1828) > 0.5;\n        }\n        else\n        {\n            _1849 = _1841;\n        }\n        if (_1849)\n        {\n            continue;\n        }\n        float _1864 = clamp(dot(geo_normal, normalize(_1823)) * _1781.z, 0.0, 1.0);\n        if (_1864 <= 0.0)\n        {\n            continue;\n        }\n        float _1884 = (clamp((0.5 - abs(_1828)) * 10.0, 0.0, 1.0) * _1864) * _1781.x;\n        vec2 _1892 = vec2(_1814 + 0.5, 0.5 - _1821);\n        vec2 _1902 = vec2(dot(_1809, _1698), dot(_1816, _1698));\n        vec2 _1912 = vec2(dot(_1809, _1701), dot(_1816, _1701));\n        int param_8 = _1776 + 5;\n        vec4 _1917 = fa_light_texel(param_8);\n        int param_9 = _1776 + 3;\n        vec4 _1922 = fa_light_texel(param_9);\n        int param_10 = _1776 + 4;\n        vec4 _1927 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1917.xyz;\n        bool _1937 = _1922.z > _1922.x;\n        if (_1937)\n        {\n            vec4 param_11 = _1922;\n            vec2 param_12 = _1892;\n            vec2 param_13 = _1726;\n            vec2 param_14 = _1902;\n            vec2 param_15 = _1912;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1736 > 0.5) && (_1736 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1963 = fa_dc_to_linear(param_16);\n                vec4 _7165 = tx;\n                _7165.x = _1963.x;\n                _7165.y = _1963.y;\n                _7165.z = _1963.z;\n                tx = _7165;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1884 * tex_a) * _1917.w, 0.0, 1.0)));\n        if (_1927.z > _1927.x)\n        {\n            vec4 param_17 = _1927;\n            vec2 param_18 = _1892;\n            vec2 param_19 = _1726;\n            vec2 param_20 = _1902;\n            vec2 param_21 = _1912;\n            vec4 _2007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1736 > 1.5)\n            {\n                vec3 param_22 = _2007.xyz;\n                vec3 _2017 = fa_dc_to_srgb(param_22);\n                _2011 = _2017;\n            }\n            else\n            {\n                _2011 = _2007.xyz;\n            }\n            vec3 _2026 = (_2011 * 2.0) - vec3(1.0);\n            vec2 _2031 = _2026.xy * _1781.y;\n            vec3 _2053 = (normalize(_1809) * _2031.x) + (normalize(_1816) * _2031.y);\n            vec3 _2056 = normalize(normal);\n            normal = normalize(mix(_2056, normalize((_2056 * max(_2026.z, 0.0500000007450580596923828125)) + (_2053 - (_2056 * dot(_2056, _2053)))), vec3(clamp(_1884 * (_1937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5405;\n    if (fa_lm.z > 0.5)\n    {\n        _5405 = 0.0;\n    }\n    else\n    {\n        _5405 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5416 = _5405 < 1.0;\n    bool _5422;\n    if (_5416)\n    {\n        int param = li;\n        _5422 = fa_light_baked(param);\n    }\n    else\n    {\n        _5422 = _5416;\n    }\n    return _5422 ? _5405 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _658 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _671 = (c - (ru * hx)) - p;\n        vec3 _677 = ru * (2.0 * hx);\n        float _683 = max(dot(_677, _677), 9.9999999392252902907785028219223e-09);\n        float _687 = dot(_671, _677);\n        float t = clamp((-_687) / _683, 0.0, 1.0);\n        if (_658)\n        {\n            float _702 = dot(r, _677);\n            float _708 = _683 - (_702 * _702);\n            if (abs(_708) > (9.9999997473787516355514526367188e-06 * _683))\n            {\n                t = clamp(((dot(r, _671) * _702) - _687) / _708, 0.0, 1.0);\n            }\n        }\n        return (p + _671) + (_677 * t);\n    }\n    vec3 q = p;\n    float _740 = dot(r, axis);\n    bool _748;\n    if (_658)\n    {\n        _748 = abs(_740) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _748 = _658;\n    }\n    if (_748)\n    {\n        float _758 = dot(c - p, axis) / _740;\n        if (_758 > 0.0)\n        {\n            q = p + (r * _758);\n        }\n    }\n    vec3 _771 = q - c;\n    vec2 xy = vec2(dot(_771, ru), dot(_771, uu));\n    if (shape > 0.5)\n    {\n        float _786 = length(xy);\n        if (_786 > hx)\n        {\n            xy *= (hx / _786);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _578 = dot(d, right);\n    float _582 = dot(d, up);\n    float _593;\n    if (((_578 * _578) + (_582 * _582)) > 1.0000000133514319600180897396058e-10)\n    {\n        _593 = atan(_582, _578) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _593 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_593 - floor(_593)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _428 = abs(d);\n    float _430 = _428.x;\n    float _432 = _428.y;\n    bool _433 = _430 >= _432;\n    bool _441;\n    if (_433)\n    {\n        _441 = _430 >= _428.z;\n    }\n    else\n    {\n        _441 = _433;\n    }\n    int _442;\n    if (_441)\n    {\n        _442 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _456;\n        if (_432 >= _428.z)\n        {\n            _456 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _456 = (d.z > 0.0) ? 4 : 5;\n        }\n        _442 = _456;\n    }\n    return _442;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _824 = fa_light_base(param);\n    bool _828 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _824;\n    vec4 _832 = fa_light_texel(param_1);\n    int param_2 = _824 + 1;\n    vec4 _837 = fa_light_texel(param_2);\n    float _840 = _837.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _852 = _828 && (_840 > 2.5);\n    fa_light_is_area = _852;\n    bool _854 = _840 < 0.5;\n    vec3 l;\n    if (_854)\n    {\n        l = normalize(_832.xyz);\n        if (_828)\n        {\n            int param_3 = _824 + 6;\n            vec4 _868 = fa_light_texel(param_3);\n            if (_868.z > 0.5)\n            {\n                int param_4 = _824 + 4;\n                vec4 _878 = fa_light_texel(param_4);\n                int param_5 = _824 + 5;\n                vec4 _883 = fa_light_texel(param_5);\n                vec2 param_6 = _868.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _878.xyz) * _878.w, (-dot(world_pos, _883.xyz)) * _883.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _913 = _832.xyz;\n        vec3 _915 = _913 - world_pos;\n        vec3 to_light = _915;\n        float _918 = length(_915);\n        float reach = _918;\n        bool front = true;\n        if (_852)\n        {\n            int param_8 = _824 + 7;\n            reach = max(_918 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _824 + 4;\n            vec4 _942 = fa_light_texel(param_9);\n            int param_10 = _824 + 5;\n            vec4 _947 = fa_light_texel(param_10);\n            int param_11 = _824 + 6;\n            vec4 _952 = fa_light_texel(param_11);\n            float _953 = _952.w;\n            int param_12 = _824 + 2;\n            vec3 _960 = normalize(fa_light_texel(param_12).xyz);\n            bool _962 = _953 > 1.5;\n            bool _970;\n            if (!_962)\n            {\n                _970 = dot(_960, to_light) < 0.0;\n            }\n            else\n            {\n                _970 = _962;\n            }\n            front = _970;\n            vec3 r = vec3(0.0);\n            vec3 _979 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _983 = dot(n, n) > 0.5;\n            bool _991;\n            if (_983)\n            {\n                _991 = dot(_979, _979) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _991 = _983;\n            }\n            if (_991)\n            {\n                r = reflect(-normalize(_979), normalize(n));\n            }\n            vec3 param_13 = _913;\n            vec3 param_14 = _960;\n            vec3 param_15 = _942.xyz;\n            vec3 param_16 = _947.xyz;\n            float param_17 = _942.w;\n            float param_18 = _947.w;\n            float param_19 = _953;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1027 = length(to_light);\n        dist = _1027;\n        l = to_light / vec3(max(_1027, 9.9999997473787516355514526367188e-05));\n        float _1041 = reach / max(_832.w, 0.001000000047497451305389404296875);\n        float _1047 = clamp(1.0 - (_1041 * _1041), 0.0, 1.0);\n        float _1049;\n        if (front)\n        {\n            _1049 = _1047 * _1047;\n        }\n        else\n        {\n            _1049 = 0.0;\n        }\n        atten = _1049;\n        bool _1060 = _840 < 2.5;\n        if ((_840 > 1.5) && _1060)\n        {\n            int param_22 = _824 + 2;\n            vec4 _1068 = fa_light_texel(param_22);\n            float _1078 = _1068.w;\n            int param_23 = _824 + 3;\n            vec4 _1083 = fa_light_texel(param_23);\n            float _1084 = _1083.x;\n            float cos_inner = _1084;\n            if (_1084 > 1.5)\n            {\n                cos_inner = mix(_1078, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1078, cos_inner, dot(-l, normalize(_1068.xyz)));\n        }\n        if (_828 && (_840 < 1.5))\n        {\n            int param_24 = _824 + 6;\n            vec4 _1108 = fa_light_texel(param_24);\n            if (_1108.z > 0.5)\n            {\n                vec3 _1116 = -to_light;\n                int param_25 = _824 + 4;\n                int param_26 = _824 + 5;\n                vec3 _1130 = fa_light_texel(param_25).xyz;\n                vec3 _1134 = fa_light_texel(param_26).xyz;\n                vec3 _1143 = vec3(dot(_1116, _1130), dot(_1116, _1134), dot(_1116, cross(_1130, _1134)));\n                vec3 param_27 = _1143;\n                int _1147 = fa_cube_face(param_27);\n                int param_28 = _1147;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1174 = vec2(dot(_1143, cross(param_29, param_30)), dot(_1143, param_30)) / vec2(max(dot(_1143, param_29), 9.9999997473787516355514526367188e-05));\n                int _1178 = _1147 / 3;\n                vec2 param_31 = _1108.xy + (vec2(float(_1147 - (_1178 * 3)), float(_1178)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1174.x), 0.5 - (0.5 * _1174.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _824 + 7;\n            vec4 _1208 = fa_light_texel(param_33);\n            if (_1208.z > 0.5)\n            {\n                int param_34 = _824 + 2;\n                int param_35 = _824 + 4;\n                int param_36 = _824 + 5;\n                vec2 param_37 = _1208.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_828 && _1060)\n            {\n                int param_42 = _824 + 6;\n                vec4 _1255 = fa_light_texel(param_42);\n                int param_43 = _824 + 7;\n                vec4 _1260 = fa_light_texel(param_43);\n                bool _1263 = _1255.z > 0.5;\n                bool _1270;\n                if (!_1263)\n                {\n                    _1270 = _1260.z > 0.5;\n                }\n                else\n                {\n                    _1270 = _1263;\n                }\n                if (_1270)\n                {\n                    int param_44 = _824 + 2;\n                    vec4 _1277 = fa_light_texel(param_44);\n                    vec3 _1281 = normalize(_1277.xyz);\n                    int param_45 = _824 + 4;\n                    vec4 _1286 = fa_light_texel(param_45);\n                    int param_46 = _824 + 5;\n                    vec4 _1291 = fa_light_texel(param_46);\n                    if (_1263)\n                    {\n                        vec3 _1299 = -to_light;\n                        float _1306 = _1277.w;\n                        float _1322 = 0.5 / max(dot(_1299, _1281) * (sqrt(max(1.0 - (_1306 * _1306), 0.0)) / max(_1306, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1255.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1299, _1286.xyz) * _1322), 0.5 - (dot(_1299, _1291.xyz) * _1322));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1260.z > 0.5)\n                    {\n                        vec2 param_49 = _1260.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1281;\n                        vec3 param_52 = _1286.xyz;\n                        vec3 param_53 = _1291.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6836 = _837.xyz * atten;\n    if (_828)\n    {\n        _6836 *= fa_light_tint;\n    }\n    int _1391;\n    if (_854)\n    {\n        _1391 = 0;\n    }\n    else\n    {\n        _1391 = ((_840 > 1.5) && (_840 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6836, atten, 1.0, dist, _1391);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5663 = n < 0;\n    bool _5670;\n    if (!_5663)\n    {\n        _5670 = n >= fa_light_count();\n    }\n    else\n    {\n        _5670 = _5663;\n    }\n    if (_5670)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5678 = fa_cl_light(param);\n    int param_1 = _5678;\n    float _5682 = fa_baked_keep(param_1);\n    if (_5682 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5678;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5698 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5698.direction, _5698.color * _5682, _5698.attenuation * _5682, _5698.shadow, _5698._distance, _5698.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3365 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3368 = _3365.w > 0.5;\n    bool _3378;\n    if (_3368)\n    {\n        _3378 = abs(d - _3365.x) <= tol;\n    }\n    else\n    {\n        _3378 = _3368;\n    }\n    if (_3378)\n    {\n        best = min(best, mod(floor(_3365.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2180 = fa_shadow_depth(param, param_1);\n    float _2184;\n    if (conv.x < 0.5)\n    {\n        _2184 = _2180;\n    }\n    else\n    {\n        _2184 = (conv.y * conv.z) / (conv.z - (_2180 * (conv.z - conv.y)));\n    }\n    return _2184;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2230 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2236 = vec2(cos(_2230), sin(_2230));\n    vec2 dir = _2236;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2245;\n        if (k < 0.0)\n        {\n            _2245 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2245 = k;\n        }\n        float _2264 = clamp((_2245 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2283 = sqrt((float(i) + 0.5) * 0.0625) * _2264;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2283));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2297 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2297 < (zr - (_2283 * plane)))\n            {\n                sum += _2297;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2325 = sum / cnt;\n        float _2335;\n        if (k < 0.0)\n        {\n            _2335 = (-k) / max(_2325, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2335 = k;\n        }\n        radius = clamp(((max(zr - _2325, 0.0) * unit) * _2335) / texel_m, 1.5, 16.0);\n        dir = _2236;\n    }\n    float lit = 0.0;\n    int _2361 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2361; i_1++)\n    {\n        float _2380 = sqrt((float(i_1) + 0.5) / float(_2361)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2380));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2380 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2361);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2585 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2592;\n    if (!_2585)\n    {\n        _2592 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2592 = _2585;\n    }\n    if (_2592)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2605 = fa_light_texel(param);\n    float _2606 = _2605.x;\n    if (_2606 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2615 = int(_2606 + 0.5);\n    int param_1 = _2615;\n    vec4 _2619 = fa_light_texel(param_1);\n    int param_2 = _2615 + 1;\n    vec4 _2624 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2627 = _2619.y;\n    if (_2627 > 0.0)\n    {\n        float _2644 = 1.0 - smoothstep(0.75 * _2627, _2627, length(world - fa_shadows[27].xyz));\n        fade = _2644;\n        if (_2644 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2619.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2668 = (_2615 + 2) + (face * 6);\n    int param_4 = _2668;\n    int param_5 = _2668 + 1;\n    int param_6 = _2668 + 3;\n    vec4 _2682 = fa_light_texel(param_6);\n    int param_7 = _2668 + 4;\n    vec4 _2687 = fa_light_texel(param_7);\n    int param_8 = _2668 + 5;\n    vec4 _2692 = fa_light_texel(param_8);\n    float _2704 = _2692.x * max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2732 = clamp(dot(n, _2682.xyz), -1.0, 1.0);\n    float _2751 = min(sqrt(1.0 - (_2732 * _2732)) / max(abs(dot(n, world - lpos)) / max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2754 = _2624.y;\n    float _2756;\n    if (_2754 > 0.0)\n    {\n        _2756 = _2754;\n    }\n    else\n    {\n        _2756 = 1.5 * _2704;\n    }\n    vec4 _2776 = vec4(world + (n * (_2756 * sqrt(1.0 - (_2709 * _2709)))), 1.0);\n    float _2780 = dot(_2682, _2776);\n    float _2783 = _2692.y;\n    if (_2780 < _2783)\n    {\n        return 1.0;\n    }\n    vec2 _2798 = vec2(dot(fa_light_texel(param_4), _2776), dot(fa_light_texel(param_5), _2776)) / vec2(_2780);\n    float _2800 = _2798.x;\n    bool _2803 = _2800 < _2687.x;\n    bool _2812;\n    if (!_2803)\n    {\n        _2812 = _2800 > _2687.z;\n    }\n    else\n    {\n        _2812 = _2803;\n    }\n    bool _2821;\n    if (!_2812)\n    {\n        _2821 = _2798.y < _2687.y;\n    }\n    else\n    {\n        _2821 = _2812;\n    }\n    bool _2830;\n    if (!_2821)\n    {\n        _2830 = _2798.y > _2687.w;\n    }\n    else\n    {\n        _2830 = _2821;\n    }\n    if (_2830)\n    {\n        return 1.0;\n    }\n    float _2836 = _2624.x;\n    float _2838;\n    if (_2836 > 0.0)\n    {\n        _2838 = _2836;\n    }\n    else\n    {\n        _2838 = 1.5 * _2704;\n    }\n    vec2 param_9 = _2798;\n    vec4 param_10 = _2687;\n    float param_11 = _2780 - (_2838 * (1.0 + (0.5 * _2751)));\n    float param_12 = _2704;\n    float param_13 = 1.0;\n    float param_14 = _2692.z * 0.25;\n    float param_15 = (_2704 * min(_2751, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2783, _2692.z);\n    int param_17 = int(_2619.z + 0.5);\n    float param_18 = _2619.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3398 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3404;\n    if (_3398)\n    {\n        _3404 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3404 = _3398;\n    }\n    bool _3410;\n    if (_3404)\n    {\n        _3410 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3410 = _3404;\n    }\n    if (_3410)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3422 = fa_light_texel(param);\n        float _3423 = _3422.z;\n        if (_3423 > 0.5)\n        {\n            traced = true;\n            float _3436 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3442 = ((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3448 = vec4(world, 1.0);\n            float _3453 = dot(fa_mesh_fs_params[28], _3448);\n            if (_3453 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3470 = vec2(dot(fa_mesh_fs_params[26], _3448), dot(fa_mesh_fs_params[27], _3448)) / vec2(_3453);\n                float _3475 = (_3470.x * 0.5) + 0.5;\n                float _3479;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3479 = (_3470.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3479 = 0.5 - (_3470.y * 0.5);\n                }\n                bool _3495 = _3475 >= 0.0;\n                bool _3501;\n                if (_3495)\n                {\n                    _3501 = _3475 < 1.0;\n                }\n                else\n                {\n                    _3501 = _3495;\n                }\n                bool _3507;\n                if (_3501)\n                {\n                    _3507 = _3479 >= 0.0;\n                }\n                else\n                {\n                    _3507 = _3501;\n                }\n                bool _3513;\n                if (_3507)\n                {\n                    _3513 = _3479 < 1.0;\n                }\n                else\n                {\n                    _3513 = _3507;\n                }\n                if (_3513)\n                {\n                    ivec2 _3520 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3531 = clamp(ivec2(vec2(_3475, _3479) * fa_mesh_fs_params[24].zw), ivec2(0), _3520 - ivec2(1));\n                    float _3535;\n                    if (_3423 < 1.5)\n                    {\n                        _3535 = 1.0;\n                    }\n                    else\n                    {\n                        _3535 = (_3423 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3550 = texelFetch(fa_screen_tex_fa_shadow_smp, _3531, 0);\n                    bool _3553 = _3550.w > 0.5;\n                    bool _3563;\n                    if (_3553)\n                    {\n                        _3563 = abs(_3436 - _3550.x) <= _3442;\n                    }\n                    else\n                    {\n                        _3563 = _3553;\n                    }\n                    if (_3563)\n                    {\n                        best = mod(floor(_3550.z / _3535), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3531 + ivec2(-1);\n                        ivec2 param_2 = _3520;\n                        float param_3 = _3436;\n                        float param_4 = _3442;\n                        float param_5 = _3535;\n                        float param_6 = best;\n                        float _3589 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3589;\n                        ivec2 param_7 = _3531 + ivec2(0, -1);\n                        ivec2 param_8 = _3520;\n                        float param_9 = _3436;\n                        float param_10 = _3442;\n                        float param_11 = _3535;\n                        float param_12 = _3589;\n                        float _3604 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3604;\n                        ivec2 param_13 = _3531 + ivec2(1, -1);\n                        ivec2 param_14 = _3520;\n                        float param_15 = _3436;\n                        float param_16 = _3442;\n                        float param_17 = _3535;\n                        float param_18 = _3604;\n                        float _3619 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3619;\n                        ivec2 param_19 = _3531 + ivec2(-1, 0);\n                        ivec2 param_20 = _3520;\n                        float param_21 = _3436;\n                        float param_22 = _3442;\n                        float param_23 = _3535;\n                        float param_24 = _3619;\n                        float _3634 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3634;\n                        ivec2 param_25 = _3531 + ivec2(1, 0);\n                        ivec2 param_26 = _3520;\n                        float param_27 = _3436;\n                        float param_28 = _3442;\n                        float param_29 = _3535;\n                        float param_30 = _3634;\n                        float _3649 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3649;\n                        ivec2 param_31 = _3531 + ivec2(-1, 1);\n                        ivec2 param_32 = _3520;\n                        float param_33 = _3436;\n                        float param_34 = _3442;\n                        float param_35 = _3535;\n                        float param_36 = _3649;\n                        float _3664 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3664;\n                        ivec2 param_37 = _3531 + ivec2(0, 1);\n                        ivec2 param_38 = _3520;\n                        float param_39 = _3436;\n                        float param_40 = _3442;\n                        float param_41 = _3535;\n                        float param_42 = _3664;\n                        float _3679 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3679;\n                        ivec2 param_43 = _3531 + ivec2(1);\n                        ivec2 param_44 = _3520;\n                        float param_45 = _3436;\n                        float param_46 = _3442;\n                        float param_47 = _3535;\n                        float param_48 = _3679;\n                        float _3694 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3694;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3697 = !traced;\n    bool _3704;\n    if (!_3697)\n    {\n        _3704 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3704 = _3697;\n    }\n    if (_3704)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2123;\n    if (i == 0)\n    {\n        _2123 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2139;\n        if (i == 1)\n        {\n            _2139 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2147;\n            if (i == 2)\n            {\n                _2147 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2147 = fa_shadows[24].w;\n            }\n            _2139 = _2147;\n        }\n        _2123 = _2139;\n    }\n    return _2123;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2426 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2431 = clamp(dot(n, l), 0.0, 1.0);\n    float _2437 = sqrt(1.0 - (_2431 * _2431));\n    float _2445 = min(_2437 / max(_2431, 0.20000000298023223876953125), 4.0);\n    float _2450;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2450 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2450 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2475 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2450 * _2437)), 1.0);\n    float _2482 = _2475.x;\n    bool _2485 = _2482 < fa_shadows[ci * 1 + 16].x;\n    bool _2494;\n    if (!_2485)\n    {\n        _2494 = _2482 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2494 = _2485;\n    }\n    bool _2503;\n    if (!_2494)\n    {\n        _2503 = _2475.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2503 = _2494;\n    }\n    bool _2512;\n    if (!_2503)\n    {\n        _2512 = _2475.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2512 = _2503;\n    }\n    bool _2519;\n    if (!_2512)\n    {\n        _2519 = _2475.z > 1.0;\n    }\n    else\n    {\n        _2519 = _2512;\n    }\n    if (_2519)\n    {\n        return -1.0;\n    }\n    float _2527;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2527 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2527 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2475.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2475.z - ((_2527 * (1.0 + (0.5 * _2445))) / _2426);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2426;\n    float param_5 = _2426 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2445, 3.0)) * 0.5) / _2426;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2905 = int(fa_shadows[25].x + 0.5);\n    if (_2905 < 1)\n    {\n        return 1.0;\n    }\n    float _2920 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2905 - 1;\n    if (_2920 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2932 = _2905 > 1;\n    bool _2939;\n    if (_2932)\n    {\n        _2939 = _2920 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2939 = _2932;\n    }\n    if (_2939)\n    {\n        ci = 1;\n    }\n    bool _2943 = _2905 > 2;\n    bool _2950;\n    if (_2943)\n    {\n        _2950 = _2920 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        ci = 2;\n    }\n    bool _2954 = _2905 > 3;\n    bool _2961;\n    if (_2954)\n    {\n        _2961 = _2920 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    if (_2961)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2972 = min(_2905, 4);\n    float _3013;\n    for (int c = ci; c < _2972; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2992 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2992;\n            break;\n        }\n        if (_2992 < 0.0)\n        {\n            continue;\n        }\n        s = _2992;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3013 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3013 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3032 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3013, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2920 - (fa_shadow_split_at(param_7) - _3032)) / _3032, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3064;\n        if ((ci + 1) < _2905)\n        {\n            _3064 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3064 = 1.0;\n        }\n        s = mix(s, _3064, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3172 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3178;\n    if (_3172)\n    {\n        _3178 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3178 = _3172;\n    }\n    if (_3178)\n    {\n        float _3192 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3200 = vec4(fa_world_pos, 1.0);\n        float _3206 = dot(fa_mesh_fs_params[28], _3200);\n        if (_3206 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3225 = vec2(dot(fa_mesh_fs_params[26], _3200), dot(fa_mesh_fs_params[27], _3200)) / vec2(_3206);\n            float _3230 = (_3225.x * 0.5) + 0.5;\n            float _3234;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3234 = (_3225.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3234 = 0.5 - (_3225.y * 0.5);\n            }\n            bool _3250 = _3230 >= 0.0;\n            bool _3256;\n            if (_3250)\n            {\n                _3256 = _3230 < 1.0;\n            }\n            else\n            {\n                _3256 = _3250;\n            }\n            bool _3262;\n            if (_3256)\n            {\n                _3262 = _3234 >= 0.0;\n            }\n            else\n            {\n                _3262 = _3256;\n            }\n            bool _3268;\n            if (_3262)\n            {\n                _3268 = _3234 < 1.0;\n            }\n            else\n            {\n                _3268 = _3262;\n            }\n            if (_3268)\n            {\n                vec4 _3293 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3230, _3234) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3296 = _3293.w > 0.5;\n                bool _3312;\n                if (_3296)\n                {\n                    _3312 = abs(_3192 - _3293.x) <= (((0.00200000009499490261077880859375 * _3192) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3312 = _3296;\n                }\n                if (_3312)\n                {\n                    rt_hit = true;\n                    rt_vis = _3293.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3319 = !rt_hit;\n    bool _3326;\n    if (!_3319)\n    {\n        _3326 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3326 = _3319;\n    }\n    if (_3326)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3342;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3342 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3342 = rt_vis;\n        }\n        return _3342;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5149 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5156;\n    if (!_5149)\n    {\n        _5156 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5156 = _5149;\n    }\n    if (_5156)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5169 = fa_light_texel(param);\n    float _5170 = _5169.y;\n    float len = _5170;\n    if (_5170 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5182 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5191 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5182);\n    if (_5191 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5197 = len;\n    float _5200 = min(_5197, 0.89999997615814208984375 * dist);\n    len = _5200;\n    float _5205 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5182);\n    float _5210 = _5205 + (0.5 * _5200);\n    vec3 _5216 = world + (gn * _5205);\n    float _5218 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5279;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5233 = (float(k) + _5218) * 0.083333335816860198974609375;\n        vec3 _5241 = _5216 + (l * (_5233 * len));\n        vec4 _5247 = vec4(_5241, 1.0);\n        float _5252 = dot(fa_mesh_fs_params[28], _5247);\n        if (_5252 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5270 = vec2(dot(fa_mesh_fs_params[26], _5247), dot(fa_mesh_fs_params[27], _5247)) / vec2(_5252);\n        float _5274 = _5270.x * 0.5;\n        float _5275 = _5274 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5279 = (_5270.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5279 = 0.5 - (_5270.y * 0.5);\n        }\n        bool _5295 = _5275 < 0.0;\n        bool _5302;\n        if (!_5295)\n        {\n            _5302 = _5275 >= 1.0;\n        }\n        else\n        {\n            _5302 = _5295;\n        }\n        bool _5309;\n        if (!_5302)\n        {\n            _5309 = _5279 < 0.0;\n        }\n        else\n        {\n            _5309 = _5302;\n        }\n        bool _5316;\n        if (!_5309)\n        {\n            _5316 = _5279 >= 1.0;\n        }\n        else\n        {\n            _5316 = _5309;\n        }\n        if (_5316)\n        {\n            break;\n        }\n        vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5275, _5279) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5340.w < 0.5)\n        {\n            continue;\n        }\n        float _5358 = (dot(fa_mesh_fs_params[29].xyz, _5241) + fa_mesh_fs_params[29].w) - _5340.x;\n        if ((_5358 > _5205) && (_5358 < _5210))\n        {\n            occ = max(occ, (1.0 - (_5233 * _5233)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5275, 0.5 - _5274), min(_5279, 1.0 - _5279))));\n        }\n    }\n    return 1.0 - (occ * _5191);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5490 = fa_baked_keep(param);\n    if (_5490 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5516 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7017 = _5516.color;\n    float _7018 = _5516.attenuation;\n    float _7019 = _5516.shadow;\n    bool _5519 = _5516.type == 0;\n    if (_5519 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5516.direction;\n        float _5530 = fa_shadow_factor(param_5, param_6);\n        _7019 = _5530;\n        _7017 *= _5530;\n    }\n    else\n    {\n        bool _5541 = _5516.type != 0;\n        bool _5547;\n        if (_5541)\n        {\n            _5547 = _7018 > 0.0;\n        }\n        else\n        {\n            _5547 = _5541;\n        }\n        if (_5547)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5516.direction;\n            float _5566 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7019 = _5566;\n            _7017 *= _5566;\n        }\n    }\n    bool _5576 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5582;\n    if (_5576)\n    {\n        _5582 = _7018 > 0.0;\n    }\n    else\n    {\n        _5582 = _5576;\n    }\n    if (_5582)\n    {\n        float _5589;\n        if (_5519)\n        {\n            _5589 = 1000000000.0;\n        }\n        else\n        {\n            _5589 = _5516._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5516.direction;\n        float param_18 = _5589;\n        float _5607 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7019 *= _5607;\n        _7017 *= _5607;\n    }\n    float _5620 = _7018;\n    float _5621 = _5620 * _5490;\n    _7018 = _5621;\n    vec3 _5625 = _7017;\n    vec3 _5626 = _5625 * _5490;\n    _7017 = _5626;\n    return LightSample(_5516.direction, _5626, _5621, _7019, _5516._distance, _5516.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5637 = n < 0;\n    bool _5644;\n    if (!_5637)\n    {\n        _5644 = n >= fa_light_count();\n    }\n    else\n    {\n        _5644 = _5637;\n    }\n    if (_5644)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5659 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5659;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4383 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4391 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4394 = int(_4383);\n    int _4397 = int(_4391);\n    float _4407 = _4391 - float(_4397);\n    int _4463 = (_4394 * 9) + _4397;\n    int _4483 = ((_4394 + 1) * 9) + _4397;\n    return mix(mix(_4458[_4463], _4458[_4463 + 1], _4407), mix(_4458[_4483], _4458[_4483 + 1], _4407), _4383 - float(_4394));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6848 = false;\n    float _6849 = 1.0;\n    float _6850 = 1.0;\n    float _6851 = 1.0;\n    float _6852 = 0.0;\n    float _6853 = 0.0;\n    float _6854 = 0.0;\n    float _6855 = 0.0;\n    float _6857 = 1.0;\n    bool _6858 = false;\n    vec3 _6859 = vec3(0.0);\n    float _6860 = 1.0;\n    float _6861 = 1.0;\n    float _6862 = 1.0;\n    float _6863 = 0.0;\n    float _6864 = 0.0;\n    vec3 _6865 = vec3(1.0, 0.0, 0.0);\n    vec3 _6866 = vec3(0.0, 0.0, 1.0);\n    float _6867 = 1.0;\n    float _6868 = 1.0;\n    bool _6869 = false;\n    float _6870 = 0.0;\n    vec3 _6871 = vec3(1.0, 0.0, 0.0);\n    float _6872 = 0.0;\n    float _6873 = 0.0;\n    vec3 _6874 = vec3(1.0);\n    float _6875 = 0.0;\n    float _4543 = clamp(s.specular, 0.0, 1.0);\n    float _4547 = clamp(s.ior, 1.0, 3.0);\n    bool _4552 = (_4543 != 1.0) || (_4547 != 1.5);\n    bool _4561;\n    if (!_4552)\n    {\n        _4561 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4561 = _4552;\n    }\n    if (_4561)\n    {\n        float _4569 = (_4547 - 1.0) / (_4547 + 1.0);\n        f0 = mix(min(vec3(_4569 * _4569) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4543, s.albedo, vec3(metallic));\n        _6849 = mix(_4543, 1.0, metallic);\n        _6848 = true;\n    }\n    float _4596 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4596 > 0.0)\n    {\n        float _4604 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6852 = _4596;\n        _6853 = _4604;\n        float _4611 = _4604 * _4604;\n        _6854 = _4611;\n        _6855 = _4611 * _4611;\n        float _4623 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6857 = _4623;\n        _6850 = 1.0 - (_4596 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4623, 0.0, 1.0), 5.0))));\n        _6848 = true;\n    }\n    vec3 _4642 = max(s.sheen_color, vec3(0.0));\n    float _4651 = max(_4642.x, max(_4642.y, _4642.z));\n    if (_4651 > 0.0)\n    {\n        float _4659 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6858 = true;\n        _6859 = _4642;\n        _6860 = _4659;\n        _6861 = _4659 * _4659;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4659;\n        float _4676 = fa_sheen_albedo(param, param_1);\n        _6863 = _4676;\n        _6862 = 1.0 - min(_4651 * _4676, 1.0);\n        _6848 = true;\n    }\n    _6851 = _6850 * _6862;\n    float _4695 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4695 != 0.0)\n    {\n        vec3 _4710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4710;\n        if (dot(_4710, _4710) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4722 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4722.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4722.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4722.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4726 = t;\n        vec3 _4727 = normalize(_4726);\n        t = _4727;\n        vec3 _4752 = normalize((_4727 * cos(s.anisotropy_rotation)) + ((cross(n, _4727) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6865 = _4752;\n        _6866 = cross(n, _4752);\n        float _4762 = roughness * roughness;\n        float _4768 = mix(_4762, 1.0, _4695 * _4695);\n        bool _4770 = _4695 > 0.0;\n        _6867 = _4770 ? _4768 : _4762;\n        _6868 = _4770 ? _4762 : _4768;\n        _6864 = _4695;\n        _6848 = true;\n    }\n    float _4787 = clamp(s.hair, 0.0, 1.0);\n    if (_4787 > 0.0)\n    {\n        vec3 _4802 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _4802;\n        if (dot(_4802, _4802) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_4813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4817 = t_1;\n        vec3 _4818 = normalize(_4817);\n        t_1 = _4818;\n        vec3 _4827 = cross(n, _4818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _6871 = normalize((t_1 * s.hair_flow.x) + (_4827 * s.hair_flow.y));\n        }\n        else\n        {\n            _6871 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_4827 * sin(s.anisotropy_rotation)));\n        }\n        _6869 = true;\n        _6870 = _4787;\n        _6872 = clamp(s.hair_shift, -1.0, 1.0);\n        _6873 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _6874 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _6875 = clamp(s.hair_wrap, 0.0, 1.0) * _4787;\n        _6848 = true;\n    }\n    return FaLayers(_6848, _6849, _6850, _6851, _6852, _6853, _6854, _6855, i.world_normal, _6857, _6858, _6859, _6860, _6861, _6862, _6863, _6864, _6865, _6866, _6867, _6868, _6869, _6870, _6871, _6872, _6873, _6874, _6875);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4347 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4350 = _4347.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4350 * _4350, exp2((-9.27999973297119140625) * ndv)) * _4350) + _4347.y)) + _4347.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3934 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3941 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3948 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3954 = dot(bx.xyz, d);\n    float _3958 = dot(by.xyz, d);\n    float _3962 = dot(bz.xyz, d);\n    float _3968;\n    if (_3954 > 9.9999999747524270787835121154785e-07)\n    {\n        _3968 = (1.0 - _3934) / _3954;\n    }\n    else\n    {\n        float _3982;\n        if (_3954 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3982 = ((-1.0) - _3934) / _3954;\n        }\n        else\n        {\n            _3982 = 1000000015047466219876688855040.0;\n        }\n        _3968 = _3982;\n    }\n    float tx = _3968;\n    float _3999;\n    if (_3958 > 9.9999999747524270787835121154785e-07)\n    {\n        _3999 = (1.0 - _3941) / _3958;\n    }\n    else\n    {\n        float _4012;\n        if (_3958 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4012 = ((-1.0) - _3941) / _3958;\n        }\n        else\n        {\n            _4012 = 1000000015047466219876688855040.0;\n        }\n        _3999 = _4012;\n    }\n    float ty = _3999;\n    float _4028;\n    if (_3962 > 9.9999999747524270787835121154785e-07)\n    {\n        _4028 = (1.0 - _3948) / _3962;\n    }\n    else\n    {\n        float _4041;\n        if (_3962 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4041 = ((-1.0) - _3948) / _3962;\n        }\n        else\n        {\n            _4041 = 1000000015047466219876688855040.0;\n        }\n        _4028 = _4041;\n    }\n    float _4053 = tx;\n    float _4056 = (_4053 > 0.0) ? _4053 : 1000000015047466219876688855040.0;\n    tx = _4056;\n    float _4057 = ty;\n    float _4060 = (_4057 > 0.0) ? _4057 : 1000000015047466219876688855040.0;\n    ty = _4060;\n    float _4070 = min(_4056, min(_4060, (_4028 > 0.0) ? _4028 : 1000000015047466219876688855040.0));\n    if (_4070 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4086 = (fa_world_pos + (d * _4070)) - posw.xyz;\n    vec3 _4091;\n    if (dot(_4086, _4086) > 1.0000000133514319600180897396058e-10)\n    {\n        _4091 = normalize(_4086);\n    }\n    else\n    {\n        _4091 = d;\n    }\n    return _4091;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3748 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3751 = _3748.x;\n    float _3753 = _3748.z;\n    vec2 e = vec2(_3751, _3753);\n    if (_3748.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3753)) * ((_3751 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3751)) * ((_3753 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = res + 2.0;\n    }\n    float _3810;\n    if (lv == 0)\n    {\n        _3810 = 0.0;\n    }\n    else\n    {\n        _3810 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3800, _3810)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3856;\n    if (res > 64.5)\n    {\n        _3856 = 5.0;\n    }\n    else\n    {\n        _3856 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3871 = clamp(rough, 0.0, 1.0) * (_3856 - 1.0);\n    int _3878 = int(min(floor(_3871), _3856 - 2.0));\n    float _3883 = _3871 - float(_3878);\n    vec3 param = d;\n    vec2 _3887 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3878;\n    vec2 param_4 = _3887;\n    vec3 _3897 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3883 < 0.00200000009499490261077880859375)\n    {\n        return _3897;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3878 + 1;\n    vec2 param_8 = _3887;\n    return mix(_3897, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3883));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4109 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4113 = _4109 > 0.0005000000237487256526947021484375;\n    bool _4120;\n    if (_4113)\n    {\n        _4120 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4120 = _4113;\n    }\n    if (_4120)\n    {\n        float _4126 = rough * rough;\n        float _4157 = 0.60000002384185791015625 * _4126;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4126)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4157, 0.0500000007450580596923828125 + _4157, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4126 * 0.60000002384185791015625)) * _4109;\n    }\n    vec4 _4223;\n    vec4 _4244;\n    vec4 _4258;\n    vec4 _4272;\n    vec4 _4286;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4109;\n        bool _4213;\n        if (_4113)\n        {\n            _4213 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4213 = _4113;\n        }\n        bool run = _4213;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4223 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4223 = fa_mesh_fs_params[47];\n            }\n            origin = _4223.xy;\n            res = _4223.z;\n            wgt = _4223.w;\n            run = _4223.w > 0.0;\n            if (t == 1)\n            {\n                _4244 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4244 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4258 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4258 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4272 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4272 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4286 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4286 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4244;\n                vec4 param_2 = _4258;\n                vec4 param_3 = _4272;\n                vec4 param_4 = _4286;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _4906 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4906, _4906) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_4906), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _4934;\n            if (L.aniso >= 0.0)\n            {\n                _4934 = L.b;\n            }\n            else\n            {\n                _4934 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_4934, v), _4934), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4965 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4965.x) + (vec3(L.f90) * _4965.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5035 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5035.x) + _5035.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5096 = clamp(s.metallic, 0.0, 1.0);\n    float _5100 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5111 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5111;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5096;\n    float param_5 = _5100;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5096));\n    FaLayers _5128 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5128;\n    vec3 param_8 = _5111;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5100;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5728 = fa_light_unshadowed(param, param_1);\n        float _5736 = dot(_5728.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5736 > bestPower)\n        {\n            bestPower = _5736;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5765 = fa_light(param_2, param_3);\n        float _5773;\n        if (dot(s.normal, _5765.direction) > 0.5)\n        {\n            _5773 = 1.0;\n        }\n        else\n        {\n            _5773 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5765.color) * _5773);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    float _3102 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3107 = _3092 > 0;\n    bool _3116;\n    if (_3107)\n    {\n        int param = _3092 - 1;\n        _3116 = _3102 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3122 = _3092 > 1;\n        bool _3129;\n        if (_3122)\n        {\n            _3129 = _3102 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3129 = _3122;\n        }\n        if (_3129)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3135 = _3092 > 2;\n        bool _3142;\n        if (_3135)\n        {\n            _3142 = _3102 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3142 = _3135;\n        }\n        if (_3142)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3148 = _3092 > 3;\n        bool _3155;\n        if (_3148)\n        {\n            _3155 = _3102 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3155 = _3148;\n        }\n        if (_3155)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5872 = ivec2(frag) & ivec2(3);\n    int _5875 = _5872.x;\n    int _5878 = _5872.y;\n    int _5879 = _5878 & 1;\n    int _5892 = _5878 >> 1;\n    return (float((4 * ((2 * ((_5875 & 1) ^ _5879)) + _5879)) + ((2 * ((_5875 >> 1) ^ _5892)) + _5892)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _5915 = fa_mesh_fs_params[54].z > 0.5;\n    if (_5915)\n    {\n        vec3 param = c;\n        vec3 _5920 = fa_linear_to_srgb(param);\n        c = _5920;\n    }\n    float _5925 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _5930;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _5930 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5930 = 0.5;\n    }\n    c = floor((c * _5925) + vec3(_5930)) / vec3(_5925);\n    if (_5915)\n    {\n        vec3 param_2 = c;\n        vec3 _5956 = fa_srgb_to_linear(param_2);\n        c = _5956;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6672 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6672 = -_6672;\n    }\n    vec2 param = fa_uv;\n    vec2 _6307 = fa_retro_uv(param);\n    vec3 _6317 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface _6325 = fa_standard_surface(param_2);\n    vec3 _6703 = _6325.albedo;\n    float _6704 = _6325.alpha;\n    vec3 _6705 = _6325.normal;\n    float _6706 = _6325.metallic;\n    float _6707 = _6325.roughness;\n    float _6708 = _6325.occlusion;\n    vec3 _6709 = _6325.emission;\n    float _6710 = _6325.clearcoat;\n    float _6711 = _6325.clearcoat_roughness;\n    vec3 _6712 = _6325.sheen_color;\n    float _6713 = _6325.sheen_roughness;\n    float _6714 = _6325.anisotropy;\n    float _6715 = _6325.anisotropy_rotation;\n    float _6716 = _6325.specular;\n    float _6717 = _6325.ior;\n    vec3 _6718 = _6325.specular_color;\n    float _6719 = _6325.transmission;\n    float _6720 = _6325.thickness;\n    vec3 _6721 = _6325.attenuation_color;\n    float _6722 = _6325.attenuation_distance;\n    float _6723 = _6325.hair;\n    float _6724 = _6325.hair_shift;\n    float _6725 = _6325.hair_secondary_shift;\n    vec3 _6726 = _6325.hair_secondary_color;\n    float _6727 = _6325.hair_wrap;\n    vec2 _6728 = _6325.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface param_4 = _6325;\n    surface(param_3, param_4);\n    _6703 = param_4.albedo;\n    _6704 = param_4.alpha;\n    _6705 = param_4.normal;\n    _6706 = param_4.metallic;\n    _6707 = param_4.roughness;\n    _6708 = param_4.occlusion;\n    _6709 = param_4.emission;\n    _6710 = param_4.clearcoat;\n    _6711 = param_4.clearcoat_roughness;\n    _6712 = param_4.sheen_color;\n    _6713 = param_4.sheen_roughness;\n    _6714 = param_4.anisotropy;\n    _6715 = param_4.anisotropy_rotation;\n    _6716 = param_4.specular;\n    _6717 = param_4.ior;\n    _6718 = param_4.specular_color;\n    _6719 = param_4.transmission;\n    _6720 = param_4.thickness;\n    _6721 = param_4.attenuation_color;\n    _6722 = param_4.attenuation_distance;\n    _6723 = param_4.hair;\n    _6724 = param_4.hair_shift;\n    _6725 = param_4.hair_secondary_shift;\n    _6726 = param_4.hair_secondary_color;\n    _6727 = param_4.hair_wrap;\n    _6728 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6672;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6703 = param_7;\n    _6705 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6703;\n    }\n    else\n    {\n        vec3 _6364 = _6705;\n        vec3 _6365 = normalize(_6364);\n        _6705 = _6365;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n        Surface param_10 = Surface(_6703, _6704, _6365, _6706, _6707, _6708, _6709, _6710, _6711, _6712, _6713, _6714, _6715, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728);\n        vec3 _6376 = lighting(param_9, param_10);\n        result = _6376;\n    }\n    vec3 _6380 = result;\n    vec3 _6381 = _6380 + _6709;\n    result = _6381;\n    vec3 param_11 = _6381;\n    vec3 param_12 = fa_world_pos;\n    result = fa_shadow_debug(param_11, param_12);\n    bool _6390 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6397;\n    if (!_6390)\n    {\n        _6397 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6397 = _6390;\n    }\n    if (_6397)\n    {\n        vec3 _6406 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6412 = dot(_6406, fa_mesh_fs_params[9].xyz);\n        bool _6416 = fa_mesh_fs_params[9].w > 0.5;\n        float _6417;\n        if (_6416)\n        {\n            _6417 = _6412;\n        }\n        else\n        {\n            _6417 = length(_6406);\n        }\n        float _6429 = _6417 - fa_mesh_fs_params[8].x;\n        if (_6429 > 0.0)\n        {\n            float _6438 = fa_mesh_fs_params[7].w * _6429;\n            float tau = _6438 * _6438;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6454;\n                if (_6416)\n                {\n                    _6454 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6412);\n                }\n                else\n                {\n                    _6454 = fa_mesh_fs_params[0].y;\n                }\n                float _6475 = mix(_6454, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6417, 0.0, 1.0));\n                float _6479 = fa_world_pos.y - _6475;\n                float _6484 = _6475 - fa_mesh_fs_params[8].z;\n                float _6489 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6492 = _6484 <= 0.0;\n                bool _6493 = !_6492;\n                bool _6499;\n                if (_6493)\n                {\n                    _6499 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6499 = _6492;\n                }\n                float _6500;\n                if (_6499)\n                {\n                    _6500 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6500 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0));\n                }\n                bool _6527;\n                if (_6493)\n                {\n                    _6527 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6527 = _6492;\n                }\n                float _6528;\n                if (_6527)\n                {\n                    _6528 = fa_mesh_fs_params[8].y * _6484;\n                }\n                else\n                {\n                    _6528 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6553 = _6489 <= 0.0;\n                bool _6560;\n                if (!_6553)\n                {\n                    _6560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6560 = _6553;\n                }\n                float _6561;\n                if (_6560)\n                {\n                    _6561 = fa_mesh_fs_params[8].y * _6489;\n                }\n                else\n                {\n                    _6561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6489, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6588;\n                if (abs(_6479) < 0.001000000047497451305389404296875)\n                {\n                    _6588 = _6500;\n                }\n                else\n                {\n                    _6588 = (_6561 - _6528) / _6479;\n                }\n                tau += (_6429 * max(_6588, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_6417 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_13 = result;\n        vec3 _6658 = fa_retro_depth(param_13);\n        result = _6658;\n    }\n    fa_frag_color = vec4(result, _6704);\n}\n\n",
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
            "inst_name": "_480",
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
            "inst_name": "_2133",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5779",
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _510 = _384.world_pos;\n    fa_world_pos = _510;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_510, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4458[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5856;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5856 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5856 = uv;\n    }\n    return _5856;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1409 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1416;\n    if (!_1409)\n    {\n        _1416 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1416 = _1409;\n    }\n    bool _1424;\n    if (!_1416)\n    {\n        _1424 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1424 = _1416;\n    }\n    bool _1431;\n    if (!_1424)\n    {\n        _1431 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1431 = _1424;\n    }\n    bool _1438;\n    if (!_1431)\n    {\n        _1438 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1438 = _1431;\n    }\n    if (_1438)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1448 = vec4(world_pos, 1.0);\n    float _1454 = dot(fa_mesh_fs_params[16], _1448);\n    if (!(_1454 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1476 = vec2(dot(fa_mesh_fs_params[14], _1448), dot(fa_mesh_fs_params[15], _1448)) / vec2(_1454);\n    int _1480 = int(fa_mesh_fs_params[18].x);\n    int _1484 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1484) + clamp(int(floor(((_1476.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1484 - 1)) * _1480)) + clamp(int(floor(((_1476.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1480 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1560 = fa_cluster_texel(param);\n    return ivec2(int(_1560.x), int(_1560.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5438 = fwidth(_5435);\n    bool _5441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5448;\n    if (!_5441)\n    {\n        _5448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5448 = _5441;\n    }\n    if (_5448)\n    {\n        fa_rt_slope = min(1.5 * _5438, 0.100000001490116119384765625 * _5435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5464 = fa_cluster_lookup(param);\n    fa_cl_slot = _5464.x;\n    fa_cl_local = _5464.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5840 = fa_linear_to_srgb(param);\n        c = _5840;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5848 = fa_srgb_to_linear(param_1);\n            c = _5848;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _361;\n    if (i.front_facing)\n    {\n        _361 = i.world_normal;\n    }\n    else\n    {\n        _361 = -i.world_normal;\n    }\n    vec3 _385 = normalize(i.world_tangent.xyz - (_361 * dot(_361, i.world_tangent.xyz)));\n    vec3 _413 = normalize(((_385 * m.x) + ((cross(_361, _385) * i.world_tangent.w) * m.y)) + (_361 * m.z));\n    vec3 _416;\n    if (i.front_facing)\n    {\n        _416 = _413;\n    }\n    else\n    {\n        _416 = -_413;\n    }\n    return _416;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5988 = fa_tex_fix(param_2, param_3);\n    vec4 _7303 = base_t;\n    _7303.x = _5988.x;\n    _7303.y = _5988.y;\n    _7303.z = _5988.z;\n    base_t = _7303;\n    vec4 _6002 = (_7303 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7065 = i.world_normal;\n    vec2 _7088 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6038 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6038 * 2.0) - vec3(1.0);\n        bool _6045 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6052;\n        if (_6045)\n        {\n            _6052 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6052 = _6045;\n        }\n        if (_6052)\n        {\n            _7088 = m.xy;\n        }\n        else\n        {\n            vec3 _6061 = m;\n            vec2 _6063 = _6061.xy * fa_mesh_fs_params[6].x;\n            vec3 _7311 = _6061;\n            _7311.x = _6063.x;\n            _7311.y = _6063.y;\n            m = _7311;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _7311;\n            _7065 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6093 = fa_tex_fix(param_12, param_13);\n    vec4 _7314 = mrt;\n    _7314.x = _6093.x;\n    _7314.y = _6093.y;\n    _7314.z = _6093.z;\n    mrt = _7314;\n    vec4 _6123 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6123.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6134 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6166 = fa_tex_fix(param_20, param_21);\n    float _7070 = fa_mesh_fs_params[20].x;\n    float _7071 = fa_mesh_fs_params[20].y;\n    float _7074 = fa_mesh_fs_params[20].z;\n    float _7073 = fa_mesh_fs_params[21].w;\n    float _7076 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7070 *= _6134.y;\n            _7071 *= _6134.z;\n            _7073 *= _6123.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7074 *= mrt.x;\n            _7076 *= mrt.w;\n        }\n    }\n    return Surface(_6002.xyz, _6002.w, _7065, clamp(fa_mesh_fs_params[5].x * _6093.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6093.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6134.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6166), _7070, _7071, fa_mesh_fs_params[21].xyz, _7073, _7074, fa_mesh_fs_params[20].w, _7076, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _7088);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1640 = rect.zw - rect.xy;\n    vec2 _1644 = _1640 * atlas;\n    vec2 _1648 = ddx * _1644;\n    vec2 _1652 = ddy * _1644;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1640), clamp(0.5 * log2(max(max(dot(_1648, _1648), dot(_1652, _1652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1685 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    if (_1692)\n    {\n        return;\n    }\n    vec3 _1698 = dFdx(world_pos);\n    vec3 _1701 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1705 = fa_cluster_texel(param);\n    int _1709 = int(_1705.w);\n    if (_1709 < 1)\n    {\n        return;\n    }\n    int _1719 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1719;\n    vec4 _1723 = fa_light_texel(param_1);\n    vec2 _1726 = _1723.yz;\n    int _1730 = int(_1723.w);\n    int param_2 = _1719 + 1;\n    vec4 _1735 = fa_light_texel(param_2);\n    float _1736 = _1735.x;\n    int _1742 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1746 = int(_1705.z);\n    vec3 _2011;\n    for (int k = 0; k < _1709; k++)\n    {\n        int _1759 = _1746 + k;\n        int param_3 = _1730 + (_1759 >> 2);\n        int _1776 = (_1719 + 2) + (int(fa_light_texel(param_3)[_1759 & 3]) * 7);\n        int param_4 = _1776 + 6;\n        vec4 _1781 = fa_light_texel(param_4);\n        if (((int(_1781.w + 0.5) >> _1742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1776;\n        vec4 _1796 = fa_light_texel(param_5);\n        int param_6 = _1776 + 1;\n        vec4 _1801 = fa_light_texel(param_6);\n        int param_7 = _1776 + 2;\n        vec4 _1806 = fa_light_texel(param_7);\n        vec3 _1809 = _1796.xyz;\n        float _1814 = dot(_1809, world_pos) + _1796.w;\n        vec3 _1816 = _1801.xyz;\n        float _1821 = dot(_1816, world_pos) + _1801.w;\n        vec3 _1823 = _1806.xyz;\n        float _1828 = dot(_1823, world_pos) + _1806.w;\n        bool _1833 = abs(_1814) > 0.5;\n        bool _1841;\n        if (!_1833)\n        {\n            _1841 = abs(_1821) > 0.5;\n        }\n        else\n        {\n            _1841 = _1833;\n        }\n        bool _1849;\n        if (!_1841)\n        {\n            _1849 = abs(_1828) > 0.5;\n        }\n        else\n        {\n            _1849 = _1841;\n        }\n        if (_1849)\n        {\n            continue;\n        }\n        float _1864 = clamp(dot(geo_normal, normalize(_1823)) * _1781.z, 0.0, 1.0);\n        if (_1864 <= 0.0)\n        {\n            continue;\n        }\n        float _1884 = (clamp((0.5 - abs(_1828)) * 10.0, 0.0, 1.0) * _1864) * _1781.x;\n        vec2 _1892 = vec2(_1814 + 0.5, 0.5 - _1821);\n        vec2 _1902 = vec2(dot(_1809, _1698), dot(_1816, _1698));\n        vec2 _1912 = vec2(dot(_1809, _1701), dot(_1816, _1701));\n        int param_8 = _1776 + 5;\n        vec4 _1917 = fa_light_texel(param_8);\n        int param_9 = _1776 + 3;\n        vec4 _1922 = fa_light_texel(param_9);\n        int param_10 = _1776 + 4;\n        vec4 _1927 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1917.xyz;\n        bool _1937 = _1922.z > _1922.x;\n        if (_1937)\n        {\n            vec4 param_11 = _1922;\n            vec2 param_12 = _1892;\n            vec2 param_13 = _1726;\n            vec2 param_14 = _1902;\n            vec2 param_15 = _1912;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1736 > 0.5) && (_1736 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1963 = fa_dc_to_linear(param_16);\n                vec4 _7165 = tx;\n                _7165.x = _1963.x;\n                _7165.y = _1963.y;\n                _7165.z = _1963.z;\n                tx = _7165;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1884 * tex_a) * _1917.w, 0.0, 1.0)));\n        if (_1927.z > _1927.x)\n        {\n            vec4 param_17 = _1927;\n            vec2 param_18 = _1892;\n            vec2 param_19 = _1726;\n            vec2 param_20 = _1902;\n            vec2 param_21 = _1912;\n            vec4 _2007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1736 > 1.5)\n            {\n                vec3 param_22 = _2007.xyz;\n                vec3 _2017 = fa_dc_to_srgb(param_22);\n                _2011 = _2017;\n            }\n            else\n            {\n                _2011 = _2007.xyz;\n            }\n            vec3 _2026 = (_2011 * 2.0) - vec3(1.0);\n            vec2 _2031 = _2026.xy * _1781.y;\n            vec3 _2053 = (normalize(_1809) * _2031.x) + (normalize(_1816) * _2031.y);\n            vec3 _2056 = normalize(normal);\n            normal = normalize(mix(_2056, normalize((_2056 * max(_2026.z, 0.0500000007450580596923828125)) + (_2053 - (_2056 * dot(_2056, _2053)))), vec3(clamp(_1884 * (_1937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5405;\n    if (fa_lm.z > 0.5)\n    {\n        _5405 = 0.0;\n    }\n    else\n    {\n        _5405 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5416 = _5405 < 1.0;\n    bool _5422;\n    if (_5416)\n    {\n        int param = li;\n        _5422 = fa_light_baked(param);\n    }\n    else\n    {\n        _5422 = _5416;\n    }\n    return _5422 ? _5405 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _658 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _671 = (c - (ru * hx)) - p;\n        vec3 _677 = ru * (2.0 * hx);\n        float _683 = max(dot(_677, _677), 9.9999999392252902907785028219223e-09);\n        float _687 = dot(_671, _677);\n        float t = clamp((-_687) / _683, 0.0, 1.0);\n        if (_658)\n        {\n            float _702 = dot(r, _677);\n            float _708 = _683 - (_702 * _702);\n            if (abs(_708) > (9.9999997473787516355514526367188e-06 * _683))\n            {\n                t = clamp(((dot(r, _671) * _702) - _687) / _708, 0.0, 1.0);\n            }\n        }\n        return (p + _671) + (_677 * t);\n    }\n    vec3 q = p;\n    float _740 = dot(r, axis);\n    bool _748;\n    if (_658)\n    {\n        _748 = abs(_740) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _748 = _658;\n    }\n    if (_748)\n    {\n        float _758 = dot(c - p, axis) / _740;\n        if (_758 > 0.0)\n        {\n            q = p + (r * _758);\n        }\n    }\n    vec3 _771 = q - c;\n    vec2 xy = vec2(dot(_771, ru), dot(_771, uu));\n    if (shape > 0.5)\n    {\n        float _786 = length(xy);\n        if (_786 > hx)\n        {\n            xy *= (hx / _786);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _578 = dot(d, right);\n    float _582 = dot(d, up);\n    float _593;\n    if (((_578 * _578) + (_582 * _582)) > 1.0000000133514319600180897396058e-10)\n    {\n        _593 = atan(_582, _578) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _593 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_593 - floor(_593)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _428 = abs(d);\n    float _430 = _428.x;\n    float _432 = _428.y;\n    bool _433 = _430 >= _432;\n    bool _441;\n    if (_433)\n    {\n        _441 = _430 >= _428.z;\n    }\n    else\n    {\n        _441 = _433;\n    }\n    int _442;\n    if (_441)\n    {\n        _442 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _456;\n        if (_432 >= _428.z)\n        {\n            _456 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _456 = (d.z > 0.0) ? 4 : 5;\n        }\n        _442 = _456;\n    }\n    return _442;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _824 = fa_light_base(param);\n    bool _828 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _824;\n    vec4 _832 = fa_light_texel(param_1);\n    int param_2 = _824 + 1;\n    vec4 _837 = fa_light_texel(param_2);\n    float _840 = _837.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _852 = _828 && (_840 > 2.5);\n    fa_light_is_area = _852;\n    bool _854 = _840 < 0.5;\n    vec3 l;\n    if (_854)\n    {\n        l = normalize(_832.xyz);\n        if (_828)\n        {\n            int param_3 = _824 + 6;\n            vec4 _868 = fa_light_texel(param_3);\n            if (_868.z > 0.5)\n            {\n                int param_4 = _824 + 4;\n                vec4 _878 = fa_light_texel(param_4);\n                int param_5 = _824 + 5;\n                vec4 _883 = fa_light_texel(param_5);\n                vec2 param_6 = _868.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _878.xyz) * _878.w, (-dot(world_pos, _883.xyz)) * _883.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _913 = _832.xyz;\n        vec3 _915 = _913 - world_pos;\n        vec3 to_light = _915;\n        float _918 = length(_915);\n        float reach = _918;\n        bool front = true;\n        if (_852)\n        {\n            int param_8 = _824 + 7;\n            reach = max(_918 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _824 + 4;\n            vec4 _942 = fa_light_texel(param_9);\n            int param_10 = _824 + 5;\n            vec4 _947 = fa_light_texel(param_10);\n            int param_11 = _824 + 6;\n            vec4 _952 = fa_light_texel(param_11);\n            float _953 = _952.w;\n            int param_12 = _824 + 2;\n            vec3 _960 = normalize(fa_light_texel(param_12).xyz);\n            bool _962 = _953 > 1.5;\n            bool _970;\n            if (!_962)\n            {\n                _970 = dot(_960, to_light) < 0.0;\n            }\n            else\n            {\n                _970 = _962;\n            }\n            front = _970;\n            vec3 r = vec3(0.0);\n            vec3 _979 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _983 = dot(n, n) > 0.5;\n            bool _991;\n            if (_983)\n            {\n                _991 = dot(_979, _979) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _991 = _983;\n            }\n            if (_991)\n            {\n                r = reflect(-normalize(_979), normalize(n));\n            }\n            vec3 param_13 = _913;\n            vec3 param_14 = _960;\n            vec3 param_15 = _942.xyz;\n            vec3 param_16 = _947.xyz;\n            float param_17 = _942.w;\n            float param_18 = _947.w;\n            float param_19 = _953;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1027 = length(to_light);\n        dist = _1027;\n        l = to_light / vec3(max(_1027, 9.9999997473787516355514526367188e-05));\n        float _1041 = reach / max(_832.w, 0.001000000047497451305389404296875);\n        float _1047 = clamp(1.0 - (_1041 * _1041), 0.0, 1.0);\n        float _1049;\n        if (front)\n        {\n            _1049 = _1047 * _1047;\n        }\n        else\n        {\n            _1049 = 0.0;\n        }\n        atten = _1049;\n        bool _1060 = _840 < 2.5;\n        if ((_840 > 1.5) && _1060)\n        {\n            int param_22 = _824 + 2;\n            vec4 _1068 = fa_light_texel(param_22);\n            float _1078 = _1068.w;\n            int param_23 = _824 + 3;\n            vec4 _1083 = fa_light_texel(param_23);\n            float _1084 = _1083.x;\n            float cos_inner = _1084;\n            if (_1084 > 1.5)\n            {\n                cos_inner = mix(_1078, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1078, cos_inner, dot(-l, normalize(_1068.xyz)));\n        }\n        if (_828 && (_840 < 1.5))\n        {\n            int param_24 = _824 + 6;\n            vec4 _1108 = fa_light_texel(param_24);\n            if (_1108.z > 0.5)\n            {\n                vec3 _1116 = -to_light;\n                int param_25 = _824 + 4;\n                int param_26 = _824 + 5;\n                vec3 _1130 = fa_light_texel(param_25).xyz;\n                vec3 _1134 = fa_light_texel(param_26).xyz;\n                vec3 _1143 = vec3(dot(_1116, _1130), dot(_1116, _1134), dot(_1116, cross(_1130, _1134)));\n                vec3 param_27 = _1143;\n                int _1147 = fa_cube_face(param_27);\n                int param_28 = _1147;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1174 = vec2(dot(_1143, cross(param_29, param_30)), dot(_1143, param_30)) / vec2(max(dot(_1143, param_29), 9.9999997473787516355514526367188e-05));\n                int _1178 = _1147 / 3;\n                vec2 param_31 = _1108.xy + (vec2(float(_1147 - (_1178 * 3)), float(_1178)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1174.x), 0.5 - (0.5 * _1174.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _824 + 7;\n            vec4 _1208 = fa_light_texel(param_33);\n            if (_1208.z > 0.5)\n            {\n                int param_34 = _824 + 2;\n                int param_35 = _824 + 4;\n                int param_36 = _824 + 5;\n                vec2 param_37 = _1208.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_828 && _1060)\n            {\n                int param_42 = _824 + 6;\n                vec4 _1255 = fa_light_texel(param_42);\n                int param_43 = _824 + 7;\n                vec4 _1260 = fa_light_texel(param_43);\n                bool _1263 = _1255.z > 0.5;\n                bool _1270;\n                if (!_1263)\n                {\n                    _1270 = _1260.z > 0.5;\n                }\n                else\n                {\n                    _1270 = _1263;\n                }\n                if (_1270)\n                {\n                    int param_44 = _824 + 2;\n                    vec4 _1277 = fa_light_texel(param_44);\n                    vec3 _1281 = normalize(_1277.xyz);\n                    int param_45 = _824 + 4;\n                    vec4 _1286 = fa_light_texel(param_45);\n                    int param_46 = _824 + 5;\n                    vec4 _1291 = fa_light_texel(param_46);\n                    if (_1263)\n                    {\n                        vec3 _1299 = -to_light;\n                        float _1306 = _1277.w;\n                        float _1322 = 0.5 / max(dot(_1299, _1281) * (sqrt(max(1.0 - (_1306 * _1306), 0.0)) / max(_1306, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1255.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1299, _1286.xyz) * _1322), 0.5 - (dot(_1299, _1291.xyz) * _1322));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1260.z > 0.5)\n                    {\n                        vec2 param_49 = _1260.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1281;\n                        vec3 param_52 = _1286.xyz;\n                        vec3 param_53 = _1291.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6836 = _837.xyz * atten;\n    if (_828)\n    {\n        _6836 *= fa_light_tint;\n    }\n    int _1391;\n    if (_854)\n    {\n        _1391 = 0;\n    }\n    else\n    {\n        _1391 = ((_840 > 1.5) && (_840 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6836, atten, 1.0, dist, _1391);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5663 = n < 0;\n    bool _5670;\n    if (!_5663)\n    {\n        _5670 = n >= fa_light_count();\n    }\n    else\n    {\n        _5670 = _5663;\n    }\n    if (_5670)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5678 = fa_cl_light(param);\n    int param_1 = _5678;\n    float _5682 = fa_baked_keep(param_1);\n    if (_5682 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5678;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5698 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5698.direction, _5698.color * _5682, _5698.attenuation * _5682, _5698.shadow, _5698._distance, _5698.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3365 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3368 = _3365.w > 0.5;\n    bool _3378;\n    if (_3368)\n    {\n        _3378 = abs(d - _3365.x) <= tol;\n    }\n    else\n    {\n        _3378 = _3368;\n    }\n    if (_3378)\n    {\n        best = min(best, mod(floor(_3365.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2180 = fa_shadow_depth(param, param_1);\n    float _2184;\n    if (conv.x < 0.5)\n    {\n        _2184 = _2180;\n    }\n    else\n    {\n        _2184 = (conv.y * conv.z) / (conv.z - (_2180 * (conv.z - conv.y)));\n    }\n    return _2184;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2230 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2236 = vec2(cos(_2230), sin(_2230));\n    vec2 dir = _2236;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2245;\n        if (k < 0.0)\n        {\n            _2245 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2245 = k;\n        }\n        float _2264 = clamp((_2245 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2283 = sqrt((float(i) + 0.5) * 0.0625) * _2264;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2283));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2297 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2297 < (zr - (_2283 * plane)))\n            {\n                sum += _2297;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2325 = sum / cnt;\n        float _2335;\n        if (k < 0.0)\n        {\n            _2335 = (-k) / max(_2325, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2335 = k;\n        }\n        radius = clamp(((max(zr - _2325, 0.0) * unit) * _2335) / texel_m, 1.5, 16.0);\n        dir = _2236;\n    }\n    float lit = 0.0;\n    int _2361 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2361; i_1++)\n    {\n        float _2380 = sqrt((float(i_1) + 0.5) / float(_2361)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2380));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2380 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2361);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2585 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2592;\n    if (!_2585)\n    {\n        _2592 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2592 = _2585;\n    }\n    if (_2592)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2605 = fa_light_texel(param);\n    float _2606 = _2605.x;\n    if (_2606 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2615 = int(_2606 + 0.5);\n    int param_1 = _2615;\n    vec4 _2619 = fa_light_texel(param_1);\n    int param_2 = _2615 + 1;\n    vec4 _2624 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2627 = _2619.y;\n    if (_2627 > 0.0)\n    {\n        float _2644 = 1.0 - smoothstep(0.75 * _2627, _2627, length(world - fa_shadows[27].xyz));\n        fade = _2644;\n        if (_2644 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2619.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2668 = (_2615 + 2) + (face * 6);\n    int param_4 = _2668;\n    int param_5 = _2668 + 1;\n    int param_6 = _2668 + 3;\n    vec4 _2682 = fa_light_texel(param_6);\n    int param_7 = _2668 + 4;\n    vec4 _2687 = fa_light_texel(param_7);\n    int param_8 = _2668 + 5;\n    vec4 _2692 = fa_light_texel(param_8);\n    float _2704 = _2692.x * max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2732 = clamp(dot(n, _2682.xyz), -1.0, 1.0);\n    float _2751 = min(sqrt(1.0 - (_2732 * _2732)) / max(abs(dot(n, world - lpos)) / max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2754 = _2624.y;\n    float _2756;\n    if (_2754 > 0.0)\n    {\n        _2756 = _2754;\n    }\n    else\n    {\n        _2756 = 1.5 * _2704;\n    }\n    vec4 _2776 = vec4(world + (n * (_2756 * sqrt(1.0 - (_2709 * _2709)))), 1.0);\n    float _2780 = dot(_2682, _2776);\n    float _2783 = _2692.y;\n    if (_2780 < _2783)\n    {\n        return 1.0;\n    }\n    vec2 _2798 = vec2(dot(fa_light_texel(param_4), _2776), dot(fa_light_texel(param_5), _2776)) / vec2(_2780);\n    float _2800 = _2798.x;\n    bool _2803 = _2800 < _2687.x;\n    bool _2812;\n    if (!_2803)\n    {\n        _2812 = _2800 > _2687.z;\n    }\n    else\n    {\n        _2812 = _2803;\n    }\n    bool _2821;\n    if (!_2812)\n    {\n        _2821 = _2798.y < _2687.y;\n    }\n    else\n    {\n        _2821 = _2812;\n    }\n    bool _2830;\n    if (!_2821)\n    {\n        _2830 = _2798.y > _2687.w;\n    }\n    else\n    {\n        _2830 = _2821;\n    }\n    if (_2830)\n    {\n        return 1.0;\n    }\n    float _2836 = _2624.x;\n    float _2838;\n    if (_2836 > 0.0)\n    {\n        _2838 = _2836;\n    }\n    else\n    {\n        _2838 = 1.5 * _2704;\n    }\n    vec2 param_9 = _2798;\n    vec4 param_10 = _2687;\n    float param_11 = _2780 - (_2838 * (1.0 + (0.5 * _2751)));\n    float param_12 = _2704;\n    float param_13 = 1.0;\n    float param_14 = _2692.z * 0.25;\n    float param_15 = (_2704 * min(_2751, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2783, _2692.z);\n    int param_17 = int(_2619.z + 0.5);\n    float param_18 = _2619.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3398 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3404;\n    if (_3398)\n    {\n        _3404 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3404 = _3398;\n    }\n    bool _3410;\n    if (_3404)\n    {\n        _3410 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3410 = _3404;\n    }\n    if (_3410)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3422 = fa_light_texel(param);\n        float _3423 = _3422.z;\n        if (_3423 > 0.5)\n        {\n            traced = true;\n            float _3436 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3442 = ((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3448 = vec4(world, 1.0);\n            float _3453 = dot(fa_mesh_fs_params[28], _3448);\n            if (_3453 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3470 = vec2(dot(fa_mesh_fs_params[26], _3448), dot(fa_mesh_fs_params[27], _3448)) / vec2(_3453);\n                float _3475 = (_3470.x * 0.5) + 0.5;\n                float _3479;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3479 = (_3470.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3479 = 0.5 - (_3470.y * 0.5);\n                }\n                bool _3495 = _3475 >= 0.0;\n                bool _3501;\n                if (_3495)\n                {\n                    _3501 = _3475 < 1.0;\n                }\n                else\n                {\n                    _3501 = _3495;\n                }\n                bool _3507;\n                if (_3501)\n                {\n                    _3507 = _3479 >= 0.0;\n                }\n                else\n                {\n                    _3507 = _3501;\n                }\n                bool _3513;\n                if (_3507)\n                {\n                    _3513 = _3479 < 1.0;\n                }\n                else\n                {\n                    _3513 = _3507;\n                }\n                if (_3513)\n                {\n                    ivec2 _3520 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3531 = clamp(ivec2(vec2(_3475, _3479) * fa_mesh_fs_params[24].zw), ivec2(0), _3520 - ivec2(1));\n                    float _3535;\n                    if (_3423 < 1.5)\n                    {\n                        _3535 = 1.0;\n                    }\n                    else\n                    {\n                        _3535 = (_3423 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3550 = texelFetch(fa_screen_tex_fa_shadow_smp, _3531, 0);\n                    bool _3553 = _3550.w > 0.5;\n                    bool _3563;\n                    if (_3553)\n                    {\n                        _3563 = abs(_3436 - _3550.x) <= _3442;\n                    }\n                    else\n                    {\n                        _3563 = _3553;\n                    }\n                    if (_3563)\n                    {\n                        best = mod(floor(_3550.z / _3535), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3531 + ivec2(-1);\n                        ivec2 param_2 = _3520;\n                        float param_3 = _3436;\n                        float param_4 = _3442;\n                        float param_5 = _3535;\n                        float param_6 = best;\n                        float _3589 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3589;\n                        ivec2 param_7 = _3531 + ivec2(0, -1);\n                        ivec2 param_8 = _3520;\n                        float param_9 = _3436;\n                        float param_10 = _3442;\n                        float param_11 = _3535;\n                        float param_12 = _3589;\n                        float _3604 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3604;\n                        ivec2 param_13 = _3531 + ivec2(1, -1);\n                        ivec2 param_14 = _3520;\n                        float param_15 = _3436;\n                        float param_16 = _3442;\n                        float param_17 = _3535;\n                        float param_18 = _3604;\n                        float _3619 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3619;\n                        ivec2 param_19 = _3531 + ivec2(-1, 0);\n                        ivec2 param_20 = _3520;\n                        float param_21 = _3436;\n                        float param_22 = _3442;\n                        float param_23 = _3535;\n                        float param_24 = _3619;\n                        float _3634 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3634;\n                        ivec2 param_25 = _3531 + ivec2(1, 0);\n                        ivec2 param_26 = _3520;\n                        float param_27 = _3436;\n                        float param_28 = _3442;\n                        float param_29 = _3535;\n                        float param_30 = _3634;\n                        float _3649 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3649;\n                        ivec2 param_31 = _3531 + ivec2(-1, 1);\n                        ivec2 param_32 = _3520;\n                        float param_33 = _3436;\n                        float param_34 = _3442;\n                        float param_35 = _3535;\n                        float param_36 = _3649;\n                        float _3664 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3664;\n                        ivec2 param_37 = _3531 + ivec2(0, 1);\n                        ivec2 param_38 = _3520;\n                        float param_39 = _3436;\n                        float param_40 = _3442;\n                        float param_41 = _3535;\n                        float param_42 = _3664;\n                        float _3679 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3679;\n                        ivec2 param_43 = _3531 + ivec2(1);\n                        ivec2 param_44 = _3520;\n                        float param_45 = _3436;\n                        float param_46 = _3442;\n                        float param_47 = _3535;\n                        float param_48 = _3679;\n                        float _3694 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3694;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3697 = !traced;\n    bool _3704;\n    if (!_3697)\n    {\n        _3704 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3704 = _3697;\n    }\n    if (_3704)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2123;\n    if (i == 0)\n    {\n        _2123 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2139;\n        if (i == 1)\n        {\n            _2139 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2147;\n            if (i == 2)\n            {\n                _2147 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2147 = fa_shadows[24].w;\n            }\n            _2139 = _2147;\n        }\n        _2123 = _2139;\n    }\n    return _2123;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2426 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2431 = clamp(dot(n, l), 0.0, 1.0);\n    float _2437 = sqrt(1.0 - (_2431 * _2431));\n    float _2445 = min(_2437 / max(_2431, 0.20000000298023223876953125), 4.0);\n    float _2450;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2450 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2450 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2475 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2450 * _2437)), 1.0);\n    float _2482 = _2475.x;\n    bool _2485 = _2482 < fa_shadows[ci * 1 + 16].x;\n    bool _2494;\n    if (!_2485)\n    {\n        _2494 = _2482 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2494 = _2485;\n    }\n    bool _2503;\n    if (!_2494)\n    {\n        _2503 = _2475.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2503 = _2494;\n    }\n    bool _2512;\n    if (!_2503)\n    {\n        _2512 = _2475.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2512 = _2503;\n    }\n    bool _2519;\n    if (!_2512)\n    {\n        _2519 = _2475.z > 1.0;\n    }\n    else\n    {\n        _2519 = _2512;\n    }\n    if (_2519)\n    {\n        return -1.0;\n    }\n    float _2527;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2527 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2527 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2475.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2475.z - ((_2527 * (1.0 + (0.5 * _2445))) / _2426);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2426;\n    float param_5 = _2426 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2445, 3.0)) * 0.5) / _2426;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2905 = int(fa_shadows[25].x + 0.5);\n    if (_2905 < 1)\n    {\n        return 1.0;\n    }\n    float _2920 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2905 - 1;\n    if (_2920 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2932 = _2905 > 1;\n    bool _2939;\n    if (_2932)\n    {\n        _2939 = _2920 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2939 = _2932;\n    }\n    if (_2939)\n    {\n        ci = 1;\n    }\n    bool _2943 = _2905 > 2;\n    bool _2950;\n    if (_2943)\n    {\n        _2950 = _2920 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        ci = 2;\n    }\n    bool _2954 = _2905 > 3;\n    bool _2961;\n    if (_2954)\n    {\n        _2961 = _2920 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    if (_2961)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2972 = min(_2905, 4);\n    float _3013;\n    for (int c = ci; c < _2972; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2992 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2992;\n            break;\n        }\n        if (_2992 < 0.0)\n        {\n            continue;\n        }\n        s = _2992;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3013 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3013 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3032 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3013, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2920 - (fa_shadow_split_at(param_7) - _3032)) / _3032, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3064;\n        if ((ci + 1) < _2905)\n        {\n            _3064 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3064 = 1.0;\n        }\n        s = mix(s, _3064, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3172 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3178;\n    if (_3172)\n    {\n        _3178 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3178 = _3172;\n    }\n    if (_3178)\n    {\n        float _3192 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3200 = vec4(fa_world_pos, 1.0);\n        float _3206 = dot(fa_mesh_fs_params[28], _3200);\n        if (_3206 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3225 = vec2(dot(fa_mesh_fs_params[26], _3200), dot(fa_mesh_fs_params[27], _3200)) / vec2(_3206);\n            float _3230 = (_3225.x * 0.5) + 0.5;\n            float _3234;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3234 = (_3225.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3234 = 0.5 - (_3225.y * 0.5);\n            }\n            bool _3250 = _3230 >= 0.0;\n            bool _3256;\n            if (_3250)\n            {\n                _3256 = _3230 < 1.0;\n            }\n            else\n            {\n                _3256 = _3250;\n            }\n            bool _3262;\n            if (_3256)\n            {\n                _3262 = _3234 >= 0.0;\n            }\n            else\n            {\n                _3262 = _3256;\n            }\n            bool _3268;\n            if (_3262)\n            {\n                _3268 = _3234 < 1.0;\n            }\n            else\n            {\n                _3268 = _3262;\n            }\n            if (_3268)\n            {\n                vec4 _3293 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3230, _3234) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3296 = _3293.w > 0.5;\n                bool _3312;\n                if (_3296)\n                {\n                    _3312 = abs(_3192 - _3293.x) <= (((0.00200000009499490261077880859375 * _3192) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3312 = _3296;\n                }\n                if (_3312)\n                {\n                    rt_hit = true;\n                    rt_vis = _3293.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3319 = !rt_hit;\n    bool _3326;\n    if (!_3319)\n    {\n        _3326 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3326 = _3319;\n    }\n    if (_3326)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3342;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3342 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3342 = rt_vis;\n        }\n        return _3342;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5149 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5156;\n    if (!_5149)\n    {\n        _5156 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5156 = _5149;\n    }\n    if (_5156)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5169 = fa_light_texel(param);\n    float _5170 = _5169.y;\n    float len = _5170;\n    if (_5170 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5182 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5191 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5182);\n    if (_5191 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5197 = len;\n    float _5200 = min(_5197, 0.89999997615814208984375 * dist);\n    len = _5200;\n    float _5205 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5182);\n    float _5210 = _5205 + (0.5 * _5200);\n    vec3 _5216 = world + (gn * _5205);\n    float _5218 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5279;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5233 = (float(k) + _5218) * 0.083333335816860198974609375;\n        vec3 _5241 = _5216 + (l * (_5233 * len));\n        vec4 _5247 = vec4(_5241, 1.0);\n        float _5252 = dot(fa_mesh_fs_params[28], _5247);\n        if (_5252 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5270 = vec2(dot(fa_mesh_fs_params[26], _5247), dot(fa_mesh_fs_params[27], _5247)) / vec2(_5252);\n        float _5274 = _5270.x * 0.5;\n        float _5275 = _5274 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5279 = (_5270.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5279 = 0.5 - (_5270.y * 0.5);\n        }\n        bool _5295 = _5275 < 0.0;\n        bool _5302;\n        if (!_5295)\n        {\n            _5302 = _5275 >= 1.0;\n        }\n        else\n        {\n            _5302 = _5295;\n        }\n        bool _5309;\n        if (!_5302)\n        {\n            _5309 = _5279 < 0.0;\n        }\n        else\n        {\n            _5309 = _5302;\n        }\n        bool _5316;\n        if (!_5309)\n        {\n            _5316 = _5279 >= 1.0;\n        }\n        else\n        {\n            _5316 = _5309;\n        }\n        if (_5316)\n        {\n            break;\n        }\n        vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5275, _5279) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5340.w < 0.5)\n        {\n            continue;\n        }\n        float _5358 = (dot(fa_mesh_fs_params[29].xyz, _5241) + fa_mesh_fs_params[29].w) - _5340.x;\n        if ((_5358 > _5205) && (_5358 < _5210))\n        {\n            occ = max(occ, (1.0 - (_5233 * _5233)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5275, 0.5 - _5274), min(_5279, 1.0 - _5279))));\n        }\n    }\n    return 1.0 - (occ * _5191);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5490 = fa_baked_keep(param);\n    if (_5490 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5516 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7017 = _5516.color;\n    float _7018 = _5516.attenuation;\n    float _7019 = _5516.shadow;\n    bool _5519 = _5516.type == 0;\n    if (_5519 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5516.direction;\n        float _5530 = fa_shadow_factor(param_5, param_6);\n        _7019 = _5530;\n        _7017 *= _5530;\n    }\n    else\n    {\n        bool _5541 = _5516.type != 0;\n        bool _5547;\n        if (_5541)\n        {\n            _5547 = _7018 > 0.0;\n        }\n        else\n        {\n            _5547 = _5541;\n        }\n        if (_5547)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5516.direction;\n            float _5566 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7019 = _5566;\n            _7017 *= _5566;\n        }\n    }\n    bool _5576 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5582;\n    if (_5576)\n    {\n        _5582 = _7018 > 0.0;\n    }\n    else\n    {\n        _5582 = _5576;\n    }\n    if (_5582)\n    {\n        float _5589;\n        if (_5519)\n        {\n            _5589 = 1000000000.0;\n        }\n        else\n        {\n            _5589 = _5516._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5516.direction;\n        float param_18 = _5589;\n        float _5607 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7019 *= _5607;\n        _7017 *= _5607;\n    }\n    float _5620 = _7018;\n    float _5621 = _5620 * _5490;\n    _7018 = _5621;\n    vec3 _5625 = _7017;\n    vec3 _5626 = _5625 * _5490;\n    _7017 = _5626;\n    return LightSample(_5516.direction, _5626, _5621, _7019, _5516._distance, _5516.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5637 = n < 0;\n    bool _5644;\n    if (!_5637)\n    {\n        _5644 = n >= fa_light_count();\n    }\n    else\n    {\n        _5644 = _5637;\n    }\n    if (_5644)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5659 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5659;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4383 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4391 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4394 = int(_4383);\n    int _4397 = int(_4391);\n    float _4407 = _4391 - float(_4397);\n    int _4463 = (_4394 * 9) + _4397;\n    int _4483 = ((_4394 + 1) * 9) + _4397;\n    return mix(mix(_4458[_4463], _4458[_4463 + 1], _4407), mix(_4458[_4483], _4458[_4483 + 1], _4407), _4383 - float(_4394));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6848 = false;\n    float _6849 = 1.0;\n    float _6850 = 1.0;\n    float _6851 = 1.0;\n    float _6852 = 0.0;\n    float _6853 = 0.0;\n    float _6854 = 0.0;\n    float _6855 = 0.0;\n    float _6857 = 1.0;\n    bool _6858 = false;\n    vec3 _6859 = vec3(0.0);\n    float _6860 = 1.0;\n    float _6861 = 1.0;\n    float _6862 = 1.0;\n    float _6863 = 0.0;\n    float _6864 = 0.0;\n    vec3 _6865 = vec3(1.0, 0.0, 0.0);\n    vec3 _6866 = vec3(0.0, 0.0, 1.0);\n    float _6867 = 1.0;\n    float _6868 = 1.0;\n    bool _6869 = false;\n    float _6870 = 0.0;\n    vec3 _6871 = vec3(1.0, 0.0, 0.0);\n    float _6872 = 0.0;\n    float _6873 = 0.0;\n    vec3 _6874 = vec3(1.0);\n    float _6875 = 0.0;\n    float _4543 = clamp(s.specular, 0.0, 1.0);\n    float _4547 = clamp(s.ior, 1.0, 3.0);\n    bool _4552 = (_4543 != 1.0) || (_4547 != 1.5);\n    bool _4561;\n    if (!_4552)\n    {\n        _4561 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4561 = _4552;\n    }\n    if (_4561)\n    {\n        float _4569 = (_4547 - 1.0) / (_4547 + 1.0);\n        f0 = mix(min(vec3(_4569 * _4569) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4543, s.albedo, vec3(metallic));\n        _6849 = mix(_4543, 1.0, metallic);\n        _6848 = true;\n    }\n    float _4596 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4596 > 0.0)\n    {\n        float _4604 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6852 = _4596;\n        _6853 = _4604;\n        float _4611 = _4604 * _4604;\n        _6854 = _4611;\n        _6855 = _4611 * _4611;\n        float _4623 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6857 = _4623;\n        _6850 = 1.0 - (_4596 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4623, 0.0, 1.0), 5.0))));\n        _6848 = true;\n    }\n    vec3 _4642 = max(s.sheen_color, vec3(0.0));\n    float _4651 = max(_4642.x, max(_4642.y, _4642.z));\n    if (_4651 > 0.0)\n    {\n        float _4659 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6858 = true;\n        _6859 = _4642;\n        _6860 = _4659;\n        _6861 = _4659 * _4659;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4659;\n        float _4676 = fa_sheen_albedo(param, param_1);\n        _6863 = _4676;\n        _6862 = 1.0 - min(_4651 * _4676, 1.0);\n        _6848 = true;\n    }\n    _6851 = _6850 * _6862;\n    float _4695 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4695 != 0.0)\n    {\n        vec3 _4710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4710;\n        if (dot(_4710, _4710) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4722 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4722.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4722.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4722.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4726 = t;\n        vec3 _4727 = normalize(_4726);\n        t = _4727;\n        vec3 _4752 = normalize((_4727 * cos(s.anisotropy_rotation)) + ((cross(n, _4727) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6865 = _4752;\n        _6866 = cross(n, _4752);\n        float _4762 = roughness * roughness;\n        float _4768 = mix(_4762, 1.0, _4695 * _4695);\n        bool _4770 = _4695 > 0.0;\n        _6867 = _4770 ? _4768 : _4762;\n        _6868 = _4770 ? _4762 : _4768;\n        _6864 = _4695;\n        _6848 = true;\n    }\n    float _4787 = clamp(s.hair, 0.0, 1.0);\n    if (_4787 > 0.0)\n    {\n        vec3 _4802 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _4802;\n        if (dot(_4802, _4802) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_4813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4817 = t_1;\n        vec3 _4818 = normalize(_4817);\n        t_1 = _4818;\n        vec3 _4827 = cross(n, _4818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _6871 = normalize((t_1 * s.hair_flow.x) + (_4827 * s.hair_flow.y));\n        }\n        else\n        {\n            _6871 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_4827 * sin(s.anisotropy_rotation)));\n        }\n        _6869 = true;\n        _6870 = _4787;\n        _6872 = clamp(s.hair_shift, -1.0, 1.0);\n        _6873 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _6874 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _6875 = clamp(s.hair_wrap, 0.0, 1.0) * _4787;\n        _6848 = true;\n    }\n    return FaLayers(_6848, _6849, _6850, _6851, _6852, _6853, _6854, _6855, i.world_normal, _6857, _6858, _6859, _6860, _6861, _6862, _6863, _6864, _6865, _6866, _6867, _6868, _6869, _6870, _6871, _6872, _6873, _6874, _6875);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4347 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4350 = _4347.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4350 * _4350, exp2((-9.27999973297119140625) * ndv)) * _4350) + _4347.y)) + _4347.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3934 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3941 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3948 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3954 = dot(bx.xyz, d);\n    float _3958 = dot(by.xyz, d);\n    float _3962 = dot(bz.xyz, d);\n    float _3968;\n    if (_3954 > 9.9999999747524270787835121154785e-07)\n    {\n        _3968 = (1.0 - _3934) / _3954;\n    }\n    else\n    {\n        float _3982;\n        if (_3954 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3982 = ((-1.0) - _3934) / _3954;\n        }\n        else\n        {\n            _3982 = 1000000015047466219876688855040.0;\n        }\n        _3968 = _3982;\n    }\n    float tx = _3968;\n    float _3999;\n    if (_3958 > 9.9999999747524270787835121154785e-07)\n    {\n        _3999 = (1.0 - _3941) / _3958;\n    }\n    else\n    {\n        float _4012;\n        if (_3958 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4012 = ((-1.0) - _3941) / _3958;\n        }\n        else\n        {\n            _4012 = 1000000015047466219876688855040.0;\n        }\n        _3999 = _4012;\n    }\n    float ty = _3999;\n    float _4028;\n    if (_3962 > 9.9999999747524270787835121154785e-07)\n    {\n        _4028 = (1.0 - _3948) / _3962;\n    }\n    else\n    {\n        float _4041;\n        if (_3962 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4041 = ((-1.0) - _3948) / _3962;\n        }\n        else\n        {\n            _4041 = 1000000015047466219876688855040.0;\n        }\n        _4028 = _4041;\n    }\n    float _4053 = tx;\n    float _4056 = (_4053 > 0.0) ? _4053 : 1000000015047466219876688855040.0;\n    tx = _4056;\n    float _4057 = ty;\n    float _4060 = (_4057 > 0.0) ? _4057 : 1000000015047466219876688855040.0;\n    ty = _4060;\n    float _4070 = min(_4056, min(_4060, (_4028 > 0.0) ? _4028 : 1000000015047466219876688855040.0));\n    if (_4070 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4086 = (fa_world_pos + (d * _4070)) - posw.xyz;\n    vec3 _4091;\n    if (dot(_4086, _4086) > 1.0000000133514319600180897396058e-10)\n    {\n        _4091 = normalize(_4086);\n    }\n    else\n    {\n        _4091 = d;\n    }\n    return _4091;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3748 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3751 = _3748.x;\n    float _3753 = _3748.z;\n    vec2 e = vec2(_3751, _3753);\n    if (_3748.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3753)) * ((_3751 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3751)) * ((_3753 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = res + 2.0;\n    }\n    float _3810;\n    if (lv == 0)\n    {\n        _3810 = 0.0;\n    }\n    else\n    {\n        _3810 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3800, _3810)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3856;\n    if (res > 64.5)\n    {\n        _3856 = 5.0;\n    }\n    else\n    {\n        _3856 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3871 = clamp(rough, 0.0, 1.0) * (_3856 - 1.0);\n    int _3878 = int(min(floor(_3871), _3856 - 2.0));\n    float _3883 = _3871 - float(_3878);\n    vec3 param = d;\n    vec2 _3887 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3878;\n    vec2 param_4 = _3887;\n    vec3 _3897 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3883 < 0.00200000009499490261077880859375)\n    {\n        return _3897;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3878 + 1;\n    vec2 param_8 = _3887;\n    return mix(_3897, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3883));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4109 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4113 = _4109 > 0.0005000000237487256526947021484375;\n    bool _4120;\n    if (_4113)\n    {\n        _4120 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4120 = _4113;\n    }\n    if (_4120)\n    {\n        float _4126 = rough * rough;\n        float _4157 = 0.60000002384185791015625 * _4126;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4126)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4157, 0.0500000007450580596923828125 + _4157, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4126 * 0.60000002384185791015625)) * _4109;\n    }\n    vec4 _4223;\n    vec4 _4244;\n    vec4 _4258;\n    vec4 _4272;\n    vec4 _4286;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4109;\n        bool _4213;\n        if (_4113)\n        {\n            _4213 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4213 = _4113;\n        }\n        bool run = _4213;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4223 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4223 = fa_mesh_fs_params[47];\n            }\n            origin = _4223.xy;\n            res = _4223.z;\n            wgt = _4223.w;\n            run = _4223.w > 0.0;\n            if (t == 1)\n            {\n                _4244 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4244 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4258 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4258 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4272 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4272 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4286 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4286 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4244;\n                vec4 param_2 = _4258;\n                vec4 param_3 = _4272;\n                vec4 param_4 = _4286;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _4906 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4906, _4906) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_4906), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _4934;\n            if (L.aniso >= 0.0)\n            {\n                _4934 = L.b;\n            }\n            else\n            {\n                _4934 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_4934, v), _4934), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4965 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4965.x) + (vec3(L.f90) * _4965.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5035 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5035.x) + _5035.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5096 = clamp(s.metallic, 0.0, 1.0);\n    float _5100 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5111 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5111;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5096;\n    float param_5 = _5100;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5096));\n    FaLayers _5128 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5128;\n    vec3 param_8 = _5111;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5100;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5728 = fa_light_unshadowed(param, param_1);\n        float _5736 = dot(_5728.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5736 > bestPower)\n        {\n            bestPower = _5736;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5765 = fa_light(param_2, param_3);\n        float _5773;\n        if (dot(s.normal, _5765.direction) > 0.5)\n        {\n            _5773 = 1.0;\n        }\n        else\n        {\n            _5773 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5765.color) * _5773);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    float _3102 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3107 = _3092 > 0;\n    bool _3116;\n    if (_3107)\n    {\n        int param = _3092 - 1;\n        _3116 = _3102 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3122 = _3092 > 1;\n        bool _3129;\n        if (_3122)\n        {\n            _3129 = _3102 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3129 = _3122;\n        }\n        if (_3129)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3135 = _3092 > 2;\n        bool _3142;\n        if (_3135)\n        {\n            _3142 = _3102 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3142 = _3135;\n        }\n        if (_3142)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3148 = _3092 > 3;\n        bool _3155;\n        if (_3148)\n        {\n            _3155 = _3102 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3155 = _3148;\n        }\n        if (_3155)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5872 = ivec2(frag) & ivec2(3);\n    int _5875 = _5872.x;\n    int _5878 = _5872.y;\n    int _5879 = _5878 & 1;\n    int _5892 = _5878 >> 1;\n    return (float((4 * ((2 * ((_5875 & 1) ^ _5879)) + _5879)) + ((2 * ((_5875 >> 1) ^ _5892)) + _5892)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _5915 = fa_mesh_fs_params[54].z > 0.5;\n    if (_5915)\n    {\n        vec3 param = c;\n        vec3 _5920 = fa_linear_to_srgb(param);\n        c = _5920;\n    }\n    float _5925 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _5930;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _5930 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5930 = 0.5;\n    }\n    c = floor((c * _5925) + vec3(_5930)) / vec3(_5925);\n    if (_5915)\n    {\n        vec3 param_2 = c;\n        vec3 _5956 = fa_srgb_to_linear(param_2);\n        c = _5956;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6672 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6672 = -_6672;\n    }\n    vec2 param = fa_uv;\n    vec2 _6307 = fa_retro_uv(param);\n    vec3 _6317 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface _6325 = fa_standard_surface(param_2);\n    vec3 _6703 = _6325.albedo;\n    float _6704 = _6325.alpha;\n    vec3 _6705 = _6325.normal;\n    float _6706 = _6325.metallic;\n    float _6707 = _6325.roughness;\n    float _6708 = _6325.occlusion;\n    vec3 _6709 = _6325.emission;\n    float _6710 = _6325.clearcoat;\n    float _6711 = _6325.clearcoat_roughness;\n    vec3 _6712 = _6325.sheen_color;\n    float _6713 = _6325.sheen_roughness;\n    float _6714 = _6325.anisotropy;\n    float _6715 = _6325.anisotropy_rotation;\n    float _6716 = _6325.specular;\n    float _6717 = _6325.ior;\n    vec3 _6718 = _6325.specular_color;\n    float _6719 = _6325.transmission;\n    float _6720 = _6325.thickness;\n    vec3 _6721 = _6325.attenuation_color;\n    float _6722 = _6325.attenuation_distance;\n    float _6723 = _6325.hair;\n    float _6724 = _6325.hair_shift;\n    float _6725 = _6325.hair_secondary_shift;\n    vec3 _6726 = _6325.hair_secondary_color;\n    float _6727 = _6325.hair_wrap;\n    vec2 _6728 = _6325.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface param_4 = _6325;\n    surface(param_3, param_4);\n    _6703 = param_4.albedo;\n    _6704 = param_4.alpha;\n    _6705 = param_4.normal;\n    _6706 = param_4.metallic;\n    _6707 = param_4.roughness;\n    _6708 = param_4.occlusion;\n    _6709 = param_4.emission;\n    _6710 = param_4.clearcoat;\n    _6711 = param_4.clearcoat_roughness;\n    _6712 = param_4.sheen_color;\n    _6713 = param_4.sheen_roughness;\n    _6714 = param_4.anisotropy;\n    _6715 = param_4.anisotropy_rotation;\n    _6716 = param_4.specular;\n    _6717 = param_4.ior;\n    _6718 = param_4.specular_color;\n    _6719 = param_4.transmission;\n    _6720 = param_4.thickness;\n    _6721 = param_4.attenuation_color;\n    _6722 = param_4.attenuation_distance;\n    _6723 = param_4.hair;\n    _6724 = param_4.hair_shift;\n    _6725 = param_4.hair_secondary_shift;\n    _6726 = param_4.hair_secondary_color;\n    _6727 = param_4.hair_wrap;\n    _6728 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6672;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6703 = param_7;\n    _6705 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6703;\n    }\n    else\n    {\n        vec3 _6364 = _6705;\n        vec3 _6365 = normalize(_6364);\n        _6705 = _6365;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n        Surface param_10 = Surface(_6703, _6704, _6365, _6706, _6707, _6708, _6709, _6710, _6711, _6712, _6713, _6714, _6715, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728);\n        vec3 _6376 = lighting(param_9, param_10);\n        result = _6376;\n    }\n    vec3 _6380 = result;\n    vec3 _6381 = _6380 + _6709;\n    result = _6381;\n    vec3 param_11 = _6381;\n    vec3 param_12 = fa_world_pos;\n    result = fa_shadow_debug(param_11, param_12);\n    bool _6390 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6397;\n    if (!_6390)\n    {\n        _6397 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6397 = _6390;\n    }\n    if (_6397)\n    {\n        vec3 _6406 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6412 = dot(_6406, fa_mesh_fs_params[9].xyz);\n        bool _6416 = fa_mesh_fs_params[9].w > 0.5;\n        float _6417;\n        if (_6416)\n        {\n            _6417 = _6412;\n        }\n        else\n        {\n            _6417 = length(_6406);\n        }\n        float _6429 = _6417 - fa_mesh_fs_params[8].x;\n        if (_6429 > 0.0)\n        {\n            float _6438 = fa_mesh_fs_params[7].w * _6429;\n            float tau = _6438 * _6438;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6454;\n                if (_6416)\n                {\n                    _6454 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6412);\n                }\n                else\n                {\n                    _6454 = fa_mesh_fs_params[0].y;\n                }\n                float _6475 = mix(_6454, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6417, 0.0, 1.0));\n                float _6479 = fa_world_pos.y - _6475;\n                float _6484 = _6475 - fa_mesh_fs_params[8].z;\n                float _6489 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6492 = _6484 <= 0.0;\n                bool _6493 = !_6492;\n                bool _6499;\n                if (_6493)\n                {\n                    _6499 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6499 = _6492;\n                }\n                float _6500;\n                if (_6499)\n                {\n                    _6500 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6500 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0));\n                }\n                bool _6527;\n                if (_6493)\n                {\n                    _6527 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6527 = _6492;\n                }\n                float _6528;\n                if (_6527)\n                {\n                    _6528 = fa_mesh_fs_params[8].y * _6484;\n                }\n                else\n                {\n                    _6528 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6553 = _6489 <= 0.0;\n                bool _6560;\n                if (!_6553)\n                {\n                    _6560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6560 = _6553;\n                }\n                float _6561;\n                if (_6560)\n                {\n                    _6561 = fa_mesh_fs_params[8].y * _6489;\n                }\n                else\n                {\n                    _6561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6489, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6588;\n                if (abs(_6479) < 0.001000000047497451305389404296875)\n                {\n                    _6588 = _6500;\n                }\n                else\n                {\n                    _6588 = (_6561 - _6528) / _6479;\n                }\n                tau += (_6429 * max(_6588, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_6417 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_13 = result;\n        vec3 _6658 = fa_retro_depth(param_13);\n        result = _6658;\n    }\n    fa_frag_color = vec4(result, _6704);\n}\n\n",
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
            "inst_name": "_480",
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
            "inst_name": "_2133",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5779",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _408 = int(fa_skin[0].y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    vec4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexID >= _427)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        vec4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexID) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _561 = tangent;\n    vec3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _274 = int(fa_skin[0].x);\n    if (_274 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _595.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 _624 = fa_retro_snap(param_6);\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4458[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _5856;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _5856 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5856 = uv;\n    }\n    return _5856;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1409 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1416;\n    if (!_1409)\n    {\n        _1416 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1416 = _1409;\n    }\n    bool _1424;\n    if (!_1416)\n    {\n        _1424 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1424 = _1416;\n    }\n    bool _1431;\n    if (!_1424)\n    {\n        _1431 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1431 = _1424;\n    }\n    bool _1438;\n    if (!_1431)\n    {\n        _1438 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1438 = _1431;\n    }\n    if (_1438)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1448 = vec4(world_pos, 1.0);\n    float _1454 = dot(fa_mesh_fs_params[16], _1448);\n    if (!(_1454 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1476 = vec2(dot(fa_mesh_fs_params[14], _1448), dot(fa_mesh_fs_params[15], _1448)) / vec2(_1454);\n    int _1480 = int(fa_mesh_fs_params[18].x);\n    int _1484 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1484) + clamp(int(floor(((_1476.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1484 - 1)) * _1480)) + clamp(int(floor(((_1476.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1480 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1560 = fa_cluster_texel(param);\n    return ivec2(int(_1560.x), int(_1560.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _5435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _5438 = fwidth(_5435);\n    bool _5441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5448;\n    if (!_5441)\n    {\n        _5448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _5448 = _5441;\n    }\n    if (_5448)\n    {\n        fa_rt_slope = min(1.5 * _5438, 0.100000001490116119384765625 * _5435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _5464 = fa_cluster_lookup(param);\n    fa_cl_slot = _5464.x;\n    fa_cl_local = _5464.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _5840 = fa_linear_to_srgb(param);\n        c = _5840;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _5848 = fa_srgb_to_linear(param_1);\n            c = _5848;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _361;\n    if (i.front_facing)\n    {\n        _361 = i.world_normal;\n    }\n    else\n    {\n        _361 = -i.world_normal;\n    }\n    vec3 _385 = normalize(i.world_tangent.xyz - (_361 * dot(_361, i.world_tangent.xyz)));\n    vec3 _413 = normalize(((_385 * m.x) + ((cross(_361, _385) * i.world_tangent.w) * m.y)) + (_361 * m.z));\n    vec3 _416;\n    if (i.front_facing)\n    {\n        _416 = _413;\n    }\n    else\n    {\n        _416 = -_413;\n    }\n    return _416;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _5988 = fa_tex_fix(param_2, param_3);\n    vec4 _7303 = base_t;\n    _7303.x = _5988.x;\n    _7303.y = _5988.y;\n    _7303.z = _5988.z;\n    base_t = _7303;\n    vec4 _6002 = (_7303 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _7065 = i.world_normal;\n    vec2 _7088 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6038 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6038 * 2.0) - vec3(1.0);\n        bool _6045 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6052;\n        if (_6045)\n        {\n            _6052 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6052 = _6045;\n        }\n        if (_6052)\n        {\n            _7088 = m.xy;\n        }\n        else\n        {\n            vec3 _6061 = m;\n            vec2 _6063 = _6061.xy * fa_mesh_fs_params[6].x;\n            vec3 _7311 = _6061;\n            _7311.x = _6063.x;\n            _7311.y = _6063.y;\n            m = _7311;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _7311;\n            _7065 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _6093 = fa_tex_fix(param_12, param_13);\n    vec4 _7314 = mrt;\n    _7314.x = _6093.x;\n    _7314.y = _6093.y;\n    _7314.z = _6093.z;\n    mrt = _7314;\n    vec4 _6123 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _6123.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _6134 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _6166 = fa_tex_fix(param_20, param_21);\n    float _7070 = fa_mesh_fs_params[20].x;\n    float _7071 = fa_mesh_fs_params[20].y;\n    float _7074 = fa_mesh_fs_params[20].z;\n    float _7073 = fa_mesh_fs_params[21].w;\n    float _7076 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _7070 *= _6134.y;\n            _7071 *= _6134.z;\n            _7073 *= _6123.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _7074 *= mrt.x;\n            _7076 *= mrt.w;\n        }\n    }\n    return Surface(_6002.xyz, _6002.w, _7065, clamp(fa_mesh_fs_params[5].x * _6093.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _6093.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_6134.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _6166), _7070, _7071, fa_mesh_fs_params[21].xyz, _7073, _7074, fa_mesh_fs_params[20].w, _7076, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _7088);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1640 = rect.zw - rect.xy;\n    vec2 _1644 = _1640 * atlas;\n    vec2 _1648 = ddx * _1644;\n    vec2 _1652 = ddy * _1644;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1640), clamp(0.5 * log2(max(max(dot(_1648, _1648), dot(_1652, _1652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1685 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    if (_1692)\n    {\n        return;\n    }\n    vec3 _1698 = dFdx(world_pos);\n    vec3 _1701 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1705 = fa_cluster_texel(param);\n    int _1709 = int(_1705.w);\n    if (_1709 < 1)\n    {\n        return;\n    }\n    int _1719 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1719;\n    vec4 _1723 = fa_light_texel(param_1);\n    vec2 _1726 = _1723.yz;\n    int _1730 = int(_1723.w);\n    int param_2 = _1719 + 1;\n    vec4 _1735 = fa_light_texel(param_2);\n    float _1736 = _1735.x;\n    int _1742 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1746 = int(_1705.z);\n    vec3 _2011;\n    for (int k = 0; k < _1709; k++)\n    {\n        int _1759 = _1746 + k;\n        int param_3 = _1730 + (_1759 >> 2);\n        int _1776 = (_1719 + 2) + (int(fa_light_texel(param_3)[_1759 & 3]) * 7);\n        int param_4 = _1776 + 6;\n        vec4 _1781 = fa_light_texel(param_4);\n        if (((int(_1781.w + 0.5) >> _1742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1776;\n        vec4 _1796 = fa_light_texel(param_5);\n        int param_6 = _1776 + 1;\n        vec4 _1801 = fa_light_texel(param_6);\n        int param_7 = _1776 + 2;\n        vec4 _1806 = fa_light_texel(param_7);\n        vec3 _1809 = _1796.xyz;\n        float _1814 = dot(_1809, world_pos) + _1796.w;\n        vec3 _1816 = _1801.xyz;\n        float _1821 = dot(_1816, world_pos) + _1801.w;\n        vec3 _1823 = _1806.xyz;\n        float _1828 = dot(_1823, world_pos) + _1806.w;\n        bool _1833 = abs(_1814) > 0.5;\n        bool _1841;\n        if (!_1833)\n        {\n            _1841 = abs(_1821) > 0.5;\n        }\n        else\n        {\n            _1841 = _1833;\n        }\n        bool _1849;\n        if (!_1841)\n        {\n            _1849 = abs(_1828) > 0.5;\n        }\n        else\n        {\n            _1849 = _1841;\n        }\n        if (_1849)\n        {\n            continue;\n        }\n        float _1864 = clamp(dot(geo_normal, normalize(_1823)) * _1781.z, 0.0, 1.0);\n        if (_1864 <= 0.0)\n        {\n            continue;\n        }\n        float _1884 = (clamp((0.5 - abs(_1828)) * 10.0, 0.0, 1.0) * _1864) * _1781.x;\n        vec2 _1892 = vec2(_1814 + 0.5, 0.5 - _1821);\n        vec2 _1902 = vec2(dot(_1809, _1698), dot(_1816, _1698));\n        vec2 _1912 = vec2(dot(_1809, _1701), dot(_1816, _1701));\n        int param_8 = _1776 + 5;\n        vec4 _1917 = fa_light_texel(param_8);\n        int param_9 = _1776 + 3;\n        vec4 _1922 = fa_light_texel(param_9);\n        int param_10 = _1776 + 4;\n        vec4 _1927 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1917.xyz;\n        bool _1937 = _1922.z > _1922.x;\n        if (_1937)\n        {\n            vec4 param_11 = _1922;\n            vec2 param_12 = _1892;\n            vec2 param_13 = _1726;\n            vec2 param_14 = _1902;\n            vec2 param_15 = _1912;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1736 > 0.5) && (_1736 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1963 = fa_dc_to_linear(param_16);\n                vec4 _7165 = tx;\n                _7165.x = _1963.x;\n                _7165.y = _1963.y;\n                _7165.z = _1963.z;\n                tx = _7165;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1884 * tex_a) * _1917.w, 0.0, 1.0)));\n        if (_1927.z > _1927.x)\n        {\n            vec4 param_17 = _1927;\n            vec2 param_18 = _1892;\n            vec2 param_19 = _1726;\n            vec2 param_20 = _1902;\n            vec2 param_21 = _1912;\n            vec4 _2007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1736 > 1.5)\n            {\n                vec3 param_22 = _2007.xyz;\n                vec3 _2017 = fa_dc_to_srgb(param_22);\n                _2011 = _2017;\n            }\n            else\n            {\n                _2011 = _2007.xyz;\n            }\n            vec3 _2026 = (_2011 * 2.0) - vec3(1.0);\n            vec2 _2031 = _2026.xy * _1781.y;\n            vec3 _2053 = (normalize(_1809) * _2031.x) + (normalize(_1816) * _2031.y);\n            vec3 _2056 = normalize(normal);\n            normal = normalize(mix(_2056, normalize((_2056 * max(_2026.z, 0.0500000007450580596923828125)) + (_2053 - (_2056 * dot(_2056, _2053)))), vec3(clamp(_1884 * (_1937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5405;\n    if (fa_lm.z > 0.5)\n    {\n        _5405 = 0.0;\n    }\n    else\n    {\n        _5405 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _5416 = _5405 < 1.0;\n    bool _5422;\n    if (_5416)\n    {\n        int param = li;\n        _5422 = fa_light_baked(param);\n    }\n    else\n    {\n        _5422 = _5416;\n    }\n    return _5422 ? _5405 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _658 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _671 = (c - (ru * hx)) - p;\n        vec3 _677 = ru * (2.0 * hx);\n        float _683 = max(dot(_677, _677), 9.9999999392252902907785028219223e-09);\n        float _687 = dot(_671, _677);\n        float t = clamp((-_687) / _683, 0.0, 1.0);\n        if (_658)\n        {\n            float _702 = dot(r, _677);\n            float _708 = _683 - (_702 * _702);\n            if (abs(_708) > (9.9999997473787516355514526367188e-06 * _683))\n            {\n                t = clamp(((dot(r, _671) * _702) - _687) / _708, 0.0, 1.0);\n            }\n        }\n        return (p + _671) + (_677 * t);\n    }\n    vec3 q = p;\n    float _740 = dot(r, axis);\n    bool _748;\n    if (_658)\n    {\n        _748 = abs(_740) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _748 = _658;\n    }\n    if (_748)\n    {\n        float _758 = dot(c - p, axis) / _740;\n        if (_758 > 0.0)\n        {\n            q = p + (r * _758);\n        }\n    }\n    vec3 _771 = q - c;\n    vec2 xy = vec2(dot(_771, ru), dot(_771, uu));\n    if (shape > 0.5)\n    {\n        float _786 = length(xy);\n        if (_786 > hx)\n        {\n            xy *= (hx / _786);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _578 = dot(d, right);\n    float _582 = dot(d, up);\n    float _593;\n    if (((_578 * _578) + (_582 * _582)) > 1.0000000133514319600180897396058e-10)\n    {\n        _593 = atan(_582, _578) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _593 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_593 - floor(_593)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _428 = abs(d);\n    float _430 = _428.x;\n    float _432 = _428.y;\n    bool _433 = _430 >= _432;\n    bool _441;\n    if (_433)\n    {\n        _441 = _430 >= _428.z;\n    }\n    else\n    {\n        _441 = _433;\n    }\n    int _442;\n    if (_441)\n    {\n        _442 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _456;\n        if (_432 >= _428.z)\n        {\n            _456 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _456 = (d.z > 0.0) ? 4 : 5;\n        }\n        _442 = _456;\n    }\n    return _442;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _824 = fa_light_base(param);\n    bool _828 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _824;\n    vec4 _832 = fa_light_texel(param_1);\n    int param_2 = _824 + 1;\n    vec4 _837 = fa_light_texel(param_2);\n    float _840 = _837.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _852 = _828 && (_840 > 2.5);\n    fa_light_is_area = _852;\n    bool _854 = _840 < 0.5;\n    vec3 l;\n    if (_854)\n    {\n        l = normalize(_832.xyz);\n        if (_828)\n        {\n            int param_3 = _824 + 6;\n            vec4 _868 = fa_light_texel(param_3);\n            if (_868.z > 0.5)\n            {\n                int param_4 = _824 + 4;\n                vec4 _878 = fa_light_texel(param_4);\n                int param_5 = _824 + 5;\n                vec4 _883 = fa_light_texel(param_5);\n                vec2 param_6 = _868.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _878.xyz) * _878.w, (-dot(world_pos, _883.xyz)) * _883.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _913 = _832.xyz;\n        vec3 _915 = _913 - world_pos;\n        vec3 to_light = _915;\n        float _918 = length(_915);\n        float reach = _918;\n        bool front = true;\n        if (_852)\n        {\n            int param_8 = _824 + 7;\n            reach = max(_918 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _824 + 4;\n            vec4 _942 = fa_light_texel(param_9);\n            int param_10 = _824 + 5;\n            vec4 _947 = fa_light_texel(param_10);\n            int param_11 = _824 + 6;\n            vec4 _952 = fa_light_texel(param_11);\n            float _953 = _952.w;\n            int param_12 = _824 + 2;\n            vec3 _960 = normalize(fa_light_texel(param_12).xyz);\n            bool _962 = _953 > 1.5;\n            bool _970;\n            if (!_962)\n            {\n                _970 = dot(_960, to_light) < 0.0;\n            }\n            else\n            {\n                _970 = _962;\n            }\n            front = _970;\n            vec3 r = vec3(0.0);\n            vec3 _979 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _983 = dot(n, n) > 0.5;\n            bool _991;\n            if (_983)\n            {\n                _991 = dot(_979, _979) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _991 = _983;\n            }\n            if (_991)\n            {\n                r = reflect(-normalize(_979), normalize(n));\n            }\n            vec3 param_13 = _913;\n            vec3 param_14 = _960;\n            vec3 param_15 = _942.xyz;\n            vec3 param_16 = _947.xyz;\n            float param_17 = _942.w;\n            float param_18 = _947.w;\n            float param_19 = _953;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1027 = length(to_light);\n        dist = _1027;\n        l = to_light / vec3(max(_1027, 9.9999997473787516355514526367188e-05));\n        float _1041 = reach / max(_832.w, 0.001000000047497451305389404296875);\n        float _1047 = clamp(1.0 - (_1041 * _1041), 0.0, 1.0);\n        float _1049;\n        if (front)\n        {\n            _1049 = _1047 * _1047;\n        }\n        else\n        {\n            _1049 = 0.0;\n        }\n        atten = _1049;\n        bool _1060 = _840 < 2.5;\n        if ((_840 > 1.5) && _1060)\n        {\n            int param_22 = _824 + 2;\n            vec4 _1068 = fa_light_texel(param_22);\n            float _1078 = _1068.w;\n            int param_23 = _824 + 3;\n            vec4 _1083 = fa_light_texel(param_23);\n            float _1084 = _1083.x;\n            float cos_inner = _1084;\n            if (_1084 > 1.5)\n            {\n                cos_inner = mix(_1078, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1078, cos_inner, dot(-l, normalize(_1068.xyz)));\n        }\n        if (_828 && (_840 < 1.5))\n        {\n            int param_24 = _824 + 6;\n            vec4 _1108 = fa_light_texel(param_24);\n            if (_1108.z > 0.5)\n            {\n                vec3 _1116 = -to_light;\n                int param_25 = _824 + 4;\n                int param_26 = _824 + 5;\n                vec3 _1130 = fa_light_texel(param_25).xyz;\n                vec3 _1134 = fa_light_texel(param_26).xyz;\n                vec3 _1143 = vec3(dot(_1116, _1130), dot(_1116, _1134), dot(_1116, cross(_1130, _1134)));\n                vec3 param_27 = _1143;\n                int _1147 = fa_cube_face(param_27);\n                int param_28 = _1147;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1174 = vec2(dot(_1143, cross(param_29, param_30)), dot(_1143, param_30)) / vec2(max(dot(_1143, param_29), 9.9999997473787516355514526367188e-05));\n                int _1178 = _1147 / 3;\n                vec2 param_31 = _1108.xy + (vec2(float(_1147 - (_1178 * 3)), float(_1178)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1174.x), 0.5 - (0.5 * _1174.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _824 + 7;\n            vec4 _1208 = fa_light_texel(param_33);\n            if (_1208.z > 0.5)\n            {\n                int param_34 = _824 + 2;\n                int param_35 = _824 + 4;\n                int param_36 = _824 + 5;\n                vec2 param_37 = _1208.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_828 && _1060)\n            {\n                int param_42 = _824 + 6;\n                vec4 _1255 = fa_light_texel(param_42);\n                int param_43 = _824 + 7;\n                vec4 _1260 = fa_light_texel(param_43);\n                bool _1263 = _1255.z > 0.5;\n                bool _1270;\n                if (!_1263)\n                {\n                    _1270 = _1260.z > 0.5;\n                }\n                else\n                {\n                    _1270 = _1263;\n                }\n                if (_1270)\n                {\n                    int param_44 = _824 + 2;\n                    vec4 _1277 = fa_light_texel(param_44);\n                    vec3 _1281 = normalize(_1277.xyz);\n                    int param_45 = _824 + 4;\n                    vec4 _1286 = fa_light_texel(param_45);\n                    int param_46 = _824 + 5;\n                    vec4 _1291 = fa_light_texel(param_46);\n                    if (_1263)\n                    {\n                        vec3 _1299 = -to_light;\n                        float _1306 = _1277.w;\n                        float _1322 = 0.5 / max(dot(_1299, _1281) * (sqrt(max(1.0 - (_1306 * _1306), 0.0)) / max(_1306, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1255.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1299, _1286.xyz) * _1322), 0.5 - (dot(_1299, _1291.xyz) * _1322));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1260.z > 0.5)\n                    {\n                        vec2 param_49 = _1260.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1281;\n                        vec3 param_52 = _1286.xyz;\n                        vec3 param_53 = _1291.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6836 = _837.xyz * atten;\n    if (_828)\n    {\n        _6836 *= fa_light_tint;\n    }\n    int _1391;\n    if (_854)\n    {\n        _1391 = 0;\n    }\n    else\n    {\n        _1391 = ((_840 > 1.5) && (_840 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6836, atten, 1.0, dist, _1391);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5663 = n < 0;\n    bool _5670;\n    if (!_5663)\n    {\n        _5670 = n >= fa_light_count();\n    }\n    else\n    {\n        _5670 = _5663;\n    }\n    if (_5670)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5678 = fa_cl_light(param);\n    int param_1 = _5678;\n    float _5682 = fa_baked_keep(param_1);\n    if (_5682 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5678;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _5698 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_5698.direction, _5698.color * _5682, _5698.attenuation * _5682, _5698.shadow, _5698._distance, _5698.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3365 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3368 = _3365.w > 0.5;\n    bool _3378;\n    if (_3368)\n    {\n        _3378 = abs(d - _3365.x) <= tol;\n    }\n    else\n    {\n        _3378 = _3368;\n    }\n    if (_3378)\n    {\n        best = min(best, mod(floor(_3365.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2180 = fa_shadow_depth(param, param_1);\n    float _2184;\n    if (conv.x < 0.5)\n    {\n        _2184 = _2180;\n    }\n    else\n    {\n        _2184 = (conv.y * conv.z) / (conv.z - (_2180 * (conv.z - conv.y)));\n    }\n    return _2184;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2230 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2236 = vec2(cos(_2230), sin(_2230));\n    vec2 dir = _2236;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2245;\n        if (k < 0.0)\n        {\n            _2245 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2245 = k;\n        }\n        float _2264 = clamp((_2245 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2283 = sqrt((float(i) + 0.5) * 0.0625) * _2264;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2283));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2297 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2297 < (zr - (_2283 * plane)))\n            {\n                sum += _2297;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2325 = sum / cnt;\n        float _2335;\n        if (k < 0.0)\n        {\n            _2335 = (-k) / max(_2325, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2335 = k;\n        }\n        radius = clamp(((max(zr - _2325, 0.0) * unit) * _2335) / texel_m, 1.5, 16.0);\n        dir = _2236;\n    }\n    float lit = 0.0;\n    int _2361 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2361; i_1++)\n    {\n        float _2380 = sqrt((float(i_1) + 0.5) / float(_2361)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2380));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2380 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2361);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2585 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2592;\n    if (!_2585)\n    {\n        _2592 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2592 = _2585;\n    }\n    if (_2592)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2605 = fa_light_texel(param);\n    float _2606 = _2605.x;\n    if (_2606 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2615 = int(_2606 + 0.5);\n    int param_1 = _2615;\n    vec4 _2619 = fa_light_texel(param_1);\n    int param_2 = _2615 + 1;\n    vec4 _2624 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2627 = _2619.y;\n    if (_2627 > 0.0)\n    {\n        float _2644 = 1.0 - smoothstep(0.75 * _2627, _2627, length(world - fa_shadows[27].xyz));\n        fade = _2644;\n        if (_2644 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2619.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2668 = (_2615 + 2) + (face * 6);\n    int param_4 = _2668;\n    int param_5 = _2668 + 1;\n    int param_6 = _2668 + 3;\n    vec4 _2682 = fa_light_texel(param_6);\n    int param_7 = _2668 + 4;\n    vec4 _2687 = fa_light_texel(param_7);\n    int param_8 = _2668 + 5;\n    vec4 _2692 = fa_light_texel(param_8);\n    float _2704 = _2692.x * max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2732 = clamp(dot(n, _2682.xyz), -1.0, 1.0);\n    float _2751 = min(sqrt(1.0 - (_2732 * _2732)) / max(abs(dot(n, world - lpos)) / max(dot(_2682, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2754 = _2624.y;\n    float _2756;\n    if (_2754 > 0.0)\n    {\n        _2756 = _2754;\n    }\n    else\n    {\n        _2756 = 1.5 * _2704;\n    }\n    vec4 _2776 = vec4(world + (n * (_2756 * sqrt(1.0 - (_2709 * _2709)))), 1.0);\n    float _2780 = dot(_2682, _2776);\n    float _2783 = _2692.y;\n    if (_2780 < _2783)\n    {\n        return 1.0;\n    }\n    vec2 _2798 = vec2(dot(fa_light_texel(param_4), _2776), dot(fa_light_texel(param_5), _2776)) / vec2(_2780);\n    float _2800 = _2798.x;\n    bool _2803 = _2800 < _2687.x;\n    bool _2812;\n    if (!_2803)\n    {\n        _2812 = _2800 > _2687.z;\n    }\n    else\n    {\n        _2812 = _2803;\n    }\n    bool _2821;\n    if (!_2812)\n    {\n        _2821 = _2798.y < _2687.y;\n    }\n    else\n    {\n        _2821 = _2812;\n    }\n    bool _2830;\n    if (!_2821)\n    {\n        _2830 = _2798.y > _2687.w;\n    }\n    else\n    {\n        _2830 = _2821;\n    }\n    if (_2830)\n    {\n        return 1.0;\n    }\n    float _2836 = _2624.x;\n    float _2838;\n    if (_2836 > 0.0)\n    {\n        _2838 = _2836;\n    }\n    else\n    {\n        _2838 = 1.5 * _2704;\n    }\n    vec2 param_9 = _2798;\n    vec4 param_10 = _2687;\n    float param_11 = _2780 - (_2838 * (1.0 + (0.5 * _2751)));\n    float param_12 = _2704;\n    float param_13 = 1.0;\n    float param_14 = _2692.z * 0.25;\n    float param_15 = (_2704 * min(_2751, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2783, _2692.z);\n    int param_17 = int(_2619.z + 0.5);\n    float param_18 = _2619.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3398 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3404;\n    if (_3398)\n    {\n        _3404 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3404 = _3398;\n    }\n    bool _3410;\n    if (_3404)\n    {\n        _3410 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3410 = _3404;\n    }\n    if (_3410)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3422 = fa_light_texel(param);\n        float _3423 = _3422.z;\n        if (_3423 > 0.5)\n        {\n            traced = true;\n            float _3436 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3442 = ((0.00200000009499490261077880859375 * _3436) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3448 = vec4(world, 1.0);\n            float _3453 = dot(fa_mesh_fs_params[28], _3448);\n            if (_3453 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3470 = vec2(dot(fa_mesh_fs_params[26], _3448), dot(fa_mesh_fs_params[27], _3448)) / vec2(_3453);\n                float _3475 = (_3470.x * 0.5) + 0.5;\n                float _3479;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3479 = (_3470.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3479 = 0.5 - (_3470.y * 0.5);\n                }\n                bool _3495 = _3475 >= 0.0;\n                bool _3501;\n                if (_3495)\n                {\n                    _3501 = _3475 < 1.0;\n                }\n                else\n                {\n                    _3501 = _3495;\n                }\n                bool _3507;\n                if (_3501)\n                {\n                    _3507 = _3479 >= 0.0;\n                }\n                else\n                {\n                    _3507 = _3501;\n                }\n                bool _3513;\n                if (_3507)\n                {\n                    _3513 = _3479 < 1.0;\n                }\n                else\n                {\n                    _3513 = _3507;\n                }\n                if (_3513)\n                {\n                    ivec2 _3520 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3531 = clamp(ivec2(vec2(_3475, _3479) * fa_mesh_fs_params[24].zw), ivec2(0), _3520 - ivec2(1));\n                    float _3535;\n                    if (_3423 < 1.5)\n                    {\n                        _3535 = 1.0;\n                    }\n                    else\n                    {\n                        _3535 = (_3423 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3550 = texelFetch(fa_screen_tex_fa_shadow_smp, _3531, 0);\n                    bool _3553 = _3550.w > 0.5;\n                    bool _3563;\n                    if (_3553)\n                    {\n                        _3563 = abs(_3436 - _3550.x) <= _3442;\n                    }\n                    else\n                    {\n                        _3563 = _3553;\n                    }\n                    if (_3563)\n                    {\n                        best = mod(floor(_3550.z / _3535), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3531 + ivec2(-1);\n                        ivec2 param_2 = _3520;\n                        float param_3 = _3436;\n                        float param_4 = _3442;\n                        float param_5 = _3535;\n                        float param_6 = best;\n                        float _3589 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3589;\n                        ivec2 param_7 = _3531 + ivec2(0, -1);\n                        ivec2 param_8 = _3520;\n                        float param_9 = _3436;\n                        float param_10 = _3442;\n                        float param_11 = _3535;\n                        float param_12 = _3589;\n                        float _3604 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3604;\n                        ivec2 param_13 = _3531 + ivec2(1, -1);\n                        ivec2 param_14 = _3520;\n                        float param_15 = _3436;\n                        float param_16 = _3442;\n                        float param_17 = _3535;\n                        float param_18 = _3604;\n                        float _3619 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3619;\n                        ivec2 param_19 = _3531 + ivec2(-1, 0);\n                        ivec2 param_20 = _3520;\n                        float param_21 = _3436;\n                        float param_22 = _3442;\n                        float param_23 = _3535;\n                        float param_24 = _3619;\n                        float _3634 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3634;\n                        ivec2 param_25 = _3531 + ivec2(1, 0);\n                        ivec2 param_26 = _3520;\n                        float param_27 = _3436;\n                        float param_28 = _3442;\n                        float param_29 = _3535;\n                        float param_30 = _3634;\n                        float _3649 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3649;\n                        ivec2 param_31 = _3531 + ivec2(-1, 1);\n                        ivec2 param_32 = _3520;\n                        float param_33 = _3436;\n                        float param_34 = _3442;\n                        float param_35 = _3535;\n                        float param_36 = _3649;\n                        float _3664 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3664;\n                        ivec2 param_37 = _3531 + ivec2(0, 1);\n                        ivec2 param_38 = _3520;\n                        float param_39 = _3436;\n                        float param_40 = _3442;\n                        float param_41 = _3535;\n                        float param_42 = _3664;\n                        float _3679 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3679;\n                        ivec2 param_43 = _3531 + ivec2(1);\n                        ivec2 param_44 = _3520;\n                        float param_45 = _3436;\n                        float param_46 = _3442;\n                        float param_47 = _3535;\n                        float param_48 = _3679;\n                        float _3694 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3694;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3697 = !traced;\n    bool _3704;\n    if (!_3697)\n    {\n        _3704 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3704 = _3697;\n    }\n    if (_3704)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2123;\n    if (i == 0)\n    {\n        _2123 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2139;\n        if (i == 1)\n        {\n            _2139 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2147;\n            if (i == 2)\n            {\n                _2147 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2147 = fa_shadows[24].w;\n            }\n            _2139 = _2147;\n        }\n        _2123 = _2139;\n    }\n    return _2123;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2426 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2431 = clamp(dot(n, l), 0.0, 1.0);\n    float _2437 = sqrt(1.0 - (_2431 * _2431));\n    float _2445 = min(_2437 / max(_2431, 0.20000000298023223876953125), 4.0);\n    float _2450;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2450 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2450 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2475 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2450 * _2437)), 1.0);\n    float _2482 = _2475.x;\n    bool _2485 = _2482 < fa_shadows[ci * 1 + 16].x;\n    bool _2494;\n    if (!_2485)\n    {\n        _2494 = _2482 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2494 = _2485;\n    }\n    bool _2503;\n    if (!_2494)\n    {\n        _2503 = _2475.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2503 = _2494;\n    }\n    bool _2512;\n    if (!_2503)\n    {\n        _2512 = _2475.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2512 = _2503;\n    }\n    bool _2519;\n    if (!_2512)\n    {\n        _2519 = _2475.z > 1.0;\n    }\n    else\n    {\n        _2519 = _2512;\n    }\n    if (_2519)\n    {\n        return -1.0;\n    }\n    float _2527;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2527 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2527 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2475.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2475.z - ((_2527 * (1.0 + (0.5 * _2445))) / _2426);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2426;\n    float param_5 = _2426 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2445, 3.0)) * 0.5) / _2426;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2905 = int(fa_shadows[25].x + 0.5);\n    if (_2905 < 1)\n    {\n        return 1.0;\n    }\n    float _2920 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2905 - 1;\n    if (_2920 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2932 = _2905 > 1;\n    bool _2939;\n    if (_2932)\n    {\n        _2939 = _2920 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2939 = _2932;\n    }\n    if (_2939)\n    {\n        ci = 1;\n    }\n    bool _2943 = _2905 > 2;\n    bool _2950;\n    if (_2943)\n    {\n        _2950 = _2920 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        ci = 2;\n    }\n    bool _2954 = _2905 > 3;\n    bool _2961;\n    if (_2954)\n    {\n        _2961 = _2920 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    if (_2961)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2972 = min(_2905, 4);\n    float _3013;\n    for (int c = ci; c < _2972; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2992 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2992;\n            break;\n        }\n        if (_2992 < 0.0)\n        {\n            continue;\n        }\n        s = _2992;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3013 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3013 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3032 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3013, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2920 - (fa_shadow_split_at(param_7) - _3032)) / _3032, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3064;\n        if ((ci + 1) < _2905)\n        {\n            _3064 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3064 = 1.0;\n        }\n        s = mix(s, _3064, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3172 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3178;\n    if (_3172)\n    {\n        _3178 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3178 = _3172;\n    }\n    if (_3178)\n    {\n        float _3192 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3200 = vec4(fa_world_pos, 1.0);\n        float _3206 = dot(fa_mesh_fs_params[28], _3200);\n        if (_3206 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3225 = vec2(dot(fa_mesh_fs_params[26], _3200), dot(fa_mesh_fs_params[27], _3200)) / vec2(_3206);\n            float _3230 = (_3225.x * 0.5) + 0.5;\n            float _3234;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3234 = (_3225.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3234 = 0.5 - (_3225.y * 0.5);\n            }\n            bool _3250 = _3230 >= 0.0;\n            bool _3256;\n            if (_3250)\n            {\n                _3256 = _3230 < 1.0;\n            }\n            else\n            {\n                _3256 = _3250;\n            }\n            bool _3262;\n            if (_3256)\n            {\n                _3262 = _3234 >= 0.0;\n            }\n            else\n            {\n                _3262 = _3256;\n            }\n            bool _3268;\n            if (_3262)\n            {\n                _3268 = _3234 < 1.0;\n            }\n            else\n            {\n                _3268 = _3262;\n            }\n            if (_3268)\n            {\n                vec4 _3293 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3230, _3234) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3296 = _3293.w > 0.5;\n                bool _3312;\n                if (_3296)\n                {\n                    _3312 = abs(_3192 - _3293.x) <= (((0.00200000009499490261077880859375 * _3192) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3312 = _3296;\n                }\n                if (_3312)\n                {\n                    rt_hit = true;\n                    rt_vis = _3293.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3319 = !rt_hit;\n    bool _3326;\n    if (!_3319)\n    {\n        _3326 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3326 = _3319;\n    }\n    if (_3326)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3342;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3342 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3342 = rt_vis;\n        }\n        return _3342;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5149 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5156;\n    if (!_5149)\n    {\n        _5156 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5156 = _5149;\n    }\n    if (_5156)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5169 = fa_light_texel(param);\n    float _5170 = _5169.y;\n    float len = _5170;\n    if (_5170 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5182 = length(world - fa_mesh_fs_params[0].xyz);\n    float _5191 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5182);\n    if (_5191 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5197 = len;\n    float _5200 = min(_5197, 0.89999997615814208984375 * dist);\n    len = _5200;\n    float _5205 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5182);\n    float _5210 = _5205 + (0.5 * _5200);\n    vec3 _5216 = world + (gn * _5205);\n    float _5218 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5279;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5233 = (float(k) + _5218) * 0.083333335816860198974609375;\n        vec3 _5241 = _5216 + (l * (_5233 * len));\n        vec4 _5247 = vec4(_5241, 1.0);\n        float _5252 = dot(fa_mesh_fs_params[28], _5247);\n        if (_5252 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5270 = vec2(dot(fa_mesh_fs_params[26], _5247), dot(fa_mesh_fs_params[27], _5247)) / vec2(_5252);\n        float _5274 = _5270.x * 0.5;\n        float _5275 = _5274 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5279 = (_5270.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5279 = 0.5 - (_5270.y * 0.5);\n        }\n        bool _5295 = _5275 < 0.0;\n        bool _5302;\n        if (!_5295)\n        {\n            _5302 = _5275 >= 1.0;\n        }\n        else\n        {\n            _5302 = _5295;\n        }\n        bool _5309;\n        if (!_5302)\n        {\n            _5309 = _5279 < 0.0;\n        }\n        else\n        {\n            _5309 = _5302;\n        }\n        bool _5316;\n        if (!_5309)\n        {\n            _5316 = _5279 >= 1.0;\n        }\n        else\n        {\n            _5316 = _5309;\n        }\n        if (_5316)\n        {\n            break;\n        }\n        vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5275, _5279) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5340.w < 0.5)\n        {\n            continue;\n        }\n        float _5358 = (dot(fa_mesh_fs_params[29].xyz, _5241) + fa_mesh_fs_params[29].w) - _5340.x;\n        if ((_5358 > _5205) && (_5358 < _5210))\n        {\n            occ = max(occ, (1.0 - (_5233 * _5233)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5275, 0.5 - _5274), min(_5279, 1.0 - _5279))));\n        }\n    }\n    return 1.0 - (occ * _5191);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _5490 = fa_baked_keep(param);\n    if (_5490 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _5516 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _7017 = _5516.color;\n    float _7018 = _5516.attenuation;\n    float _7019 = _5516.shadow;\n    bool _5519 = _5516.type == 0;\n    if (_5519 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _5516.direction;\n        float _5530 = fa_shadow_factor(param_5, param_6);\n        _7019 = _5530;\n        _7017 *= _5530;\n    }\n    else\n    {\n        bool _5541 = _5516.type != 0;\n        bool _5547;\n        if (_5541)\n        {\n            _5547 = _7018 > 0.0;\n        }\n        else\n        {\n            _5547 = _5541;\n        }\n        if (_5547)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _5516.direction;\n            float _5566 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7019 = _5566;\n            _7017 *= _5566;\n        }\n    }\n    bool _5576 = fa_mesh_fs_params[24].x > 0.5;\n    bool _5582;\n    if (_5576)\n    {\n        _5582 = _7018 > 0.0;\n    }\n    else\n    {\n        _5582 = _5576;\n    }\n    if (_5582)\n    {\n        float _5589;\n        if (_5519)\n        {\n            _5589 = 1000000000.0;\n        }\n        else\n        {\n            _5589 = _5516._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _5516.direction;\n        float param_18 = _5589;\n        float _5607 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7019 *= _5607;\n        _7017 *= _5607;\n    }\n    float _5620 = _7018;\n    float _5621 = _5620 * _5490;\n    _7018 = _5621;\n    vec3 _5625 = _7017;\n    vec3 _5626 = _5625 * _5490;\n    _7017 = _5626;\n    return LightSample(_5516.direction, _5626, _5621, _7019, _5516._distance, _5516.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5637 = n < 0;\n    bool _5644;\n    if (!_5637)\n    {\n        _5644 = n >= fa_light_count();\n    }\n    else\n    {\n        _5644 = _5637;\n    }\n    if (_5644)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    LightSample _5659 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5659;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4383 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4391 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4394 = int(_4383);\n    int _4397 = int(_4391);\n    float _4407 = _4391 - float(_4397);\n    int _4463 = (_4394 * 9) + _4397;\n    int _4483 = ((_4394 + 1) * 9) + _4397;\n    return mix(mix(_4458[_4463], _4458[_4463 + 1], _4407), mix(_4458[_4483], _4458[_4483 + 1], _4407), _4383 - float(_4394));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _6848 = false;\n    float _6849 = 1.0;\n    float _6850 = 1.0;\n    float _6851 = 1.0;\n    float _6852 = 0.0;\n    float _6853 = 0.0;\n    float _6854 = 0.0;\n    float _6855 = 0.0;\n    float _6857 = 1.0;\n    bool _6858 = false;\n    vec3 _6859 = vec3(0.0);\n    float _6860 = 1.0;\n    float _6861 = 1.0;\n    float _6862 = 1.0;\n    float _6863 = 0.0;\n    float _6864 = 0.0;\n    vec3 _6865 = vec3(1.0, 0.0, 0.0);\n    vec3 _6866 = vec3(0.0, 0.0, 1.0);\n    float _6867 = 1.0;\n    float _6868 = 1.0;\n    bool _6869 = false;\n    float _6870 = 0.0;\n    vec3 _6871 = vec3(1.0, 0.0, 0.0);\n    float _6872 = 0.0;\n    float _6873 = 0.0;\n    vec3 _6874 = vec3(1.0);\n    float _6875 = 0.0;\n    float _4543 = clamp(s.specular, 0.0, 1.0);\n    float _4547 = clamp(s.ior, 1.0, 3.0);\n    bool _4552 = (_4543 != 1.0) || (_4547 != 1.5);\n    bool _4561;\n    if (!_4552)\n    {\n        _4561 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _4561 = _4552;\n    }\n    if (_4561)\n    {\n        float _4569 = (_4547 - 1.0) / (_4547 + 1.0);\n        f0 = mix(min(vec3(_4569 * _4569) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _4543, s.albedo, vec3(metallic));\n        _6849 = mix(_4543, 1.0, metallic);\n        _6848 = true;\n    }\n    float _4596 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_4596 > 0.0)\n    {\n        float _4604 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _6852 = _4596;\n        _6853 = _4604;\n        float _4611 = _4604 * _4604;\n        _6854 = _4611;\n        _6855 = _4611 * _4611;\n        float _4623 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _6857 = _4623;\n        _6850 = 1.0 - (_4596 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _4623, 0.0, 1.0), 5.0))));\n        _6848 = true;\n    }\n    vec3 _4642 = max(s.sheen_color, vec3(0.0));\n    float _4651 = max(_4642.x, max(_4642.y, _4642.z));\n    if (_4651 > 0.0)\n    {\n        float _4659 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _6858 = true;\n        _6859 = _4642;\n        _6860 = _4659;\n        _6861 = _4659 * _4659;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4659;\n        float _4676 = fa_sheen_albedo(param, param_1);\n        _6863 = _4676;\n        _6862 = 1.0 - min(_4651 * _4676, 1.0);\n        _6848 = true;\n    }\n    _6851 = _6850 * _6862;\n    float _4695 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_4695 != 0.0)\n    {\n        vec3 _4710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _4710;\n        if (dot(_4710, _4710) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4722 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_4722.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4722.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4722.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4726 = t;\n        vec3 _4727 = normalize(_4726);\n        t = _4727;\n        vec3 _4752 = normalize((_4727 * cos(s.anisotropy_rotation)) + ((cross(n, _4727) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _6865 = _4752;\n        _6866 = cross(n, _4752);\n        float _4762 = roughness * roughness;\n        float _4768 = mix(_4762, 1.0, _4695 * _4695);\n        bool _4770 = _4695 > 0.0;\n        _6867 = _4770 ? _4768 : _4762;\n        _6868 = _4770 ? _4762 : _4768;\n        _6864 = _4695;\n        _6848 = true;\n    }\n    float _4787 = clamp(s.hair, 0.0, 1.0);\n    if (_4787 > 0.0)\n    {\n        vec3 _4802 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _4802;\n        if (dot(_4802, _4802) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _4813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_4813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _4813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _4813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _4817 = t_1;\n        vec3 _4818 = normalize(_4817);\n        t_1 = _4818;\n        vec3 _4827 = cross(n, _4818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _6871 = normalize((t_1 * s.hair_flow.x) + (_4827 * s.hair_flow.y));\n        }\n        else\n        {\n            _6871 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_4827 * sin(s.anisotropy_rotation)));\n        }\n        _6869 = true;\n        _6870 = _4787;\n        _6872 = clamp(s.hair_shift, -1.0, 1.0);\n        _6873 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _6874 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _6875 = clamp(s.hair_wrap, 0.0, 1.0) * _4787;\n        _6848 = true;\n    }\n    return FaLayers(_6848, _6849, _6850, _6851, _6852, _6853, _6854, _6855, i.world_normal, _6857, _6858, _6859, _6860, _6861, _6862, _6863, _6864, _6865, _6866, _6867, _6868, _6869, _6870, _6871, _6872, _6873, _6874, _6875);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4347 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4350 = _4347.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4350 * _4350, exp2((-9.27999973297119140625) * ndv)) * _4350) + _4347.y)) + _4347.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3934 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3941 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3948 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3954 = dot(bx.xyz, d);\n    float _3958 = dot(by.xyz, d);\n    float _3962 = dot(bz.xyz, d);\n    float _3968;\n    if (_3954 > 9.9999999747524270787835121154785e-07)\n    {\n        _3968 = (1.0 - _3934) / _3954;\n    }\n    else\n    {\n        float _3982;\n        if (_3954 < (-9.9999999747524270787835121154785e-07))\n        {\n            _3982 = ((-1.0) - _3934) / _3954;\n        }\n        else\n        {\n            _3982 = 1000000015047466219876688855040.0;\n        }\n        _3968 = _3982;\n    }\n    float tx = _3968;\n    float _3999;\n    if (_3958 > 9.9999999747524270787835121154785e-07)\n    {\n        _3999 = (1.0 - _3941) / _3958;\n    }\n    else\n    {\n        float _4012;\n        if (_3958 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4012 = ((-1.0) - _3941) / _3958;\n        }\n        else\n        {\n            _4012 = 1000000015047466219876688855040.0;\n        }\n        _3999 = _4012;\n    }\n    float ty = _3999;\n    float _4028;\n    if (_3962 > 9.9999999747524270787835121154785e-07)\n    {\n        _4028 = (1.0 - _3948) / _3962;\n    }\n    else\n    {\n        float _4041;\n        if (_3962 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4041 = ((-1.0) - _3948) / _3962;\n        }\n        else\n        {\n            _4041 = 1000000015047466219876688855040.0;\n        }\n        _4028 = _4041;\n    }\n    float _4053 = tx;\n    float _4056 = (_4053 > 0.0) ? _4053 : 1000000015047466219876688855040.0;\n    tx = _4056;\n    float _4057 = ty;\n    float _4060 = (_4057 > 0.0) ? _4057 : 1000000015047466219876688855040.0;\n    ty = _4060;\n    float _4070 = min(_4056, min(_4060, (_4028 > 0.0) ? _4028 : 1000000015047466219876688855040.0));\n    if (_4070 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4086 = (fa_world_pos + (d * _4070)) - posw.xyz;\n    vec3 _4091;\n    if (dot(_4086, _4086) > 1.0000000133514319600180897396058e-10)\n    {\n        _4091 = normalize(_4086);\n    }\n    else\n    {\n        _4091 = d;\n    }\n    return _4091;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3748 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3751 = _3748.x;\n    float _3753 = _3748.z;\n    vec2 e = vec2(_3751, _3753);\n    if (_3748.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3753)) * ((_3751 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3751)) * ((_3753 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _3800;\n    if (lv == 0)\n    {\n        _3800 = 0.0;\n    }\n    else\n    {\n        _3800 = res + 2.0;\n    }\n    float _3810;\n    if (lv == 0)\n    {\n        _3810 = 0.0;\n    }\n    else\n    {\n        _3810 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_3800, _3810)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _3856;\n    if (res > 64.5)\n    {\n        _3856 = 5.0;\n    }\n    else\n    {\n        _3856 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3871 = clamp(rough, 0.0, 1.0) * (_3856 - 1.0);\n    int _3878 = int(min(floor(_3871), _3856 - 2.0));\n    float _3883 = _3871 - float(_3878);\n    vec3 param = d;\n    vec2 _3887 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3878;\n    vec2 param_4 = _3887;\n    vec3 _3897 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3883 < 0.00200000009499490261077880859375)\n    {\n        return _3897;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3878 + 1;\n    vec2 param_8 = _3887;\n    return mix(_3897, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_3883));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4109 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4113 = _4109 > 0.0005000000237487256526947021484375;\n    bool _4120;\n    if (_4113)\n    {\n        _4120 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4120 = _4113;\n    }\n    if (_4120)\n    {\n        float _4126 = rough * rough;\n        float _4157 = 0.60000002384185791015625 * _4126;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4126)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4157, 0.0500000007450580596923828125 + _4157, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4126 * 0.60000002384185791015625)) * _4109;\n    }\n    vec4 _4223;\n    vec4 _4244;\n    vec4 _4258;\n    vec4 _4272;\n    vec4 _4286;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4109;\n        bool _4213;\n        if (_4113)\n        {\n            _4213 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4213 = _4113;\n        }\n        bool run = _4213;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4223 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4223 = fa_mesh_fs_params[47];\n            }\n            origin = _4223.xy;\n            res = _4223.z;\n            wgt = _4223.w;\n            run = _4223.w > 0.0;\n            if (t == 1)\n            {\n                _4244 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4244 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4258 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4258 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4272 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4272 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4286 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4286 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4244;\n                vec4 param_2 = _4258;\n                vec4 param_3 = _4272;\n                vec4 param_4 = _4286;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _4906 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4906, _4906) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_4906), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _4934;\n            if (L.aniso >= 0.0)\n            {\n                _4934 = L.b;\n            }\n            else\n            {\n                _4934 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_4934, v), _4934), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _4965 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _4965.x) + (vec3(L.f90) * _4965.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5035 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5035.x) + _5035.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5096 = clamp(s.metallic, 0.0, 1.0);\n    float _5100 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _5111 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _5111;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _5096;\n    float param_5 = _5100;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_5096));\n    FaLayers _5128 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5128;\n    vec3 param_8 = _5111;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _5100;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5728 = fa_light_unshadowed(param, param_1);\n        float _5736 = dot(_5728.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5736 > bestPower)\n        {\n            bestPower = _5736;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5765 = fa_light(param_2, param_3);\n        float _5773;\n        if (dot(s.normal, _5765.direction) > 0.5)\n        {\n            _5773 = 1.0;\n        }\n        else\n        {\n            _5773 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _5765.color) * _5773);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3092 = int(fa_shadows[25].x + 0.5);\n    float _3102 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3107 = _3092 > 0;\n    bool _3116;\n    if (_3107)\n    {\n        int param = _3092 - 1;\n        _3116 = _3102 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3122 = _3092 > 1;\n        bool _3129;\n        if (_3122)\n        {\n            _3129 = _3102 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3129 = _3122;\n        }\n        if (_3129)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3135 = _3092 > 2;\n        bool _3142;\n        if (_3135)\n        {\n            _3142 = _3102 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3142 = _3135;\n        }\n        if (_3142)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3148 = _3092 > 3;\n        bool _3155;\n        if (_3148)\n        {\n            _3155 = _3102 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3155 = _3148;\n        }\n        if (_3155)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _5872 = ivec2(frag) & ivec2(3);\n    int _5875 = _5872.x;\n    int _5878 = _5872.y;\n    int _5879 = _5878 & 1;\n    int _5892 = _5878 >> 1;\n    return (float((4 * ((2 * ((_5875 & 1) ^ _5879)) + _5879)) + ((2 * ((_5875 >> 1) ^ _5892)) + _5892)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _5915 = fa_mesh_fs_params[54].z > 0.5;\n    if (_5915)\n    {\n        vec3 param = c;\n        vec3 _5920 = fa_linear_to_srgb(param);\n        c = _5920;\n    }\n    float _5925 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _5930;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _5930 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5930 = 0.5;\n    }\n    c = floor((c * _5925) + vec3(_5930)) / vec3(_5925);\n    if (_5915)\n    {\n        vec3 param_2 = c;\n        vec3 _5956 = fa_srgb_to_linear(param_2);\n        c = _5956;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6672 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6672 = -_6672;\n    }\n    vec2 param = fa_uv;\n    vec2 _6307 = fa_retro_uv(param);\n    vec3 _6317 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface _6325 = fa_standard_surface(param_2);\n    vec3 _6703 = _6325.albedo;\n    float _6704 = _6325.alpha;\n    vec3 _6705 = _6325.normal;\n    float _6706 = _6325.metallic;\n    float _6707 = _6325.roughness;\n    float _6708 = _6325.occlusion;\n    vec3 _6709 = _6325.emission;\n    float _6710 = _6325.clearcoat;\n    float _6711 = _6325.clearcoat_roughness;\n    vec3 _6712 = _6325.sheen_color;\n    float _6713 = _6325.sheen_roughness;\n    float _6714 = _6325.anisotropy;\n    float _6715 = _6325.anisotropy_rotation;\n    float _6716 = _6325.specular;\n    float _6717 = _6325.ior;\n    vec3 _6718 = _6325.specular_color;\n    float _6719 = _6325.transmission;\n    float _6720 = _6325.thickness;\n    vec3 _6721 = _6325.attenuation_color;\n    float _6722 = _6325.attenuation_distance;\n    float _6723 = _6325.hair;\n    float _6724 = _6325.hair_shift;\n    float _6725 = _6325.hair_secondary_shift;\n    vec3 _6726 = _6325.hair_secondary_color;\n    float _6727 = _6325.hair_wrap;\n    vec2 _6728 = _6325.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n    Surface param_4 = _6325;\n    surface(param_3, param_4);\n    _6703 = param_4.albedo;\n    _6704 = param_4.alpha;\n    _6705 = param_4.normal;\n    _6706 = param_4.metallic;\n    _6707 = param_4.roughness;\n    _6708 = param_4.occlusion;\n    _6709 = param_4.emission;\n    _6710 = param_4.clearcoat;\n    _6711 = param_4.clearcoat_roughness;\n    _6712 = param_4.sheen_color;\n    _6713 = param_4.sheen_roughness;\n    _6714 = param_4.anisotropy;\n    _6715 = param_4.anisotropy_rotation;\n    _6716 = param_4.specular;\n    _6717 = param_4.ior;\n    _6718 = param_4.specular_color;\n    _6719 = param_4.transmission;\n    _6720 = param_4.thickness;\n    _6721 = param_4.attenuation_color;\n    _6722 = param_4.attenuation_distance;\n    _6723 = param_4.hair;\n    _6724 = param_4.hair_shift;\n    _6725 = param_4.hair_secondary_shift;\n    _6726 = param_4.hair_secondary_color;\n    _6727 = param_4.hair_wrap;\n    _6728 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6672;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6703 = param_7;\n    _6705 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6703;\n    }\n    else\n    {\n        vec3 _6364 = _6705;\n        vec3 _6365 = normalize(_6364);\n        _6705 = _6365;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _6672, fa_world_tangent, _6307, fa_vertex_color, _6317, gl_FrontFacing);\n        Surface param_10 = Surface(_6703, _6704, _6365, _6706, _6707, _6708, _6709, _6710, _6711, _6712, _6713, _6714, _6715, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728);\n        vec3 _6376 = lighting(param_9, param_10);\n        result = _6376;\n    }\n    vec3 _6380 = result;\n    vec3 _6381 = _6380 + _6709;\n    result = _6381;\n    vec3 param_11 = _6381;\n    vec3 param_12 = fa_world_pos;\n    result = fa_shadow_debug(param_11, param_12);\n    bool _6390 = fa_mesh_fs_params[7].w > 0.0;\n    bool _6397;\n    if (!_6390)\n    {\n        _6397 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _6397 = _6390;\n    }\n    if (_6397)\n    {\n        vec3 _6406 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _6412 = dot(_6406, fa_mesh_fs_params[9].xyz);\n        bool _6416 = fa_mesh_fs_params[9].w > 0.5;\n        float _6417;\n        if (_6416)\n        {\n            _6417 = _6412;\n        }\n        else\n        {\n            _6417 = length(_6406);\n        }\n        float _6429 = _6417 - fa_mesh_fs_params[8].x;\n        if (_6429 > 0.0)\n        {\n            float _6438 = fa_mesh_fs_params[7].w * _6429;\n            float tau = _6438 * _6438;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6454;\n                if (_6416)\n                {\n                    _6454 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _6412);\n                }\n                else\n                {\n                    _6454 = fa_mesh_fs_params[0].y;\n                }\n                float _6475 = mix(_6454, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _6417, 0.0, 1.0));\n                float _6479 = fa_world_pos.y - _6475;\n                float _6484 = _6475 - fa_mesh_fs_params[8].z;\n                float _6489 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6492 = _6484 <= 0.0;\n                bool _6493 = !_6492;\n                bool _6499;\n                if (_6493)\n                {\n                    _6499 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6499 = _6492;\n                }\n                float _6500;\n                if (_6499)\n                {\n                    _6500 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6500 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0));\n                }\n                bool _6527;\n                if (_6493)\n                {\n                    _6527 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6527 = _6492;\n                }\n                float _6528;\n                if (_6527)\n                {\n                    _6528 = fa_mesh_fs_params[8].y * _6484;\n                }\n                else\n                {\n                    _6528 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6484, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6553 = _6489 <= 0.0;\n                bool _6560;\n                if (!_6553)\n                {\n                    _6560 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6560 = _6553;\n                }\n                float _6561;\n                if (_6560)\n                {\n                    _6561 = fa_mesh_fs_params[8].y * _6489;\n                }\n                else\n                {\n                    _6561 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6489, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6588;\n                if (abs(_6479) < 0.001000000047497451305389404296875)\n                {\n                    _6588 = _6500;\n                }\n                else\n                {\n                    _6588 = (_6561 - _6528) / _6479;\n                }\n                tau += (_6429 * max(_6588, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_6417 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_13 = result;\n        vec3 _6658 = fa_retro_depth(param_13);\n        result = _6658;\n    }\n    fa_frag_color = vec4(result, _6704);\n}\n\n",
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
            "inst_name": "_480",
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
            "inst_name": "_2133",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5779",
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _534 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_534, 1.0);\n    fa_world_pos = _534;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_534 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _310 = int(fa_skin[0].y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    vec4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexID >= _329)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        vec4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexID) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _463 = tangent;\n    vec3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _103 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexID) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _585 = int(fa_skin[0].z);\n    if (_585 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _585;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _946 = _710.world_pos;\n    mat4 _714 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _721 = vec4(_946, 1.0);\n    fa_world_pos = _946;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _721;\n    vec4 _742 = fa_retro_snap(param_6);\n    vec2 param_7 = _710.uv;\n    vec4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_714 * _721).z;\n    fa_pre_r0 = vec3(_714[0].x, _714[1].x, _714[2].x);\n    fa_pre_r1 = vec3(_714[0].y, _714[1].y, _714[2].y);\n    fa_pre_r2 = vec3(_714[0].z, _714[1].z, _714[2].z);\n    gl_Position = _742;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_695)\n    {\n        vec4 _801 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _721).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_946 + (fa_prev_model() * _801).xyz) - (model * _801).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _832 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_832, 1.0);\n    fa_world_pos = _832;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_832 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _557 = int(fa_skin[0].y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    vec4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexID >= _576)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        vec4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexID) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _710 = tangent;\n    vec3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _309 = int(fa_skin[0].x);\n    if (_309 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexID >= _748)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexID) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _832 = int(fa_skin[0].z);\n    if (_832 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _832;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1210 = _952.world_pos;\n    mat4 _956 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _963 = vec4(_1210, 1.0);\n    fa_world_pos = _1210;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _963;\n    vec4 _984 = fa_retro_snap(param_6);\n    vec2 param_7 = _952.uv;\n    vec4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_956 * _963).z;\n    fa_pre_r0 = vec3(_956[0].x, _956[1].x, _956[2].x);\n    fa_pre_r1 = vec3(_956[0].y, _956[1].y, _956[2].y);\n    fa_pre_r2 = vec3(_956[0].z, _956[1].z, _956[2].z);\n    gl_Position = _984;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_937)\n    {\n        vec4 _1043 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _963).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1210 + (fa_prev_model() * _1043).xyz) - (model * _1043).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
