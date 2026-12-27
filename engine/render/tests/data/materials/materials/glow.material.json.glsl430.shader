{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "glsl430",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6572[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9811;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9811 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9811 = uv;\n    }\n    return _9811;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1857 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1864;\n    if (!_1857)\n    {\n        _1864 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1864 = _1857;\n    }\n    bool _1872;\n    if (!_1864)\n    {\n        _1872 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1872 = _1864;\n    }\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    bool _1886;\n    if (!_1879)\n    {\n        _1886 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1886 = _1879;\n    }\n    if (_1886)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1896 = vec4(world_pos, 1.0);\n    float _1902 = dot(fa_mesh_fs_params[16], _1896);\n    if (!(_1902 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1924 = vec2(dot(fa_mesh_fs_params[14], _1896), dot(fa_mesh_fs_params[15], _1896)) / vec2(_1902);\n    int _1928 = int(fa_mesh_fs_params[18].x);\n    int _1932 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1932) + clamp(int(floor(((_1924.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1932 - 1)) * _1928)) + clamp(int(floor(((_1924.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1928 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2008 = fa_cluster_texel(param);\n    return ivec2(int(_2008.x), int(_2008.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8517 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8520 = fwidth(_8517);\n    bool _8523 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8530;\n    if (!_8523)\n    {\n        _8530 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8530 = _8523;\n    }\n    if (_8530)\n    {\n        fa_rt_slope = min(1.5 * _8520, 0.100000001490116119384765625 * _8517);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8545 = fa_cluster_lookup(param);\n    fa_cl_slot = _8545.x;\n    fa_cl_local = _8545.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9795 = fa_linear_to_srgb(param);\n        c = _9795;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9803 = fa_srgb_to_linear(param_1);\n            c = _9803;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _706;\n    if (i.front_facing)\n    {\n        _706 = i.world_normal;\n    }\n    else\n    {\n        _706 = -i.world_normal;\n    }\n    vec3 _730 = normalize(i.world_tangent.xyz - (_706 * dot(_706, i.world_tangent.xyz)));\n    vec3 _757 = normalize(((_730 * m.x) + ((cross(_706, _730) * i.world_tangent.w) * m.y)) + (_706 * m.z));\n    vec3 _760;\n    if (i.front_facing)\n    {\n        _760 = _757;\n    }\n    else\n    {\n        _760 = -_757;\n    }\n    return _760;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9957 = fa_tex_fix(param_2, param_3);\n    vec4 _14794 = base_t;\n    _14794.x = _9957.x;\n    _14794.y = _9957.y;\n    _14794.z = _9957.z;\n    base_t = _14794;\n    vec4 _9971 = (_14794 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14467 = i.world_normal;\n    vec2 _14490 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10006 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10006 * 2.0) - vec3(1.0);\n        bool _10013 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10020;\n        if (_10013)\n        {\n            _10020 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10020 = _10013;\n        }\n        if (_10020)\n        {\n            _14490 = m.xy;\n        }\n        else\n        {\n            vec3 _10029 = m;\n            vec2 _10031 = _10029.xy * fa_mesh_fs_params[6].x;\n            vec3 _14802 = _10029;\n            _14802.x = _10031.x;\n            _14802.y = _10031.y;\n            m = _14802;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _14802;\n            _14467 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10061 = fa_tex_fix(param_12, param_13);\n    vec4 _14805 = mrt;\n    _14805.x = _10061.x;\n    _14805.y = _10061.y;\n    _14805.z = _10061.z;\n    mrt = _14805;\n    vec4 _10091 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10091.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10102 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10134 = fa_tex_fix(param_20, param_21);\n    float _14472 = fa_mesh_fs_params[20].x;\n    float _14473 = fa_mesh_fs_params[20].y;\n    float _14476 = fa_mesh_fs_params[20].z;\n    float _14475 = fa_mesh_fs_params[21].w;\n    float _14478 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14472 *= _10102.y;\n            _14473 *= _10102.z;\n            _14475 *= _10091.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14476 *= mrt.x;\n            _14478 *= mrt.w;\n        }\n    }\n    return Surface(_9971.xyz, _9971.w, _14467, clamp(fa_mesh_fs_params[5].x * _10061.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10061.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10102.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10134), _14472, _14473, fa_mesh_fs_params[21].xyz, _14475, _14476, fa_mesh_fs_params[20].w, _14478, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14490);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2088 = rect.zw - rect.xy;\n    vec2 _2092 = _2088 * atlas;\n    vec2 _2096 = ddx * _2092;\n    vec2 _2100 = ddy * _2092;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2088), clamp(0.5 * log2(max(max(dot(_2096, _2096), dot(_2100, _2100)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2133 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2140;\n    if (!_2133)\n    {\n        _2140 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2140 = _2133;\n    }\n    if (_2140)\n    {\n        return;\n    }\n    vec3 _2146 = dFdx(world_pos);\n    vec3 _2149 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2153 = fa_cluster_texel(param);\n    int _2157 = int(_2153.w);\n    if (_2157 < 1)\n    {\n        return;\n    }\n    int _2167 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2167;\n    vec4 _2171 = fa_light_texel(param_1);\n    vec2 _2174 = _2171.yz;\n    int _2178 = int(_2171.w);\n    int param_2 = _2167 + 1;\n    vec4 _2183 = fa_light_texel(param_2);\n    float _2184 = _2183.x;\n    int _2190 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2194 = int(_2153.z);\n    vec3 _2459;\n    for (int k = 0; k < _2157; k++)\n    {\n        int _2207 = _2194 + k;\n        int param_3 = _2178 + (_2207 >> 2);\n        int _2224 = (_2167 + 2) + (int(fa_light_texel(param_3)[_2207 & 3]) * 7);\n        int param_4 = _2224 + 6;\n        vec4 _2229 = fa_light_texel(param_4);\n        if (((int(_2229.w + 0.5) >> _2190) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2224;\n        vec4 _2244 = fa_light_texel(param_5);\n        int param_6 = _2224 + 1;\n        vec4 _2249 = fa_light_texel(param_6);\n        int param_7 = _2224 + 2;\n        vec4 _2254 = fa_light_texel(param_7);\n        vec3 _2257 = _2244.xyz;\n        float _2262 = dot(_2257, world_pos) + _2244.w;\n        vec3 _2264 = _2249.xyz;\n        float _2269 = dot(_2264, world_pos) + _2249.w;\n        vec3 _2271 = _2254.xyz;\n        float _2276 = dot(_2271, world_pos) + _2254.w;\n        bool _2281 = abs(_2262) > 0.5;\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2269) > 0.5;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        bool _2297;\n        if (!_2289)\n        {\n            _2297 = abs(_2276) > 0.5;\n        }\n        else\n        {\n            _2297 = _2289;\n        }\n        if (_2297)\n        {\n            continue;\n        }\n        float _2312 = clamp(dot(geo_normal, normalize(_2271)) * _2229.z, 0.0, 1.0);\n        if (_2312 <= 0.0)\n        {\n            continue;\n        }\n        float _2332 = (clamp((0.5 - abs(_2276)) * 10.0, 0.0, 1.0) * _2312) * _2229.x;\n        vec2 _2340 = vec2(_2262 + 0.5, 0.5 - _2269);\n        vec2 _2350 = vec2(dot(_2257, _2146), dot(_2264, _2146));\n        vec2 _2360 = vec2(dot(_2257, _2149), dot(_2264, _2149));\n        int param_8 = _2224 + 5;\n        vec4 _2365 = fa_light_texel(param_8);\n        int param_9 = _2224 + 3;\n        vec4 _2370 = fa_light_texel(param_9);\n        int param_10 = _2224 + 4;\n        vec4 _2375 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2365.xyz;\n        bool _2385 = _2370.z > _2370.x;\n        if (_2385)\n        {\n            vec4 param_11 = _2370;\n            vec2 param_12 = _2340;\n            vec2 param_13 = _2174;\n            vec2 param_14 = _2350;\n            vec2 param_15 = _2360;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2184 > 0.5) && (_2184 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2411 = fa_dc_to_linear(param_16);\n                vec4 _14568 = tx;\n                _14568.x = _2411.x;\n                _14568.y = _2411.y;\n                _14568.z = _2411.z;\n                tx = _14568;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2332 * tex_a) * _2365.w, 0.0, 1.0)));\n        if (_2375.z > _2375.x)\n        {\n            vec4 param_17 = _2375;\n            vec2 param_18 = _2340;\n            vec2 param_19 = _2174;\n            vec2 param_20 = _2350;\n            vec2 param_21 = _2360;\n            vec4 _2455 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2184 > 1.5)\n            {\n                vec3 param_22 = _2455.xyz;\n                vec3 _2465 = fa_dc_to_srgb(param_22);\n                _2459 = _2465;\n            }\n            else\n            {\n                _2459 = _2455.xyz;\n            }\n            vec3 _2474 = (_2459 * 2.0) - vec3(1.0);\n            vec2 _2479 = _2474.xy * _2229.y;\n            vec3 _2501 = (normalize(_2257) * _2479.x) + (normalize(_2264) * _2479.y);\n            vec3 _2504 = normalize(normal);\n            normal = normalize(mix(_2504, normalize((_2504 * max(_2474.z, 0.0500000007450580596923828125)) + (_2501 - (_2504 * dot(_2504, _2501)))), vec3(clamp(_2332 * (_2385 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10463 = ix < org.x;\n    bool _10472;\n    if (!_10463)\n    {\n        _10472 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10472 = _10463;\n    }\n    bool _10480;\n    if (!_10472)\n    {\n        _10480 = iz < org.y;\n    }\n    else\n    {\n        _10480 = _10472;\n    }\n    bool _10489;\n    if (!_10480)\n    {\n        _10489 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10489 = _10480;\n    }\n    if (_10489)\n    {\n        return 0.0;\n    }\n    int _10499 = ((ix & 31) * 32) + (iz & 31);\n    int _10504 = base + (_10499 >> 2);\n    vec4 _10515 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10504 & 1023, _10504 >> 10), 0);\n    int _10518 = _10499 & 3;\n    float _10522;\n    if (_10518 == 0)\n    {\n        _10522 = _10515.x;\n    }\n    else\n    {\n        float _10530;\n        if (_10518 == 1)\n        {\n            _10530 = _10515.y;\n        }\n        else\n        {\n            float _10538;\n            if (_10518 == 2)\n            {\n                _10538 = _10515.z;\n            }\n            else\n            {\n                _10538 = _10515.w;\n            }\n            _10530 = _10538;\n        }\n        _10522 = _10530;\n    }\n    return float(y < (_10522 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10568 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10573 = _10568.xz - vec2(0.5);\n    vec2 _10576 = floor(_10573);\n    vec2 _10580 = _10573 - _10576;\n    int _10584 = int(_10576.x);\n    int _10588 = int(_10576.y);\n    int _10592 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10600 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10584;\n    int param_1 = _10588;\n    float _10608 = _10568.y;\n    float param_2 = _10608;\n    int param_3 = _10592;\n    ivec2 param_4 = _10600;\n    int _10616 = _10584 + 1;\n    int param_5 = _10616;\n    int param_6 = _10588;\n    float param_7 = _10608;\n    int param_8 = _10592;\n    ivec2 param_9 = _10600;\n    int _10630 = _10588 + 1;\n    int param_10 = _10584;\n    int param_11 = _10630;\n    float param_12 = _10608;\n    int param_13 = _10592;\n    ivec2 param_14 = _10600;\n    int param_15 = _10616;\n    int param_16 = _10630;\n    float param_17 = _10608;\n    int param_18 = _10592;\n    ivec2 param_19 = _10600;\n    float _10660 = _10580.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10660), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10660), _10580.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10250 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10260 = _10250 + vec3(dot(_10250, _10250.yzx + vec3(33.3300018310546875)));\n    return fract((_10260.x + _10260.y) * _10260.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10274 = floor(p);\n    vec2 _10277 = fract(p);\n    vec2 _10285 = (_10277 * _10277) * (vec2(3.0) - (_10277 * 2.0));\n    vec2 _10290 = mod(_10274, vec2(period));\n    vec2 _10297 = mod(_10274 + vec2(1.0), vec2(period));\n    vec2 param = _10290;\n    vec2 param_1 = vec2(_10297.x, _10290.y);\n    float _10309 = _10285.x;\n    vec2 param_2 = vec2(_10290.x, _10297.y);\n    vec2 param_3 = _10297;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10309), mix(fa_hash21(param_2), fa_hash21(param_3), _10309), _10285.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10352 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10352 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10360 = xz * 3.0;\n    vec2 _10366 = mod(floor(_10360), vec2(3840.0));\n    vec2 param = _10366 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10384 = fract(_10360) - vec2(0.5);\n    vec2 param_1 = _10366 + vec2(3.0);\n    vec2 param_2 = _10366 + vec2(29.0);\n    vec2 _10402 = _10384 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10366 + vec2(17.0);\n    float _10414 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10417 = length(_10402);\n    float _10422 = _10417 - (_10414 * 0.3499999940395355224609375);\n    return (_10402 / vec2(max(_10417, 9.9999997473787516355514526367188e-05))) * ((sin(_10422 * 70.0) * (((1.0 - _10414) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10422)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10384.x), abs(_10384.y))))) * _10352);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10676 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10676;\n    float _10680 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10680;\n    float _10684 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10684;\n    if (((_10676 <= 0.0) && (_10680 <= 0.0)) && (_10684 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10702 = 1.0 - fa_shelter(param);\n    float _10704 = wet;\n    float _10705 = _10704 * _10702;\n    wet = _10705;\n    float _10707 = snow;\n    float _10708 = _10707 * _10702;\n    snow = _10708;\n    float _10710 = pud;\n    float _10711 = _10710 * _10702;\n    pud = _10711;\n    if (((_10705 <= 0.0) && (_10708 <= 0.0)) && (_10711 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10726 = s.normal;\n    float _10730 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10726).y);\n    float _10733 = s.metallic;\n    float _10735 = 1.0 - clamp(_10733, 0.0, 1.0);\n    float _10739 = 1.0 - _10730;\n    float _10740 = wet * _10739;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10740) * _10735));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10740);\n    float _10763 = (0.300000011920928955078125 * _10740) * _10735;\n    if (_10763 > s.clearcoat)\n    {\n        s.clearcoat = _10763;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10776;\n    if (pud > 0.0)\n    {\n        _10776 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10776 = 0.0;\n    }\n    if (_10776 > 0.0)\n    {\n        vec2 _10794 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10794 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10794 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10827 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10776) * _10739;\n        if (_10827 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10827));\n            float _10842 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10842 > 0.0)\n            {\n                vec2 param_5 = _10794;\n                float param_6 = _10842;\n                float param_7 = fa_footprint;\n                vec2 _10854 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10854.x, 0.0, _10854.y) * _10827);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10827));\n            s.metallic *= (1.0 - _10827);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10827);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10827);\n            s.clearcoat = max(s.clearcoat, _10827);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10730 * 0.949999988079071044921875));\n    s.metallic *= _10739;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10730);\n    s.clearcoat *= _10739;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _11556 = float(3 << rootLevel);\n    float span = _11556;\n    vec3 _11562 = floor(rel / vec3(_11556));\n    bool _11565 = any(lessThan(_11562, vec3(0.0)));\n    bool _11573;\n    if (!_11565)\n    {\n        _11573 = any(greaterThanEqual(_11562, dims));\n    }\n    else\n    {\n        _11573 = _11565;\n    }\n    if (_11573)\n    {\n        return 0;\n    }\n    int _11593 = int((_11562.x + (dims.x * (_11562.y + (dims.y * _11562.z)))) + 0.5);\n    int param = base + (_11593 / 4);\n    int code = int(fa_light_texel(param)[_11593 & 3]);\n    vec3 org = _11562 * span;\n    int _11611 = rootLevel + 2;\n    for (int k = 0; (k < _11611) && (code > 0); k++)\n    {\n        float _11624 = span;\n        float _11625 = _11624 * 0.5;\n        span = _11625;\n        vec3 _11627 = org;\n        vec3 _11632 = step(_11627 + vec3(_11625), rel);\n        org = _11627 + (_11632 * _11625);\n        int _11650 = int(((_11632.x + (2.0 * _11632.y)) + (4.0 * _11632.z)) + 0.5);\n        int param_1 = (base + code) + (_11650 / 4);\n        code = int(fa_light_texel(param_1)[_11650 & 3]);\n    }\n    int _11667;\n    if (code < 0)\n    {\n        _11667 = -code;\n    }\n    else\n    {\n        _11667 = 0;\n    }\n    return _11667;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5677 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5680 = _5677.x;\n    float _5682 = _5677.z;\n    vec2 e = vec2(_5680, _5682);\n    if (_5677.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5682)) * ((_5680 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5680)) * ((_5682 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _11682 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _11690 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _11698 = fa_light_texel(param_2);\n    float _11702 = max(_11682.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11710 = (fa_world_pos - _11682.xyz) / vec3(_11702);\n    int _11717 = region + int(_11698.x + 0.5);\n    int param_3 = _11717;\n    vec3 param_4 = _11710;\n    vec3 param_5 = _11690.xyz;\n    int param_6 = int(_11690.w + 0.5);\n    int _11731 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11731 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _11745 = _11710 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11749 = _11717 + _11731;\n    int param_7 = _11749;\n    vec4 _11751 = fa_light_texel(param_7);\n    bool _11755 = _11751.x < 0.0;\n    int _11758;\n    if (_11755)\n    {\n        _11758 = min(int(_11751.y + 0.5), 8);\n    }\n    else\n    {\n        _11758 = 1;\n    }\n    float _11772 = 0.3257350027561187744140625 * n.y;\n    float _11776 = 0.3257350027561187744140625 * n.z;\n    float _11780 = 0.3257350027561187744140625 * n.x;\n    float _11787 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11794 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11803 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11810 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11823 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11833 = 8 + int(_11698.w);\n    int _11845;\n    float _12001;\n    float _12014;\n    float _12028;\n    for (int i = 0; i < _11758; i++)\n    {\n        if (_11755)\n        {\n            int param_8 = (_11749 + 1) + (i / 4);\n            _11845 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11845 = _11731;\n        }\n        vec4 brick = _11751;\n        if (_11755)\n        {\n            int param_9 = _11717 + _11845;\n            brick = fa_light_texel(param_9);\n        }\n        int _11878 = int(brick.x + 0.5);\n        int _11881 = _11878 & 15;\n        float _11885 = float(1 << _11881);\n        bool _11888 = !_11755;\n        bool _11894;\n        if (_11888)\n        {\n            _11894 = (_11878 & 16) != 0;\n        }\n        else\n        {\n            _11894 = _11888;\n        }\n        bool _11898 = (_11878 & 32) != 0;\n        vec3 spot = _11710;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11755)\n        {\n            vec3 _11907 = spot;\n            vec3 _11916 = clamp(_11907, brick.yzw, brick.yzw + vec3(3.0 * _11885));\n            float _11923 = 1.0 - (length(_11907 - _11916) / _11885);\n            within = _11923;\n            spot = _11916;\n            if (!(_11923 > 0.0))\n            {\n                continue;\n            }\n            float _11933 = 1.0 - within;\n            pull = within / max(_11933 * _11933, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11702 * _11885;\n            info.x = float(_11881);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _11960 = (spot - brick.yzw) / vec3(_11885);\n        vec3 _11963 = floor(_11960);\n        vec3 _11964 = clamp(_11963, vec3(0.0), vec3(2.0));\n        vec3 _11969 = clamp(_11960 - _11964, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _11833; k++)\n        {\n            float _11987 = float(k & 1);\n            float _11991 = float((k >> 1) & 1);\n            float _11995 = float((k >> 2) & 1);\n            if (_11987 > 0.5)\n            {\n                _12001 = _11969.x;\n            }\n            else\n            {\n                _12001 = 1.0 - _11969.x;\n            }\n            if (_11991 > 0.5)\n            {\n                _12014 = _11969.y;\n            }\n            else\n            {\n                _12014 = 1.0 - _11969.y;\n            }\n            if (_11995 > 0.5)\n            {\n                _12028 = _11969.z;\n            }\n            else\n            {\n                _12028 = 1.0 - _11969.z;\n            }\n            float w = (_12001 * _12014) * _12028;\n            vec3 _12042 = _11964 + vec3(_11987, _11991, _11995);\n            int _12055 = int(((_12042.x + (4.0 * _12042.y)) + (16.0 * _12042.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11717 + _11845) + 1) + (_12055 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12075 = int(blocks[_12055 & 3]);\n            if (_12075 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12075 < 0))\n            {\n                continue;\n            }\n            vec2 _12102 = vec2(float(_12075 % 102) * 10.0, 1024.0 + (float(_12075 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_11898)\n            {\n                vec2 param_11 = _12102 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12125 = ((_11745 - (brick.yzw + (_12042 * _11885))) * _11702) - moved;\n            float _12128 = length(_12125);\n            if (_12128 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12137 = _12125 / vec3(_12128);\n                float _12144 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12137, n)) * 0.5);\n                w *= (_12144 * _12144);\n                if (!_11894)\n                {\n                    vec3 param_12 = _12137;\n                    vec2 param_13 = (_12102 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12165 = fa_gi_fetch(param_13);\n                    float _12172 = min(_12128 / _11698.y, 1.0);\n                    float _12175 = _12165.x;\n                    if (_12172 > _12175)\n                    {\n                        float _12188 = max(_12165.y - (_12175 * _12175), 0.0);\n                        float _12193 = _12172 - _12175;\n                        float _12202 = _12188 / max(_12188 + (_12193 * _12193), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12202 * _12202) * _12202);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12102 + vec2(0.5, 10.5);\n            vec4 _12222 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12102 + vec2(1.5, 10.5);\n            vec4 _12227 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12102 + vec2(2.5, 10.5);\n            vec4 _12232 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12102 + vec2(3.5, 10.5);\n            vec4 _12237 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12102 + vec2(4.5, 10.5);\n            vec4 _12242 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12102 + vec2(5.5, 10.5);\n            vec4 _12247 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12102 + vec2(6.5, 10.5);\n            here += ((((((((((_12222.xyz * 0.2820948064327239990234375) + (vec3(_12222.w, _12227.xy) * _11772)) + (vec3(_12227.zw, _12232.x) * _11776)) + (_12232.yzw * _11780)) + (_12237.xyz * _11787)) + (vec3(_12237.w, _12242.xy) * _11794)) + (vec3(_12242.zw, _12247.x) * _11803)) + (_12247.yzw * _11810)) + (fa_gi_fetch(param_20).xyz * _11823)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12338 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12338 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12338 / total));\n        weights += _12338;\n        if (_11888 || (_12338 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11963, vec3(1.0)), 2.0);\n        }\n        if (_11755 && (_12338 > strongest))\n        {\n            strongest = _12338;\n            spacing = _11702 * _11885;\n            info.x = float(_11881);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _11698.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12412 = !moving;\n    bool _12419;\n    if (_12412)\n    {\n        _12419 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12419 = _12412;\n    }\n    if (_12419)\n    {\n        return;\n    }\n    vec4 _12424 = slot;\n    float _12426 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12424;\n    spacing = _12426;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12435 = left * layer.w;\n    bool _12438 = !(left > 0.001000000047497451305389404296875);\n    bool _12445;\n    if (!_12438)\n    {\n        _12445 = !(_12435 > 0.0);\n    }\n    else\n    {\n        _12445 = _12438;\n    }\n    if (_12445)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12435);\n    left -= _12435;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12463 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _12468 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12468) && (i < 8); i++)\n    {\n        int param = _12463;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12510 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _12510;\n        if (!(_12510.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12468 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6497 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6505 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6508 = int(_6497);\n    int _6511 = int(_6505);\n    float _6521 = _6505 - float(_6511);\n    int _6576 = (_6508 * 9) + _6511;\n    int _6596 = ((_6508 + 1) * 9) + _6511;\n    return mix(mix(_6572[_6576], _6572[_6576 + 1], _6521), mix(_6572[_6596], _6572[_6596 + 1], _6521), _6497 - float(_6508));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14376 = false;\n    float _14377 = 1.0;\n    float _14378 = 1.0;\n    float _14379 = 1.0;\n    float _14380 = 0.0;\n    float _14381 = 0.0;\n    float _14382 = 0.0;\n    float _14383 = 0.0;\n    float _14385 = 1.0;\n    bool _14386 = false;\n    vec3 _14387 = vec3(0.0);\n    float _14388 = 1.0;\n    float _14389 = 1.0;\n    float _14390 = 1.0;\n    float _14391 = 0.0;\n    float _14392 = 0.0;\n    vec3 _14393 = vec3(1.0, 0.0, 0.0);\n    vec3 _14394 = vec3(0.0, 0.0, 1.0);\n    float _14395 = 1.0;\n    float _14396 = 1.0;\n    bool _14397 = false;\n    float _14398 = 0.0;\n    vec3 _14399 = vec3(1.0, 0.0, 0.0);\n    float _14400 = 0.0;\n    float _14401 = 0.0;\n    vec3 _14402 = vec3(1.0);\n    float _14403 = 0.0;\n    float _6655 = clamp(s.specular, 0.0, 1.0);\n    float _6659 = clamp(s.ior, 1.0, 3.0);\n    bool _6664 = (_6655 != 1.0) || (_6659 != 1.5);\n    bool _6672;\n    if (!_6664)\n    {\n        _6672 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6672 = _6664;\n    }\n    if (_6672)\n    {\n        float _6680 = (_6659 - 1.0) / (_6659 + 1.0);\n        f0 = mix(min(vec3(_6680 * _6680) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6655, s.albedo, vec3(metallic));\n        _14377 = mix(_6655, 1.0, metallic);\n        _14376 = true;\n    }\n    float _6707 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6707 > 0.0)\n    {\n        float _6715 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14380 = _6707;\n        _14381 = _6715;\n        float _6722 = _6715 * _6715;\n        _14382 = _6722;\n        _14383 = _6722 * _6722;\n        float _6734 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14385 = _6734;\n        _14378 = 1.0 - (_6707 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6734, 0.0, 1.0), 5.0))));\n        _14376 = true;\n    }\n    vec3 _6753 = max(s.sheen_color, vec3(0.0));\n    float _6762 = max(_6753.x, max(_6753.y, _6753.z));\n    if (_6762 > 0.0)\n    {\n        float _6770 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14386 = true;\n        _14387 = _6753;\n        _14388 = _6770;\n        _14389 = _6770 * _6770;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6770;\n        float _6787 = fa_sheen_albedo(param, param_1);\n        _14391 = _6787;\n        _14390 = 1.0 - min(_6762 * _6787, 1.0);\n        _14376 = true;\n    }\n    _14379 = _14378 * _14390;\n    float _6806 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6806 != 0.0)\n    {\n        vec3 _6821 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6821;\n        if (dot(_6821, _6821) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6833 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6833.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6833.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6833.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6837 = t;\n        vec3 _6838 = normalize(_6837);\n        t = _6838;\n        vec3 _6863 = normalize((_6838 * cos(s.anisotropy_rotation)) + ((cross(n, _6838) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14393 = _6863;\n        _14394 = cross(n, _6863);\n        float _6873 = roughness * roughness;\n        float _6879 = mix(_6873, 1.0, _6806 * _6806);\n        bool _6881 = _6806 > 0.0;\n        _14395 = _6881 ? _6879 : _6873;\n        _14396 = _6881 ? _6873 : _6879;\n        _14392 = _6806;\n        _14376 = true;\n    }\n    float _6898 = clamp(s.hair, 0.0, 1.0);\n    if (_6898 > 0.0)\n    {\n        vec3 _6913 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6913;\n        if (dot(_6913, _6913) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6924 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6924.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6924.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6924.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6928 = t_1;\n        vec3 _6929 = normalize(_6928);\n        t_1 = _6929;\n        vec3 _6938 = cross(n, _6929) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14399 = normalize((t_1 * s.hair_flow.x) + (_6938 * s.hair_flow.y));\n        }\n        else\n        {\n            _14399 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6938 * sin(s.anisotropy_rotation)));\n        }\n        _14397 = true;\n        _14398 = _6898;\n        _14400 = clamp(s.hair_shift, -1.0, 1.0);\n        _14401 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14402 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14403 = clamp(s.hair_wrap, 0.0, 1.0) * _6898;\n        _14376 = true;\n    }\n    return FaLayers(_14376, _14377, _14378, _14379, _14380, _14381, _14382, _14383, i.world_normal, _14385, _14386, _14387, _14388, _14389, _14390, _14391, _14392, _14393, _14394, _14395, _14396, _14397, _14398, _14399, _14400, _14401, _14402, _14403);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5657 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5657;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6309 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6314 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6309 > 0.0005000000237487256526947021484375)\n    {\n        if (_6314)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6309;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6309;\n        }\n    }\n    bool _6364 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6364)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6395 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6395)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6314 || _6364) || _6395)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10942 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10947 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10952 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10957 = fa_light_texel(param_3);\n    bool _10960 = _10957.z < 0.5;\n    bool _10968;\n    if (!_10960)\n    {\n        _10968 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10968 = _10960;\n    }\n    if (_10968)\n    {\n        return vec3(0.0);\n    }\n    float _10975 = max(_10942.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10978 = _10947.xyz;\n    vec3 _10982 = _10942.xyz;\n    vec3 _10986 = (fa_world_pos - _10982) / vec3(_10975);\n    vec3 _10995 = min(_10986 + vec3(0.5), (_10978 - vec3(0.5)) - _10986);\n    float _11004 = min(_10995.x, min(_10995.y, _10995.z));\n    if (!(_11004 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11019 = _10978 - vec3(1.0);\n    vec3 _11020 = clamp(_10986, vec3(0.0), _11019);\n    vec3 _11028 = min(floor(_11020), max(_10978 - vec3(2.0), vec3(0.0)));\n    vec3 _11032 = _11020 - _11028;\n    vec3 _11043 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10975));\n    int _11048 = int(_10952.y + 0.5);\n    float _11053 = 0.3257350027561187744140625 * n.y;\n    float _11057 = 0.3257350027561187744140625 * n.z;\n    float _11061 = 0.3257350027561187744140625 * n.x;\n    float _11068 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11075 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11084 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11091 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11104 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11111 = 8 + int(_10957.w);\n    float _11138;\n    float _11151;\n    float _11165;\n    for (int k = 0; k < _11111; k++)\n    {\n        float _11124 = float(k & 1);\n        float _11128 = float((k >> 1) & 1);\n        float _11132 = float((k >> 2) & 1);\n        if (_11124 > 0.5)\n        {\n            _11138 = _11032.x;\n        }\n        else\n        {\n            _11138 = 1.0 - _11032.x;\n        }\n        if (_11128 > 0.5)\n        {\n            _11151 = _11032.y;\n        }\n        else\n        {\n            _11151 = 1.0 - _11032.y;\n        }\n        if (_11132 > 0.5)\n        {\n            _11165 = _11032.z;\n        }\n        else\n        {\n            _11165 = 1.0 - _11032.z;\n        }\n        float _11175 = (_11138 * _11151) * _11165;\n        if (!(_11175 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11188 = min(_11028 + vec3(_11124, _11128, _11132), _11019);\n        int _11208 = int(((_10952.x + _11188.x) + (_10947.x * (_11188.y + (_10947.y * _11188.z)))) + 0.5);\n        vec2 _11222 = vec2(float(_11208 % _11048) * 10.0, 1024.0 + (float(_11208 / _11048) * 11.0));\n        vec2 param_4 = _11222 + vec2(9.5, 10.5);\n        vec4 _11230 = fa_gi_fetch(param_4);\n        bool _11233 = _11230.y < 0.5;\n        bool _11242;\n        if (!_11233)\n        {\n            _11242 = _11230.x > _10957.y;\n        }\n        else\n        {\n            _11242 = _11233;\n        }\n        if (_11242)\n        {\n            continue;\n        }\n        vec3 _11254 = _11043 - (_10982 + (_11188 * _10975));\n        float _11257 = length(_11254);\n        vec3 _11263 = _11254 / vec3(max(_11257, 9.9999997473787516355514526367188e-05));\n        float _11273 = max(9.9999997473787516355514526367188e-05, (dot(-_11263, n) + 1.0) * 0.5);\n        float w = _11175 * (_11273 * _11273);\n        vec3 param_5 = _11263;\n        vec2 param_6 = (_11222 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11292 = fa_gi_fetch(param_6);\n        float _11299 = _11257 / max(_10952.z, 9.9999997473787516355514526367188e-05);\n        float _11302 = _11292.x;\n        if (_11299 > _11302)\n        {\n            float _11315 = max(_11292.y - (_11302 * _11302), 0.0);\n            float _11320 = _11299 - _11302;\n            float _11329 = _11315 / max(_11315 + (_11320 * _11320), 9.9999999600419720025001879548654e-13);\n            w *= ((_11329 * _11329) * _11329);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11222 + vec2(0.5, 10.5);\n        vec2 param_8 = _11222 + vec2(1.5, 10.5);\n        vec2 param_9 = _11222 + vec2(2.5, 10.5);\n        vec2 param_10 = _11222 + vec2(3.5, 10.5);\n        vec2 param_11 = _11222 + vec2(4.5, 10.5);\n        vec2 param_12 = _11222 + vec2(5.5, 10.5);\n        vec2 param_13 = _11222 + vec2(6.5, 10.5);\n        vec2 param_14 = _11222 + vec2(7.5, 10.5);\n        vec2 param_15 = _11222 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11053)) + (fa_gi_fetch(param_9).xyz * _11057)) + (fa_gi_fetch(param_10).xyz * _11061)) + (fa_gi_fetch(param_11).xyz * _11068)) + (fa_gi_fetch(param_12).xyz * _11075)) + (fa_gi_fetch(param_13).xyz * _11084)) + (fa_gi_fetch(param_14).xyz * _11091)) + (fa_gi_fetch(param_15).xyz * _11104)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11004 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11453;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11453 = _10957.x;\n    }\n    else\n    {\n        _11453 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10952.w * _11453);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11473 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11481;\n    if (_11473)\n    {\n        _11481 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11481 = _11473;\n    }\n    vec4 _11482;\n    if (_11481)\n    {\n        _11482 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11482 = fa_mesh_fs_params[0];\n    }\n    vec3 _11494 = normalize(_11482.xyz - fa_world_pos);\n    int _11499 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11504 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11504) && (k < 8); k++)\n    {\n        int param = _11499 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11494;\n        vec3 _11529 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11534 = param_3 * left;\n        acc += (_11529 * _11534);\n        left -= _11534;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _12847 = 1.0 - fa_pv_cover;\n    float left = _12847;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_12847 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _12862 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12862;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12903 = vec4(fa_world_pos, 1.0);\n        vec2 _12922 = vec2(dot(fa_mesh_fs_params[26], _12903), dot(fa_mesh_fs_params[27], _12903)) / vec2(max(dot(fa_mesh_fs_params[28], _12903), 9.9999997473787516355514526367188e-05));\n        float _12931;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12931 = (_12922.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12931 = 0.5 - (_12922.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12922.x * 0.5) + 0.5, _12931) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8485;\n    if (fa_lm.z > 0.5)\n    {\n        _8485 = 0.0;\n    }\n    else\n    {\n        _8485 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8498 = _8485 < 1.0;\n    bool _8504;\n    if (_8498)\n    {\n        int param = li;\n        _8504 = fa_light_baked(param);\n    }\n    else\n    {\n        _8504 = _8498;\n    }\n    return _8504 ? _8485 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8759 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8765;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8765 = normalize(_8759);\n    }\n    else\n    {\n        _8765 = normalize(_8759 - world_pos);\n    }\n    vec3 _8780;\n    if (dot(gn, _8765) < 0.0)\n    {\n        _8780 = -gn;\n    }\n    else\n    {\n        _8780 = gn;\n    }\n    return _8780;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1085 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1098 = (c - (ru * hx)) - p;\n        vec3 _1104 = ru * (2.0 * hx);\n        float _1110 = max(dot(_1104, _1104), 9.9999999392252902907785028219223e-09);\n        float _1114 = dot(_1098, _1104);\n        float t = clamp((-_1114) / _1110, 0.0, 1.0);\n        if (_1085)\n        {\n            float _1129 = dot(r, _1104);\n            float _1135 = _1110 - (_1129 * _1129);\n            if (abs(_1135) > (9.9999997473787516355514526367188e-06 * _1110))\n            {\n                t = clamp(((dot(r, _1098) * _1129) - _1114) / _1135, 0.0, 1.0);\n            }\n        }\n        return (p + _1098) + (_1104 * t);\n    }\n    vec3 q = p;\n    float _1167 = dot(r, axis);\n    bool _1175;\n    if (_1085)\n    {\n        _1175 = abs(_1167) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1175 = _1085;\n    }\n    if (_1175)\n    {\n        float _1185 = dot(c - p, axis) / _1167;\n        if (_1185 > 0.0)\n        {\n            q = p + (r * _1185);\n        }\n    }\n    vec3 _1198 = q - c;\n    vec2 xy = vec2(dot(_1198, ru), dot(_1198, uu));\n    if (shape > 0.5)\n    {\n        float _1213 = length(xy);\n        if (_1213 > hx)\n        {\n            xy *= (hx / _1213);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _772 = abs(d);\n    float _774 = _772.x;\n    float _776 = _772.y;\n    bool _777 = _774 >= _776;\n    bool _785;\n    if (_777)\n    {\n        _785 = _774 >= _772.z;\n    }\n    else\n    {\n        _785 = _777;\n    }\n    int _786;\n    if (_785)\n    {\n        _786 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _800;\n        if (_776 >= _772.z)\n        {\n            _800 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _800 = (d.z > 0.0) ? 4 : 5;\n        }\n        _786 = _800;\n    }\n    return _786;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1005 = dot(d, right);\n    float _1009 = dot(d, up);\n    float _1020;\n    if (((_1005 * _1005) + (_1009 * _1009)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1020 = atan(_1009, _1005) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1020 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1020 - floor(_1020)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1251 = fa_light_base(param);\n    bool _1255 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1251;\n    vec4 _1259 = fa_light_texel(param_1);\n    int param_2 = _1251 + 1;\n    vec4 _1264 = fa_light_texel(param_2);\n    float _1267 = _1264.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1278 = _1255 && (_1267 > 2.5);\n    fa_light_is_area = _1278;\n    bool _1280 = _1267 < 0.5;\n    vec3 l;\n    if (_1280)\n    {\n        l = normalize(_1259.xyz);\n        if (_1255)\n        {\n            int param_3 = _1251 + 6;\n            vec4 _1294 = fa_light_texel(param_3);\n            if (_1294.z > 0.5)\n            {\n                int param_4 = _1251 + 4;\n                vec4 _1304 = fa_light_texel(param_4);\n                int param_5 = _1251 + 5;\n                vec4 _1309 = fa_light_texel(param_5);\n                vec2 param_6 = _1294.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1304.xyz) * _1304.w, (-dot(world_pos, _1309.xyz)) * _1309.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1339 = _1259.xyz;\n        vec3 _1341 = _1339 - world_pos;\n        vec3 to_light = _1341;\n        float _1344 = length(_1341);\n        float reach = _1344;\n        bool front = true;\n        if (_1278)\n        {\n            int param_8 = _1251 + 7;\n            reach = max(_1344 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1251 + 4;\n            vec4 _1368 = fa_light_texel(param_9);\n            int param_10 = _1251 + 5;\n            vec4 _1373 = fa_light_texel(param_10);\n            int param_11 = _1251 + 6;\n            vec4 _1378 = fa_light_texel(param_11);\n            float _1379 = _1378.w;\n            int param_12 = _1251 + 2;\n            vec3 _1386 = normalize(fa_light_texel(param_12).xyz);\n            bool _1388 = _1379 > 1.5;\n            bool _1396;\n            if (!_1388)\n            {\n                _1396 = dot(_1386, to_light) < 0.0;\n            }\n            else\n            {\n                _1396 = _1388;\n            }\n            front = _1396;\n            vec3 r = vec3(0.0);\n            bool _1402 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1413;\n            if (_1402)\n            {\n                _1413 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1413 = _1402;\n            }\n            vec4 _1414;\n            if (_1413)\n            {\n                _1414 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1414 = fa_mesh_fs_params[0];\n            }\n            vec3 _1427 = _1414.xyz - world_pos;\n            bool _1431 = dot(n, n) > 0.5;\n            bool _1439;\n            if (_1431)\n            {\n                _1439 = dot(_1427, _1427) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1439 = _1431;\n            }\n            if (_1439)\n            {\n                r = reflect(-normalize(_1427), normalize(n));\n            }\n            vec3 param_13 = _1339;\n            vec3 param_14 = _1386;\n            vec3 param_15 = _1368.xyz;\n            vec3 param_16 = _1373.xyz;\n            float param_17 = _1368.w;\n            float param_18 = _1373.w;\n            float param_19 = _1379;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1475 = length(to_light);\n        dist = _1475;\n        l = to_light / vec3(max(_1475, 9.9999997473787516355514526367188e-05));\n        float _1489 = reach / max(_1259.w, 0.001000000047497451305389404296875);\n        float _1495 = clamp(1.0 - (_1489 * _1489), 0.0, 1.0);\n        float _1497;\n        if (front)\n        {\n            _1497 = _1495 * _1495;\n        }\n        else\n        {\n            _1497 = 0.0;\n        }\n        atten = _1497;\n        bool _1508 = _1267 < 2.5;\n        if ((_1267 > 1.5) && _1508)\n        {\n            int param_22 = _1251 + 2;\n            vec4 _1516 = fa_light_texel(param_22);\n            float _1526 = _1516.w;\n            int param_23 = _1251 + 3;\n            vec4 _1531 = fa_light_texel(param_23);\n            float _1532 = _1531.x;\n            float cos_inner = _1532;\n            if (_1532 > 1.5)\n            {\n                cos_inner = mix(_1526, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1526, cos_inner, dot(-l, normalize(_1516.xyz)));\n        }\n        if (_1255 && (_1267 < 1.5))\n        {\n            int param_24 = _1251 + 6;\n            vec4 _1556 = fa_light_texel(param_24);\n            if (_1556.z > 0.5)\n            {\n                vec3 _1564 = -to_light;\n                int param_25 = _1251 + 4;\n                int param_26 = _1251 + 5;\n                vec3 _1578 = fa_light_texel(param_25).xyz;\n                vec3 _1582 = fa_light_texel(param_26).xyz;\n                vec3 _1591 = vec3(dot(_1564, _1578), dot(_1564, _1582), dot(_1564, cross(_1578, _1582)));\n                vec3 param_27 = _1591;\n                int _1595 = fa_cube_face(param_27);\n                int param_28 = _1595;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1622 = vec2(dot(_1591, cross(param_29, param_30)), dot(_1591, param_30)) / vec2(max(dot(_1591, param_29), 9.9999997473787516355514526367188e-05));\n                int _1626 = _1595 / 3;\n                vec2 param_31 = _1556.xy + (vec2(float(_1595 - (_1626 * 3)), float(_1626)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1622.x), 0.5 - (0.5 * _1622.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1251 + 7;\n            vec4 _1656 = fa_light_texel(param_33);\n            if (_1656.z > 0.5)\n            {\n                int param_34 = _1251 + 2;\n                int param_35 = _1251 + 4;\n                int param_36 = _1251 + 5;\n                vec2 param_37 = _1656.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1255 && _1508)\n            {\n                int param_42 = _1251 + 6;\n                vec4 _1703 = fa_light_texel(param_42);\n                int param_43 = _1251 + 7;\n                vec4 _1708 = fa_light_texel(param_43);\n                bool _1711 = _1703.z > 0.5;\n                bool _1718;\n                if (!_1711)\n                {\n                    _1718 = _1708.z > 0.5;\n                }\n                else\n                {\n                    _1718 = _1711;\n                }\n                if (_1718)\n                {\n                    int param_44 = _1251 + 2;\n                    vec4 _1725 = fa_light_texel(param_44);\n                    vec3 _1729 = normalize(_1725.xyz);\n                    int param_45 = _1251 + 4;\n                    vec4 _1734 = fa_light_texel(param_45);\n                    int param_46 = _1251 + 5;\n                    vec4 _1739 = fa_light_texel(param_46);\n                    if (_1711)\n                    {\n                        vec3 _1747 = -to_light;\n                        float _1754 = _1725.w;\n                        float _1770 = 0.5 / max(dot(_1747, _1729) * (sqrt(max(1.0 - (_1754 * _1754), 0.0)) / max(_1754, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1703.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1747, _1734.xyz) * _1770), 0.5 - (dot(_1747, _1739.xyz) * _1770));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1708.z > 0.5)\n                    {\n                        vec2 param_49 = _1708.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1729;\n                        vec3 param_52 = _1734.xyz;\n                        vec3 param_53 = _1739.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14364 = _1264.xyz * atten;\n    if (_1255)\n    {\n        _14364 *= fa_light_tint;\n    }\n    int _1839;\n    if (_1280)\n    {\n        _1839 = 0;\n    }\n    else\n    {\n        _1839 = ((_1267 > 1.5) && (_1267 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14364, atten, 1.0, dist, _1839);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2583;\n    if (i == 0)\n    {\n        _2583 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2601;\n        if (i == 1)\n        {\n            _2601 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2609;\n            if (i == 2)\n            {\n                _2609 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2609 = fa_shadows[24].w;\n            }\n            _2601 = _2609;\n        }\n        _2583 = _2601;\n    }\n    return _2583;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3052 = fa_vsm_texel(param);\n    int _3055 = entry & 3;\n    float _3058;\n    if (_3055 == 0)\n    {\n        _3058 = _3052.x;\n    }\n    else\n    {\n        float _3066;\n        if (_3055 == 1)\n        {\n            _3066 = _3052.y;\n        }\n        else\n        {\n            float _3074;\n            if (_3055 == 2)\n            {\n                _3074 = _3052.z;\n            }\n            else\n            {\n                _3074 = _3052.w;\n            }\n            _3066 = _3074;\n        }\n        _3058 = _3066;\n    }\n    return _3058;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3101 = 0.125 * exp2(float(level));\n    float _3107 = exp2(float(got - level));\n    float _3130 = _3101 * _3107;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3101)) + vec2(0.5))) / vec2(_3107)) * _3130), _3130, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3149 = 0.125 * exp2(float(level));\n    vec2 _3158 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3149));\n    float _3160 = _3158.x;\n    bool _3161 = _3160 < 0.0;\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3158.y < 0.0;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    bool _3175;\n    if (!_3168)\n    {\n        _3175 = _3160 >= 64.0;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    bool _3182;\n    if (!_3175)\n    {\n        _3182 = _3158.y >= 64.0;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3198 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3158)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3198.y * 64) + _3198.x;\n    float _3210 = fa_vsm_entry(param, param_1);\n    if (_3210 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3222 = (int(_3210 + 0.5) >> 14) & 15;\n    if (_3222 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3222;\n        vec2 param_4 = _3158;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3210);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3158 * _3149), _3149, _3210);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3259 = int(found.w + 0.5);\n    int _3267 = (_3259 & 16383) - 1;\n    int _3273 = int(fa_shadows[44].w + 0.5);\n    float _3277 = found.z * 0.0078125;\n    float _3282;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3282 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3282 = found.z * 0.01171875;\n    }\n    float _3295 = _3282 * b.z;\n    int _3321 = _3267 / _3273;\n    vec2 _3332 = vec2(float(_3267 - (_3321 * _3273)), float(_3321)) * 136.0;\n    uv = ((_3332 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3295)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3332 + vec2(0.5)) / fa_shadows[46].xy, (_3332 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3366 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3371;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3371 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3371 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3295)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3371 * (1.0 + (0.5 * b.w))) / _3366), _3277, _3366, ((_3277 * min(b.w, 3.0)) * 0.5) / _3366);\n    fa_vsm_fresh = float(_3259 >> 18);\n    return (_3259 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2899 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2904 = clamp(dot(n, l), 0.0, 1.0);\n    float _2910 = sqrt(1.0 - (_2904 * _2904));\n    float _2918 = min(_2910 / max(_2904, 0.20000000298023223876953125), 4.0);\n    float _2923;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2923 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2923 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2948 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2923 * _2910)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2948.xy;\n    z = vec4(0.0);\n    float _2956 = _2948.x;\n    bool _2959 = _2956 < rect.x;\n    bool _2968;\n    if (!_2959)\n    {\n        _2968 = _2956 > rect.z;\n    }\n    else\n    {\n        _2968 = _2959;\n    }\n    bool _2977;\n    if (!_2968)\n    {\n        _2977 = _2948.y < rect.y;\n    }\n    else\n    {\n        _2977 = _2968;\n    }\n    bool _2986;\n    if (!_2977)\n    {\n        _2986 = _2948.y > rect.w;\n    }\n    else\n    {\n        _2986 = _2977;\n    }\n    bool _2993;\n    if (!_2986)\n    {\n        _2993 = _2948.z > 1.0;\n    }\n    else\n    {\n        _2993 = _2986;\n    }\n    if (_2993)\n    {\n        return false;\n    }\n    float _3002;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3002 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3002 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2948.z - ((_3002 * (1.0 + (0.5 * _2918))) / _2899), fa_shadows[ci * 1 + 20].x, _2899, ((fa_shadows[ci * 1 + 20].x * min(_2918, 3.0)) * 0.5) / _2899);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2642 = fa_shadow_depth(param, param_1);\n    float _2646;\n    if (conv.x < 0.5)\n    {\n        _2646 = _2642;\n    }\n    else\n    {\n        _2646 = (conv.y * conv.z) / (conv.z - (_2642 * (conv.z - conv.y)));\n    }\n    return _2646;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2544;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2544 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2544, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2692 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2698 = vec2(cos(_2692), sin(_2692));\n    vec2 dir = _2698;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2707;\n        if (k < 0.0)\n        {\n            _2707 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2707 = k;\n        }\n        float _2730 = clamp((_2707 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2748 = sqrt((float(i) + 0.5) * 0.0625) * _2730;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2748));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2762 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2762 < (zr - (_2748 * plane)))\n            {\n                sum += _2762;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2790 = sum / cnt;\n        float _2800;\n        if (k < 0.0)\n        {\n            _2800 = (-k) / max(_2790, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2800 = k;\n        }\n        fa_shadow_want = ((max(zr - _2790, 0.0) * unit) * _2800) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2698;\n    }\n    float lit = 0.0;\n    int _2834 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2834; i_1++)\n    {\n        float _2853 = sqrt((float(i_1) + 0.5) / float(_2834)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2853));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2853 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2834);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4355 = int(fa_shadows[25].x + 0.5);\n    if (_4355 < 1)\n    {\n        return 1.0;\n    }\n    bool _4364 = fa_shadows[29].y > 0.5;\n    float _4374 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4377;\n    if (_4364)\n    {\n        _4377 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4355 - 1;\n        _4377 = fa_shadow_split_at(param);\n    }\n    if (_4374 > _4377)\n    {\n        return 1.0;\n    }\n    int _4399 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4364)\n    {\n        int _4416 = int(fa_shadows[45].w + 0.5);\n        float _4431 = log2(max(((fa_shadows[45].x * _4374) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4436 = clamp(int(floor(_4431)), 0, _4416);\n        own = _4436;\n        if (((fa_shadows[25].y > 0.0) && (_4431 > 0.0)) && (_4436 < _4416))\n        {\n            t = clamp((fract(_4431) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4461 = (_4399 == 2) && (own < _4416);\n        wide = _4461;\n        int _4463;\n        if (_4461)\n        {\n            _4463 = min((own + 2), _4416);\n        }\n        else\n        {\n            _4463 = own;\n        }\n        m = _4463;\n        end = _4416 + 1;\n        tries = _4416 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4479 = _4355 > 1;\n        bool _4486;\n        if (_4479)\n        {\n            _4486 = _4374 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4486 = _4479;\n        }\n        if (_4486)\n        {\n            m = 1;\n        }\n        bool _4490 = _4355 > 2;\n        bool _4497;\n        if (_4490)\n        {\n            _4497 = _4374 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4497 = _4490;\n        }\n        if (_4497)\n        {\n            m = 2;\n        }\n        bool _4501 = _4355 > 3;\n        bool _4508;\n        if (_4501)\n        {\n            _4508 = _4374 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4508 = _4501;\n        }\n        if (_4508)\n        {\n            m = 3;\n        }\n        int _4512 = min(_4355, 4);\n        end = _4512;\n        tries = _4512;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4364)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4548 = clamp(dot(n, l), 0.0, 1.0);\n        float _4554 = sqrt(1.0 - (_4548 * _4548));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4554, min(_4554 / max(_4548, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4647;\n    int _4718;\n    float _4746;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4364)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4601 = fa_vsm_page_at(param_1, param_2);\n            float _4603 = _4601.w;\n            bool _4604 = _4603 >= 0.0;\n            has = _4604;\n            none = (_4603 > (-1.5)) && (!_4604);\n            if (_4604)\n            {\n                vec4 param_3 = _4601;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4624 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4624;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4640 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4640;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4647 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4647 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4399;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4647;\n            float _4689 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4689;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4718 = end;\n            }\n            else\n            {\n                _4718 = m + 1;\n            }\n            m = _4718;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4364)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4746 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4746 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4765 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4746, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4374 - (fa_shadow_split_at(param_29) - _4765)) / _4765, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4364)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4364)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4814 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4374 - (fa_shadows[24].x - _4814)) / _4814, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4835;\n        if ((found + 1) < _4355)\n        {\n            _4835 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4835 = 1.0;\n        }\n        s = mix(s, _4835, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5007 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        float _5027 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5035 = vec4(fa_world_pos, 1.0);\n        float _5041 = dot(fa_mesh_fs_params[28], _5035);\n        if (_5041 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5060 = vec2(dot(fa_mesh_fs_params[26], _5035), dot(fa_mesh_fs_params[27], _5035)) / vec2(_5041);\n            float _5065 = (_5060.x * 0.5) + 0.5;\n            float _5069;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5069 = (_5060.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5069 = 0.5 - (_5060.y * 0.5);\n            }\n            bool _5085 = _5065 >= 0.0;\n            bool _5091;\n            if (_5085)\n            {\n                _5091 = _5065 < 1.0;\n            }\n            else\n            {\n                _5091 = _5085;\n            }\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5069 >= 0.0;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5069 < 1.0;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            if (_5103)\n            {\n                vec4 _5128 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5065, _5069) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5131 = _5128.w > 0.5;\n                bool _5147;\n                if (_5131)\n                {\n                    _5147 = abs(_5027 - _5128.x) <= (((0.00200000009499490261077880859375 * _5027) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5147 = _5131;\n                }\n                if (_5147)\n                {\n                    rt_hit = true;\n                    rt_vis = _5128.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5154 = !rt_hit;\n    bool _5161;\n    if (!_5154)\n    {\n        _5161 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5161 = _5154;\n    }\n    if (_5161)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5170 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5170;\n    }\n    if (rt_hit)\n    {\n        float _5177;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5177 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5177 = rt_vis;\n        }\n        return _5177;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5200 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5203 = _5200.w > 0.5;\n    bool _5213;\n    if (_5203)\n    {\n        _5213 = abs(d - _5200.x) <= tol;\n    }\n    else\n    {\n        _5213 = _5203;\n    }\n    if (_5213)\n    {\n        best = min(best, mod(floor(_5200.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3430 = int(face.y + 0.5);\n    int _3441 = 32 >> _3430;\n    int _3444 = 32 >> ((want < _3430) ? _3430 : want);\n    int n = _3444;\n    vec2 _3456 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3468 = ivec2(clamp(floor(_3456 * float(_3444)), vec2(0.0), vec2(float(_3444 - 1))));\n    ivec2 page = _3468;\n    int _3486 = (((((_3441 * _3441) - (_3444 * _3444)) * 4) / 3) + (_3468.y * _3444)) + _3468.x;\n    int param = int(face.x + 0.5) + (_3486 >> 2);\n    vec4 _3496 = fa_light_texel(param);\n    int _3499 = _3486 & 3;\n    float _3503;\n    if (_3499 == 0)\n    {\n        _3503 = _3496.x;\n    }\n    else\n    {\n        float _3511;\n        if (_3499 == 1)\n        {\n            _3511 = _3496.y;\n        }\n        else\n        {\n            float _3519;\n            if (_3499 == 2)\n            {\n                _3519 = _3496.z;\n            }\n            else\n            {\n                _3519 = _3496.w;\n            }\n            _3511 = _3519;\n        }\n        _3503 = _3511;\n    }\n    if (_3503 < 0.5)\n    {\n        return -1;\n    }\n    int _3538 = int(_3503 + 0.5);\n    int _3542 = (_3538 >> 14) & 15;\n    int _3544 = 32 >> _3542;\n    n = _3544;\n    float _3547 = float(_3544);\n    page = ivec2(clamp(floor(_3456 * _3547), vec2(0.0), vec2(float(_3544 - 1))));\n    int _3559 = (_3538 & 16383) - 1;\n    int _3564 = int(fa_shadows[44].w + 0.5);\n    float _3575 = ((2.0 * face.z) * q.z) / (_3547 * 128.0);\n    float _3580;\n    if (biases.y > 0.0)\n    {\n        _3580 = biases.y;\n    }\n    else\n    {\n        _3580 = 1.5 * _3575;\n    }\n    vec3 _3594 = q + (dq * _3580);\n    float _3602 = _3594.z;\n    int _3622 = _3559 / _3564;\n    vec2 _3632 = vec2(float(_3559 - (_3622 * _3564)), float(_3622)) * 136.0;\n    uv = ((_3632 + vec2(4.0)) + clamp(((((_3594.xy / vec2((2.0 * face.z) * max(_3602, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3632 + vec2(0.5)) / fa_shadows[46].xy, (_3632 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3662;\n    if (biases.x > 0.0)\n    {\n        _3662 = biases.x;\n    }\n    else\n    {\n        _3662 = 1.5 * _3575;\n    }\n    z = vec4(_3602 - (_3662 * (1.0 + (0.5 * biases.z))), _3575, (_3575 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3538 >> 18);\n    return _3542;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3696 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3703;\n    if (!_3696)\n    {\n        _3703 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3703 = _3696;\n    }\n    if (_3703)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3716 = fa_light_texel(param);\n    float _3717 = _3716.x;\n    if (_3717 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3726 = int(_3717 + 0.5);\n    int param_1 = _3726;\n    vec4 _3730 = fa_light_texel(param_1);\n    int param_2 = _3726 + 1;\n    vec4 _3735 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3738 = _3730.y;\n    if (_3738 > 0.0)\n    {\n        float _3755 = 1.0 - smoothstep(0.75 * _3738, _3738, length(world - fa_shadows[27].xyz));\n        fade = _3755;\n        if (_3755 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3763 = _3730.x;\n    bool _3764 = _3763 > 2.5;\n    int face = 0;\n    bool _3768 = _3763 > 3.5;\n    bool _3780;\n    if (!_3768)\n    {\n        bool _3773 = !_3764;\n        bool _3779;\n        if (_3773)\n        {\n            _3779 = _3763 > 1.5;\n        }\n        else\n        {\n            _3779 = _3773;\n        }\n        _3780 = _3779;\n    }\n    else\n    {\n        _3780 = _3768;\n    }\n    if (_3780)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3794 = clamp(dot(n, l), 0.0, 1.0);\n    float _3800 = sqrt(1.0 - (_3794 * _3794));\n    int _3805 = int(_3730.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3764)\n    {\n        int param_4 = _3726 + 2;\n        vec4 _3824 = fa_light_texel(param_4);\n        int param_5 = (_3726 + 3) + face;\n        vec4 _3831 = fa_light_texel(param_5);\n        if (_3831.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3842 = world - lpos;\n        vec3 axis;\n        if (_3768)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3842;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3800;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3726 + 4;\n            vec3 _3872 = fa_light_texel(param_12).xyz;\n            int param_13 = _3726 + 5;\n            vec3 _3878 = fa_light_texel(param_13).xyz;\n            int param_14 = _3726 + 6;\n            vec3 _3884 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3842, _3872), dot(_3842, _3878), dot(_3842, _3884));\n            vec3 _3904 = vec3(dot(n, _3872), dot(n, _3878), dot(n, _3884));\n            axis = _3904;\n            dq = _3904 * _3800;\n        }\n        planes = _3824.xy;\n        bool _3914 = q.z < _3824.x;\n        bool _3923;\n        if (!_3914)\n        {\n            _3923 = q.z > planes.y;\n        }\n        else\n        {\n            _3923 = _3914;\n        }\n        bool _3936;\n        if (!_3923)\n        {\n            _3936 = abs(q.x) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3936 = _3923;\n        }\n        bool _3949;\n        if (!_3936)\n        {\n            _3949 = abs(q.y) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3949 = _3936;\n        }\n        if (_3949)\n        {\n            return 1.0;\n        }\n        float _3956 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3735.xy, min(sqrt(1.0 - (_3956 * _3956)) / max(abs(dot(n, _3842)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3831.xy, _3824.w, 0.0);\n        int _4029 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3824.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3735.z)), int(_3831.z + 0.5), 5);\n        own = _4029;\n        bool _4034 = (_3805 == 2) && (_4029 < 5);\n        wide = _4034;\n        tries = _4034 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4043 = (_3726 + 2) + (face * 6);\n        int param_15 = _4043;\n        int param_16 = _4043 + 1;\n        int param_17 = _4043 + 3;\n        vec4 _4057 = fa_light_texel(param_17);\n        int param_18 = _4043 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4043 + 5;\n        vec4 _4066 = fa_light_texel(param_19);\n        float _4078 = _4066.x * max(dot(_4057, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4095 = clamp(dot(n, _4057.xyz), -1.0, 1.0);\n        float _4114 = min(sqrt(1.0 - (_4095 * _4095)) / max(abs(dot(n, world - lpos)) / max(dot(_4057, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4117 = _3735.y;\n        float _4119;\n        if (_4117 > 0.0)\n        {\n            _4119 = _4117;\n        }\n        else\n        {\n            _4119 = 1.5 * _4078;\n        }\n        vec4 _4139 = vec4(world + (n * (_4119 * _3800)), 1.0);\n        float _4143 = dot(_4057, _4139);\n        if (_4143 < _4066.y)\n        {\n            return 1.0;\n        }\n        vec2 _4160 = vec2(dot(fa_light_texel(param_15), _4139), dot(fa_light_texel(param_16), _4139)) / vec2(_4143);\n        uv = _4160;\n        bool _4165 = _4160.x < rect.x;\n        bool _4174;\n        if (!_4165)\n        {\n            _4174 = uv.x > rect.z;\n        }\n        else\n        {\n            _4174 = _4165;\n        }\n        bool _4183;\n        if (!_4174)\n        {\n            _4183 = uv.y < rect.y;\n        }\n        else\n        {\n            _4183 = _4174;\n        }\n        bool _4192;\n        if (!_4183)\n        {\n            _4192 = uv.y > rect.w;\n        }\n        else\n        {\n            _4192 = _4183;\n        }\n        if (_4192)\n        {\n            return 1.0;\n        }\n        float _4198 = _3735.x;\n        float _4200;\n        if (_4198 > 0.0)\n        {\n            _4200 = _4198;\n        }\n        else\n        {\n            _4200 = 1.5 * _4078;\n        }\n        z = vec4(_4143 - (_4200 * (1.0 + (0.5 * _4114))), _4078, (_4078 * min(_4114, 3.0)) * 0.5, 0.0);\n        planes = _4066.yz;\n    }\n    float s = -1.0;\n    int _4240;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4272;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3764)\n        {\n            if (wide)\n            {\n                _4240 = min((own + 2), 5);\n            }\n            else\n            {\n                _4240 = own;\n            }\n            int param_20 = _4240;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4261 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4261;\n            if (_4261 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4272 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4272 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3805;\n        float param_37 = _3730.w;\n        float param_38 = _4272;\n        float _4315 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4315 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4315;\n        if (_3764)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4335;\n    if (s < 0.0)\n    {\n        _4335 = 1.0;\n    }\n    else\n    {\n        _4335 = mix(1.0, s, fade);\n    }\n    return _4335;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5233 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5239;\n    if (_5233)\n    {\n        _5239 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5239 = _5233;\n    }\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    if (_5245)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5257 = fa_light_texel(param);\n        float _5258 = _5257.z;\n        if (_5258 > 0.5)\n        {\n            traced = true;\n            float _5271 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5277 = ((0.00200000009499490261077880859375 * _5271) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5283 = vec4(world, 1.0);\n            float _5288 = dot(fa_mesh_fs_params[28], _5283);\n            if (_5288 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5305 = vec2(dot(fa_mesh_fs_params[26], _5283), dot(fa_mesh_fs_params[27], _5283)) / vec2(_5288);\n                float _5310 = (_5305.x * 0.5) + 0.5;\n                float _5314;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5314 = (_5305.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5314 = 0.5 - (_5305.y * 0.5);\n                }\n                bool _5330 = _5310 >= 0.0;\n                bool _5336;\n                if (_5330)\n                {\n                    _5336 = _5310 < 1.0;\n                }\n                else\n                {\n                    _5336 = _5330;\n                }\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5314 >= 0.0;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5314 < 1.0;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                if (_5348)\n                {\n                    ivec2 _5355 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5366 = clamp(ivec2(vec2(_5310, _5314) * fa_mesh_fs_params[24].zw), ivec2(0), _5355 - ivec2(1));\n                    float _5370;\n                    if (_5258 < 1.5)\n                    {\n                        _5370 = 1.0;\n                    }\n                    else\n                    {\n                        _5370 = (_5258 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5385 = texelFetch(fa_screen_tex_fa_shadow_smp, _5366, 0);\n                    bool _5388 = _5385.w > 0.5;\n                    bool _5398;\n                    if (_5388)\n                    {\n                        _5398 = abs(_5271 - _5385.x) <= _5277;\n                    }\n                    else\n                    {\n                        _5398 = _5388;\n                    }\n                    if (_5398)\n                    {\n                        best = mod(floor(_5385.z / _5370), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5366 + ivec2(-1);\n                        ivec2 param_2 = _5355;\n                        float param_3 = _5271;\n                        float param_4 = _5277;\n                        float param_5 = _5370;\n                        float param_6 = best;\n                        float _5423 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5423;\n                        ivec2 param_7 = _5366 + ivec2(0, -1);\n                        ivec2 param_8 = _5355;\n                        float param_9 = _5271;\n                        float param_10 = _5277;\n                        float param_11 = _5370;\n                        float param_12 = _5423;\n                        float _5438 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5438;\n                        ivec2 param_13 = _5366 + ivec2(1, -1);\n                        ivec2 param_14 = _5355;\n                        float param_15 = _5271;\n                        float param_16 = _5277;\n                        float param_17 = _5370;\n                        float param_18 = _5438;\n                        float _5453 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5453;\n                        ivec2 param_19 = _5366 + ivec2(-1, 0);\n                        ivec2 param_20 = _5355;\n                        float param_21 = _5271;\n                        float param_22 = _5277;\n                        float param_23 = _5370;\n                        float param_24 = _5453;\n                        float _5468 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5468;\n                        ivec2 param_25 = _5366 + ivec2(1, 0);\n                        ivec2 param_26 = _5355;\n                        float param_27 = _5271;\n                        float param_28 = _5277;\n                        float param_29 = _5370;\n                        float param_30 = _5468;\n                        float _5483 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5483;\n                        ivec2 param_31 = _5366 + ivec2(-1, 1);\n                        ivec2 param_32 = _5355;\n                        float param_33 = _5271;\n                        float param_34 = _5277;\n                        float param_35 = _5370;\n                        float param_36 = _5483;\n                        float _5498 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5498;\n                        ivec2 param_37 = _5366 + ivec2(0, 1);\n                        ivec2 param_38 = _5355;\n                        float param_39 = _5271;\n                        float param_40 = _5277;\n                        float param_41 = _5370;\n                        float param_42 = _5498;\n                        float _5513 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5513;\n                        ivec2 param_43 = _5366 + ivec2(1);\n                        ivec2 param_44 = _5355;\n                        float param_45 = _5271;\n                        float param_46 = _5277;\n                        float param_47 = _5370;\n                        float param_48 = _5513;\n                        float _5528 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5528;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5531 = !traced;\n    bool _5538;\n    if (!_5531)\n    {\n        _5538 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5538 = _5531;\n    }\n    if (_5538)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5551 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5551;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7683 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7690;\n    if (!_7683)\n    {\n        _7690 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7690 = _7683;\n    }\n    if (_7690)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7703 = fa_light_texel(param);\n    float _7704 = _7703.y;\n    float len = _7704;\n    if (_7704 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7714 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7722;\n    if (_7714)\n    {\n        _7722 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7722 = _7714;\n    }\n    vec4 _7723;\n    if (_7722)\n    {\n        _7723 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7723 = fa_mesh_fs_params[0];\n    }\n    float _7734 = length(world - _7723.xyz);\n    float _7743 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7734);\n    if (_7743 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7749 = len;\n    float _7752 = min(_7749, 0.89999997615814208984375 * dist);\n    len = _7752;\n    float _7757 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7734);\n    float _7762 = _7757 + (0.5 * _7752);\n    vec3 _7768 = world + (gn * _7757);\n    float _7770 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7831;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7785 = (float(k) + _7770) * 0.083333335816860198974609375;\n        vec3 _7793 = _7768 + (l * (_7785 * len));\n        vec4 _7799 = vec4(_7793, 1.0);\n        float _7804 = dot(fa_mesh_fs_params[28], _7799);\n        if (_7804 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7822 = vec2(dot(fa_mesh_fs_params[26], _7799), dot(fa_mesh_fs_params[27], _7799)) / vec2(_7804);\n        float _7826 = _7822.x * 0.5;\n        float _7827 = _7826 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7831 = (_7822.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7831 = 0.5 - (_7822.y * 0.5);\n        }\n        bool _7847 = _7827 < 0.0;\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7827 >= 1.0;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        bool _7861;\n        if (!_7854)\n        {\n            _7861 = _7831 < 0.0;\n        }\n        else\n        {\n            _7861 = _7854;\n        }\n        bool _7868;\n        if (!_7861)\n        {\n            _7868 = _7831 >= 1.0;\n        }\n        else\n        {\n            _7868 = _7861;\n        }\n        if (_7868)\n        {\n            break;\n        }\n        vec4 _7892 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7827, _7831) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7892.w < 0.5)\n        {\n            continue;\n        }\n        float _7910 = (dot(fa_mesh_fs_params[29].xyz, _7793) + fa_mesh_fs_params[29].w) - _7892.x;\n        if ((_7910 > _7757) && (_7910 < _7762))\n        {\n            occ = max(occ, (1.0 - (_7785 * _7785)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7827, 0.5 - _7826), min(_7831, 1.0 - _7831))));\n        }\n    }\n    return 1.0 - (occ * _7743);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8571 = fa_baked_keep(param);\n    if (_8571 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8597 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14447 = _8597.color;\n    float _14448 = _8597.attenuation;\n    float _14449 = _8597.shadow;\n    bool _8601 = shadow_always || fa_light_is_area;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    bool _8617;\n    if (!_8608)\n    {\n        _8617 = dot(seen, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8617 = _8608;\n    }\n    bool _8626;\n    if (!_8617)\n    {\n        _8626 = dot(coat, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8626 = _8617;\n    }\n    bool _8633;\n    if (_8626)\n    {\n        _8633 = _8597.type == 0;\n    }\n    else\n    {\n        _8633 = _8626;\n    }\n    if (_8633 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8597.direction;\n        float _8644 = fa_shadow_factor(param_5, param_6);\n        _14449 = _8644;\n        _14447 *= _8644;\n    }\n    else\n    {\n        bool _8659;\n        if (_8626)\n        {\n            _8659 = _8597.type != 0;\n        }\n        else\n        {\n            _8659 = _8626;\n        }\n        bool _8665;\n        if (_8659)\n        {\n            _8665 = _14448 > 0.0;\n        }\n        else\n        {\n            _8665 = _8659;\n        }\n        if (_8665)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8597.direction;\n            float _8684 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14449 = _8684;\n            _14447 *= _8684;\n        }\n    }\n    bool _8698;\n    if (_8626)\n    {\n        _8698 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8698 = _8626;\n    }\n    bool _8704;\n    if (_8698)\n    {\n        _8704 = _14448 > 0.0;\n    }\n    else\n    {\n        _8704 = _8698;\n    }\n    if (_8704)\n    {\n        float _8711;\n        if (_8597.type == 0)\n        {\n            _8711 = 1000000000.0;\n        }\n        else\n        {\n            _8711 = _8597._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8597.direction;\n        float param_18 = _8711;\n        float _8729 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14449 *= _8729;\n        _14447 *= _8729;\n    }\n    float _8742 = _14448;\n    float _8743 = _8742 * _8571;\n    _14448 = _8743;\n    vec3 _8747 = _14447;\n    vec3 _8748 = _8747 * _8571;\n    _14447 = _8748;\n    return LightSample(_8597.direction, _8748, _8743, _14449, _8597._distance, _8597.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8819 = v - (n * dot(v, n));\n    vec3 t = _8819;\n    float _8823 = dot(_8819, _8819);\n    float l2 = _8823;\n    if (_8823 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8833;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8833 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8833 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8833;\n        l2 = dot(_8833, _8833);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9220;\n    if ((j == 0) || (j == 7))\n    {\n        _9220 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9230;\n        if ((j == 3) || (j == 4))\n        {\n            _9230 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9230 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9220 = _9230;\n    }\n    float _9251;\n    if ((j == 1) || (j == 2))\n    {\n        _9251 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9260;\n        if ((j == 5) || (j == 6))\n        {\n            _9260 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9260 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9251 = _9260;\n    }\n    return (pc + (ex * _9220)) + (ey * _9251);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8868 = dot(a, a);\n    float _8872 = dot(b, b);\n    if ((_8868 < 1.0000000195414813782625560981111e-24) || (_8872 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8886 = a * inversesqrt(_8868);\n    vec3 _8891 = b * inversesqrt(_8872);\n    float _8895 = dot(_8886, _8891);\n    float _8898 = abs(_8895);\n    float g = (((((((((((0.0416471660137176513671875 * _8898) - 0.1924748718738555908203125) * _8898) + 0.4179156124591827392578125) * _8898) - 0.616057217121124267578125) * _8898) + 0.777722418308258056640625) * _8898) - 0.999542415142059326171875) * _8898) + 1.570791721343994140625;\n    if (_8895 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8895 * _8895), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8886, _8891) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8955 = a.z > 0.0;\n    bool _8959 = b.z > 0.0;\n    if (_8955 && _8959)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8955 != _8959)\n        {\n            vec3 _8994 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8994.z = 0.0;\n            if (_8955)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8994;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8994;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8994;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8994;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9043 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9069 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9095 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9121 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9043;\n    vec3 param_1 = _9069;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9069;\n    vec3 param_7 = _9095;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9095;\n    vec3 param_13 = _9121;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9121;\n    vec3 param_19 = _9043;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9289 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9307;\n    for (int k = 0; k < (2 * _9289); k++)\n    {\n        bool _9304 = k >= _9289;\n        if (_9304)\n        {\n            _9307 = k - _9289;\n        }\n        else\n        {\n            _9307 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9289 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9353 = 2 * _9307;\n            int param_4 = _9353 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9353 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9353 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9390 = bvec4(_9304);\n        vec4 param_16 = vec4(_9390.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9390.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9390.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9390.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9401 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9304)\n        {\n            vec2 _14771 = sum;\n            _14771.y = _14771.y + _9401;\n            sum = _14771;\n        }\n        else\n        {\n            vec2 _14774 = sum;\n            _14774.x = _14774.x + _9401;\n            sum = _14774;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9425 = fa_light_base(param);\n    int param_1 = _9425;\n    int param_2 = _9425 + 1;\n    int param_3 = _9425 + 2;\n    int param_4 = _9425 + 4;\n    vec4 _9447 = fa_light_texel(param_4);\n    int param_5 = _9425 + 5;\n    vec4 _9452 = fa_light_texel(param_5);\n    int param_6 = _9425 + 6;\n    vec4 _9457 = fa_light_texel(param_6);\n    float _9458 = _9457.w;\n    vec3 _9463 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9465 = _9458 < 1.5;\n    bool _9472;\n    if (_9465)\n    {\n        _9472 = dot(normalize(fa_light_texel(param_3).xyz), _9463) >= 0.0;\n    }\n    else\n    {\n        _9472 = _9465;\n    }\n    if (_9472)\n    {\n        return vec3(0.0);\n    }\n    bool _9481 = (_9458 > 0.5) && _9465;\n    float _9485 = _9481 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9488 = _9447.xyz;\n    float _9490 = _9447.w;\n    vec3 _9496 = _9452.xyz;\n    float _9498 = _9452.w;\n    vec3 up = _9496 * (_9498 * _9485);\n    float _9504;\n    if (_9481)\n    {\n        _9504 = (3.1415927410125732421875 * _9490) * _9490;\n    }\n    else\n    {\n        _9504 = (4.0 * _9490) * _9498;\n    }\n    if (_9458 > 1.5)\n    {\n        vec3 _9530 = cross(_9488, -_9463);\n        vec3 perp = _9530;\n        float _9534 = dot(_9530, _9530);\n        vec3 _9537;\n        if (_9534 > 1.0000000133514319600180897396058e-10)\n        {\n            _9537 = perp * inversesqrt(_9534);\n        }\n        else\n        {\n            _9537 = _9496;\n        }\n        perp = _9537;\n        up = _9537 * _9498;\n    }\n    float _9558 = max(_9504, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9568 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9568;\n    vec3 param_10 = n;\n    vec3 param_11 = _9463;\n    vec3 param_12 = _9568;\n    vec3 param_13 = n;\n    vec3 param_14 = _9488 * (_9490 * _9485);\n    vec3 param_15 = _9568;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9599 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9599;\n    vec2 param_21 = _9599 + vec2(64.0, 0.0);\n    vec4 _9609 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9458;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9621 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9621.x) + (((f0 * _9609.x) + ((vec3(f90) - f0) * _9609.y)) * _9621.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9463, _9463)) + _9558) / _9558) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7294 = 1.0 / alpha;\n    return ((2.0 + _7294) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7294)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7329 = max(dot(L.nc, l), 0.0);\n    float _7335 = max(dot(L.nc, h), 0.0);\n    float _7344 = ((_7335 * _7335) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7344) * _7344)) * (0.5 / max(mix((2.0 * _7329) * L.coat_ndv, _7329 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7329)) * _7329;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9658;\n    if (L.sheen_on)\n    {\n        _9658 = L.sheen_scale;\n    }\n    else\n    {\n        _9658 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9658);\n    vec3 _9671 = normalize(l + v);\n    int param = li;\n    vec3 _9682 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9691 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9671), 0.0);\n        float param_3 = _9691;\n        float param_4 = ndv;\n        result += ((L.sheen * _9682) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9691)) * _9691) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9671;\n        float param_8 = max(dot(v, _9671), 0.0);\n        result += (_9682 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7197 = tdh / at;\n    float _7201 = bdh / ab;\n    float _7213 = ((_7197 * _7197) + (_7201 * _7201)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7213) * _7213);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7397 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7401 = max(_7397 * 0.25, 1.0);\n    float _7423 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7427 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7423) * pow(sqrt(max(1.0 - (_7423 * _7423), 0.0)), _7397)) * (_7397 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7427) * pow(sqrt(max(1.0 - (_7427 * _7427), 0.0)), _7401)) * (_7401 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7474 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7487 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7553 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7553) * _7553);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7487;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7474));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6461 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6464 = _6461.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6464 * _6464, exp2((-9.27999973297119140625) * ndv)) * _6464) + _6461.y)) + _6461.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5896 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5903 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5910 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5916 = dot(bx.xyz, d);\n    float _5920 = dot(by.xyz, d);\n    float _5924 = dot(bz.xyz, d);\n    float _5930;\n    if (_5916 > 9.9999999747524270787835121154785e-07)\n    {\n        _5930 = (1.0 - _5896) / _5916;\n    }\n    else\n    {\n        float _5944;\n        if (_5916 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5944 = ((-1.0) - _5896) / _5916;\n        }\n        else\n        {\n            _5944 = 1000000015047466219876688855040.0;\n        }\n        _5930 = _5944;\n    }\n    float tx = _5930;\n    float _5961;\n    if (_5920 > 9.9999999747524270787835121154785e-07)\n    {\n        _5961 = (1.0 - _5903) / _5920;\n    }\n    else\n    {\n        float _5974;\n        if (_5920 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5974 = ((-1.0) - _5903) / _5920;\n        }\n        else\n        {\n            _5974 = 1000000015047466219876688855040.0;\n        }\n        _5961 = _5974;\n    }\n    float ty = _5961;\n    float _5990;\n    if (_5924 > 9.9999999747524270787835121154785e-07)\n    {\n        _5990 = (1.0 - _5910) / _5924;\n    }\n    else\n    {\n        float _6003;\n        if (_5924 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6003 = ((-1.0) - _5910) / _5924;\n        }\n        else\n        {\n            _6003 = 1000000015047466219876688855040.0;\n        }\n        _5990 = _6003;\n    }\n    float _6015 = tx;\n    float _6018 = (_6015 > 0.0) ? _6015 : 1000000015047466219876688855040.0;\n    tx = _6018;\n    float _6019 = ty;\n    float _6022 = (_6019 > 0.0) ? _6019 : 1000000015047466219876688855040.0;\n    ty = _6022;\n    float _6032 = min(_6018, min(_6022, (_5990 > 0.0) ? _5990 : 1000000015047466219876688855040.0));\n    if (_6032 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6048 = (fa_world_pos + (d * _6032)) - posw.xyz;\n    vec3 _6053;\n    if (dot(_6048, _6048) > 1.0000000133514319600180897396058e-10)\n    {\n        _6053 = normalize(_6048);\n    }\n    else\n    {\n        _6053 = d;\n    }\n    return _6053;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5729;\n    if (lv == 0)\n    {\n        _5729 = 0.0;\n    }\n    else\n    {\n        _5729 = res + 2.0;\n    }\n    float _5739;\n    if (lv == 0)\n    {\n        _5739 = 0.0;\n    }\n    else\n    {\n        _5739 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5729, _5739)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5785;\n    if (res > 64.5)\n    {\n        _5785 = 5.0;\n    }\n    else\n    {\n        _5785 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5800 = clamp(rough, 0.0, 1.0) * (_5785 - 1.0);\n    int _5807 = int(min(floor(_5800), _5785 - 2.0));\n    float _5812 = _5800 - float(_5807);\n    vec3 param = d;\n    vec2 _5816 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5807;\n    vec2 param_4 = _5816;\n    vec3 _5826 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5812 < 0.00200000009499490261077880859375)\n    {\n        return _5826;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5807 + 1;\n    vec2 param_8 = _5816;\n    return mix(_5826, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5812));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6079 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6083 = _6079 > 0.0005000000237487256526947021484375;\n    bool _6089;\n    if (_6083)\n    {\n        _6089 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6089 = _6083;\n    }\n    if (_6089)\n    {\n        float _6095 = rough * rough;\n        float _6124 = 0.60000002384185791015625 * _6095;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6095)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6124, 0.0500000007450580596923828125 + _6124, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6095 * 0.60000002384185791015625)) * _6079;\n    }\n    vec4 _6188;\n    vec4 _6209;\n    vec4 _6223;\n    vec4 _6237;\n    vec4 _6251;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6079;\n        bool _6178;\n        if (_6083)\n        {\n            _6178 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6178 = _6083;\n        }\n        bool run = _6178;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6188 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6188 = fa_mesh_fs_params[47];\n            }\n            origin = _6188.xy;\n            res = _6188.z;\n            wgt = _6188.w;\n            run = _6188.w > 0.0;\n            if (t == 1)\n            {\n                _6209 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6209 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6223 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6223 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6237 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6237 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6251 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6251 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6209;\n                vec4 param_2 = _6223;\n                vec4 param_3 = _6237;\n                vec4 param_4 = _6251;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7017 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7017, _7017) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7017), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7045;\n            if (L.aniso >= 0.0)\n            {\n                _7045 = L.b;\n            }\n            else\n            {\n                _7045 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7045, v), _7045), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7076 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7076.x) + (vec3(L.f90) * _7076.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7146 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7146.x) + _7146.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _12744 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12744 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12744);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8013 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8017 = fa_xm_origin(param_1);\n    vec2 _8023 = (uv * _8013) - vec2(0.5);\n    vec2 _8026 = fract(_8023);\n    vec2 _8029 = floor(_8023);\n    vec2 param_2 = _8013;\n    vec2 param_3 = _8017;\n    vec2 param_4 = _8029;\n    vec2 param_5 = _8013;\n    vec2 param_6 = _8017;\n    vec2 param_7 = _8029 + vec2(1.0, 0.0);\n    vec2 param_8 = _8013;\n    vec2 param_9 = _8017;\n    vec2 param_10 = _8029 + vec2(0.0, 1.0);\n    vec2 param_11 = _8013;\n    vec2 param_12 = _8017;\n    vec2 param_13 = _8029 + vec2(1.0);\n    vec3 _8071 = vec3(_8026.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8071), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8071), vec3(_8026.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8090 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8094 = clamp(lod, 0.0, _8090);\n    int _8098 = int(floor(_8094));\n    int param = _8098;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8108 = float(_8098);\n    float _8109 = _8094 - _8108;\n    bool _8111 = _8109 > 0.001000000047497451305389404296875;\n    bool _8118;\n    if (_8111)\n    {\n        _8118 = _8108 < _8090;\n    }\n    else\n    {\n        _8118 = _8111;\n    }\n    if (_8118)\n    {\n        int param_2 = _8098 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8109));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8144 = fa_env_brdf(param, param_1);\n    vec3 _8168 = ((vec3(1.0) - clamp((f0 * _8144.x) + (vec3(f90) * _8144.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8168;\n    float _8174 = max(s.thickness, 0.0);\n    bool _8179 = _8174 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8179)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8174);\n    }\n    bool _8204 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8210;\n    if (_8204)\n    {\n        _8210 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8210 = _8204;\n    }\n    bool _8217;\n    if (!_8210)\n    {\n        _8217 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8217 = _8210;\n    }\n    if (_8217)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8232 = vec4(fa_world_pos, 1.0);\n    float _8237 = dot(fa_mesh_fs_params[28], _8232);\n    vec2 uv0 = vec2(0.5);\n    if (_8237 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8255 = vec2(dot(fa_mesh_fs_params[26], _8232), dot(fa_mesh_fs_params[27], _8232)) / vec2(_8237);\n        float _8263;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8263 = (_8255.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8263 = 0.5 - (_8255.y * 0.5);\n        }\n        uv0 = vec2((_8255.x * 0.5) + 0.5, _8263);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8284 = fa_xm_size(param_2);\n        vec2 _8292 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8284);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8292), 0).w > 0.5)\n        {\n            int _8312 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8335 = abs(dx) > _8312;\n                    bool _8343;\n                    if (!_8335)\n                    {\n                        _8343 = abs(dy) > _8312;\n                    }\n                    else\n                    {\n                        _8343 = _8335;\n                    }\n                    if (_8343)\n                    {\n                        continue;\n                    }\n                    vec4 _8364 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8292 + vec2(float(dx), float(dy)), vec2(0.0), _8284 - vec2(1.0))), 0);\n                    if (_8364.w > 0.5)\n                    {\n                        acc += _8364.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8168 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8179)\n    {\n        vec4 _8412 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8174), 1.0);\n        float _8417 = dot(fa_mesh_fs_params[28], _8412);\n        uv = vec2(0.5);\n        if (_8417 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8434 = vec2(dot(fa_mesh_fs_params[26], _8412), dot(fa_mesh_fs_params[27], _8412)) / vec2(_8417);\n            float _8442;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8442 = (_8434.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8442 = 0.5 - (_8434.y * 0.5);\n            }\n            uv = vec2((_8434.x * 0.5) + 0.5, _8442);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4879 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4882;\n            if (_4879 == 0)\n            {\n                _4882 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4890;\n                if (_4879 == 1)\n                {\n                    _4890 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4898;\n                    if (_4879 == 2)\n                    {\n                        _4898 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4906;\n                        if (_4879 == 3)\n                        {\n                            _4906 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4916 = bvec3(_4879 == 4);\n                            _4906 = vec3(_4916.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4916.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4916.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4898 = _4906;\n                    }\n                    _4890 = _4898;\n                }\n                _4882 = _4890;\n            }\n            paint = mix(_4882, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4938 = int(fa_shadows[25].x + 0.5);\n    float _4948 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4951 = _4938 > 0;\n    bool _4960;\n    if (_4951)\n    {\n        int param = _4938 - 1;\n        _4960 = _4948 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4960 = _4951;\n    }\n    if (_4960)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4964 = _4938 > 1;\n        bool _4971;\n        if (_4964)\n        {\n            _4971 = _4948 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4971 = _4964;\n        }\n        if (_4971)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4975 = _4938 > 2;\n        bool _4982;\n        if (_4975)\n        {\n            _4982 = _4948 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4982 = _4975;\n        }\n        if (_4982)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4986 = _4938 > 3;\n        bool _4993;\n        if (_4986)\n        {\n            _4993 = _4948 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4993 = _4986;\n        }\n        if (_4993)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12796 = int(fa_pv_info.x + 0.5);\n    vec3 _12800;\n    if (_12796 == 0)\n    {\n        _12800 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _12807;\n        if (_12796 == 1)\n        {\n            _12807 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _12817 = bvec3(_12796 == 2);\n            _12807 = vec3(_12817.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _12817.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _12817.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _12800 = _12807;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12800 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9827 = ivec2(frag) & ivec2(3);\n    int _9830 = _9827.x;\n    int _9833 = _9827.y;\n    int _9834 = _9833 & 1;\n    int _9847 = _9833 >> 1;\n    return (float((4 * ((2 * ((_9830 & 1) ^ _9834)) + _9834)) + ((2 * ((_9830 >> 1) ^ _9847)) + _9847)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9870 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9870)\n    {\n        vec3 param = c;\n        vec3 _9875 = fa_linear_to_srgb(param);\n        c = _9875;\n    }\n    float _9880 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9885;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9895;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9895 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9895 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9895, 0.0);\n        _9885 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9885 = 0.5;\n    }\n    c = floor((c * _9880) + vec3(_9885)) / vec3(_9880);\n    if (_9870)\n    {\n        vec3 param_2 = c;\n        vec3 _9925 = fa_srgb_to_linear(param_2);\n        c = _9925;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13968 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13968 = -_13968;\n    }\n    vec2 param = fa_uv;\n    vec2 _13049 = fa_retro_uv(param);\n    bool _13056 = fa_mesh_fs_params[65].x > 0.0;\n    bool _13064;\n    if (_13056)\n    {\n        _13064 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _13064 = _13056;\n    }\n    vec4 _13065;\n    if (_13064)\n    {\n        _13065 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _13065 = fa_mesh_fs_params[0];\n    }\n    vec3 _13077 = normalize(_13065.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing);\n    Surface _13085 = fa_standard_surface(param_2);\n    vec3 _13999 = _13085.albedo;\n    float _14000 = _13085.alpha;\n    vec3 _14001 = _13085.normal;\n    float _14002 = _13085.metallic;\n    float _14003 = _13085.roughness;\n    float _14004 = _13085.occlusion;\n    vec3 _14005 = _13085.emission;\n    float _14006 = _13085.clearcoat;\n    float _14007 = _13085.clearcoat_roughness;\n    vec3 _14008 = _13085.sheen_color;\n    float _14009 = _13085.sheen_roughness;\n    float _14010 = _13085.anisotropy;\n    float _14011 = _13085.anisotropy_rotation;\n    float _14012 = _13085.specular;\n    float _14013 = _13085.ior;\n    vec3 _14014 = _13085.specular_color;\n    float _14015 = _13085.transmission;\n    float _14016 = _13085.thickness;\n    vec3 _14017 = _13085.attenuation_color;\n    float _14018 = _13085.attenuation_distance;\n    float _14019 = _13085.hair;\n    float _14020 = _13085.hair_shift;\n    float _14021 = _13085.hair_secondary_shift;\n    vec3 _14022 = _13085.hair_secondary_color;\n    float _14023 = _13085.hair_wrap;\n    vec2 _14024 = _13085.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing);\n    Surface param_4 = _13085;\n    surface(param_3, param_4);\n    _13999 = param_4.albedo;\n    _14000 = param_4.alpha;\n    _14001 = param_4.normal;\n    _14002 = param_4.metallic;\n    _14003 = param_4.roughness;\n    _14004 = param_4.occlusion;\n    _14005 = param_4.emission;\n    _14006 = param_4.clearcoat;\n    _14007 = param_4.clearcoat_roughness;\n    _14008 = param_4.sheen_color;\n    _14009 = param_4.sheen_roughness;\n    _14010 = param_4.anisotropy;\n    _14011 = param_4.anisotropy_rotation;\n    _14012 = param_4.specular;\n    _14013 = param_4.ior;\n    _14014 = param_4.specular_color;\n    _14015 = param_4.transmission;\n    _14016 = param_4.thickness;\n    _14017 = param_4.attenuation_color;\n    _14018 = param_4.attenuation_distance;\n    _14019 = param_4.hair;\n    _14020 = param_4.hair_shift;\n    _14021 = param_4.hair_secondary_shift;\n    _14022 = param_4.hair_secondary_color;\n    _14023 = param_4.hair_wrap;\n    _14024 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13968;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13999 = param_7;\n    _14001 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024);\n        vec3 param_10 = _13968;\n        fa_apply_weather(param_9, param_10);\n        _13999 = param_9.albedo;\n        _14000 = param_9.alpha;\n        _14001 = param_9.normal;\n        _14002 = param_9.metallic;\n        _14003 = param_9.roughness;\n        _14004 = param_9.occlusion;\n        _14005 = param_9.emission;\n        _14006 = param_9.clearcoat;\n        _14007 = param_9.clearcoat_roughness;\n        _14008 = param_9.sheen_color;\n        _14009 = param_9.sheen_roughness;\n        _14010 = param_9.anisotropy;\n        _14011 = param_9.anisotropy_rotation;\n        _14012 = param_9.specular;\n        _14013 = param_9.ior;\n        _14014 = param_9.specular_color;\n        _14015 = param_9.transmission;\n        _14016 = param_9.thickness;\n        _14017 = param_9.attenuation_color;\n        _14018 = param_9.attenuation_distance;\n        _14019 = param_9.hair;\n        _14020 = param_9.hair_shift;\n        _14021 = param_9.hair_secondary_shift;\n        _14022 = param_9.hair_secondary_color;\n        _14023 = param_9.hair_wrap;\n        _14024 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13999;\n    }\n    else\n    {\n        vec3 _13137 = normalize(_14001);\n        bool _13143 = fa_mesh_fs_params[53].z > 0.5;\n        bool _13149;\n        if (_13143)\n        {\n            _13149 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13149 = _13143;\n        }\n        if (_13149)\n        {\n            vec3 param_11 = _13137;\n            vec3 param_12 = _13077;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13160 = clamp(_14002, 0.0, 1.0);\n        float _13164 = clamp(_14003, 0.0500000007450580596923828125, 1.0);\n        float _13168 = _13164 * _13164;\n        float _13172 = _13168 * _13168;\n        float _13177 = max(dot(_13137, _13077), 9.9999997473787516355514526367188e-05);\n        float _13183 = 1.0 - _13160;\n        float _13184 = clamp(_14015, 0.0, 1.0) * _13183;\n        vec3 _13193 = (_13999 * _13183) * (1.0 - _13184);\n        vec3 _13200 = mix(vec3(0.039999999105930328369140625), _13999, vec3(_13160));\n        vec3 f0 = _13200;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing);\n        Surface param_14 = Surface(_13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024);\n        vec3 param_15 = _13137;\n        vec3 param_16 = _13077;\n        float param_17 = _13160;\n        float param_18 = _13164;\n        vec3 param_19 = _13200;\n        FaLayers _13216 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _13137;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _13193) * _14004;\n        if (_13216.on)\n        {\n            lit *= _13216.base_scale;\n        }\n        int _13238 = fa_cl_ndir + fa_cl_local;\n        vec3 _13291;\n        float _13362;\n        for (int ln = 0; ln < _13238; ln++)\n        {\n            int param_21 = ln;\n            int _13251 = fa_cl_light(param_21);\n            int param_22 = _13251;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13968;\n            bool _13264 = fa_mesh_fs_params[58].x > 0.0;\n            bool _13271;\n            if (_13264)\n            {\n                int param_23 = _13251;\n                _13271 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _13271 = _13264;\n            }\n            if (_13271)\n            {\n                int param_24 = _13251;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _13968;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13290;\n            if (_13216.on)\n            {\n                _13290 = _13216.coat > 0.0;\n            }\n            else\n            {\n                _13290 = _13216.on;\n            }\n            if (_13290)\n            {\n                _13291 = _13216.nc;\n            }\n            else\n            {\n                _13291 = _13137;\n            }\n            bool _13311;\n            if (!_13264)\n            {\n                _13311 = _13216.on && _13216.hair_on;\n            }\n            else\n            {\n                _13311 = _13264;\n            }\n            int param_27 = _13251;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            vec3 param_30 = _13137;\n            vec3 param_31 = _13291;\n            bool param_32 = _13311;\n            LightSample _13326 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13333 = dot(_13137, _13326.direction);\n            float _13334 = max(_13333, 0.0);\n            float _13340 = _13326.attenuation * _13326.shadow;\n            vec3 _13345 = normalize(_13326.direction + _13077);\n            float _13350 = max(dot(_13137, _13345), 0.0);\n            float _13355 = max(dot(_13077, _13345), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13216.on)\n                {\n                    _13362 = _13216.f90;\n                }\n                else\n                {\n                    _13362 = 1.0;\n                }\n                int param_33 = _13251;\n                vec3 param_34 = fa_world_pos;\n                vec3 param_35 = _13137;\n                vec3 param_36 = _13077;\n                vec3 param_37 = _13193;\n                vec3 param_38 = f0;\n                float param_39 = _13362;\n                float param_40 = _13164;\n                float param_41 = _13177;\n                float param_42 = _13340;\n                vec3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_13216.on)\n                {\n                    FaLayers param_43 = _13216;\n                    vec3 param_44 = area;\n                    int param_45 = _13251;\n                    vec3 param_46 = _13137;\n                    vec3 param_47 = _13077;\n                    vec3 param_48 = _13326.direction;\n                    float param_49 = _13177;\n                    float param_50 = _13340;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13216.on)\n                {\n                    FaLayers param_51 = _13216;\n                    vec3 param_52 = _13193;\n                    vec3 param_53 = f0;\n                    vec3 param_54 = _13137;\n                    vec3 param_55 = _13077;\n                    vec3 param_56 = _13326.direction;\n                    vec3 param_57 = _13345;\n                    float param_58 = _13334;\n                    float param_59 = _13177;\n                    float param_60 = _13350;\n                    float param_61 = _13355;\n                    float param_62 = _13168;\n                    float param_63 = _13172;\n                    int param_64 = _13251;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13340));\n                }\n                else\n                {\n                    float _13464 = ((_13350 * _13350) * (_13172 - 1.0)) + 1.0;\n                    int param_65 = _13251;\n                    lit += (((_13193 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13355, 5.0))) * (((_13172 / ((3.1415927410125732421875 * _13464) * _13464)) * (0.5 / max(mix((2.0 * _13334) * _13177, _13334 + _13177, _13168), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13334))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13334 * _13340));\n                }\n            }\n            if (_13264 && (!fa_light_is_area))\n            {\n                float _13532 = clamp(-_13333, 0.0, 1.0);\n                if (_13532 > 0.0)\n                {\n                    int param_66 = _13251;\n                    lit += (((_13193 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13340 * _13532) * pow(clamp(dot(_13077, -_13326.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_67 = _13216;\n        vec3 param_68 = _13137;\n        vec3 param_69 = _13077;\n        vec3 param_70 = f0;\n        float param_71 = _13164;\n        float param_72 = _14004;\n        vec3 param_73 = _13137;\n        float param_74 = _13164;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_13184 > 0.0)\n        {\n            float _13599;\n            if (_13216.on)\n            {\n                _13599 = _13216.f90;\n            }\n            else\n            {\n                _13599 = 1.0;\n            }\n            float _13607;\n            if (_13216.on)\n            {\n                _13607 = _13216.base_scale;\n            }\n            else\n            {\n                _13607 = 1.0;\n            }\n            Surface param_75 = Surface(_13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024);\n            vec3 param_76 = _13137;\n            vec3 param_77 = _13077;\n            float param_78 = _13164;\n            vec3 param_79 = f0;\n            float param_80 = _13599;\n            float param_81 = _13607;\n            float param_82 = _13184;\n            float param_83 = fa_tr_blend;\n            vec3 _13631 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13631;\n        }\n        result = lit;\n    }\n    vec3 _13638 = result;\n    vec3 _13639 = _13638 + _14005;\n    result = _13639;\n    vec3 param_84 = _13639;\n    vec3 param_85 = fa_world_pos;\n    vec3 _13645 = fa_shadow_debug(param_84, param_85);\n    result = _13645;\n    vec3 param_86 = _13645;\n    result = fa_pv_debug(param_86);\n    bool _13651 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13658;\n    if (!_13651)\n    {\n        _13658 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13658 = _13651;\n    }\n    if (_13658)\n    {\n        bool _13674;\n        if (_13056)\n        {\n            _13674 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _13674 = _13056;\n        }\n        vec4 _13675;\n        if (_13674)\n        {\n            _13675 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _13675 = fa_mesh_fs_params[0];\n        }\n        vec3 _13685 = fa_world_pos - _13675.xyz;\n        float _13691 = dot(_13685, fa_mesh_fs_params[9].xyz);\n        bool _13695 = fa_mesh_fs_params[9].w > 0.5;\n        float _13696;\n        if (_13695)\n        {\n            _13696 = _13691;\n        }\n        else\n        {\n            _13696 = length(_13685);\n        }\n        float _13708 = _13696 - fa_mesh_fs_params[8].x;\n        if (_13708 > 0.0)\n        {\n            float _13717 = fa_mesh_fs_params[7].w * _13708;\n            float tau = _13717 * _13717;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13733;\n                if (_13695)\n                {\n                    _13733 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13691);\n                }\n                else\n                {\n                    bool _13753;\n                    if (_13056)\n                    {\n                        _13753 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _13753 = _13056;\n                    }\n                    vec4 _13754;\n                    if (_13753)\n                    {\n                        _13754 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _13754 = fa_mesh_fs_params[0];\n                    }\n                    _13733 = _13754.y;\n                }\n                float _13773 = mix(_13733, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13696, 0.0, 1.0));\n                float _13777 = fa_world_pos.y - _13773;\n                float _13782 = _13773 - fa_mesh_fs_params[8].z;\n                float _13787 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13790 = _13782 <= 0.0;\n                bool _13791 = !_13790;\n                bool _13797;\n                if (_13791)\n                {\n                    _13797 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13797 = _13790;\n                }\n                float _13798;\n                if (_13797)\n                {\n                    _13798 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13798 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13782, 80.0));\n                }\n                bool _13825;\n                if (_13791)\n                {\n                    _13825 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13825 = _13790;\n                }\n                float _13826;\n                if (_13825)\n                {\n                    _13826 = fa_mesh_fs_params[8].y * _13782;\n                }\n                else\n                {\n                    _13826 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13782, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13851 = _13787 <= 0.0;\n                bool _13858;\n                if (!_13851)\n                {\n                    _13858 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13858 = _13851;\n                }\n                float _13859;\n                if (_13858)\n                {\n                    _13859 = fa_mesh_fs_params[8].y * _13787;\n                }\n                else\n                {\n                    _13859 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13787, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13886;\n                if (abs(_13777) < 0.001000000047497451305389404296875)\n                {\n                    _13886 = _13798;\n                }\n                else\n                {\n                    _13886 = (_13859 - _13826) / _13777;\n                }\n                tau += (_13708 * max(_13886, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13696 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13939 = 1.0 - fa_tr_blend;\n        result /= vec3(_13939);\n        _14000 *= _13939;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_87 = result;\n        vec3 _13956 = fa_retro_depth(param_87);\n        result = _13956;\n    }\n    fa_frag_color = vec4(result, _14000);\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2595",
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
            "inst_name": "_9748",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2595",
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
            "inst_name": "_9748",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2595",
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
            "inst_name": "_9748",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2595",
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
            "inst_name": "_9748",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _224;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _224 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _224 = uv;\n    }\n    return _224;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _202 = fa_linear_to_srgb(param);\n        c = _202;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _211 = fa_srgb_to_linear(param_1);\n            c = _211;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _277 = fa_tex_fix(param_2, param_3);\n    vec4 _987 = base_t;\n    _987.x = _277.x;\n    _987.y = _277.y;\n    _987.z = _277.z;\n    base_t = _987;\n    vec4 _292 = (_987 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _930 = i.world_normal;\n    vec2 _953 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _330 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_330 * 2.0) - vec3(1.0);\n        bool _338 = fa_mesh_fs_params[57].w > 0.5;\n        bool _345;\n        if (_338)\n        {\n            _345 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _345 = _338;\n        }\n        if (_345)\n        {\n            _953 = m.xy;\n        }\n        else\n        {\n            vec3 _354 = m;\n            vec2 _356 = _354.xy * fa_mesh_fs_params[6].x;\n            vec3 _995 = _354;\n            _995.x = _356.x;\n            _995.y = _356.y;\n            m = _995;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _995;\n            _930 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _387 = fa_tex_fix(param_12, param_13);\n    vec4 _998 = mrt;\n    _998.x = _387.x;\n    _998.y = _387.y;\n    _998.z = _387.z;\n    mrt = _998;\n    vec4 _419 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _419.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _431 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _463 = fa_tex_fix(param_20, param_21);\n    float _935 = fa_mesh_fs_params[20].x;\n    float _936 = fa_mesh_fs_params[20].y;\n    float _939 = fa_mesh_fs_params[20].z;\n    float _938 = fa_mesh_fs_params[21].w;\n    float _941 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _935 *= _431.y;\n            _936 *= _431.z;\n            _938 *= _419.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _939 *= mrt.x;\n            _941 *= mrt.w;\n        }\n    }\n    return Surface(_292.xyz, _292.w, _930, clamp(fa_mesh_fs_params[5].x * _387.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _387.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_431.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _463), _935, _936, fa_mesh_fs_params[21].xyz, _938, _939, fa_mesh_fs_params[20].w, _941, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _953);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _801 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _801 = -_801;\n    }\n    vec2 param = fa_uv;\n    vec2 _633 = fa_retro_uv(param);\n    bool _641 = fa_mesh_fs_params[65].x > 0.0;\n    bool _649;\n    if (_641)\n    {\n        _649 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _649 = _641;\n    }\n    vec4 _650;\n    if (_649)\n    {\n        _650 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _650 = fa_mesh_fs_params[0];\n    }\n    vec3 _663 = normalize(_650.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _633, fa_vertex_color, _663, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _633, fa_vertex_color, _663, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _678 = normalize(param_3.normal);\n    vec3 _693 = normalize(vec3(dot(fa_pre_r0, _678), dot(fa_pre_r1, _678), dot(fa_pre_r2, _678)));\n    float _705 = _693.z;\n    vec2 e = _693.xy / vec2((abs(_693.x) + abs(_693.y)) + abs(_705));\n    if (_705 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _748 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _755;\n    if (_748)\n    {\n        _755 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _755 = _748;\n    }\n    if (_755)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
