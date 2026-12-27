{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _451 = _290.uv;\n    VertexData param_6 = _290;\n    vertex(param_6);\n    _451 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _321 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _321;\n    vec4 param_7 = _321;\n    vec4 _324 = fa_retro_snap(param_7);\n    clip = _324;\n    vec2 param_8 = _451;\n    vec4 param_9 = _324;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6572[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9809;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9809 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9809 = uv;\n    }\n    return _9809;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1857 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1864;\n    if (!_1857)\n    {\n        _1864 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1864 = _1857;\n    }\n    bool _1872;\n    if (!_1864)\n    {\n        _1872 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1872 = _1864;\n    }\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    bool _1886;\n    if (!_1879)\n    {\n        _1886 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1886 = _1879;\n    }\n    if (_1886)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1896 = vec4(world_pos, 1.0);\n    float _1902 = dot(fa_mesh_fs_params[16], _1896);\n    if (!(_1902 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1924 = vec2(dot(fa_mesh_fs_params[14], _1896), dot(fa_mesh_fs_params[15], _1896)) / vec2(_1902);\n    int _1928 = int(fa_mesh_fs_params[18].x);\n    int _1932 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1932) + clamp(int(floor(((_1924.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1932 - 1)) * _1928)) + clamp(int(floor(((_1924.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1928 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2008 = fa_cluster_texel(param);\n    return ivec2(int(_2008.x), int(_2008.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8517 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8520 = fwidth(_8517);\n    bool _8523 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8530;\n    if (!_8523)\n    {\n        _8530 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8530 = _8523;\n    }\n    if (_8530)\n    {\n        fa_rt_slope = min(1.5 * _8520, 0.100000001490116119384765625 * _8517);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8545 = fa_cluster_lookup(param);\n    fa_cl_slot = _8545.x;\n    fa_cl_local = _8545.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9793 = fa_linear_to_srgb(param);\n        c = _9793;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9801 = fa_srgb_to_linear(param_1);\n            c = _9801;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _706;\n    if (i.front_facing)\n    {\n        _706 = i.world_normal;\n    }\n    else\n    {\n        _706 = -i.world_normal;\n    }\n    vec3 _730 = normalize(i.world_tangent.xyz - (_706 * dot(_706, i.world_tangent.xyz)));\n    vec3 _757 = normalize(((_730 * m.x) + ((cross(_706, _730) * i.world_tangent.w) * m.y)) + (_706 * m.z));\n    vec3 _760;\n    if (i.front_facing)\n    {\n        _760 = _757;\n    }\n    else\n    {\n        _760 = -_757;\n    }\n    return _760;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9955 = fa_tex_fix(param_2, param_3);\n    vec4 _14792 = base_t;\n    _14792.x = _9955.x;\n    _14792.y = _9955.y;\n    _14792.z = _9955.z;\n    base_t = _14792;\n    vec4 _9969 = (_14792 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14465 = i.world_normal;\n    vec2 _14488 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10004 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10004 * 2.0) - vec3(1.0);\n        bool _10011 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10018;\n        if (_10011)\n        {\n            _10018 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10018 = _10011;\n        }\n        if (_10018)\n        {\n            _14488 = m.xy;\n        }\n        else\n        {\n            vec3 _10027 = m;\n            vec2 _10029 = _10027.xy * fa_mesh_fs_params[6].x;\n            vec3 _14800 = _10027;\n            _14800.x = _10029.x;\n            _14800.y = _10029.y;\n            m = _14800;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _14800;\n            _14465 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10059 = fa_tex_fix(param_12, param_13);\n    vec4 _14803 = mrt;\n    _14803.x = _10059.x;\n    _14803.y = _10059.y;\n    _14803.z = _10059.z;\n    mrt = _14803;\n    vec4 _10089 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10089.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10100 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10132 = fa_tex_fix(param_20, param_21);\n    float _14470 = fa_mesh_fs_params[20].x;\n    float _14471 = fa_mesh_fs_params[20].y;\n    float _14474 = fa_mesh_fs_params[20].z;\n    float _14473 = fa_mesh_fs_params[21].w;\n    float _14476 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14470 *= _10100.y;\n            _14471 *= _10100.z;\n            _14473 *= _10089.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14474 *= mrt.x;\n            _14476 *= mrt.w;\n        }\n    }\n    return Surface(_9969.xyz, _9969.w, _14465, clamp(fa_mesh_fs_params[5].x * _10059.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10059.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10100.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10132), _14470, _14471, fa_mesh_fs_params[21].xyz, _14473, _14474, fa_mesh_fs_params[20].w, _14476, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14488);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2088 = rect.zw - rect.xy;\n    vec2 _2092 = _2088 * atlas;\n    vec2 _2096 = ddx * _2092;\n    vec2 _2100 = ddy * _2092;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2088), clamp(0.5 * log2(max(max(dot(_2096, _2096), dot(_2100, _2100)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2133 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2140;\n    if (!_2133)\n    {\n        _2140 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2140 = _2133;\n    }\n    if (_2140)\n    {\n        return;\n    }\n    vec3 _2146 = dFdx(world_pos);\n    vec3 _2149 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2153 = fa_cluster_texel(param);\n    int _2157 = int(_2153.w);\n    if (_2157 < 1)\n    {\n        return;\n    }\n    int _2167 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2167;\n    vec4 _2171 = fa_light_texel(param_1);\n    vec2 _2174 = _2171.yz;\n    int _2178 = int(_2171.w);\n    int param_2 = _2167 + 1;\n    vec4 _2183 = fa_light_texel(param_2);\n    float _2184 = _2183.x;\n    int _2190 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2194 = int(_2153.z);\n    vec3 _2459;\n    for (int k = 0; k < _2157; k++)\n    {\n        int _2207 = _2194 + k;\n        int param_3 = _2178 + (_2207 >> 2);\n        int _2224 = (_2167 + 2) + (int(fa_light_texel(param_3)[_2207 & 3]) * 7);\n        int param_4 = _2224 + 6;\n        vec4 _2229 = fa_light_texel(param_4);\n        if (((int(_2229.w + 0.5) >> _2190) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2224;\n        vec4 _2244 = fa_light_texel(param_5);\n        int param_6 = _2224 + 1;\n        vec4 _2249 = fa_light_texel(param_6);\n        int param_7 = _2224 + 2;\n        vec4 _2254 = fa_light_texel(param_7);\n        vec3 _2257 = _2244.xyz;\n        float _2262 = dot(_2257, world_pos) + _2244.w;\n        vec3 _2264 = _2249.xyz;\n        float _2269 = dot(_2264, world_pos) + _2249.w;\n        vec3 _2271 = _2254.xyz;\n        float _2276 = dot(_2271, world_pos) + _2254.w;\n        bool _2281 = abs(_2262) > 0.5;\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2269) > 0.5;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        bool _2297;\n        if (!_2289)\n        {\n            _2297 = abs(_2276) > 0.5;\n        }\n        else\n        {\n            _2297 = _2289;\n        }\n        if (_2297)\n        {\n            continue;\n        }\n        float _2312 = clamp(dot(geo_normal, normalize(_2271)) * _2229.z, 0.0, 1.0);\n        if (_2312 <= 0.0)\n        {\n            continue;\n        }\n        float _2332 = (clamp((0.5 - abs(_2276)) * 10.0, 0.0, 1.0) * _2312) * _2229.x;\n        vec2 _2340 = vec2(_2262 + 0.5, 0.5 - _2269);\n        vec2 _2350 = vec2(dot(_2257, _2146), dot(_2264, _2146));\n        vec2 _2360 = vec2(dot(_2257, _2149), dot(_2264, _2149));\n        int param_8 = _2224 + 5;\n        vec4 _2365 = fa_light_texel(param_8);\n        int param_9 = _2224 + 3;\n        vec4 _2370 = fa_light_texel(param_9);\n        int param_10 = _2224 + 4;\n        vec4 _2375 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2365.xyz;\n        bool _2385 = _2370.z > _2370.x;\n        if (_2385)\n        {\n            vec4 param_11 = _2370;\n            vec2 param_12 = _2340;\n            vec2 param_13 = _2174;\n            vec2 param_14 = _2350;\n            vec2 param_15 = _2360;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2184 > 0.5) && (_2184 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2411 = fa_dc_to_linear(param_16);\n                vec4 _14566 = tx;\n                _14566.x = _2411.x;\n                _14566.y = _2411.y;\n                _14566.z = _2411.z;\n                tx = _14566;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2332 * tex_a) * _2365.w, 0.0, 1.0)));\n        if (_2375.z > _2375.x)\n        {\n            vec4 param_17 = _2375;\n            vec2 param_18 = _2340;\n            vec2 param_19 = _2174;\n            vec2 param_20 = _2350;\n            vec2 param_21 = _2360;\n            vec4 _2455 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2184 > 1.5)\n            {\n                vec3 param_22 = _2455.xyz;\n                vec3 _2465 = fa_dc_to_srgb(param_22);\n                _2459 = _2465;\n            }\n            else\n            {\n                _2459 = _2455.xyz;\n            }\n            vec3 _2474 = (_2459 * 2.0) - vec3(1.0);\n            vec2 _2479 = _2474.xy * _2229.y;\n            vec3 _2501 = (normalize(_2257) * _2479.x) + (normalize(_2264) * _2479.y);\n            vec3 _2504 = normalize(normal);\n            normal = normalize(mix(_2504, normalize((_2504 * max(_2474.z, 0.0500000007450580596923828125)) + (_2501 - (_2504 * dot(_2504, _2501)))), vec3(clamp(_2332 * (_2385 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10461 = ix < org.x;\n    bool _10470;\n    if (!_10461)\n    {\n        _10470 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10470 = _10461;\n    }\n    bool _10478;\n    if (!_10470)\n    {\n        _10478 = iz < org.y;\n    }\n    else\n    {\n        _10478 = _10470;\n    }\n    bool _10487;\n    if (!_10478)\n    {\n        _10487 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10487 = _10478;\n    }\n    if (_10487)\n    {\n        return 0.0;\n    }\n    int _10497 = ((ix & 31) * 32) + (iz & 31);\n    int _10502 = base + (_10497 >> 2);\n    vec4 _10513 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10502 & 1023, _10502 >> 10), 0);\n    int _10516 = _10497 & 3;\n    float _10520;\n    if (_10516 == 0)\n    {\n        _10520 = _10513.x;\n    }\n    else\n    {\n        float _10528;\n        if (_10516 == 1)\n        {\n            _10528 = _10513.y;\n        }\n        else\n        {\n            float _10536;\n            if (_10516 == 2)\n            {\n                _10536 = _10513.z;\n            }\n            else\n            {\n                _10536 = _10513.w;\n            }\n            _10528 = _10536;\n        }\n        _10520 = _10528;\n    }\n    return float(y < (_10520 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10566 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10571 = _10566.xz - vec2(0.5);\n    vec2 _10574 = floor(_10571);\n    vec2 _10578 = _10571 - _10574;\n    int _10582 = int(_10574.x);\n    int _10586 = int(_10574.y);\n    int _10590 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10598 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10582;\n    int param_1 = _10586;\n    float _10606 = _10566.y;\n    float param_2 = _10606;\n    int param_3 = _10590;\n    ivec2 param_4 = _10598;\n    int _10614 = _10582 + 1;\n    int param_5 = _10614;\n    int param_6 = _10586;\n    float param_7 = _10606;\n    int param_8 = _10590;\n    ivec2 param_9 = _10598;\n    int _10628 = _10586 + 1;\n    int param_10 = _10582;\n    int param_11 = _10628;\n    float param_12 = _10606;\n    int param_13 = _10590;\n    ivec2 param_14 = _10598;\n    int param_15 = _10614;\n    int param_16 = _10628;\n    float param_17 = _10606;\n    int param_18 = _10590;\n    ivec2 param_19 = _10598;\n    float _10658 = _10578.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10658), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10658), _10578.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10248 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10258 = _10248 + vec3(dot(_10248, _10248.yzx + vec3(33.3300018310546875)));\n    return fract((_10258.x + _10258.y) * _10258.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10272 = floor(p);\n    vec2 _10275 = fract(p);\n    vec2 _10283 = (_10275 * _10275) * (vec2(3.0) - (_10275 * 2.0));\n    vec2 _10288 = mod(_10272, vec2(period));\n    vec2 _10295 = mod(_10272 + vec2(1.0), vec2(period));\n    vec2 param = _10288;\n    vec2 param_1 = vec2(_10295.x, _10288.y);\n    float _10307 = _10283.x;\n    vec2 param_2 = vec2(_10288.x, _10295.y);\n    vec2 param_3 = _10295;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10307), mix(fa_hash21(param_2), fa_hash21(param_3), _10307), _10283.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10350 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10350 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10358 = xz * 3.0;\n    vec2 _10364 = mod(floor(_10358), vec2(3840.0));\n    vec2 param = _10364 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10382 = fract(_10358) - vec2(0.5);\n    vec2 param_1 = _10364 + vec2(3.0);\n    vec2 param_2 = _10364 + vec2(29.0);\n    vec2 _10400 = _10382 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10364 + vec2(17.0);\n    float _10412 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10415 = length(_10400);\n    float _10420 = _10415 - (_10412 * 0.3499999940395355224609375);\n    return (_10400 / vec2(max(_10415, 9.9999997473787516355514526367188e-05))) * ((sin(_10420 * 70.0) * (((1.0 - _10412) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10420)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10382.x), abs(_10382.y))))) * _10350);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10674 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10674;\n    float _10678 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10678;\n    float _10682 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10682;\n    if (((_10674 <= 0.0) && (_10678 <= 0.0)) && (_10682 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10700 = 1.0 - fa_shelter(param);\n    float _10702 = wet;\n    float _10703 = _10702 * _10700;\n    wet = _10703;\n    float _10705 = snow;\n    float _10706 = _10705 * _10700;\n    snow = _10706;\n    float _10708 = pud;\n    float _10709 = _10708 * _10700;\n    pud = _10709;\n    if (((_10703 <= 0.0) && (_10706 <= 0.0)) && (_10709 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10724 = s.normal;\n    float _10728 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10724).y);\n    float _10731 = s.metallic;\n    float _10733 = 1.0 - clamp(_10731, 0.0, 1.0);\n    float _10737 = 1.0 - _10728;\n    float _10738 = wet * _10737;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10738) * _10733));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10738);\n    float _10761 = (0.300000011920928955078125 * _10738) * _10733;\n    if (_10761 > s.clearcoat)\n    {\n        s.clearcoat = _10761;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10774;\n    if (pud > 0.0)\n    {\n        _10774 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10774 = 0.0;\n    }\n    if (_10774 > 0.0)\n    {\n        vec2 _10792 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10792 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10792 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10825 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10774) * _10737;\n        if (_10825 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10825));\n            float _10840 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10840 > 0.0)\n            {\n                vec2 param_5 = _10792;\n                float param_6 = _10840;\n                float param_7 = fa_footprint;\n                vec2 _10852 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10852.x, 0.0, _10852.y) * _10825);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10825));\n            s.metallic *= (1.0 - _10825);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10825);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10825);\n            s.clearcoat = max(s.clearcoat, _10825);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10728 * 0.949999988079071044921875));\n    s.metallic *= _10737;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10728);\n    s.clearcoat *= _10737;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _11554 = float(3 << rootLevel);\n    float span = _11554;\n    vec3 _11560 = floor(rel / vec3(_11554));\n    bool _11563 = any(lessThan(_11560, vec3(0.0)));\n    bool _11571;\n    if (!_11563)\n    {\n        _11571 = any(greaterThanEqual(_11560, dims));\n    }\n    else\n    {\n        _11571 = _11563;\n    }\n    if (_11571)\n    {\n        return 0;\n    }\n    int _11591 = int((_11560.x + (dims.x * (_11560.y + (dims.y * _11560.z)))) + 0.5);\n    int param = base + (_11591 / 4);\n    int code = int(fa_light_texel(param)[_11591 & 3]);\n    vec3 org = _11560 * span;\n    int _11609 = rootLevel + 2;\n    for (int k = 0; (k < _11609) && (code > 0); k++)\n    {\n        float _11622 = span;\n        float _11623 = _11622 * 0.5;\n        span = _11623;\n        vec3 _11625 = org;\n        vec3 _11630 = step(_11625 + vec3(_11623), rel);\n        org = _11625 + (_11630 * _11623);\n        int _11648 = int(((_11630.x + (2.0 * _11630.y)) + (4.0 * _11630.z)) + 0.5);\n        int param_1 = (base + code) + (_11648 / 4);\n        code = int(fa_light_texel(param_1)[_11648 & 3]);\n    }\n    int _11665;\n    if (code < 0)\n    {\n        _11665 = -code;\n    }\n    else\n    {\n        _11665 = 0;\n    }\n    return _11665;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5677 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5680 = _5677.x;\n    float _5682 = _5677.z;\n    vec2 e = vec2(_5680, _5682);\n    if (_5677.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5682)) * ((_5680 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5680)) * ((_5682 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _11680 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _11688 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _11696 = fa_light_texel(param_2);\n    float _11700 = max(_11680.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11708 = (fa_world_pos - _11680.xyz) / vec3(_11700);\n    int _11715 = region + int(_11696.x + 0.5);\n    int param_3 = _11715;\n    vec3 param_4 = _11708;\n    vec3 param_5 = _11688.xyz;\n    int param_6 = int(_11688.w + 0.5);\n    int _11729 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11729 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _11743 = _11708 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11747 = _11715 + _11729;\n    int param_7 = _11747;\n    vec4 _11749 = fa_light_texel(param_7);\n    bool _11753 = _11749.x < 0.0;\n    int _11756;\n    if (_11753)\n    {\n        _11756 = min(int(_11749.y + 0.5), 8);\n    }\n    else\n    {\n        _11756 = 1;\n    }\n    float _11770 = 0.3257350027561187744140625 * n.y;\n    float _11774 = 0.3257350027561187744140625 * n.z;\n    float _11778 = 0.3257350027561187744140625 * n.x;\n    float _11785 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11792 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11801 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11808 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11821 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11831 = 8 + int(_11696.w);\n    int _11843;\n    float _11999;\n    float _12012;\n    float _12026;\n    for (int i = 0; i < _11756; i++)\n    {\n        if (_11753)\n        {\n            int param_8 = (_11747 + 1) + (i / 4);\n            _11843 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11843 = _11729;\n        }\n        vec4 brick = _11749;\n        if (_11753)\n        {\n            int param_9 = _11715 + _11843;\n            brick = fa_light_texel(param_9);\n        }\n        int _11876 = int(brick.x + 0.5);\n        int _11879 = _11876 & 15;\n        float _11883 = float(1 << _11879);\n        bool _11886 = !_11753;\n        bool _11892;\n        if (_11886)\n        {\n            _11892 = (_11876 & 16) != 0;\n        }\n        else\n        {\n            _11892 = _11886;\n        }\n        bool _11896 = (_11876 & 32) != 0;\n        vec3 spot = _11708;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11753)\n        {\n            vec3 _11905 = spot;\n            vec3 _11914 = clamp(_11905, brick.yzw, brick.yzw + vec3(3.0 * _11883));\n            float _11921 = 1.0 - (length(_11905 - _11914) / _11883);\n            within = _11921;\n            spot = _11914;\n            if (!(_11921 > 0.0))\n            {\n                continue;\n            }\n            float _11931 = 1.0 - within;\n            pull = within / max(_11931 * _11931, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11700 * _11883;\n            info.x = float(_11879);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _11958 = (spot - brick.yzw) / vec3(_11883);\n        vec3 _11961 = floor(_11958);\n        vec3 _11962 = clamp(_11961, vec3(0.0), vec3(2.0));\n        vec3 _11967 = clamp(_11958 - _11962, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _11831; k++)\n        {\n            float _11985 = float(k & 1);\n            float _11989 = float((k >> 1) & 1);\n            float _11993 = float((k >> 2) & 1);\n            if (_11985 > 0.5)\n            {\n                _11999 = _11967.x;\n            }\n            else\n            {\n                _11999 = 1.0 - _11967.x;\n            }\n            if (_11989 > 0.5)\n            {\n                _12012 = _11967.y;\n            }\n            else\n            {\n                _12012 = 1.0 - _11967.y;\n            }\n            if (_11993 > 0.5)\n            {\n                _12026 = _11967.z;\n            }\n            else\n            {\n                _12026 = 1.0 - _11967.z;\n            }\n            float w = (_11999 * _12012) * _12026;\n            vec3 _12040 = _11962 + vec3(_11985, _11989, _11993);\n            int _12053 = int(((_12040.x + (4.0 * _12040.y)) + (16.0 * _12040.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11715 + _11843) + 1) + (_12053 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12073 = int(blocks[_12053 & 3]);\n            if (_12073 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12073 < 0))\n            {\n                continue;\n            }\n            vec2 _12100 = vec2(float(_12073 % 102) * 10.0, 1024.0 + (float(_12073 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_11896)\n            {\n                vec2 param_11 = _12100 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12123 = ((_11743 - (brick.yzw + (_12040 * _11883))) * _11700) - moved;\n            float _12126 = length(_12123);\n            if (_12126 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12135 = _12123 / vec3(_12126);\n                float _12142 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12135, n)) * 0.5);\n                w *= (_12142 * _12142);\n                if (!_11892)\n                {\n                    vec3 param_12 = _12135;\n                    vec2 param_13 = (_12100 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12163 = fa_gi_fetch(param_13);\n                    float _12170 = min(_12126 / _11696.y, 1.0);\n                    float _12173 = _12163.x;\n                    if (_12170 > _12173)\n                    {\n                        float _12186 = max(_12163.y - (_12173 * _12173), 0.0);\n                        float _12191 = _12170 - _12173;\n                        float _12200 = _12186 / max(_12186 + (_12191 * _12191), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12200 * _12200) * _12200);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12100 + vec2(0.5, 10.5);\n            vec4 _12220 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12100 + vec2(1.5, 10.5);\n            vec4 _12225 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12100 + vec2(2.5, 10.5);\n            vec4 _12230 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12100 + vec2(3.5, 10.5);\n            vec4 _12235 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12100 + vec2(4.5, 10.5);\n            vec4 _12240 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12100 + vec2(5.5, 10.5);\n            vec4 _12245 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12100 + vec2(6.5, 10.5);\n            here += ((((((((((_12220.xyz * 0.2820948064327239990234375) + (vec3(_12220.w, _12225.xy) * _11770)) + (vec3(_12225.zw, _12230.x) * _11774)) + (_12230.yzw * _11778)) + (_12235.xyz * _11785)) + (vec3(_12235.w, _12240.xy) * _11792)) + (vec3(_12240.zw, _12245.x) * _11801)) + (_12245.yzw * _11808)) + (fa_gi_fetch(param_20).xyz * _11821)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12336 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12336 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12336 / total));\n        weights += _12336;\n        if (_11886 || (_12336 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11961, vec3(1.0)), 2.0);\n        }\n        if (_11753 && (_12336 > strongest))\n        {\n            strongest = _12336;\n            spacing = _11700 * _11883;\n            info.x = float(_11879);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _11696.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12410 = !moving;\n    bool _12417;\n    if (_12410)\n    {\n        _12417 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12417 = _12410;\n    }\n    if (_12417)\n    {\n        return;\n    }\n    vec4 _12422 = slot;\n    float _12424 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12422;\n    spacing = _12424;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12433 = left * layer.w;\n    bool _12436 = !(left > 0.001000000047497451305389404296875);\n    bool _12443;\n    if (!_12436)\n    {\n        _12443 = !(_12433 > 0.0);\n    }\n    else\n    {\n        _12443 = _12436;\n    }\n    if (_12443)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12433);\n    left -= _12433;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12461 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _12466 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12466) && (i < 8); i++)\n    {\n        int param = _12461;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12508 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _12508;\n        if (!(_12508.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12466 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6497 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6505 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6508 = int(_6497);\n    int _6511 = int(_6505);\n    float _6521 = _6505 - float(_6511);\n    int _6576 = (_6508 * 9) + _6511;\n    int _6596 = ((_6508 + 1) * 9) + _6511;\n    return mix(mix(_6572[_6576], _6572[_6576 + 1], _6521), mix(_6572[_6596], _6572[_6596 + 1], _6521), _6497 - float(_6508));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14374 = false;\n    float _14375 = 1.0;\n    float _14376 = 1.0;\n    float _14377 = 1.0;\n    float _14378 = 0.0;\n    float _14379 = 0.0;\n    float _14380 = 0.0;\n    float _14381 = 0.0;\n    float _14383 = 1.0;\n    bool _14384 = false;\n    vec3 _14385 = vec3(0.0);\n    float _14386 = 1.0;\n    float _14387 = 1.0;\n    float _14388 = 1.0;\n    float _14389 = 0.0;\n    float _14390 = 0.0;\n    vec3 _14391 = vec3(1.0, 0.0, 0.0);\n    vec3 _14392 = vec3(0.0, 0.0, 1.0);\n    float _14393 = 1.0;\n    float _14394 = 1.0;\n    bool _14395 = false;\n    float _14396 = 0.0;\n    vec3 _14397 = vec3(1.0, 0.0, 0.0);\n    float _14398 = 0.0;\n    float _14399 = 0.0;\n    vec3 _14400 = vec3(1.0);\n    float _14401 = 0.0;\n    float _6655 = clamp(s.specular, 0.0, 1.0);\n    float _6659 = clamp(s.ior, 1.0, 3.0);\n    bool _6664 = (_6655 != 1.0) || (_6659 != 1.5);\n    bool _6672;\n    if (!_6664)\n    {\n        _6672 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6672 = _6664;\n    }\n    if (_6672)\n    {\n        float _6680 = (_6659 - 1.0) / (_6659 + 1.0);\n        f0 = mix(min(vec3(_6680 * _6680) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6655, s.albedo, vec3(metallic));\n        _14375 = mix(_6655, 1.0, metallic);\n        _14374 = true;\n    }\n    float _6707 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6707 > 0.0)\n    {\n        float _6715 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14378 = _6707;\n        _14379 = _6715;\n        float _6722 = _6715 * _6715;\n        _14380 = _6722;\n        _14381 = _6722 * _6722;\n        float _6734 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14383 = _6734;\n        _14376 = 1.0 - (_6707 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6734, 0.0, 1.0), 5.0))));\n        _14374 = true;\n    }\n    vec3 _6753 = max(s.sheen_color, vec3(0.0));\n    float _6762 = max(_6753.x, max(_6753.y, _6753.z));\n    if (_6762 > 0.0)\n    {\n        float _6770 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14384 = true;\n        _14385 = _6753;\n        _14386 = _6770;\n        _14387 = _6770 * _6770;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6770;\n        float _6787 = fa_sheen_albedo(param, param_1);\n        _14389 = _6787;\n        _14388 = 1.0 - min(_6762 * _6787, 1.0);\n        _14374 = true;\n    }\n    _14377 = _14376 * _14388;\n    float _6806 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6806 != 0.0)\n    {\n        vec3 _6821 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6821;\n        if (dot(_6821, _6821) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6833 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6833.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6833.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6833.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6837 = t;\n        vec3 _6838 = normalize(_6837);\n        t = _6838;\n        vec3 _6863 = normalize((_6838 * cos(s.anisotropy_rotation)) + ((cross(n, _6838) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14391 = _6863;\n        _14392 = cross(n, _6863);\n        float _6873 = roughness * roughness;\n        float _6879 = mix(_6873, 1.0, _6806 * _6806);\n        bool _6881 = _6806 > 0.0;\n        _14393 = _6881 ? _6879 : _6873;\n        _14394 = _6881 ? _6873 : _6879;\n        _14390 = _6806;\n        _14374 = true;\n    }\n    float _6898 = clamp(s.hair, 0.0, 1.0);\n    if (_6898 > 0.0)\n    {\n        vec3 _6913 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6913;\n        if (dot(_6913, _6913) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6924 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6924.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6924.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6924.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6928 = t_1;\n        vec3 _6929 = normalize(_6928);\n        t_1 = _6929;\n        vec3 _6938 = cross(n, _6929) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14397 = normalize((t_1 * s.hair_flow.x) + (_6938 * s.hair_flow.y));\n        }\n        else\n        {\n            _14397 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6938 * sin(s.anisotropy_rotation)));\n        }\n        _14395 = true;\n        _14396 = _6898;\n        _14398 = clamp(s.hair_shift, -1.0, 1.0);\n        _14399 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14400 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14401 = clamp(s.hair_wrap, 0.0, 1.0) * _6898;\n        _14374 = true;\n    }\n    return FaLayers(_14374, _14375, _14376, _14377, _14378, _14379, _14380, _14381, i.world_normal, _14383, _14384, _14385, _14386, _14387, _14388, _14389, _14390, _14391, _14392, _14393, _14394, _14395, _14396, _14397, _14398, _14399, _14400, _14401);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5657 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5657;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6309 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6314 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6309 > 0.0005000000237487256526947021484375)\n    {\n        if (_6314)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6309;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6309;\n        }\n    }\n    bool _6364 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6364)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6395 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6395)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6314 || _6364) || _6395)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10940 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10945 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10950 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10955 = fa_light_texel(param_3);\n    bool _10958 = _10955.z < 0.5;\n    bool _10966;\n    if (!_10958)\n    {\n        _10966 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10966 = _10958;\n    }\n    if (_10966)\n    {\n        return vec3(0.0);\n    }\n    float _10973 = max(_10940.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10976 = _10945.xyz;\n    vec3 _10980 = _10940.xyz;\n    vec3 _10984 = (fa_world_pos - _10980) / vec3(_10973);\n    vec3 _10993 = min(_10984 + vec3(0.5), (_10976 - vec3(0.5)) - _10984);\n    float _11002 = min(_10993.x, min(_10993.y, _10993.z));\n    if (!(_11002 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11017 = _10976 - vec3(1.0);\n    vec3 _11018 = clamp(_10984, vec3(0.0), _11017);\n    vec3 _11026 = min(floor(_11018), max(_10976 - vec3(2.0), vec3(0.0)));\n    vec3 _11030 = _11018 - _11026;\n    vec3 _11041 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10973));\n    int _11046 = int(_10950.y + 0.5);\n    float _11051 = 0.3257350027561187744140625 * n.y;\n    float _11055 = 0.3257350027561187744140625 * n.z;\n    float _11059 = 0.3257350027561187744140625 * n.x;\n    float _11066 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11073 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11082 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11089 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11102 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11109 = 8 + int(_10955.w);\n    float _11136;\n    float _11149;\n    float _11163;\n    for (int k = 0; k < _11109; k++)\n    {\n        float _11122 = float(k & 1);\n        float _11126 = float((k >> 1) & 1);\n        float _11130 = float((k >> 2) & 1);\n        if (_11122 > 0.5)\n        {\n            _11136 = _11030.x;\n        }\n        else\n        {\n            _11136 = 1.0 - _11030.x;\n        }\n        if (_11126 > 0.5)\n        {\n            _11149 = _11030.y;\n        }\n        else\n        {\n            _11149 = 1.0 - _11030.y;\n        }\n        if (_11130 > 0.5)\n        {\n            _11163 = _11030.z;\n        }\n        else\n        {\n            _11163 = 1.0 - _11030.z;\n        }\n        float _11173 = (_11136 * _11149) * _11163;\n        if (!(_11173 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11186 = min(_11026 + vec3(_11122, _11126, _11130), _11017);\n        int _11206 = int(((_10950.x + _11186.x) + (_10945.x * (_11186.y + (_10945.y * _11186.z)))) + 0.5);\n        vec2 _11220 = vec2(float(_11206 % _11046) * 10.0, 1024.0 + (float(_11206 / _11046) * 11.0));\n        vec2 param_4 = _11220 + vec2(9.5, 10.5);\n        vec4 _11228 = fa_gi_fetch(param_4);\n        bool _11231 = _11228.y < 0.5;\n        bool _11240;\n        if (!_11231)\n        {\n            _11240 = _11228.x > _10955.y;\n        }\n        else\n        {\n            _11240 = _11231;\n        }\n        if (_11240)\n        {\n            continue;\n        }\n        vec3 _11252 = _11041 - (_10980 + (_11186 * _10973));\n        float _11255 = length(_11252);\n        vec3 _11261 = _11252 / vec3(max(_11255, 9.9999997473787516355514526367188e-05));\n        float _11271 = max(9.9999997473787516355514526367188e-05, (dot(-_11261, n) + 1.0) * 0.5);\n        float w = _11173 * (_11271 * _11271);\n        vec3 param_5 = _11261;\n        vec2 param_6 = (_11220 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11290 = fa_gi_fetch(param_6);\n        float _11297 = _11255 / max(_10950.z, 9.9999997473787516355514526367188e-05);\n        float _11300 = _11290.x;\n        if (_11297 > _11300)\n        {\n            float _11313 = max(_11290.y - (_11300 * _11300), 0.0);\n            float _11318 = _11297 - _11300;\n            float _11327 = _11313 / max(_11313 + (_11318 * _11318), 9.9999999600419720025001879548654e-13);\n            w *= ((_11327 * _11327) * _11327);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11220 + vec2(0.5, 10.5);\n        vec2 param_8 = _11220 + vec2(1.5, 10.5);\n        vec2 param_9 = _11220 + vec2(2.5, 10.5);\n        vec2 param_10 = _11220 + vec2(3.5, 10.5);\n        vec2 param_11 = _11220 + vec2(4.5, 10.5);\n        vec2 param_12 = _11220 + vec2(5.5, 10.5);\n        vec2 param_13 = _11220 + vec2(6.5, 10.5);\n        vec2 param_14 = _11220 + vec2(7.5, 10.5);\n        vec2 param_15 = _11220 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11051)) + (fa_gi_fetch(param_9).xyz * _11055)) + (fa_gi_fetch(param_10).xyz * _11059)) + (fa_gi_fetch(param_11).xyz * _11066)) + (fa_gi_fetch(param_12).xyz * _11073)) + (fa_gi_fetch(param_13).xyz * _11082)) + (fa_gi_fetch(param_14).xyz * _11089)) + (fa_gi_fetch(param_15).xyz * _11102)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11002 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11451;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11451 = _10955.x;\n    }\n    else\n    {\n        _11451 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10950.w * _11451);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11471 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11479;\n    if (_11471)\n    {\n        _11479 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11479 = _11471;\n    }\n    vec4 _11480;\n    if (_11479)\n    {\n        _11480 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11480 = fa_mesh_fs_params[0];\n    }\n    vec3 _11492 = normalize(_11480.xyz - fa_world_pos);\n    int _11497 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11502 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11502) && (k < 8); k++)\n    {\n        int param = _11497 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11492;\n        vec3 _11527 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11532 = param_3 * left;\n        acc += (_11527 * _11532);\n        left -= _11532;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _12845 = 1.0 - fa_pv_cover;\n    float left = _12845;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_12845 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _12860 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12860;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12901 = vec4(fa_world_pos, 1.0);\n        vec2 _12920 = vec2(dot(fa_mesh_fs_params[26], _12901), dot(fa_mesh_fs_params[27], _12901)) / vec2(max(dot(fa_mesh_fs_params[28], _12901), 9.9999997473787516355514526367188e-05));\n        float _12929;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12929 = (_12920.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12929 = 0.5 - (_12920.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12920.x * 0.5) + 0.5, _12929) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8485;\n    if (fa_lm.z > 0.5)\n    {\n        _8485 = 0.0;\n    }\n    else\n    {\n        _8485 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8498 = _8485 < 1.0;\n    bool _8504;\n    if (_8498)\n    {\n        int param = li;\n        _8504 = fa_light_baked(param);\n    }\n    else\n    {\n        _8504 = _8498;\n    }\n    return _8504 ? _8485 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8759 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8765;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8765 = normalize(_8759);\n    }\n    else\n    {\n        _8765 = normalize(_8759 - world_pos);\n    }\n    vec3 _8780;\n    if (dot(gn, _8765) < 0.0)\n    {\n        _8780 = -gn;\n    }\n    else\n    {\n        _8780 = gn;\n    }\n    return _8780;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1085 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1098 = (c - (ru * hx)) - p;\n        vec3 _1104 = ru * (2.0 * hx);\n        float _1110 = max(dot(_1104, _1104), 9.9999999392252902907785028219223e-09);\n        float _1114 = dot(_1098, _1104);\n        float t = clamp((-_1114) / _1110, 0.0, 1.0);\n        if (_1085)\n        {\n            float _1129 = dot(r, _1104);\n            float _1135 = _1110 - (_1129 * _1129);\n            if (abs(_1135) > (9.9999997473787516355514526367188e-06 * _1110))\n            {\n                t = clamp(((dot(r, _1098) * _1129) - _1114) / _1135, 0.0, 1.0);\n            }\n        }\n        return (p + _1098) + (_1104 * t);\n    }\n    vec3 q = p;\n    float _1167 = dot(r, axis);\n    bool _1175;\n    if (_1085)\n    {\n        _1175 = abs(_1167) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1175 = _1085;\n    }\n    if (_1175)\n    {\n        float _1185 = dot(c - p, axis) / _1167;\n        if (_1185 > 0.0)\n        {\n            q = p + (r * _1185);\n        }\n    }\n    vec3 _1198 = q - c;\n    vec2 xy = vec2(dot(_1198, ru), dot(_1198, uu));\n    if (shape > 0.5)\n    {\n        float _1213 = length(xy);\n        if (_1213 > hx)\n        {\n            xy *= (hx / _1213);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _772 = abs(d);\n    float _774 = _772.x;\n    float _776 = _772.y;\n    bool _777 = _774 >= _776;\n    bool _785;\n    if (_777)\n    {\n        _785 = _774 >= _772.z;\n    }\n    else\n    {\n        _785 = _777;\n    }\n    int _786;\n    if (_785)\n    {\n        _786 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _800;\n        if (_776 >= _772.z)\n        {\n            _800 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _800 = (d.z > 0.0) ? 4 : 5;\n        }\n        _786 = _800;\n    }\n    return _786;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1005 = dot(d, right);\n    float _1009 = dot(d, up);\n    float _1020;\n    if (((_1005 * _1005) + (_1009 * _1009)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1020 = atan(_1009, _1005) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1020 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1020 - floor(_1020)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1251 = fa_light_base(param);\n    bool _1255 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1251;\n    vec4 _1259 = fa_light_texel(param_1);\n    int param_2 = _1251 + 1;\n    vec4 _1264 = fa_light_texel(param_2);\n    float _1267 = _1264.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1278 = _1255 && (_1267 > 2.5);\n    fa_light_is_area = _1278;\n    bool _1280 = _1267 < 0.5;\n    vec3 l;\n    if (_1280)\n    {\n        l = normalize(_1259.xyz);\n        if (_1255)\n        {\n            int param_3 = _1251 + 6;\n            vec4 _1294 = fa_light_texel(param_3);\n            if (_1294.z > 0.5)\n            {\n                int param_4 = _1251 + 4;\n                vec4 _1304 = fa_light_texel(param_4);\n                int param_5 = _1251 + 5;\n                vec4 _1309 = fa_light_texel(param_5);\n                vec2 param_6 = _1294.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1304.xyz) * _1304.w, (-dot(world_pos, _1309.xyz)) * _1309.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1339 = _1259.xyz;\n        vec3 _1341 = _1339 - world_pos;\n        vec3 to_light = _1341;\n        float _1344 = length(_1341);\n        float reach = _1344;\n        bool front = true;\n        if (_1278)\n        {\n            int param_8 = _1251 + 7;\n            reach = max(_1344 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1251 + 4;\n            vec4 _1368 = fa_light_texel(param_9);\n            int param_10 = _1251 + 5;\n            vec4 _1373 = fa_light_texel(param_10);\n            int param_11 = _1251 + 6;\n            vec4 _1378 = fa_light_texel(param_11);\n            float _1379 = _1378.w;\n            int param_12 = _1251 + 2;\n            vec3 _1386 = normalize(fa_light_texel(param_12).xyz);\n            bool _1388 = _1379 > 1.5;\n            bool _1396;\n            if (!_1388)\n            {\n                _1396 = dot(_1386, to_light) < 0.0;\n            }\n            else\n            {\n                _1396 = _1388;\n            }\n            front = _1396;\n            vec3 r = vec3(0.0);\n            bool _1402 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1413;\n            if (_1402)\n            {\n                _1413 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1413 = _1402;\n            }\n            vec4 _1414;\n            if (_1413)\n            {\n                _1414 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1414 = fa_mesh_fs_params[0];\n            }\n            vec3 _1427 = _1414.xyz - world_pos;\n            bool _1431 = dot(n, n) > 0.5;\n            bool _1439;\n            if (_1431)\n            {\n                _1439 = dot(_1427, _1427) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1439 = _1431;\n            }\n            if (_1439)\n            {\n                r = reflect(-normalize(_1427), normalize(n));\n            }\n            vec3 param_13 = _1339;\n            vec3 param_14 = _1386;\n            vec3 param_15 = _1368.xyz;\n            vec3 param_16 = _1373.xyz;\n            float param_17 = _1368.w;\n            float param_18 = _1373.w;\n            float param_19 = _1379;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1475 = length(to_light);\n        dist = _1475;\n        l = to_light / vec3(max(_1475, 9.9999997473787516355514526367188e-05));\n        float _1489 = reach / max(_1259.w, 0.001000000047497451305389404296875);\n        float _1495 = clamp(1.0 - (_1489 * _1489), 0.0, 1.0);\n        float _1497;\n        if (front)\n        {\n            _1497 = _1495 * _1495;\n        }\n        else\n        {\n            _1497 = 0.0;\n        }\n        atten = _1497;\n        bool _1508 = _1267 < 2.5;\n        if ((_1267 > 1.5) && _1508)\n        {\n            int param_22 = _1251 + 2;\n            vec4 _1516 = fa_light_texel(param_22);\n            float _1526 = _1516.w;\n            int param_23 = _1251 + 3;\n            vec4 _1531 = fa_light_texel(param_23);\n            float _1532 = _1531.x;\n            float cos_inner = _1532;\n            if (_1532 > 1.5)\n            {\n                cos_inner = mix(_1526, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1526, cos_inner, dot(-l, normalize(_1516.xyz)));\n        }\n        if (_1255 && (_1267 < 1.5))\n        {\n            int param_24 = _1251 + 6;\n            vec4 _1556 = fa_light_texel(param_24);\n            if (_1556.z > 0.5)\n            {\n                vec3 _1564 = -to_light;\n                int param_25 = _1251 + 4;\n                int param_26 = _1251 + 5;\n                vec3 _1578 = fa_light_texel(param_25).xyz;\n                vec3 _1582 = fa_light_texel(param_26).xyz;\n                vec3 _1591 = vec3(dot(_1564, _1578), dot(_1564, _1582), dot(_1564, cross(_1578, _1582)));\n                vec3 param_27 = _1591;\n                int _1595 = fa_cube_face(param_27);\n                int param_28 = _1595;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1622 = vec2(dot(_1591, cross(param_29, param_30)), dot(_1591, param_30)) / vec2(max(dot(_1591, param_29), 9.9999997473787516355514526367188e-05));\n                int _1626 = _1595 / 3;\n                vec2 param_31 = _1556.xy + (vec2(float(_1595 - (_1626 * 3)), float(_1626)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1622.x), 0.5 - (0.5 * _1622.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1251 + 7;\n            vec4 _1656 = fa_light_texel(param_33);\n            if (_1656.z > 0.5)\n            {\n                int param_34 = _1251 + 2;\n                int param_35 = _1251 + 4;\n                int param_36 = _1251 + 5;\n                vec2 param_37 = _1656.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1255 && _1508)\n            {\n                int param_42 = _1251 + 6;\n                vec4 _1703 = fa_light_texel(param_42);\n                int param_43 = _1251 + 7;\n                vec4 _1708 = fa_light_texel(param_43);\n                bool _1711 = _1703.z > 0.5;\n                bool _1718;\n                if (!_1711)\n                {\n                    _1718 = _1708.z > 0.5;\n                }\n                else\n                {\n                    _1718 = _1711;\n                }\n                if (_1718)\n                {\n                    int param_44 = _1251 + 2;\n                    vec4 _1725 = fa_light_texel(param_44);\n                    vec3 _1729 = normalize(_1725.xyz);\n                    int param_45 = _1251 + 4;\n                    vec4 _1734 = fa_light_texel(param_45);\n                    int param_46 = _1251 + 5;\n                    vec4 _1739 = fa_light_texel(param_46);\n                    if (_1711)\n                    {\n                        vec3 _1747 = -to_light;\n                        float _1754 = _1725.w;\n                        float _1770 = 0.5 / max(dot(_1747, _1729) * (sqrt(max(1.0 - (_1754 * _1754), 0.0)) / max(_1754, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1703.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1747, _1734.xyz) * _1770), 0.5 - (dot(_1747, _1739.xyz) * _1770));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1708.z > 0.5)\n                    {\n                        vec2 param_49 = _1708.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1729;\n                        vec3 param_52 = _1734.xyz;\n                        vec3 param_53 = _1739.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14362 = _1264.xyz * atten;\n    if (_1255)\n    {\n        _14362 *= fa_light_tint;\n    }\n    int _1839;\n    if (_1280)\n    {\n        _1839 = 0;\n    }\n    else\n    {\n        _1839 = ((_1267 > 1.5) && (_1267 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14362, atten, 1.0, dist, _1839);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2583;\n    if (i == 0)\n    {\n        _2583 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2601;\n        if (i == 1)\n        {\n            _2601 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2609;\n            if (i == 2)\n            {\n                _2609 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2609 = fa_shadows[24].w;\n            }\n            _2601 = _2609;\n        }\n        _2583 = _2601;\n    }\n    return _2583;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3052 = fa_vsm_texel(param);\n    int _3055 = entry & 3;\n    float _3058;\n    if (_3055 == 0)\n    {\n        _3058 = _3052.x;\n    }\n    else\n    {\n        float _3066;\n        if (_3055 == 1)\n        {\n            _3066 = _3052.y;\n        }\n        else\n        {\n            float _3074;\n            if (_3055 == 2)\n            {\n                _3074 = _3052.z;\n            }\n            else\n            {\n                _3074 = _3052.w;\n            }\n            _3066 = _3074;\n        }\n        _3058 = _3066;\n    }\n    return _3058;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3101 = 0.125 * exp2(float(level));\n    float _3107 = exp2(float(got - level));\n    float _3130 = _3101 * _3107;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3101)) + vec2(0.5))) / vec2(_3107)) * _3130), _3130, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3149 = 0.125 * exp2(float(level));\n    vec2 _3158 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3149));\n    float _3160 = _3158.x;\n    bool _3161 = _3160 < 0.0;\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3158.y < 0.0;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    bool _3175;\n    if (!_3168)\n    {\n        _3175 = _3160 >= 64.0;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    bool _3182;\n    if (!_3175)\n    {\n        _3182 = _3158.y >= 64.0;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3198 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3158)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3198.y * 64) + _3198.x;\n    float _3210 = fa_vsm_entry(param, param_1);\n    if (_3210 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3222 = (int(_3210 + 0.5) >> 14) & 15;\n    if (_3222 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3222;\n        vec2 param_4 = _3158;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3210);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3158 * _3149), _3149, _3210);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3259 = int(found.w + 0.5);\n    int _3267 = (_3259 & 16383) - 1;\n    int _3273 = int(fa_shadows[44].w + 0.5);\n    float _3277 = found.z * 0.0078125;\n    float _3282;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3282 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3282 = found.z * 0.01171875;\n    }\n    float _3295 = _3282 * b.z;\n    int _3321 = _3267 / _3273;\n    vec2 _3332 = vec2(float(_3267 - (_3321 * _3273)), float(_3321)) * 136.0;\n    uv = ((_3332 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3295)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3332 + vec2(0.5)) / fa_shadows[46].xy, (_3332 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3366 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3371;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3371 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3371 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3295)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3371 * (1.0 + (0.5 * b.w))) / _3366), _3277, _3366, ((_3277 * min(b.w, 3.0)) * 0.5) / _3366);\n    fa_vsm_fresh = float(_3259 >> 18);\n    return (_3259 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2899 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2904 = clamp(dot(n, l), 0.0, 1.0);\n    float _2910 = sqrt(1.0 - (_2904 * _2904));\n    float _2918 = min(_2910 / max(_2904, 0.20000000298023223876953125), 4.0);\n    float _2923;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2923 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2923 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2948 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2923 * _2910)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2948.xy;\n    z = vec4(0.0);\n    float _2956 = _2948.x;\n    bool _2959 = _2956 < rect.x;\n    bool _2968;\n    if (!_2959)\n    {\n        _2968 = _2956 > rect.z;\n    }\n    else\n    {\n        _2968 = _2959;\n    }\n    bool _2977;\n    if (!_2968)\n    {\n        _2977 = _2948.y < rect.y;\n    }\n    else\n    {\n        _2977 = _2968;\n    }\n    bool _2986;\n    if (!_2977)\n    {\n        _2986 = _2948.y > rect.w;\n    }\n    else\n    {\n        _2986 = _2977;\n    }\n    bool _2993;\n    if (!_2986)\n    {\n        _2993 = _2948.z > 1.0;\n    }\n    else\n    {\n        _2993 = _2986;\n    }\n    if (_2993)\n    {\n        return false;\n    }\n    float _3002;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3002 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3002 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2948.z - ((_3002 * (1.0 + (0.5 * _2918))) / _2899), fa_shadows[ci * 1 + 20].x, _2899, ((fa_shadows[ci * 1 + 20].x * min(_2918, 3.0)) * 0.5) / _2899);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2642 = fa_shadow_depth(param, param_1);\n    float _2646;\n    if (conv.x < 0.5)\n    {\n        _2646 = _2642;\n    }\n    else\n    {\n        _2646 = (conv.y * conv.z) / (conv.z - (_2642 * (conv.z - conv.y)));\n    }\n    return _2646;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2544;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2544 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2544, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2692 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2698 = vec2(cos(_2692), sin(_2692));\n    vec2 dir = _2698;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2707;\n        if (k < 0.0)\n        {\n            _2707 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2707 = k;\n        }\n        float _2730 = clamp((_2707 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2748 = sqrt((float(i) + 0.5) * 0.0625) * _2730;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2748));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2762 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2762 < (zr - (_2748 * plane)))\n            {\n                sum += _2762;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2790 = sum / cnt;\n        float _2800;\n        if (k < 0.0)\n        {\n            _2800 = (-k) / max(_2790, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2800 = k;\n        }\n        fa_shadow_want = ((max(zr - _2790, 0.0) * unit) * _2800) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2698;\n    }\n    float lit = 0.0;\n    int _2834 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2834; i_1++)\n    {\n        float _2853 = sqrt((float(i_1) + 0.5) / float(_2834)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2853));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2853 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2834);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4355 = int(fa_shadows[25].x + 0.5);\n    if (_4355 < 1)\n    {\n        return 1.0;\n    }\n    bool _4364 = fa_shadows[29].y > 0.5;\n    float _4374 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4377;\n    if (_4364)\n    {\n        _4377 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4355 - 1;\n        _4377 = fa_shadow_split_at(param);\n    }\n    if (_4374 > _4377)\n    {\n        return 1.0;\n    }\n    int _4399 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4364)\n    {\n        int _4416 = int(fa_shadows[45].w + 0.5);\n        float _4431 = log2(max(((fa_shadows[45].x * _4374) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4436 = clamp(int(floor(_4431)), 0, _4416);\n        own = _4436;\n        if (((fa_shadows[25].y > 0.0) && (_4431 > 0.0)) && (_4436 < _4416))\n        {\n            t = clamp((fract(_4431) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4461 = (_4399 == 2) && (own < _4416);\n        wide = _4461;\n        int _4463;\n        if (_4461)\n        {\n            _4463 = min((own + 2), _4416);\n        }\n        else\n        {\n            _4463 = own;\n        }\n        m = _4463;\n        end = _4416 + 1;\n        tries = _4416 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4479 = _4355 > 1;\n        bool _4486;\n        if (_4479)\n        {\n            _4486 = _4374 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4486 = _4479;\n        }\n        if (_4486)\n        {\n            m = 1;\n        }\n        bool _4490 = _4355 > 2;\n        bool _4497;\n        if (_4490)\n        {\n            _4497 = _4374 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4497 = _4490;\n        }\n        if (_4497)\n        {\n            m = 2;\n        }\n        bool _4501 = _4355 > 3;\n        bool _4508;\n        if (_4501)\n        {\n            _4508 = _4374 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4508 = _4501;\n        }\n        if (_4508)\n        {\n            m = 3;\n        }\n        int _4512 = min(_4355, 4);\n        end = _4512;\n        tries = _4512;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4364)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4548 = clamp(dot(n, l), 0.0, 1.0);\n        float _4554 = sqrt(1.0 - (_4548 * _4548));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4554, min(_4554 / max(_4548, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4647;\n    int _4718;\n    float _4746;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4364)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4601 = fa_vsm_page_at(param_1, param_2);\n            float _4603 = _4601.w;\n            bool _4604 = _4603 >= 0.0;\n            has = _4604;\n            none = (_4603 > (-1.5)) && (!_4604);\n            if (_4604)\n            {\n                vec4 param_3 = _4601;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4624 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4624;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4640 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4640;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4647 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4647 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4399;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4647;\n            float _4689 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4689;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4718 = end;\n            }\n            else\n            {\n                _4718 = m + 1;\n            }\n            m = _4718;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4364)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4746 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4746 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4765 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4746, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4374 - (fa_shadow_split_at(param_29) - _4765)) / _4765, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4364)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4364)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4814 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4374 - (fa_shadows[24].x - _4814)) / _4814, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4835;\n        if ((found + 1) < _4355)\n        {\n            _4835 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4835 = 1.0;\n        }\n        s = mix(s, _4835, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5007 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        float _5027 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5035 = vec4(fa_world_pos, 1.0);\n        float _5041 = dot(fa_mesh_fs_params[28], _5035);\n        if (_5041 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5060 = vec2(dot(fa_mesh_fs_params[26], _5035), dot(fa_mesh_fs_params[27], _5035)) / vec2(_5041);\n            float _5065 = (_5060.x * 0.5) + 0.5;\n            float _5069;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5069 = (_5060.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5069 = 0.5 - (_5060.y * 0.5);\n            }\n            bool _5085 = _5065 >= 0.0;\n            bool _5091;\n            if (_5085)\n            {\n                _5091 = _5065 < 1.0;\n            }\n            else\n            {\n                _5091 = _5085;\n            }\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5069 >= 0.0;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5069 < 1.0;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            if (_5103)\n            {\n                vec4 _5128 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5065, _5069) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5131 = _5128.w > 0.5;\n                bool _5147;\n                if (_5131)\n                {\n                    _5147 = abs(_5027 - _5128.x) <= (((0.00200000009499490261077880859375 * _5027) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5147 = _5131;\n                }\n                if (_5147)\n                {\n                    rt_hit = true;\n                    rt_vis = _5128.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5154 = !rt_hit;\n    bool _5161;\n    if (!_5154)\n    {\n        _5161 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5161 = _5154;\n    }\n    if (_5161)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5170 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5170;\n    }\n    if (rt_hit)\n    {\n        float _5177;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5177 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5177 = rt_vis;\n        }\n        return _5177;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5200 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5203 = _5200.w > 0.5;\n    bool _5213;\n    if (_5203)\n    {\n        _5213 = abs(d - _5200.x) <= tol;\n    }\n    else\n    {\n        _5213 = _5203;\n    }\n    if (_5213)\n    {\n        best = min(best, mod(floor(_5200.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3430 = int(face.y + 0.5);\n    int _3441 = 32 >> _3430;\n    int _3444 = 32 >> ((want < _3430) ? _3430 : want);\n    int n = _3444;\n    vec2 _3456 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3468 = ivec2(clamp(floor(_3456 * float(_3444)), vec2(0.0), vec2(float(_3444 - 1))));\n    ivec2 page = _3468;\n    int _3486 = (((((_3441 * _3441) - (_3444 * _3444)) * 4) / 3) + (_3468.y * _3444)) + _3468.x;\n    int param = int(face.x + 0.5) + (_3486 >> 2);\n    vec4 _3496 = fa_light_texel(param);\n    int _3499 = _3486 & 3;\n    float _3503;\n    if (_3499 == 0)\n    {\n        _3503 = _3496.x;\n    }\n    else\n    {\n        float _3511;\n        if (_3499 == 1)\n        {\n            _3511 = _3496.y;\n        }\n        else\n        {\n            float _3519;\n            if (_3499 == 2)\n            {\n                _3519 = _3496.z;\n            }\n            else\n            {\n                _3519 = _3496.w;\n            }\n            _3511 = _3519;\n        }\n        _3503 = _3511;\n    }\n    if (_3503 < 0.5)\n    {\n        return -1;\n    }\n    int _3538 = int(_3503 + 0.5);\n    int _3542 = (_3538 >> 14) & 15;\n    int _3544 = 32 >> _3542;\n    n = _3544;\n    float _3547 = float(_3544);\n    page = ivec2(clamp(floor(_3456 * _3547), vec2(0.0), vec2(float(_3544 - 1))));\n    int _3559 = (_3538 & 16383) - 1;\n    int _3564 = int(fa_shadows[44].w + 0.5);\n    float _3575 = ((2.0 * face.z) * q.z) / (_3547 * 128.0);\n    float _3580;\n    if (biases.y > 0.0)\n    {\n        _3580 = biases.y;\n    }\n    else\n    {\n        _3580 = 1.5 * _3575;\n    }\n    vec3 _3594 = q + (dq * _3580);\n    float _3602 = _3594.z;\n    int _3622 = _3559 / _3564;\n    vec2 _3632 = vec2(float(_3559 - (_3622 * _3564)), float(_3622)) * 136.0;\n    uv = ((_3632 + vec2(4.0)) + clamp(((((_3594.xy / vec2((2.0 * face.z) * max(_3602, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3632 + vec2(0.5)) / fa_shadows[46].xy, (_3632 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3662;\n    if (biases.x > 0.0)\n    {\n        _3662 = biases.x;\n    }\n    else\n    {\n        _3662 = 1.5 * _3575;\n    }\n    z = vec4(_3602 - (_3662 * (1.0 + (0.5 * biases.z))), _3575, (_3575 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3538 >> 18);\n    return _3542;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3696 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3703;\n    if (!_3696)\n    {\n        _3703 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3703 = _3696;\n    }\n    if (_3703)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3716 = fa_light_texel(param);\n    float _3717 = _3716.x;\n    if (_3717 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3726 = int(_3717 + 0.5);\n    int param_1 = _3726;\n    vec4 _3730 = fa_light_texel(param_1);\n    int param_2 = _3726 + 1;\n    vec4 _3735 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3738 = _3730.y;\n    if (_3738 > 0.0)\n    {\n        float _3755 = 1.0 - smoothstep(0.75 * _3738, _3738, length(world - fa_shadows[27].xyz));\n        fade = _3755;\n        if (_3755 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3763 = _3730.x;\n    bool _3764 = _3763 > 2.5;\n    int face = 0;\n    bool _3768 = _3763 > 3.5;\n    bool _3780;\n    if (!_3768)\n    {\n        bool _3773 = !_3764;\n        bool _3779;\n        if (_3773)\n        {\n            _3779 = _3763 > 1.5;\n        }\n        else\n        {\n            _3779 = _3773;\n        }\n        _3780 = _3779;\n    }\n    else\n    {\n        _3780 = _3768;\n    }\n    if (_3780)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3794 = clamp(dot(n, l), 0.0, 1.0);\n    float _3800 = sqrt(1.0 - (_3794 * _3794));\n    int _3805 = int(_3730.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3764)\n    {\n        int param_4 = _3726 + 2;\n        vec4 _3824 = fa_light_texel(param_4);\n        int param_5 = (_3726 + 3) + face;\n        vec4 _3831 = fa_light_texel(param_5);\n        if (_3831.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3842 = world - lpos;\n        vec3 axis;\n        if (_3768)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3842;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3800;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3726 + 4;\n            vec3 _3872 = fa_light_texel(param_12).xyz;\n            int param_13 = _3726 + 5;\n            vec3 _3878 = fa_light_texel(param_13).xyz;\n            int param_14 = _3726 + 6;\n            vec3 _3884 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3842, _3872), dot(_3842, _3878), dot(_3842, _3884));\n            vec3 _3904 = vec3(dot(n, _3872), dot(n, _3878), dot(n, _3884));\n            axis = _3904;\n            dq = _3904 * _3800;\n        }\n        planes = _3824.xy;\n        bool _3914 = q.z < _3824.x;\n        bool _3923;\n        if (!_3914)\n        {\n            _3923 = q.z > planes.y;\n        }\n        else\n        {\n            _3923 = _3914;\n        }\n        bool _3936;\n        if (!_3923)\n        {\n            _3936 = abs(q.x) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3936 = _3923;\n        }\n        bool _3949;\n        if (!_3936)\n        {\n            _3949 = abs(q.y) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3949 = _3936;\n        }\n        if (_3949)\n        {\n            return 1.0;\n        }\n        float _3956 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3735.xy, min(sqrt(1.0 - (_3956 * _3956)) / max(abs(dot(n, _3842)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3831.xy, _3824.w, 0.0);\n        int _4029 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3824.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3735.z)), int(_3831.z + 0.5), 5);\n        own = _4029;\n        bool _4034 = (_3805 == 2) && (_4029 < 5);\n        wide = _4034;\n        tries = _4034 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4043 = (_3726 + 2) + (face * 6);\n        int param_15 = _4043;\n        int param_16 = _4043 + 1;\n        int param_17 = _4043 + 3;\n        vec4 _4057 = fa_light_texel(param_17);\n        int param_18 = _4043 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4043 + 5;\n        vec4 _4066 = fa_light_texel(param_19);\n        float _4078 = _4066.x * max(dot(_4057, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4095 = clamp(dot(n, _4057.xyz), -1.0, 1.0);\n        float _4114 = min(sqrt(1.0 - (_4095 * _4095)) / max(abs(dot(n, world - lpos)) / max(dot(_4057, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4117 = _3735.y;\n        float _4119;\n        if (_4117 > 0.0)\n        {\n            _4119 = _4117;\n        }\n        else\n        {\n            _4119 = 1.5 * _4078;\n        }\n        vec4 _4139 = vec4(world + (n * (_4119 * _3800)), 1.0);\n        float _4143 = dot(_4057, _4139);\n        if (_4143 < _4066.y)\n        {\n            return 1.0;\n        }\n        vec2 _4160 = vec2(dot(fa_light_texel(param_15), _4139), dot(fa_light_texel(param_16), _4139)) / vec2(_4143);\n        uv = _4160;\n        bool _4165 = _4160.x < rect.x;\n        bool _4174;\n        if (!_4165)\n        {\n            _4174 = uv.x > rect.z;\n        }\n        else\n        {\n            _4174 = _4165;\n        }\n        bool _4183;\n        if (!_4174)\n        {\n            _4183 = uv.y < rect.y;\n        }\n        else\n        {\n            _4183 = _4174;\n        }\n        bool _4192;\n        if (!_4183)\n        {\n            _4192 = uv.y > rect.w;\n        }\n        else\n        {\n            _4192 = _4183;\n        }\n        if (_4192)\n        {\n            return 1.0;\n        }\n        float _4198 = _3735.x;\n        float _4200;\n        if (_4198 > 0.0)\n        {\n            _4200 = _4198;\n        }\n        else\n        {\n            _4200 = 1.5 * _4078;\n        }\n        z = vec4(_4143 - (_4200 * (1.0 + (0.5 * _4114))), _4078, (_4078 * min(_4114, 3.0)) * 0.5, 0.0);\n        planes = _4066.yz;\n    }\n    float s = -1.0;\n    int _4240;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4272;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3764)\n        {\n            if (wide)\n            {\n                _4240 = min((own + 2), 5);\n            }\n            else\n            {\n                _4240 = own;\n            }\n            int param_20 = _4240;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4261 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4261;\n            if (_4261 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4272 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4272 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3805;\n        float param_37 = _3730.w;\n        float param_38 = _4272;\n        float _4315 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4315 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4315;\n        if (_3764)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4335;\n    if (s < 0.0)\n    {\n        _4335 = 1.0;\n    }\n    else\n    {\n        _4335 = mix(1.0, s, fade);\n    }\n    return _4335;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5233 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5239;\n    if (_5233)\n    {\n        _5239 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5239 = _5233;\n    }\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    if (_5245)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5257 = fa_light_texel(param);\n        float _5258 = _5257.z;\n        if (_5258 > 0.5)\n        {\n            traced = true;\n            float _5271 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5277 = ((0.00200000009499490261077880859375 * _5271) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5283 = vec4(world, 1.0);\n            float _5288 = dot(fa_mesh_fs_params[28], _5283);\n            if (_5288 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5305 = vec2(dot(fa_mesh_fs_params[26], _5283), dot(fa_mesh_fs_params[27], _5283)) / vec2(_5288);\n                float _5310 = (_5305.x * 0.5) + 0.5;\n                float _5314;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5314 = (_5305.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5314 = 0.5 - (_5305.y * 0.5);\n                }\n                bool _5330 = _5310 >= 0.0;\n                bool _5336;\n                if (_5330)\n                {\n                    _5336 = _5310 < 1.0;\n                }\n                else\n                {\n                    _5336 = _5330;\n                }\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5314 >= 0.0;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5314 < 1.0;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                if (_5348)\n                {\n                    ivec2 _5355 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5366 = clamp(ivec2(vec2(_5310, _5314) * fa_mesh_fs_params[24].zw), ivec2(0), _5355 - ivec2(1));\n                    float _5370;\n                    if (_5258 < 1.5)\n                    {\n                        _5370 = 1.0;\n                    }\n                    else\n                    {\n                        _5370 = (_5258 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5385 = texelFetch(fa_screen_tex_fa_shadow_smp, _5366, 0);\n                    bool _5388 = _5385.w > 0.5;\n                    bool _5398;\n                    if (_5388)\n                    {\n                        _5398 = abs(_5271 - _5385.x) <= _5277;\n                    }\n                    else\n                    {\n                        _5398 = _5388;\n                    }\n                    if (_5398)\n                    {\n                        best = mod(floor(_5385.z / _5370), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5366 + ivec2(-1);\n                        ivec2 param_2 = _5355;\n                        float param_3 = _5271;\n                        float param_4 = _5277;\n                        float param_5 = _5370;\n                        float param_6 = best;\n                        float _5423 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5423;\n                        ivec2 param_7 = _5366 + ivec2(0, -1);\n                        ivec2 param_8 = _5355;\n                        float param_9 = _5271;\n                        float param_10 = _5277;\n                        float param_11 = _5370;\n                        float param_12 = _5423;\n                        float _5438 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5438;\n                        ivec2 param_13 = _5366 + ivec2(1, -1);\n                        ivec2 param_14 = _5355;\n                        float param_15 = _5271;\n                        float param_16 = _5277;\n                        float param_17 = _5370;\n                        float param_18 = _5438;\n                        float _5453 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5453;\n                        ivec2 param_19 = _5366 + ivec2(-1, 0);\n                        ivec2 param_20 = _5355;\n                        float param_21 = _5271;\n                        float param_22 = _5277;\n                        float param_23 = _5370;\n                        float param_24 = _5453;\n                        float _5468 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5468;\n                        ivec2 param_25 = _5366 + ivec2(1, 0);\n                        ivec2 param_26 = _5355;\n                        float param_27 = _5271;\n                        float param_28 = _5277;\n                        float param_29 = _5370;\n                        float param_30 = _5468;\n                        float _5483 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5483;\n                        ivec2 param_31 = _5366 + ivec2(-1, 1);\n                        ivec2 param_32 = _5355;\n                        float param_33 = _5271;\n                        float param_34 = _5277;\n                        float param_35 = _5370;\n                        float param_36 = _5483;\n                        float _5498 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5498;\n                        ivec2 param_37 = _5366 + ivec2(0, 1);\n                        ivec2 param_38 = _5355;\n                        float param_39 = _5271;\n                        float param_40 = _5277;\n                        float param_41 = _5370;\n                        float param_42 = _5498;\n                        float _5513 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5513;\n                        ivec2 param_43 = _5366 + ivec2(1);\n                        ivec2 param_44 = _5355;\n                        float param_45 = _5271;\n                        float param_46 = _5277;\n                        float param_47 = _5370;\n                        float param_48 = _5513;\n                        float _5528 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5528;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5531 = !traced;\n    bool _5538;\n    if (!_5531)\n    {\n        _5538 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5538 = _5531;\n    }\n    if (_5538)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5551 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5551;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7683 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7690;\n    if (!_7683)\n    {\n        _7690 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7690 = _7683;\n    }\n    if (_7690)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7703 = fa_light_texel(param);\n    float _7704 = _7703.y;\n    float len = _7704;\n    if (_7704 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7714 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7722;\n    if (_7714)\n    {\n        _7722 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7722 = _7714;\n    }\n    vec4 _7723;\n    if (_7722)\n    {\n        _7723 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7723 = fa_mesh_fs_params[0];\n    }\n    float _7734 = length(world - _7723.xyz);\n    float _7743 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7734);\n    if (_7743 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7749 = len;\n    float _7752 = min(_7749, 0.89999997615814208984375 * dist);\n    len = _7752;\n    float _7757 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7734);\n    float _7762 = _7757 + (0.5 * _7752);\n    vec3 _7768 = world + (gn * _7757);\n    float _7770 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7831;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7785 = (float(k) + _7770) * 0.083333335816860198974609375;\n        vec3 _7793 = _7768 + (l * (_7785 * len));\n        vec4 _7799 = vec4(_7793, 1.0);\n        float _7804 = dot(fa_mesh_fs_params[28], _7799);\n        if (_7804 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7822 = vec2(dot(fa_mesh_fs_params[26], _7799), dot(fa_mesh_fs_params[27], _7799)) / vec2(_7804);\n        float _7826 = _7822.x * 0.5;\n        float _7827 = _7826 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7831 = (_7822.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7831 = 0.5 - (_7822.y * 0.5);\n        }\n        bool _7847 = _7827 < 0.0;\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7827 >= 1.0;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        bool _7861;\n        if (!_7854)\n        {\n            _7861 = _7831 < 0.0;\n        }\n        else\n        {\n            _7861 = _7854;\n        }\n        bool _7868;\n        if (!_7861)\n        {\n            _7868 = _7831 >= 1.0;\n        }\n        else\n        {\n            _7868 = _7861;\n        }\n        if (_7868)\n        {\n            break;\n        }\n        vec4 _7892 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7827, _7831) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7892.w < 0.5)\n        {\n            continue;\n        }\n        float _7910 = (dot(fa_mesh_fs_params[29].xyz, _7793) + fa_mesh_fs_params[29].w) - _7892.x;\n        if ((_7910 > _7757) && (_7910 < _7762))\n        {\n            occ = max(occ, (1.0 - (_7785 * _7785)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7827, 0.5 - _7826), min(_7831, 1.0 - _7831))));\n        }\n    }\n    return 1.0 - (occ * _7743);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8571 = fa_baked_keep(param);\n    if (_8571 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8597 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14445 = _8597.color;\n    float _14446 = _8597.attenuation;\n    float _14447 = _8597.shadow;\n    bool _8601 = shadow_always || fa_light_is_area;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    bool _8617;\n    if (!_8608)\n    {\n        _8617 = dot(seen, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8617 = _8608;\n    }\n    bool _8626;\n    if (!_8617)\n    {\n        _8626 = dot(coat, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8626 = _8617;\n    }\n    bool _8633;\n    if (_8626)\n    {\n        _8633 = _8597.type == 0;\n    }\n    else\n    {\n        _8633 = _8626;\n    }\n    if (_8633 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8597.direction;\n        float _8644 = fa_shadow_factor(param_5, param_6);\n        _14447 = _8644;\n        _14445 *= _8644;\n    }\n    else\n    {\n        bool _8659;\n        if (_8626)\n        {\n            _8659 = _8597.type != 0;\n        }\n        else\n        {\n            _8659 = _8626;\n        }\n        bool _8665;\n        if (_8659)\n        {\n            _8665 = _14446 > 0.0;\n        }\n        else\n        {\n            _8665 = _8659;\n        }\n        if (_8665)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8597.direction;\n            float _8684 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14447 = _8684;\n            _14445 *= _8684;\n        }\n    }\n    bool _8698;\n    if (_8626)\n    {\n        _8698 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8698 = _8626;\n    }\n    bool _8704;\n    if (_8698)\n    {\n        _8704 = _14446 > 0.0;\n    }\n    else\n    {\n        _8704 = _8698;\n    }\n    if (_8704)\n    {\n        float _8711;\n        if (_8597.type == 0)\n        {\n            _8711 = 1000000000.0;\n        }\n        else\n        {\n            _8711 = _8597._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8597.direction;\n        float param_18 = _8711;\n        float _8729 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14447 *= _8729;\n        _14445 *= _8729;\n    }\n    float _8742 = _14446;\n    float _8743 = _8742 * _8571;\n    _14446 = _8743;\n    vec3 _8747 = _14445;\n    vec3 _8748 = _8747 * _8571;\n    _14445 = _8748;\n    return LightSample(_8597.direction, _8748, _8743, _14447, _8597._distance, _8597.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8819 = v - (n * dot(v, n));\n    vec3 t = _8819;\n    float _8823 = dot(_8819, _8819);\n    float l2 = _8823;\n    if (_8823 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8833;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8833 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8833 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8833;\n        l2 = dot(_8833, _8833);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9220;\n    if ((j == 0) || (j == 7))\n    {\n        _9220 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9230;\n        if ((j == 3) || (j == 4))\n        {\n            _9230 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9230 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9220 = _9230;\n    }\n    float _9251;\n    if ((j == 1) || (j == 2))\n    {\n        _9251 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9260;\n        if ((j == 5) || (j == 6))\n        {\n            _9260 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9260 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9251 = _9260;\n    }\n    return (pc + (ex * _9220)) + (ey * _9251);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8868 = dot(a, a);\n    float _8872 = dot(b, b);\n    if ((_8868 < 1.0000000195414813782625560981111e-24) || (_8872 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8886 = a * inversesqrt(_8868);\n    vec3 _8891 = b * inversesqrt(_8872);\n    float _8895 = dot(_8886, _8891);\n    float _8898 = abs(_8895);\n    float g = (((((((((((0.0416471660137176513671875 * _8898) - 0.1924748718738555908203125) * _8898) + 0.4179156124591827392578125) * _8898) - 0.616057217121124267578125) * _8898) + 0.777722418308258056640625) * _8898) - 0.999542415142059326171875) * _8898) + 1.570791721343994140625;\n    if (_8895 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8895 * _8895), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8886, _8891) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8955 = a.z > 0.0;\n    bool _8959 = b.z > 0.0;\n    if (_8955 && _8959)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8955 != _8959)\n        {\n            vec3 _8994 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8994.z = 0.0;\n            if (_8955)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8994;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8994;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8994;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8994;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9043 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9069 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9095 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9121 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9043;\n    vec3 param_1 = _9069;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9069;\n    vec3 param_7 = _9095;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9095;\n    vec3 param_13 = _9121;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9121;\n    vec3 param_19 = _9043;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9289 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9307;\n    for (int k = 0; k < (2 * _9289); k++)\n    {\n        bool _9304 = k >= _9289;\n        if (_9304)\n        {\n            _9307 = k - _9289;\n        }\n        else\n        {\n            _9307 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9289 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9353 = 2 * _9307;\n            int param_4 = _9353 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9353 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9353 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9390 = bvec4(_9304);\n        vec4 param_16 = vec4(_9390.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9390.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9390.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9390.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9401 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9304)\n        {\n            vec2 _14769 = sum;\n            _14769.y = _14769.y + _9401;\n            sum = _14769;\n        }\n        else\n        {\n            vec2 _14772 = sum;\n            _14772.x = _14772.x + _9401;\n            sum = _14772;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9425 = fa_light_base(param);\n    int param_1 = _9425;\n    int param_2 = _9425 + 1;\n    int param_3 = _9425 + 2;\n    int param_4 = _9425 + 4;\n    vec4 _9447 = fa_light_texel(param_4);\n    int param_5 = _9425 + 5;\n    vec4 _9452 = fa_light_texel(param_5);\n    int param_6 = _9425 + 6;\n    vec4 _9457 = fa_light_texel(param_6);\n    float _9458 = _9457.w;\n    vec3 _9463 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9465 = _9458 < 1.5;\n    bool _9472;\n    if (_9465)\n    {\n        _9472 = dot(normalize(fa_light_texel(param_3).xyz), _9463) >= 0.0;\n    }\n    else\n    {\n        _9472 = _9465;\n    }\n    if (_9472)\n    {\n        return vec3(0.0);\n    }\n    bool _9481 = (_9458 > 0.5) && _9465;\n    float _9485 = _9481 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9488 = _9447.xyz;\n    float _9490 = _9447.w;\n    vec3 _9496 = _9452.xyz;\n    float _9498 = _9452.w;\n    vec3 up = _9496 * (_9498 * _9485);\n    float _9504;\n    if (_9481)\n    {\n        _9504 = (3.1415927410125732421875 * _9490) * _9490;\n    }\n    else\n    {\n        _9504 = (4.0 * _9490) * _9498;\n    }\n    if (_9458 > 1.5)\n    {\n        vec3 _9530 = cross(_9488, -_9463);\n        vec3 perp = _9530;\n        float _9534 = dot(_9530, _9530);\n        vec3 _9537;\n        if (_9534 > 1.0000000133514319600180897396058e-10)\n        {\n            _9537 = perp * inversesqrt(_9534);\n        }\n        else\n        {\n            _9537 = _9496;\n        }\n        perp = _9537;\n        up = _9537 * _9498;\n    }\n    float _9558 = max(_9504, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9568 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9568;\n    vec3 param_10 = n;\n    vec3 param_11 = _9463;\n    vec3 param_12 = _9568;\n    vec3 param_13 = n;\n    vec3 param_14 = _9488 * (_9490 * _9485);\n    vec3 param_15 = _9568;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9599 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9599;\n    vec2 param_21 = _9599 + vec2(64.0, 0.0);\n    vec4 _9609 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9458;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9621 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9621.x) + (((f0 * _9609.x) + ((vec3(f90) - f0) * _9609.y)) * _9621.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9463, _9463)) + _9558) / _9558) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7294 = 1.0 / alpha;\n    return ((2.0 + _7294) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7294)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7329 = max(dot(L.nc, l), 0.0);\n    float _7335 = max(dot(L.nc, h), 0.0);\n    float _7344 = ((_7335 * _7335) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7344) * _7344)) * (0.5 / max(mix((2.0 * _7329) * L.coat_ndv, _7329 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7329)) * _7329;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9658;\n    if (L.sheen_on)\n    {\n        _9658 = L.sheen_scale;\n    }\n    else\n    {\n        _9658 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9658);\n    vec3 _9671 = normalize(l + v);\n    int param = li;\n    vec3 _9682 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9691 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9671), 0.0);\n        float param_3 = _9691;\n        float param_4 = ndv;\n        result += ((L.sheen * _9682) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9691)) * _9691) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9671;\n        float param_8 = max(dot(v, _9671), 0.0);\n        result += (_9682 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7197 = tdh / at;\n    float _7201 = bdh / ab;\n    float _7213 = ((_7197 * _7197) + (_7201 * _7201)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7213) * _7213);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7397 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7401 = max(_7397 * 0.25, 1.0);\n    float _7423 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7427 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7423) * pow(sqrt(max(1.0 - (_7423 * _7423), 0.0)), _7397)) * (_7397 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7427) * pow(sqrt(max(1.0 - (_7427 * _7427), 0.0)), _7401)) * (_7401 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7474 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7487 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7553 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7553) * _7553);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7487;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7474));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6461 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6464 = _6461.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6464 * _6464, exp2((-9.27999973297119140625) * ndv)) * _6464) + _6461.y)) + _6461.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5896 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5903 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5910 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5916 = dot(bx.xyz, d);\n    float _5920 = dot(by.xyz, d);\n    float _5924 = dot(bz.xyz, d);\n    float _5930;\n    if (_5916 > 9.9999999747524270787835121154785e-07)\n    {\n        _5930 = (1.0 - _5896) / _5916;\n    }\n    else\n    {\n        float _5944;\n        if (_5916 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5944 = ((-1.0) - _5896) / _5916;\n        }\n        else\n        {\n            _5944 = 1000000015047466219876688855040.0;\n        }\n        _5930 = _5944;\n    }\n    float tx = _5930;\n    float _5961;\n    if (_5920 > 9.9999999747524270787835121154785e-07)\n    {\n        _5961 = (1.0 - _5903) / _5920;\n    }\n    else\n    {\n        float _5974;\n        if (_5920 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5974 = ((-1.0) - _5903) / _5920;\n        }\n        else\n        {\n            _5974 = 1000000015047466219876688855040.0;\n        }\n        _5961 = _5974;\n    }\n    float ty = _5961;\n    float _5990;\n    if (_5924 > 9.9999999747524270787835121154785e-07)\n    {\n        _5990 = (1.0 - _5910) / _5924;\n    }\n    else\n    {\n        float _6003;\n        if (_5924 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6003 = ((-1.0) - _5910) / _5924;\n        }\n        else\n        {\n            _6003 = 1000000015047466219876688855040.0;\n        }\n        _5990 = _6003;\n    }\n    float _6015 = tx;\n    float _6018 = (_6015 > 0.0) ? _6015 : 1000000015047466219876688855040.0;\n    tx = _6018;\n    float _6019 = ty;\n    float _6022 = (_6019 > 0.0) ? _6019 : 1000000015047466219876688855040.0;\n    ty = _6022;\n    float _6032 = min(_6018, min(_6022, (_5990 > 0.0) ? _5990 : 1000000015047466219876688855040.0));\n    if (_6032 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6048 = (fa_world_pos + (d * _6032)) - posw.xyz;\n    vec3 _6053;\n    if (dot(_6048, _6048) > 1.0000000133514319600180897396058e-10)\n    {\n        _6053 = normalize(_6048);\n    }\n    else\n    {\n        _6053 = d;\n    }\n    return _6053;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5729;\n    if (lv == 0)\n    {\n        _5729 = 0.0;\n    }\n    else\n    {\n        _5729 = res + 2.0;\n    }\n    float _5739;\n    if (lv == 0)\n    {\n        _5739 = 0.0;\n    }\n    else\n    {\n        _5739 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5729, _5739)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5785;\n    if (res > 64.5)\n    {\n        _5785 = 5.0;\n    }\n    else\n    {\n        _5785 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5800 = clamp(rough, 0.0, 1.0) * (_5785 - 1.0);\n    int _5807 = int(min(floor(_5800), _5785 - 2.0));\n    float _5812 = _5800 - float(_5807);\n    vec3 param = d;\n    vec2 _5816 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5807;\n    vec2 param_4 = _5816;\n    vec3 _5826 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5812 < 0.00200000009499490261077880859375)\n    {\n        return _5826;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5807 + 1;\n    vec2 param_8 = _5816;\n    return mix(_5826, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5812));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6079 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6083 = _6079 > 0.0005000000237487256526947021484375;\n    bool _6089;\n    if (_6083)\n    {\n        _6089 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6089 = _6083;\n    }\n    if (_6089)\n    {\n        float _6095 = rough * rough;\n        float _6124 = 0.60000002384185791015625 * _6095;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6095)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6124, 0.0500000007450580596923828125 + _6124, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6095 * 0.60000002384185791015625)) * _6079;\n    }\n    vec4 _6188;\n    vec4 _6209;\n    vec4 _6223;\n    vec4 _6237;\n    vec4 _6251;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6079;\n        bool _6178;\n        if (_6083)\n        {\n            _6178 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6178 = _6083;\n        }\n        bool run = _6178;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6188 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6188 = fa_mesh_fs_params[47];\n            }\n            origin = _6188.xy;\n            res = _6188.z;\n            wgt = _6188.w;\n            run = _6188.w > 0.0;\n            if (t == 1)\n            {\n                _6209 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6209 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6223 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6223 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6237 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6237 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6251 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6251 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6209;\n                vec4 param_2 = _6223;\n                vec4 param_3 = _6237;\n                vec4 param_4 = _6251;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7017 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7017, _7017) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7017), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7045;\n            if (L.aniso >= 0.0)\n            {\n                _7045 = L.b;\n            }\n            else\n            {\n                _7045 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7045, v), _7045), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7076 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7076.x) + (vec3(L.f90) * _7076.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7146 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7146.x) + _7146.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _12742 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12742 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12742);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8013 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8017 = fa_xm_origin(param_1);\n    vec2 _8023 = (uv * _8013) - vec2(0.5);\n    vec2 _8026 = fract(_8023);\n    vec2 _8029 = floor(_8023);\n    vec2 param_2 = _8013;\n    vec2 param_3 = _8017;\n    vec2 param_4 = _8029;\n    vec2 param_5 = _8013;\n    vec2 param_6 = _8017;\n    vec2 param_7 = _8029 + vec2(1.0, 0.0);\n    vec2 param_8 = _8013;\n    vec2 param_9 = _8017;\n    vec2 param_10 = _8029 + vec2(0.0, 1.0);\n    vec2 param_11 = _8013;\n    vec2 param_12 = _8017;\n    vec2 param_13 = _8029 + vec2(1.0);\n    vec3 _8071 = vec3(_8026.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8071), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8071), vec3(_8026.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8090 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8094 = clamp(lod, 0.0, _8090);\n    int _8098 = int(floor(_8094));\n    int param = _8098;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8108 = float(_8098);\n    float _8109 = _8094 - _8108;\n    bool _8111 = _8109 > 0.001000000047497451305389404296875;\n    bool _8118;\n    if (_8111)\n    {\n        _8118 = _8108 < _8090;\n    }\n    else\n    {\n        _8118 = _8111;\n    }\n    if (_8118)\n    {\n        int param_2 = _8098 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8109));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8144 = fa_env_brdf(param, param_1);\n    vec3 _8168 = ((vec3(1.0) - clamp((f0 * _8144.x) + (vec3(f90) * _8144.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8168;\n    float _8174 = max(s.thickness, 0.0);\n    bool _8179 = _8174 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8179)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8174);\n    }\n    bool _8204 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8210;\n    if (_8204)\n    {\n        _8210 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8210 = _8204;\n    }\n    bool _8217;\n    if (!_8210)\n    {\n        _8217 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8217 = _8210;\n    }\n    if (_8217)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8232 = vec4(fa_world_pos, 1.0);\n    float _8237 = dot(fa_mesh_fs_params[28], _8232);\n    vec2 uv0 = vec2(0.5);\n    if (_8237 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8255 = vec2(dot(fa_mesh_fs_params[26], _8232), dot(fa_mesh_fs_params[27], _8232)) / vec2(_8237);\n        float _8263;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8263 = (_8255.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8263 = 0.5 - (_8255.y * 0.5);\n        }\n        uv0 = vec2((_8255.x * 0.5) + 0.5, _8263);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8284 = fa_xm_size(param_2);\n        vec2 _8292 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8284);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8292), 0).w > 0.5)\n        {\n            int _8312 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8335 = abs(dx) > _8312;\n                    bool _8343;\n                    if (!_8335)\n                    {\n                        _8343 = abs(dy) > _8312;\n                    }\n                    else\n                    {\n                        _8343 = _8335;\n                    }\n                    if (_8343)\n                    {\n                        continue;\n                    }\n                    vec4 _8364 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8292 + vec2(float(dx), float(dy)), vec2(0.0), _8284 - vec2(1.0))), 0);\n                    if (_8364.w > 0.5)\n                    {\n                        acc += _8364.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8168 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8179)\n    {\n        vec4 _8412 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8174), 1.0);\n        float _8417 = dot(fa_mesh_fs_params[28], _8412);\n        uv = vec2(0.5);\n        if (_8417 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8434 = vec2(dot(fa_mesh_fs_params[26], _8412), dot(fa_mesh_fs_params[27], _8412)) / vec2(_8417);\n            float _8442;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8442 = (_8434.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8442 = 0.5 - (_8434.y * 0.5);\n            }\n            uv = vec2((_8434.x * 0.5) + 0.5, _8442);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4879 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4882;\n            if (_4879 == 0)\n            {\n                _4882 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4890;\n                if (_4879 == 1)\n                {\n                    _4890 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4898;\n                    if (_4879 == 2)\n                    {\n                        _4898 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4906;\n                        if (_4879 == 3)\n                        {\n                            _4906 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4916 = bvec3(_4879 == 4);\n                            _4906 = vec3(_4916.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4916.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4916.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4898 = _4906;\n                    }\n                    _4890 = _4898;\n                }\n                _4882 = _4890;\n            }\n            paint = mix(_4882, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4938 = int(fa_shadows[25].x + 0.5);\n    float _4948 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4951 = _4938 > 0;\n    bool _4960;\n    if (_4951)\n    {\n        int param = _4938 - 1;\n        _4960 = _4948 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4960 = _4951;\n    }\n    if (_4960)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4964 = _4938 > 1;\n        bool _4971;\n        if (_4964)\n        {\n            _4971 = _4948 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4971 = _4964;\n        }\n        if (_4971)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4975 = _4938 > 2;\n        bool _4982;\n        if (_4975)\n        {\n            _4982 = _4948 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4982 = _4975;\n        }\n        if (_4982)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4986 = _4938 > 3;\n        bool _4993;\n        if (_4986)\n        {\n            _4993 = _4948 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4993 = _4986;\n        }\n        if (_4993)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12794 = int(fa_pv_info.x + 0.5);\n    vec3 _12798;\n    if (_12794 == 0)\n    {\n        _12798 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _12805;\n        if (_12794 == 1)\n        {\n            _12805 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _12815 = bvec3(_12794 == 2);\n            _12805 = vec3(_12815.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _12815.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _12815.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _12798 = _12805;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12798 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9825 = ivec2(frag) & ivec2(3);\n    int _9828 = _9825.x;\n    int _9831 = _9825.y;\n    int _9832 = _9831 & 1;\n    int _9845 = _9831 >> 1;\n    return (float((4 * ((2 * ((_9828 & 1) ^ _9832)) + _9832)) + ((2 * ((_9828 >> 1) ^ _9845)) + _9845)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9868 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9868)\n    {\n        vec3 param = c;\n        vec3 _9873 = fa_linear_to_srgb(param);\n        c = _9873;\n    }\n    float _9878 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9883;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9893;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9893 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9893 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9893, 0.0);\n        _9883 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9883 = 0.5;\n    }\n    c = floor((c * _9878) + vec3(_9883)) / vec3(_9878);\n    if (_9868)\n    {\n        vec3 param_2 = c;\n        vec3 _9923 = fa_srgb_to_linear(param_2);\n        c = _9923;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13966 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13966 = -_13966;\n    }\n    vec2 param = fa_uv;\n    vec2 _13047 = fa_retro_uv(param);\n    bool _13054 = fa_mesh_fs_params[65].x > 0.0;\n    bool _13062;\n    if (_13054)\n    {\n        _13062 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _13062 = _13054;\n    }\n    vec4 _13063;\n    if (_13062)\n    {\n        _13063 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _13063 = fa_mesh_fs_params[0];\n    }\n    vec3 _13075 = normalize(_13063.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13966, fa_world_tangent, _13047, fa_vertex_color, _13075, gl_FrontFacing);\n    Surface _13083 = fa_standard_surface(param_2);\n    vec3 _13997 = _13083.albedo;\n    float _13998 = _13083.alpha;\n    vec3 _13999 = _13083.normal;\n    float _14000 = _13083.metallic;\n    float _14001 = _13083.roughness;\n    float _14002 = _13083.occlusion;\n    vec3 _14003 = _13083.emission;\n    float _14004 = _13083.clearcoat;\n    float _14005 = _13083.clearcoat_roughness;\n    vec3 _14006 = _13083.sheen_color;\n    float _14007 = _13083.sheen_roughness;\n    float _14008 = _13083.anisotropy;\n    float _14009 = _13083.anisotropy_rotation;\n    float _14010 = _13083.specular;\n    float _14011 = _13083.ior;\n    vec3 _14012 = _13083.specular_color;\n    float _14013 = _13083.transmission;\n    float _14014 = _13083.thickness;\n    vec3 _14015 = _13083.attenuation_color;\n    float _14016 = _13083.attenuation_distance;\n    float _14017 = _13083.hair;\n    float _14018 = _13083.hair_shift;\n    float _14019 = _13083.hair_secondary_shift;\n    vec3 _14020 = _13083.hair_secondary_color;\n    float _14021 = _13083.hair_wrap;\n    vec2 _14022 = _13083.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13966, fa_world_tangent, _13047, fa_vertex_color, _13075, gl_FrontFacing);\n    Surface param_4 = _13083;\n    surface(param_3, param_4);\n    _13997 = param_4.albedo;\n    _13998 = param_4.alpha;\n    _13999 = param_4.normal;\n    _14000 = param_4.metallic;\n    _14001 = param_4.roughness;\n    _14002 = param_4.occlusion;\n    _14003 = param_4.emission;\n    _14004 = param_4.clearcoat;\n    _14005 = param_4.clearcoat_roughness;\n    _14006 = param_4.sheen_color;\n    _14007 = param_4.sheen_roughness;\n    _14008 = param_4.anisotropy;\n    _14009 = param_4.anisotropy_rotation;\n    _14010 = param_4.specular;\n    _14011 = param_4.ior;\n    _14012 = param_4.specular_color;\n    _14013 = param_4.transmission;\n    _14014 = param_4.thickness;\n    _14015 = param_4.attenuation_color;\n    _14016 = param_4.attenuation_distance;\n    _14017 = param_4.hair;\n    _14018 = param_4.hair_shift;\n    _14019 = param_4.hair_secondary_shift;\n    _14020 = param_4.hair_secondary_color;\n    _14021 = param_4.hair_wrap;\n    _14022 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13966;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13997 = param_7;\n    _13999 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13997, _13998, _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022);\n        vec3 param_10 = _13966;\n        fa_apply_weather(param_9, param_10);\n        _13997 = param_9.albedo;\n        _13998 = param_9.alpha;\n        _13999 = param_9.normal;\n        _14000 = param_9.metallic;\n        _14001 = param_9.roughness;\n        _14002 = param_9.occlusion;\n        _14003 = param_9.emission;\n        _14004 = param_9.clearcoat;\n        _14005 = param_9.clearcoat_roughness;\n        _14006 = param_9.sheen_color;\n        _14007 = param_9.sheen_roughness;\n        _14008 = param_9.anisotropy;\n        _14009 = param_9.anisotropy_rotation;\n        _14010 = param_9.specular;\n        _14011 = param_9.ior;\n        _14012 = param_9.specular_color;\n        _14013 = param_9.transmission;\n        _14014 = param_9.thickness;\n        _14015 = param_9.attenuation_color;\n        _14016 = param_9.attenuation_distance;\n        _14017 = param_9.hair;\n        _14018 = param_9.hair_shift;\n        _14019 = param_9.hair_secondary_shift;\n        _14020 = param_9.hair_secondary_color;\n        _14021 = param_9.hair_wrap;\n        _14022 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13997;\n    }\n    else\n    {\n        vec3 _13135 = normalize(_13999);\n        bool _13141 = fa_mesh_fs_params[53].z > 0.5;\n        bool _13147;\n        if (_13141)\n        {\n            _13147 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13147 = _13141;\n        }\n        if (_13147)\n        {\n            vec3 param_11 = _13135;\n            vec3 param_12 = _13075;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13158 = clamp(_14000, 0.0, 1.0);\n        float _13162 = clamp(_14001, 0.0500000007450580596923828125, 1.0);\n        float _13166 = _13162 * _13162;\n        float _13170 = _13166 * _13166;\n        float _13175 = max(dot(_13135, _13075), 9.9999997473787516355514526367188e-05);\n        float _13181 = 1.0 - _13158;\n        float _13182 = clamp(_14013, 0.0, 1.0) * _13181;\n        vec3 _13191 = (_13997 * _13181) * (1.0 - _13182);\n        vec3 _13198 = mix(vec3(0.039999999105930328369140625), _13997, vec3(_13158));\n        vec3 f0 = _13198;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _13966, fa_world_tangent, _13047, fa_vertex_color, _13075, gl_FrontFacing);\n        Surface param_14 = Surface(_13997, _13998, _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022);\n        vec3 param_15 = _13135;\n        vec3 param_16 = _13075;\n        float param_17 = _13158;\n        float param_18 = _13162;\n        vec3 param_19 = _13198;\n        FaLayers _13214 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _13135;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _13191) * _14002;\n        if (_13214.on)\n        {\n            lit *= _13214.base_scale;\n        }\n        int _13236 = fa_cl_ndir + fa_cl_local;\n        vec3 _13289;\n        float _13360;\n        for (int ln = 0; ln < _13236; ln++)\n        {\n            int param_21 = ln;\n            int _13249 = fa_cl_light(param_21);\n            int param_22 = _13249;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13966;\n            bool _13262 = fa_mesh_fs_params[58].x > 0.0;\n            bool _13269;\n            if (_13262)\n            {\n                int param_23 = _13249;\n                _13269 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _13269 = _13262;\n            }\n            if (_13269)\n            {\n                int param_24 = _13249;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _13966;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13288;\n            if (_13214.on)\n            {\n                _13288 = _13214.coat > 0.0;\n            }\n            else\n            {\n                _13288 = _13214.on;\n            }\n            if (_13288)\n            {\n                _13289 = _13214.nc;\n            }\n            else\n            {\n                _13289 = _13135;\n            }\n            bool _13309;\n            if (!_13262)\n            {\n                _13309 = _13214.on && _13214.hair_on;\n            }\n            else\n            {\n                _13309 = _13262;\n            }\n            int param_27 = _13249;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            vec3 param_30 = _13135;\n            vec3 param_31 = _13289;\n            bool param_32 = _13309;\n            LightSample _13324 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13331 = dot(_13135, _13324.direction);\n            float _13332 = max(_13331, 0.0);\n            float _13338 = _13324.attenuation * _13324.shadow;\n            vec3 _13343 = normalize(_13324.direction + _13075);\n            float _13348 = max(dot(_13135, _13343), 0.0);\n            float _13353 = max(dot(_13075, _13343), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13214.on)\n                {\n                    _13360 = _13214.f90;\n                }\n                else\n                {\n                    _13360 = 1.0;\n                }\n                int param_33 = _13249;\n                vec3 param_34 = fa_world_pos;\n                vec3 param_35 = _13135;\n                vec3 param_36 = _13075;\n                vec3 param_37 = _13191;\n                vec3 param_38 = f0;\n                float param_39 = _13360;\n                float param_40 = _13162;\n                float param_41 = _13175;\n                float param_42 = _13338;\n                vec3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_13214.on)\n                {\n                    FaLayers param_43 = _13214;\n                    vec3 param_44 = area;\n                    int param_45 = _13249;\n                    vec3 param_46 = _13135;\n                    vec3 param_47 = _13075;\n                    vec3 param_48 = _13324.direction;\n                    float param_49 = _13175;\n                    float param_50 = _13338;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13214.on)\n                {\n                    FaLayers param_51 = _13214;\n                    vec3 param_52 = _13191;\n                    vec3 param_53 = f0;\n                    vec3 param_54 = _13135;\n                    vec3 param_55 = _13075;\n                    vec3 param_56 = _13324.direction;\n                    vec3 param_57 = _13343;\n                    float param_58 = _13332;\n                    float param_59 = _13175;\n                    float param_60 = _13348;\n                    float param_61 = _13353;\n                    float param_62 = _13166;\n                    float param_63 = _13170;\n                    int param_64 = _13249;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13338));\n                }\n                else\n                {\n                    float _13462 = ((_13348 * _13348) * (_13170 - 1.0)) + 1.0;\n                    int param_65 = _13249;\n                    lit += (((_13191 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13353, 5.0))) * (((_13170 / ((3.1415927410125732421875 * _13462) * _13462)) * (0.5 / max(mix((2.0 * _13332) * _13175, _13332 + _13175, _13166), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13332))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13332 * _13338));\n                }\n            }\n            if (_13262 && (!fa_light_is_area))\n            {\n                float _13530 = clamp(-_13331, 0.0, 1.0);\n                if (_13530 > 0.0)\n                {\n                    int param_66 = _13249;\n                    lit += (((_13191 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13338 * _13530) * pow(clamp(dot(_13075, -_13324.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_67 = _13214;\n        vec3 param_68 = _13135;\n        vec3 param_69 = _13075;\n        vec3 param_70 = f0;\n        float param_71 = _13162;\n        float param_72 = _14002;\n        vec3 param_73 = _13135;\n        float param_74 = _13162;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_13182 > 0.0)\n        {\n            float _13597;\n            if (_13214.on)\n            {\n                _13597 = _13214.f90;\n            }\n            else\n            {\n                _13597 = 1.0;\n            }\n            float _13605;\n            if (_13214.on)\n            {\n                _13605 = _13214.base_scale;\n            }\n            else\n            {\n                _13605 = 1.0;\n            }\n            Surface param_75 = Surface(_13997, _13998, _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022);\n            vec3 param_76 = _13135;\n            vec3 param_77 = _13075;\n            float param_78 = _13162;\n            vec3 param_79 = f0;\n            float param_80 = _13597;\n            float param_81 = _13605;\n            float param_82 = _13182;\n            float param_83 = fa_tr_blend;\n            vec3 _13629 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13629;\n        }\n        result = lit;\n    }\n    vec3 _13636 = result;\n    vec3 _13637 = _13636 + _14003;\n    result = _13637;\n    vec3 param_84 = _13637;\n    vec3 param_85 = fa_world_pos;\n    vec3 _13643 = fa_shadow_debug(param_84, param_85);\n    result = _13643;\n    vec3 param_86 = _13643;\n    result = fa_pv_debug(param_86);\n    bool _13649 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13656;\n    if (!_13649)\n    {\n        _13656 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13656 = _13649;\n    }\n    if (_13656)\n    {\n        bool _13672;\n        if (_13054)\n        {\n            _13672 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _13672 = _13054;\n        }\n        vec4 _13673;\n        if (_13672)\n        {\n            _13673 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _13673 = fa_mesh_fs_params[0];\n        }\n        vec3 _13683 = fa_world_pos - _13673.xyz;\n        float _13689 = dot(_13683, fa_mesh_fs_params[9].xyz);\n        bool _13693 = fa_mesh_fs_params[9].w > 0.5;\n        float _13694;\n        if (_13693)\n        {\n            _13694 = _13689;\n        }\n        else\n        {\n            _13694 = length(_13683);\n        }\n        float _13706 = _13694 - fa_mesh_fs_params[8].x;\n        if (_13706 > 0.0)\n        {\n            float _13715 = fa_mesh_fs_params[7].w * _13706;\n            float tau = _13715 * _13715;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13731;\n                if (_13693)\n                {\n                    _13731 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13689);\n                }\n                else\n                {\n                    bool _13751;\n                    if (_13054)\n                    {\n                        _13751 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _13751 = _13054;\n                    }\n                    vec4 _13752;\n                    if (_13751)\n                    {\n                        _13752 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _13752 = fa_mesh_fs_params[0];\n                    }\n                    _13731 = _13752.y;\n                }\n                float _13771 = mix(_13731, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13694, 0.0, 1.0));\n                float _13775 = fa_world_pos.y - _13771;\n                float _13780 = _13771 - fa_mesh_fs_params[8].z;\n                float _13785 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13788 = _13780 <= 0.0;\n                bool _13789 = !_13788;\n                bool _13795;\n                if (_13789)\n                {\n                    _13795 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13795 = _13788;\n                }\n                float _13796;\n                if (_13795)\n                {\n                    _13796 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13796 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13780, 80.0));\n                }\n                bool _13823;\n                if (_13789)\n                {\n                    _13823 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13823 = _13788;\n                }\n                float _13824;\n                if (_13823)\n                {\n                    _13824 = fa_mesh_fs_params[8].y * _13780;\n                }\n                else\n                {\n                    _13824 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13780, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13849 = _13785 <= 0.0;\n                bool _13856;\n                if (!_13849)\n                {\n                    _13856 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13856 = _13849;\n                }\n                float _13857;\n                if (_13856)\n                {\n                    _13857 = fa_mesh_fs_params[8].y * _13785;\n                }\n                else\n                {\n                    _13857 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13785, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13884;\n                if (abs(_13775) < 0.001000000047497451305389404296875)\n                {\n                    _13884 = _13796;\n                }\n                else\n                {\n                    _13884 = (_13857 - _13824) / _13775;\n                }\n                tau += (_13706 * max(_13884, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13694 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13937 = 1.0 - fa_tr_blend;\n        result /= vec3(_13937);\n        _13998 *= _13937;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_87 = result;\n        vec3 _13954 = fa_retro_depth(param_87);\n        result = _13954;\n    }\n    fa_frag_color = vec4(result, _13998);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _350 = int(fa_skin[0].y);\n    return (_350 == (-2)) ? fa_anim_header : _350;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _360 = fa_morph_header();\n    if (_360 < 0)\n    {\n        return;\n    }\n    int param = _360;\n    vec4 _369 = fa_pal_texel(param);\n    int _375 = min(int(_369.x), 64);\n    int _379 = int(_369.y);\n    int _384 = max(int(_369.z), 1);\n    int _388 = int(_369.w);\n    int _391 = _388 & 1;\n    int _392 = 1 + _391;\n    int _396 = _392 + ((_388 >> 1) & 1);\n    if (gl_VertexID >= _379)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _436;\n    for (int i = 0; i < _375; i++)\n    {\n        int param_1 = (_360 + 1) + (i >> 1);\n        vec4 _431 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _436 = _431.xy;\n        }\n        else\n        {\n            _436 = _431.zw;\n        }\n        int _454 = ((int(_436.x) * _379) + gl_VertexID) * _396;\n        int param_2 = _454;\n        int param_3 = _384;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _436.y);\n        if (shading)\n        {\n            if (_391 != 0)\n            {\n                int param_4 = _454 + 1;\n                int param_5 = _384;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _436.y);\n            }\n            if ((_388 & 2) != 0)\n            {\n                int param_6 = _454 + _392;\n                int param_7 = _384;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _436.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _513 = tangent;\n    vec3 _515 = _513.xyz + dt;\n    tangent.x = _515.x;\n    tangent.y = _515.y;\n    tangent.z = _515.z;\n    bool _529;\n    if (shading)\n    {\n        _529 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _529 = shading;\n    }\n    if (_529)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_388 & 2) != 0)\n        {\n            vec4 _545 = tangent;\n            vec4 _547 = tangent;\n            vec4 _552 = tangent;\n            vec3 _554 = _552.xyz * inversesqrt(max(dot(_545.xyz, _547.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _554.x;\n            tangent.y = _554.y;\n            tangent.z = _554.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _586 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _766 = _586.uv;\n    VertexData param_6 = _586;\n    vertex(param_6);\n    _766 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _617 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _617;\n    vec4 param_7 = _617;\n    vec4 _620 = fa_retro_snap(param_7);\n    clip = _620;\n    vec2 param_8 = _766;\n    vec4 param_9 = _620;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_94",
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
            "inst_name": "_347",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _324 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _324) & 65535u);\n    return float((weights[i >> 1] >> _324) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _371 = int(fa_skin[1].x);\n    if (_371 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _388 = uintBitsToFloat(weights[i]);\n            int _401 = base + ((int(joints[i]) + ((_388 < 0.0) ? 256 : 0)) * 3);\n            float _404 = abs(_388);\n            int param = _401;\n            r0 += (fa_pal_texel(param) * _404);\n            int param_1 = _401 + 1;\n            r1 += (fa_pal_texel(param_1) * _404);\n            int param_2 = _401 + 2;\n            r2 += (fa_pal_texel(param_2) * _404);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _371)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _455 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_455 == 0.0)\n            {\n                break;\n            }\n            int _466 = base + (param_6 * 3);\n            total += _455;\n            int param_7 = _466;\n            r0 += (fa_pal_texel(param_7) * _455);\n            int param_8 = _466 + 1;\n            r1 += (fa_pal_texel(param_8) * _455);\n            int param_9 = _466 + 2;\n            r2 += (fa_pal_texel(param_9) * _455);\n        }\n        if ((_371 < 8) && (total > 0.0))\n        {\n            vec4 _504 = vec4(total);\n            r0 /= _504;\n            r1 /= _504;\n            r2 /= _504;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _222 = cross(model[1].xyz, model[2].xyz);\n    float _226 = (dot(model[0].xyz, _222) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_222 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _226, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _226), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _578 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _578.uv;\n    VertexData param_6 = _578;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _609 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _609;\n    vec4 param_7 = _609;\n    vec4 _612 = fa_retro_snap(param_7);\n    clip = _612;\n    vec2 param_8 = _737;\n    vec4 param_9 = _612;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _699 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _699;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_84",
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
            "inst_name": "_358",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _609 = int(fa_skin[0].y);\n    return (_609 == (-2)) ? fa_anim_header : _609;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _619 = fa_morph_header();\n    if (_619 < 0)\n    {\n        return;\n    }\n    int param = _619;\n    vec4 _628 = fa_pal_texel(param);\n    int _634 = min(int(_628.x), 64);\n    int _638 = int(_628.y);\n    int _643 = max(int(_628.z), 1);\n    int _647 = int(_628.w);\n    int _650 = _647 & 1;\n    int _651 = 1 + _650;\n    int _655 = _651 + ((_647 >> 1) & 1);\n    if (gl_VertexID >= _638)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _695;\n    for (int i = 0; i < _634; i++)\n    {\n        int param_1 = (_619 + 1) + (i >> 1);\n        vec4 _690 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _695 = _690.xy;\n        }\n        else\n        {\n            _695 = _690.zw;\n        }\n        int _713 = ((int(_695.x) * _638) + gl_VertexID) * _655;\n        int param_2 = _713;\n        int param_3 = _643;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _695.y);\n        if (shading)\n        {\n            if (_650 != 0)\n            {\n                int param_4 = _713 + 1;\n                int param_5 = _643;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _695.y);\n            }\n            if ((_647 & 2) != 0)\n            {\n                int param_6 = _713 + _651;\n                int param_7 = _643;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _695.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _772 = tangent;\n    vec3 _774 = _772.xyz + dt;\n    tangent.x = _774.x;\n    tangent.y = _774.y;\n    tangent.z = _774.z;\n    bool _788;\n    if (shading)\n    {\n        _788 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _788 = shading;\n    }\n    if (_788)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_647 & 2) != 0)\n        {\n            vec4 _804 = tangent;\n            vec4 _806 = tangent;\n            vec4 _811 = tangent;\n            vec3 _813 = _811.xyz * inversesqrt(max(dot(_804.xyz, _806.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _813.x;\n            tangent.y = _813.y;\n            tangent.z = _813.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _350 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _350) & 65535u);\n    return float((weights[i >> 1] >> _350) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _397 = int(fa_skin[1].x);\n    if (_397 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _414 = uintBitsToFloat(weights[i]);\n            int _427 = base + ((int(joints[i]) + ((_414 < 0.0) ? 256 : 0)) * 3);\n            float _430 = abs(_414);\n            int param = _427;\n            r0 += (fa_pal_texel(param) * _430);\n            int param_1 = _427 + 1;\n            r1 += (fa_pal_texel(param_1) * _430);\n            int param_2 = _427 + 2;\n            r2 += (fa_pal_texel(param_2) * _430);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _397)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _481 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_481 == 0.0)\n            {\n                break;\n            }\n            int _492 = base + (param_6 * 3);\n            total += _481;\n            int param_7 = _492;\n            r0 += (fa_pal_texel(param_7) * _481);\n            int param_8 = _492 + 1;\n            r1 += (fa_pal_texel(param_8) * _481);\n            int param_9 = _492 + 2;\n            r2 += (fa_pal_texel(param_9) * _481);\n        }\n        if ((_397 < 8) && (total > 0.0))\n        {\n            vec4 _530 = vec4(total);\n            r0 /= _530;\n            r1 /= _530;\n            r2 /= _530;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _845 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1019 = _845.uv;\n    VertexData param_6 = _845;\n    vertex(param_6);\n    _1019 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _876 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _876;\n    vec4 param_7 = _876;\n    vec4 _879 = fa_retro_snap(param_7);\n    clip = _879;\n    vec2 param_8 = _1019;\n    vec4 param_9 = _879;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _986 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _986;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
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
            "inst_name": "_384",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _634 = _373.uv;\n    VertexData param_6 = _373;\n    vertex(param_6);\n    _634 = param_6.uv;\n    mat4 _381 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _388 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _407 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _388;\n    vec4 clip = _407;\n    vec4 param_7 = _407;\n    vec4 _413 = fa_retro_snap(param_7);\n    clip = _413;\n    vec2 param_8 = _634;\n    vec4 param_9 = _413;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_381 * _388).z;\n    fa_pre_r0 = vec3(_381[0].x, _381[1].x, _381[2].x);\n    fa_pre_r1 = vec3(_381[0].y, _381[1].y, _381[2].y);\n    fa_pre_r2 = vec3(_381[0].z, _381[1].z, _381[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _388).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _223;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _275 = fa_tex_fix(param_2, param_3);\n    vec4 _985 = base_t;\n    _985.x = _275.x;\n    _985.y = _275.y;\n    _985.z = _275.z;\n    base_t = _985;\n    vec4 _290 = (_985 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _928 = i.world_normal;\n    vec2 _951 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _329 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_329 * 2.0) - vec3(1.0);\n        bool _336 = fa_mesh_fs_params[57].w > 0.5;\n        bool _343;\n        if (_336)\n        {\n            _343 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            vec3 _352 = m;\n            vec2 _354 = _352.xy * fa_mesh_fs_params[6].x;\n            vec3 _993 = _352;\n            _993.x = _354.x;\n            _993.y = _354.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _385 = fa_tex_fix(param_12, param_13);\n    vec4 _996 = mrt;\n    _996.x = _385.x;\n    _996.y = _385.y;\n    _996.z = _385.z;\n    mrt = _996;\n    vec4 _417 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _461 = fa_tex_fix(param_20, param_21);\n    float _933 = fa_mesh_fs_params[20].x;\n    float _934 = fa_mesh_fs_params[20].y;\n    float _937 = fa_mesh_fs_params[20].z;\n    float _936 = fa_mesh_fs_params[21].w;\n    float _939 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _933 *= _429.y;\n            _934 *= _429.z;\n            _936 *= _417.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface(_290.xyz, _290.w, _928, clamp(fa_mesh_fs_params[5].x * _385.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _385.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_429.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _461), _933, _934, fa_mesh_fs_params[21].xyz, _936, _937, fa_mesh_fs_params[20].w, _939, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _951);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    vec2 param = fa_uv;\n    vec2 _631 = fa_retro_uv(param);\n    bool _639 = fa_mesh_fs_params[65].x > 0.0;\n    bool _647;\n    if (_639)\n    {\n        _647 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _647 = _639;\n    }\n    vec4 _648;\n    if (_647)\n    {\n        _648 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _648 = fa_mesh_fs_params[0];\n    }\n    vec3 _661 = normalize(_648.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _799, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _676 = normalize(param_3.normal);\n    vec3 _691 = normalize(vec3(dot(fa_pre_r0, _676), dot(fa_pre_r1, _676), dot(fa_pre_r2, _676)));\n    float _703 = _691.z;\n    vec2 e = _691.xy / vec2((abs(_691.x) + abs(_691.y)) + abs(_703));\n    if (_703 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _746 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _753;\n    if (_746)\n    {\n        _753 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _753 = _746;\n    }\n    if (_753)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "inst_name": "_80",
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
            "inst_name": "_354",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _375 = int(fa_skin[0].y);\n    return (_375 == (-2)) ? fa_anim_header : _375;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _385 = fa_morph_header();\n    if (_385 < 0)\n    {\n        return;\n    }\n    int param = _385;\n    vec4 _394 = fa_pal_texel(param);\n    int _400 = min(int(_394.x), 64);\n    int _404 = int(_394.y);\n    int _409 = max(int(_394.z), 1);\n    int _413 = int(_394.w);\n    int _416 = _413 & 1;\n    int _417 = 1 + _416;\n    int _421 = _417 + ((_413 >> 1) & 1);\n    if (gl_VertexID >= _404)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _461;\n    for (int i = 0; i < _400; i++)\n    {\n        int param_1 = (_385 + 1) + (i >> 1);\n        vec4 _456 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _461 = _456.xy;\n        }\n        else\n        {\n            _461 = _456.zw;\n        }\n        int _479 = ((int(_461.x) * _404) + gl_VertexID) * _421;\n        int param_2 = _479;\n        int param_3 = _409;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _461.y);\n        if (shading)\n        {\n            if (_416 != 0)\n            {\n                int param_4 = _479 + 1;\n                int param_5 = _409;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _461.y);\n            }\n            if ((_413 & 2) != 0)\n            {\n                int param_6 = _479 + _417;\n                int param_7 = _409;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _461.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _538 = tangent;\n    vec3 _540 = _538.xyz + dt;\n    tangent.x = _540.x;\n    tangent.y = _540.y;\n    tangent.z = _540.z;\n    bool _554;\n    if (shading)\n    {\n        _554 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _554 = shading;\n    }\n    if (_554)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_413 & 2) != 0)\n        {\n            vec4 _570 = tangent;\n            vec4 _572 = tangent;\n            vec4 _577 = tangent;\n            vec3 _579 = _577.xyz * inversesqrt(max(dot(_570.xyz, _572.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _579.x;\n            tangent.y = _579.y;\n            tangent.z = _579.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _259 = cross(model[1].xyz, model[2].xyz);\n    float _263 = (dot(model[0].xyz, _259) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_259 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _263, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _263), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _606 = fa_pal_texel(param);\n    int _611 = min(int(_606.x), 64);\n    int _615 = int(_606.y);\n    int _620 = max(int(_606.z), 1);\n    int _624 = int(_606.w);\n    int _632 = (1 + (_624 & 1)) + ((_624 >> 1) & 1);\n    if (gl_VertexID >= _615)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _663;\n    for (int i = 0; i < _611; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _658 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _663 = _658.xy;\n        }\n        else\n        {\n            _663 = _658.zw;\n        }\n        int param_2 = ((int(_663.x) * _615) + gl_VertexID) * _632;\n        int param_3 = _620;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _663.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _699 = int(fa_skin[0].z);\n    int hp = _699;\n    if (_699 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _812;\n    if (has_prev)\n    {\n        _812 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _812 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _827 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1110 = _827.uv;\n    VertexData param_6 = _827;\n    vertex(param_6);\n    _1110 = param_6.uv;\n    mat4 _835 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _842 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _861 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _842;\n    vec4 clip = _861;\n    vec4 param_7 = _861;\n    vec4 _867 = fa_retro_snap(param_7);\n    clip = _867;\n    vec2 param_8 = _1110;\n    vec4 param_9 = _867;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_835 * _842).z;\n    fa_pre_r0 = vec3(_835[0].x, _835[1].x, _835[2].x);\n    fa_pre_r1 = vec3(_835[0].y, _835[1].y, _835[2].y);\n    fa_pre_r2 = vec3(_835[0].z, _835[1].z, _835[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_812)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _842).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "inst_name": "_117",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_808",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _352 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _352) & 65535u);\n    return float((weights[i >> 1] >> _352) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _398 = int(fa_skin[1].x);\n    if (_398 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _415 = uintBitsToFloat(weights[i]);\n            int _428 = base + ((int(joints[i]) + ((_415 < 0.0) ? 256 : 0)) * 3);\n            float _431 = abs(_415);\n            int param = _428;\n            r0 += (fa_pal_texel(param) * _431);\n            int param_1 = _428 + 1;\n            r1 += (fa_pal_texel(param_1) * _431);\n            int param_2 = _428 + 2;\n            r2 += (fa_pal_texel(param_2) * _431);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _398)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _482 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_482 == 0.0)\n            {\n                break;\n            }\n            int _493 = base + (param_6 * 3);\n            total += _482;\n            int param_7 = _493;\n            r0 += (fa_pal_texel(param_7) * _482);\n            int param_8 = _493 + 1;\n            r1 += (fa_pal_texel(param_8) * _482);\n            int param_9 = _493 + 2;\n            r2 += (fa_pal_texel(param_9) * _482);\n        }\n        if ((_398 < 8) && (total > 0.0))\n        {\n            vec4 _531 = vec4(total);\n            r0 /= _531;\n            r1 /= _531;\n            r2 /= _531;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _616 = int(fa_skin[1].x);\n    if (_616 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _633 = uintBitsToFloat(weights[i]);\n            int _645 = base + ((int(joints[i]) + ((_633 < 0.0) ? 256 : 0)) * 3);\n            float _648 = abs(_633);\n            int param = _645;\n            r0 += (fa_prev_pal_texel(param) * _648);\n            int param_1 = _645 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _648);\n            int param_2 = _645 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _648);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _616)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _699 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_699 == 0.0)\n            {\n                break;\n            }\n            int _710 = base + (param_6 * 3);\n            total += _699;\n            int param_7 = _710;\n            r0 += (fa_prev_pal_texel(param_7) * _699);\n            int param_8 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _699);\n            int param_9 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _699);\n        }\n        if ((_616 < 8) && (total > 0.0))\n        {\n            vec4 _748 = vec4(total);\n            r0 /= _748;\n            r1 /= _748;\n            r2 /= _748;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _870;\n    if (has_prev)\n    {\n        _870 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _870 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _885 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1172 = _885.uv;\n    VertexData param_6 = _885;\n    vertex(param_6);\n    _1172 = param_6.uv;\n    mat4 _893 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _900 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _919 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _900;\n    vec4 clip = _919;\n    vec4 param_7 = _919;\n    vec4 _925 = fa_retro_snap(param_7);\n    clip = _925;\n    vec2 param_8 = _1172;\n    vec4 param_9 = _925;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_893 * _900).z;\n    fa_pre_r0 = vec3(_893[0].x, _893[1].x, _893[2].x);\n    fa_pre_r1 = vec3(_893[0].y, _893[1].y, _893[2].y);\n    fa_pre_r2 = vec3(_893[0].z, _893[1].z, _893[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_870)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _900).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 15,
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
            "inst_name": "_110",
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
            "inst_name": "_866",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _858 = int(fa_skin[0].y);\n    return (_858 == (-2)) ? fa_anim_header : _858;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _868 = fa_morph_header();\n    if (_868 < 0)\n    {\n        return;\n    }\n    int param = _868;\n    vec4 _877 = fa_pal_texel(param);\n    int _883 = min(int(_877.x), 64);\n    int _887 = int(_877.y);\n    int _892 = max(int(_877.z), 1);\n    int _896 = int(_877.w);\n    int _899 = _896 & 1;\n    int _900 = 1 + _899;\n    int _904 = _900 + ((_896 >> 1) & 1);\n    if (gl_VertexID >= _887)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _944;\n    for (int i = 0; i < _883; i++)\n    {\n        int param_1 = (_868 + 1) + (i >> 1);\n        vec4 _939 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _944 = _939.xy;\n        }\n        else\n        {\n            _944 = _939.zw;\n        }\n        int _962 = ((int(_944.x) * _887) + gl_VertexID) * _904;\n        int param_2 = _962;\n        int param_3 = _892;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _944.y);\n        if (shading)\n        {\n            if (_899 != 0)\n            {\n                int param_4 = _962 + 1;\n                int param_5 = _892;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _944.y);\n            }\n            if ((_896 & 2) != 0)\n            {\n                int param_6 = _962 + _900;\n                int param_7 = _892;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _944.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1021 = tangent;\n    vec3 _1023 = _1021.xyz + dt;\n    tangent.x = _1023.x;\n    tangent.y = _1023.y;\n    tangent.z = _1023.z;\n    bool _1037;\n    if (shading)\n    {\n        _1037 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1037 = shading;\n    }\n    if (_1037)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_896 & 2) != 0)\n        {\n            vec4 _1053 = tangent;\n            vec4 _1055 = tangent;\n            vec4 _1060 = tangent;\n            vec3 _1062 = _1060.xyz * inversesqrt(max(dot(_1053.xyz, _1055.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1062.x;\n            tangent.y = _1062.y;\n            tangent.z = _1062.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _383 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _383) & 65535u);\n    return float((weights[i >> 1] >> _383) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _429 = int(fa_skin[1].x);\n    if (_429 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _446 = uintBitsToFloat(weights[i]);\n            int _459 = base + ((int(joints[i]) + ((_446 < 0.0) ? 256 : 0)) * 3);\n            float _462 = abs(_446);\n            int param = _459;\n            r0 += (fa_pal_texel(param) * _462);\n            int param_1 = _459 + 1;\n            r1 += (fa_pal_texel(param_1) * _462);\n            int param_2 = _459 + 2;\n            r2 += (fa_pal_texel(param_2) * _462);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _429)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _513 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_513 == 0.0)\n            {\n                break;\n            }\n            int _524 = base + (param_6 * 3);\n            total += _513;\n            int param_7 = _524;\n            r0 += (fa_pal_texel(param_7) * _513);\n            int param_8 = _524 + 1;\n            r1 += (fa_pal_texel(param_8) * _513);\n            int param_9 = _524 + 2;\n            r2 += (fa_pal_texel(param_9) * _513);\n        }\n        if ((_429 < 8) && (total > 0.0))\n        {\n            vec4 _562 = vec4(total);\n            r0 /= _562;\n            r1 /= _562;\n            r2 /= _562;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _647 = int(fa_skin[1].x);\n    if (_647 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _664 = uintBitsToFloat(weights[i]);\n            int _676 = base + ((int(joints[i]) + ((_664 < 0.0) ? 256 : 0)) * 3);\n            float _679 = abs(_664);\n            int param = _676;\n            r0 += (fa_prev_pal_texel(param) * _679);\n            int param_1 = _676 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _679);\n            int param_2 = _676 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _679);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _647)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _730 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_730 == 0.0)\n            {\n                break;\n            }\n            int _741 = base + (param_6 * 3);\n            total += _730;\n            int param_7 = _741;\n            r0 += (fa_prev_pal_texel(param_7) * _730);\n            int param_8 = _741 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _730);\n            int param_9 = _741 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _730);\n        }\n        if ((_647 < 8) && (total > 0.0))\n        {\n            vec4 _779 = vec4(total);\n            r0 /= _779;\n            r1 /= _779;\n            r2 /= _779;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1089 = fa_pal_texel(param);\n    int _1094 = min(int(_1089.x), 64);\n    int _1098 = int(_1089.y);\n    int _1103 = max(int(_1089.z), 1);\n    int _1107 = int(_1089.w);\n    int _1115 = (1 + (_1107 & 1)) + ((_1107 >> 1) & 1);\n    if (gl_VertexID >= _1098)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1146;\n    for (int i = 0; i < _1094; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1141 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1146 = _1141.xy;\n        }\n        else\n        {\n            _1146 = _1141.zw;\n        }\n        int param_2 = ((int(_1146.x) * _1098) + gl_VertexID) * _1115;\n        int param_3 = _1103;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1146.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1182 = int(fa_skin[0].z);\n    int hp = _1182;\n    if (_1182 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1490 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1490) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1290;\n    if (has_prev)\n    {\n        _1290 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1290 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1305 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1609 = _1305.uv;\n    VertexData param_6 = _1305;\n    vertex(param_6);\n    _1609 = param_6.uv;\n    mat4 _1313 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1320 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1339 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1320;\n    vec4 clip = _1339;\n    vec4 param_7 = _1339;\n    vec4 _1345 = fa_retro_snap(param_7);\n    clip = _1345;\n    vec2 param_8 = _1609;\n    vec4 param_9 = _1345;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1313 * _1320).z;\n    fa_pre_r0 = vec3(_1313[0].x, _1313[1].x, _1313[2].x);\n    fa_pre_r1 = vec3(_1313[0].y, _1313[1].y, _1313[2].y);\n    fa_pre_r2 = vec3(_1313[0].z, _1313[1].z, _1313[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1290)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1320).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1572 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1572;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 15,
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
            "inst_name": "_141",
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
            "inst_name": "_417",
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
            "inst_name": "_1286",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
      "fs": "#version 430\n\nlayout(location = 0) out vec4 fa_frag_color;\n\nvoid main()\n{\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
          },
          {
            "slot": 9,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _273 = int(fa_skin[0].y);\n    return (_273 == (-2)) ? fa_anim_header : _273;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _283 = fa_morph_header();\n    if (_283 < 0)\n    {\n        return;\n    }\n    int param = _283;\n    vec4 _292 = fa_pal_texel(param);\n    int _298 = min(int(_292.x), 64);\n    int _302 = int(_292.y);\n    int _307 = max(int(_292.z), 1);\n    int _311 = int(_292.w);\n    int _314 = _311 & 1;\n    int _315 = 1 + _314;\n    int _319 = _315 + ((_311 >> 1) & 1);\n    if (gl_VertexID >= _302)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _359;\n    for (int i = 0; i < _298; i++)\n    {\n        int param_1 = (_283 + 1) + (i >> 1);\n        vec4 _354 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _359 = _354.xy;\n        }\n        else\n        {\n            _359 = _354.zw;\n        }\n        int _377 = ((int(_359.x) * _302) + gl_VertexID) * _319;\n        int param_2 = _377;\n        int param_3 = _307;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _359.y);\n        if (shading)\n        {\n            if (_314 != 0)\n            {\n                int param_4 = _377 + 1;\n                int param_5 = _307;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _359.y);\n            }\n            if ((_311 & 2) != 0)\n            {\n                int param_6 = _377 + _315;\n                int param_7 = _307;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _359.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _436 = tangent;\n    vec3 _438 = _436.xyz + dt;\n    tangent.x = _438.x;\n    tangent.y = _438.y;\n    tangent.z = _438.z;\n    bool _452;\n    if (shading)\n    {\n        _452 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _452 = shading;\n    }\n    if (_452)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_311 & 2) != 0)\n        {\n            vec4 _468 = tangent;\n            vec4 _470 = tangent;\n            vec4 _475 = tangent;\n            vec3 _477 = _475.xyz * inversesqrt(max(dot(_468.xyz, _470.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _477.x;\n            tangent.y = _477.y;\n            tangent.z = _477.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
          },
          {
            "slot": 9,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_205",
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
            "inst_name": "_269",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _294 = int(fa_skin[1].x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = uintBitsToFloat(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0))\n        {\n            vec4 _427 = vec4(total);\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _560 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _560;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
          },
          {
            "slot": 11,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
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
            "inst_name": "_280",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _272 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _272) & 65535u);\n    return float((weights[i >> 1] >> _272) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _320 = int(fa_skin[1].x);\n    if (_320 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _337 = uintBitsToFloat(weights[i]);\n            int _350 = base + ((int(joints[i]) + ((_337 < 0.0) ? 256 : 0)) * 3);\n            float _353 = abs(_337);\n            int param = _350;\n            r0 += (fa_pal_texel(param) * _353);\n            int param_1 = _350 + 1;\n            r1 += (fa_pal_texel(param_1) * _353);\n            int param_2 = _350 + 2;\n            r2 += (fa_pal_texel(param_2) * _353);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _320)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _404 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_404 == 0.0)\n            {\n                break;\n            }\n            int _415 = base + (param_6 * 3);\n            total += _404;\n            int param_7 = _415;\n            r0 += (fa_pal_texel(param_7) * _404);\n            int param_8 = _415 + 1;\n            r1 += (fa_pal_texel(param_8) * _404);\n            int param_9 = _415 + 2;\n            r2 += (fa_pal_texel(param_9) * _404);\n        }\n        if ((_320 < 8) && (total > 0.0))\n        {\n            vec4 _453 = vec4(total);\n            r0 /= _453;\n            r1 /= _453;\n            r2 /= _453;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _532 = int(fa_skin[0].y);\n    return (_532 == (-2)) ? fa_anim_header : _532;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _542 = fa_morph_header();\n    if (_542 < 0)\n    {\n        return;\n    }\n    int param = _542;\n    vec4 _551 = fa_pal_texel(param);\n    int _557 = min(int(_551.x), 64);\n    int _561 = int(_551.y);\n    int _566 = max(int(_551.z), 1);\n    int _570 = int(_551.w);\n    int _573 = _570 & 1;\n    int _574 = 1 + _573;\n    int _578 = _574 + ((_570 >> 1) & 1);\n    if (gl_VertexID >= _561)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _618;\n    for (int i = 0; i < _557; i++)\n    {\n        int param_1 = (_542 + 1) + (i >> 1);\n        vec4 _613 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _618 = _613.xy;\n        }\n        else\n        {\n            _618 = _613.zw;\n        }\n        int _636 = ((int(_618.x) * _561) + gl_VertexID) * _578;\n        int param_2 = _636;\n        int param_3 = _566;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _618.y);\n        if (shading)\n        {\n            if (_573 != 0)\n            {\n                int param_4 = _636 + 1;\n                int param_5 = _566;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _618.y);\n            }\n            if ((_570 & 2) != 0)\n            {\n                int param_6 = _636 + _574;\n                int param_7 = _566;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _618.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _695 = tangent;\n    vec3 _697 = _695.xyz + dt;\n    tangent.x = _697.x;\n    tangent.y = _697.y;\n    tangent.z = _697.z;\n    bool _711;\n    if (shading)\n    {\n        _711 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _711 = shading;\n    }\n    if (_711)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_570 & 2) != 0)\n        {\n            vec4 _727 = tangent;\n            vec4 _729 = tangent;\n            vec4 _734 = tangent;\n            vec3 _736 = _734.xyz * inversesqrt(max(dot(_727.xyz, _729.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _736.x;\n            tangent.y = _736.y;\n            tangent.z = _736.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _827 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _827;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
          },
          {
            "slot": 11,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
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
            "inst_name": "_306",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
