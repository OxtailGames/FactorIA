{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6552[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9793;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9793 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9793 = uv;\n    }\n    return _9793;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1837 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1844;\n    if (!_1837)\n    {\n        _1844 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1844 = _1837;\n    }\n    bool _1852;\n    if (!_1844)\n    {\n        _1852 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1852 = _1844;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    bool _1866;\n    if (!_1859)\n    {\n        _1866 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1866 = _1859;\n    }\n    if (_1866)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1876 = vec4(world_pos, 1.0);\n    float _1882 = dot(fa_mesh_fs_params[16], _1876);\n    if (!(_1882 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1904 = vec2(dot(fa_mesh_fs_params[14], _1876), dot(fa_mesh_fs_params[15], _1876)) / vec2(_1882);\n    int _1908 = int(fa_mesh_fs_params[18].x);\n    int _1912 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1912) + clamp(int(floor(((_1904.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1912 - 1)) * _1908)) + clamp(int(floor(((_1904.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1908 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1988 = fa_cluster_texel(param);\n    return ivec2(int(_1988.x), int(_1988.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8501 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8504 = fwidth(_8501);\n    bool _8507 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8514;\n    if (!_8507)\n    {\n        _8514 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8514 = _8507;\n    }\n    if (_8514)\n    {\n        fa_rt_slope = min(1.5 * _8504, 0.100000001490116119384765625 * _8501);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8529 = fa_cluster_lookup(param);\n    fa_cl_slot = _8529.x;\n    fa_cl_local = _8529.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9777 = fa_linear_to_srgb(param);\n        c = _9777;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9785 = fa_srgb_to_linear(param_1);\n            c = _9785;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _659;\n    if (i.front_facing)\n    {\n        _659 = i.world_normal;\n    }\n    else\n    {\n        _659 = -i.world_normal;\n    }\n    vec3 _683 = normalize(i.world_tangent.xyz - (_659 * dot(_659, i.world_tangent.xyz)));\n    vec3 _710 = normalize(((_683 * m.x) + ((cross(_659, _683) * i.world_tangent.w) * m.y)) + (_659 * m.z));\n    vec3 _713;\n    if (i.front_facing)\n    {\n        _713 = _710;\n    }\n    else\n    {\n        _713 = -_710;\n    }\n    return _713;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9939 = fa_tex_fix(param_2, param_3);\n    vec4 _13441 = base_t;\n    _13441.x = _9939.x;\n    _13441.y = _9939.y;\n    _13441.z = _9939.z;\n    base_t = _13441;\n    vec4 _9953 = (_13441 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13114 = i.world_normal;\n    vec2 _13137 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9988 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9988 * 2.0) - vec3(1.0);\n        bool _9995 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10002;\n        if (_9995)\n        {\n            _10002 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10002 = _9995;\n        }\n        if (_10002)\n        {\n            _13137 = m.xy;\n        }\n        else\n        {\n            vec3 _10011 = m;\n            vec2 _10013 = _10011.xy * fa_mesh_fs_params[6].x;\n            vec3 _13449 = _10011;\n            _13449.x = _10013.x;\n            _13449.y = _10013.y;\n            m = _13449;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13449;\n            _13114 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10043 = fa_tex_fix(param_12, param_13);\n    vec4 _13452 = mrt;\n    _13452.x = _10043.x;\n    _13452.y = _10043.y;\n    _13452.z = _10043.z;\n    mrt = _13452;\n    vec4 _10073 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10073.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10084 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10116 = fa_tex_fix(param_20, param_21);\n    float _13119 = fa_mesh_fs_params[20].x;\n    float _13120 = fa_mesh_fs_params[20].y;\n    float _13123 = fa_mesh_fs_params[20].z;\n    float _13122 = fa_mesh_fs_params[21].w;\n    float _13125 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13119 *= _10084.y;\n            _13120 *= _10084.z;\n            _13122 *= _10073.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13123 *= mrt.x;\n            _13125 *= mrt.w;\n        }\n    }\n    return Surface(_9953.xyz, _9953.w, _13114, clamp(fa_mesh_fs_params[5].x * _10043.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10043.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10084.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10116), _13119, _13120, fa_mesh_fs_params[21].xyz, _13122, _13123, fa_mesh_fs_params[20].w, _13125, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13137);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2068 = rect.zw - rect.xy;\n    vec2 _2072 = _2068 * atlas;\n    vec2 _2076 = ddx * _2072;\n    vec2 _2080 = ddy * _2072;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2068), clamp(0.5 * log2(max(max(dot(_2076, _2076), dot(_2080, _2080)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2113 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2120;\n    if (!_2113)\n    {\n        _2120 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2120 = _2113;\n    }\n    if (_2120)\n    {\n        return;\n    }\n    vec3 _2126 = dFdx(world_pos);\n    vec3 _2129 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2133 = fa_cluster_texel(param);\n    int _2137 = int(_2133.w);\n    if (_2137 < 1)\n    {\n        return;\n    }\n    int _2147 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2147;\n    vec4 _2151 = fa_light_texel(param_1);\n    vec2 _2154 = _2151.yz;\n    int _2158 = int(_2151.w);\n    int param_2 = _2147 + 1;\n    vec4 _2163 = fa_light_texel(param_2);\n    float _2164 = _2163.x;\n    int _2170 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2174 = int(_2133.z);\n    vec3 _2439;\n    for (int k = 0; k < _2137; k++)\n    {\n        int _2187 = _2174 + k;\n        int param_3 = _2158 + (_2187 >> 2);\n        int _2204 = (_2147 + 2) + (int(fa_light_texel(param_3)[_2187 & 3]) * 7);\n        int param_4 = _2204 + 6;\n        vec4 _2209 = fa_light_texel(param_4);\n        if (((int(_2209.w + 0.5) >> _2170) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2204;\n        vec4 _2224 = fa_light_texel(param_5);\n        int param_6 = _2204 + 1;\n        vec4 _2229 = fa_light_texel(param_6);\n        int param_7 = _2204 + 2;\n        vec4 _2234 = fa_light_texel(param_7);\n        vec3 _2237 = _2224.xyz;\n        float _2242 = dot(_2237, world_pos) + _2224.w;\n        vec3 _2244 = _2229.xyz;\n        float _2249 = dot(_2244, world_pos) + _2229.w;\n        vec3 _2251 = _2234.xyz;\n        float _2256 = dot(_2251, world_pos) + _2234.w;\n        bool _2261 = abs(_2242) > 0.5;\n        bool _2269;\n        if (!_2261)\n        {\n            _2269 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2269 = _2261;\n        }\n        bool _2277;\n        if (!_2269)\n        {\n            _2277 = abs(_2256) > 0.5;\n        }\n        else\n        {\n            _2277 = _2269;\n        }\n        if (_2277)\n        {\n            continue;\n        }\n        float _2292 = clamp(dot(geo_normal, normalize(_2251)) * _2209.z, 0.0, 1.0);\n        if (_2292 <= 0.0)\n        {\n            continue;\n        }\n        float _2312 = (clamp((0.5 - abs(_2256)) * 10.0, 0.0, 1.0) * _2292) * _2209.x;\n        vec2 _2320 = vec2(_2242 + 0.5, 0.5 - _2249);\n        vec2 _2330 = vec2(dot(_2237, _2126), dot(_2244, _2126));\n        vec2 _2340 = vec2(dot(_2237, _2129), dot(_2244, _2129));\n        int param_8 = _2204 + 5;\n        vec4 _2345 = fa_light_texel(param_8);\n        int param_9 = _2204 + 3;\n        vec4 _2350 = fa_light_texel(param_9);\n        int param_10 = _2204 + 4;\n        vec4 _2355 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2345.xyz;\n        bool _2365 = _2350.z > _2350.x;\n        if (_2365)\n        {\n            vec4 param_11 = _2350;\n            vec2 param_12 = _2320;\n            vec2 param_13 = _2154;\n            vec2 param_14 = _2330;\n            vec2 param_15 = _2340;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2164 > 0.5) && (_2164 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2391 = fa_dc_to_linear(param_16);\n                vec4 _13215 = tx;\n                _13215.x = _2391.x;\n                _13215.y = _2391.y;\n                _13215.z = _2391.z;\n                tx = _13215;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2312 * tex_a) * _2345.w, 0.0, 1.0)));\n        if (_2355.z > _2355.x)\n        {\n            vec4 param_17 = _2355;\n            vec2 param_18 = _2320;\n            vec2 param_19 = _2154;\n            vec2 param_20 = _2330;\n            vec2 param_21 = _2340;\n            vec4 _2435 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2164 > 1.5)\n            {\n                vec3 param_22 = _2435.xyz;\n                vec3 _2445 = fa_dc_to_srgb(param_22);\n                _2439 = _2445;\n            }\n            else\n            {\n                _2439 = _2435.xyz;\n            }\n            vec3 _2454 = (_2439 * 2.0) - vec3(1.0);\n            vec2 _2459 = _2454.xy * _2209.y;\n            vec3 _2481 = (normalize(_2237) * _2459.x) + (normalize(_2244) * _2459.y);\n            vec3 _2484 = normalize(normal);\n            normal = normalize(mix(_2484, normalize((_2484 * max(_2454.z, 0.0500000007450580596923828125)) + (_2481 - (_2484 * dot(_2484, _2481)))), vec3(clamp(_2312 * (_2365 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10445 = ix < org.x;\n    bool _10454;\n    if (!_10445)\n    {\n        _10454 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10454 = _10445;\n    }\n    bool _10462;\n    if (!_10454)\n    {\n        _10462 = iz < org.y;\n    }\n    else\n    {\n        _10462 = _10454;\n    }\n    bool _10471;\n    if (!_10462)\n    {\n        _10471 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10471 = _10462;\n    }\n    if (_10471)\n    {\n        return 0.0;\n    }\n    int _10481 = ((ix & 31) * 32) + (iz & 31);\n    int _10486 = base + (_10481 >> 2);\n    vec4 _10497 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10486 & 1023, _10486 >> 10), 0);\n    int _10500 = _10481 & 3;\n    float _10504;\n    if (_10500 == 0)\n    {\n        _10504 = _10497.x;\n    }\n    else\n    {\n        float _10512;\n        if (_10500 == 1)\n        {\n            _10512 = _10497.y;\n        }\n        else\n        {\n            float _10520;\n            if (_10500 == 2)\n            {\n                _10520 = _10497.z;\n            }\n            else\n            {\n                _10520 = _10497.w;\n            }\n            _10512 = _10520;\n        }\n        _10504 = _10512;\n    }\n    return float(y < (_10504 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10550 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10555 = _10550.xz - vec2(0.5);\n    vec2 _10558 = floor(_10555);\n    vec2 _10562 = _10555 - _10558;\n    int _10566 = int(_10558.x);\n    int _10570 = int(_10558.y);\n    int _10574 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10582 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10566;\n    int param_1 = _10570;\n    float _10590 = _10550.y;\n    float param_2 = _10590;\n    int param_3 = _10574;\n    ivec2 param_4 = _10582;\n    int _10598 = _10566 + 1;\n    int param_5 = _10598;\n    int param_6 = _10570;\n    float param_7 = _10590;\n    int param_8 = _10574;\n    ivec2 param_9 = _10582;\n    int _10612 = _10570 + 1;\n    int param_10 = _10566;\n    int param_11 = _10612;\n    float param_12 = _10590;\n    int param_13 = _10574;\n    ivec2 param_14 = _10582;\n    int param_15 = _10598;\n    int param_16 = _10612;\n    float param_17 = _10590;\n    int param_18 = _10574;\n    ivec2 param_19 = _10582;\n    float _10642 = _10562.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10642), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10642), _10562.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10232 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10242 = _10232 + vec3(dot(_10232, _10232.yzx + vec3(33.3300018310546875)));\n    return fract((_10242.x + _10242.y) * _10242.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10256 = floor(p);\n    vec2 _10259 = fract(p);\n    vec2 _10267 = (_10259 * _10259) * (vec2(3.0) - (_10259 * 2.0));\n    vec2 _10272 = mod(_10256, vec2(period));\n    vec2 _10279 = mod(_10256 + vec2(1.0), vec2(period));\n    vec2 param = _10272;\n    vec2 param_1 = vec2(_10279.x, _10272.y);\n    float _10291 = _10267.x;\n    vec2 param_2 = vec2(_10272.x, _10279.y);\n    vec2 param_3 = _10279;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10291), mix(fa_hash21(param_2), fa_hash21(param_3), _10291), _10267.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10334 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10334 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10342 = xz * 3.0;\n    vec2 _10348 = mod(floor(_10342), vec2(3840.0));\n    vec2 param = _10348 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10366 = fract(_10342) - vec2(0.5);\n    vec2 param_1 = _10348 + vec2(3.0);\n    vec2 param_2 = _10348 + vec2(29.0);\n    vec2 _10384 = _10366 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10348 + vec2(17.0);\n    float _10396 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10399 = length(_10384);\n    float _10404 = _10399 - (_10396 * 0.3499999940395355224609375);\n    return (_10384 / vec2(max(_10399, 9.9999997473787516355514526367188e-05))) * ((sin(_10404 * 70.0) * (((1.0 - _10396) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10404)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10366.x), abs(_10366.y))))) * _10334);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10658 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10658;\n    float _10662 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10662;\n    float _10666 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10666;\n    if (((_10658 <= 0.0) && (_10662 <= 0.0)) && (_10666 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10684 = 1.0 - fa_shelter(param);\n    float _10686 = wet;\n    float _10687 = _10686 * _10684;\n    wet = _10687;\n    float _10689 = snow;\n    float _10690 = _10689 * _10684;\n    snow = _10690;\n    float _10692 = pud;\n    float _10693 = _10692 * _10684;\n    pud = _10693;\n    if (((_10687 <= 0.0) && (_10690 <= 0.0)) && (_10693 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10708 = s.normal;\n    float _10712 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10708).y);\n    float _10715 = s.metallic;\n    float _10717 = 1.0 - clamp(_10715, 0.0, 1.0);\n    float _10721 = 1.0 - _10712;\n    float _10722 = wet * _10721;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10722) * _10717));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10722);\n    float _10745 = (0.300000011920928955078125 * _10722) * _10717;\n    if (_10745 > s.clearcoat)\n    {\n        s.clearcoat = _10745;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10758;\n    if (pud > 0.0)\n    {\n        _10758 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10758 = 0.0;\n    }\n    if (_10758 > 0.0)\n    {\n        vec2 _10776 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10776 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10776 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10809 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10758) * _10721;\n        if (_10809 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10809));\n            float _10824 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10824 > 0.0)\n            {\n                vec2 param_5 = _10776;\n                float param_6 = _10824;\n                float param_7 = fa_footprint;\n                vec2 _10836 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10836.x, 0.0, _10836.y) * _10809);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10809));\n            s.metallic *= (1.0 - _10809);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10809);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10809);\n            s.clearcoat = max(s.clearcoat, _10809);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10712 * 0.949999988079071044921875));\n    s.metallic *= _10721;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10712);\n    s.clearcoat *= _10721;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6477 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6485 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6488 = int(_6477);\n    int _6491 = int(_6485);\n    float _6501 = _6485 - float(_6491);\n    int _6556 = (_6488 * 9) + _6491;\n    int _6576 = ((_6488 + 1) * 9) + _6491;\n    return mix(mix(_6552[_6556], _6552[_6556 + 1], _6501), mix(_6552[_6576], _6552[_6576 + 1], _6501), _6477 - float(_6488));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13023 = false;\n    float _13024 = 1.0;\n    float _13025 = 1.0;\n    float _13026 = 1.0;\n    float _13027 = 0.0;\n    float _13028 = 0.0;\n    float _13029 = 0.0;\n    float _13030 = 0.0;\n    float _13032 = 1.0;\n    bool _13033 = false;\n    vec3 _13034 = vec3(0.0);\n    float _13035 = 1.0;\n    float _13036 = 1.0;\n    float _13037 = 1.0;\n    float _13038 = 0.0;\n    float _13039 = 0.0;\n    vec3 _13040 = vec3(1.0, 0.0, 0.0);\n    vec3 _13041 = vec3(0.0, 0.0, 1.0);\n    float _13042 = 1.0;\n    float _13043 = 1.0;\n    bool _13044 = false;\n    float _13045 = 0.0;\n    vec3 _13046 = vec3(1.0, 0.0, 0.0);\n    float _13047 = 0.0;\n    float _13048 = 0.0;\n    vec3 _13049 = vec3(1.0);\n    float _13050 = 0.0;\n    float _6635 = clamp(s.specular, 0.0, 1.0);\n    float _6639 = clamp(s.ior, 1.0, 3.0);\n    bool _6644 = (_6635 != 1.0) || (_6639 != 1.5);\n    bool _6652;\n    if (!_6644)\n    {\n        _6652 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6652 = _6644;\n    }\n    if (_6652)\n    {\n        float _6660 = (_6639 - 1.0) / (_6639 + 1.0);\n        f0 = mix(min(vec3(_6660 * _6660) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6635, s.albedo, vec3(metallic));\n        _13024 = mix(_6635, 1.0, metallic);\n        _13023 = true;\n    }\n    float _6687 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6687 > 0.0)\n    {\n        float _6695 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13027 = _6687;\n        _13028 = _6695;\n        float _6702 = _6695 * _6695;\n        _13029 = _6702;\n        _13030 = _6702 * _6702;\n        float _6714 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13032 = _6714;\n        _13025 = 1.0 - (_6687 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6714, 0.0, 1.0), 5.0))));\n        _13023 = true;\n    }\n    vec3 _6733 = max(s.sheen_color, vec3(0.0));\n    float _6742 = max(_6733.x, max(_6733.y, _6733.z));\n    if (_6742 > 0.0)\n    {\n        float _6750 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13033 = true;\n        _13034 = _6733;\n        _13035 = _6750;\n        _13036 = _6750 * _6750;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6750;\n        float _6767 = fa_sheen_albedo(param, param_1);\n        _13038 = _6767;\n        _13037 = 1.0 - min(_6742 * _6767, 1.0);\n        _13023 = true;\n    }\n    _13026 = _13025 * _13037;\n    float _6786 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6786 != 0.0)\n    {\n        vec3 _6801 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6801;\n        if (dot(_6801, _6801) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6817 = t;\n        vec3 _6818 = normalize(_6817);\n        t = _6818;\n        vec3 _6843 = normalize((_6818 * cos(s.anisotropy_rotation)) + ((cross(n, _6818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13040 = _6843;\n        _13041 = cross(n, _6843);\n        float _6853 = roughness * roughness;\n        float _6859 = mix(_6853, 1.0, _6786 * _6786);\n        bool _6861 = _6786 > 0.0;\n        _13042 = _6861 ? _6859 : _6853;\n        _13043 = _6861 ? _6853 : _6859;\n        _13039 = _6786;\n        _13023 = true;\n    }\n    float _6878 = clamp(s.hair, 0.0, 1.0);\n    if (_6878 > 0.0)\n    {\n        vec3 _6893 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6893;\n        if (dot(_6893, _6893) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6904 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6904.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6904.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6904.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6908 = t_1;\n        vec3 _6909 = normalize(_6908);\n        t_1 = _6909;\n        vec3 _6918 = cross(n, _6909) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13046 = normalize((t_1 * s.hair_flow.x) + (_6918 * s.hair_flow.y));\n        }\n        else\n        {\n            _13046 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6918 * sin(s.anisotropy_rotation)));\n        }\n        _13044 = true;\n        _13045 = _6878;\n        _13047 = clamp(s.hair_shift, -1.0, 1.0);\n        _13048 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13049 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13050 = clamp(s.hair_wrap, 0.0, 1.0) * _6878;\n        _13023 = true;\n    }\n    return FaLayers(_13023, _13024, _13025, _13026, _13027, _13028, _13029, _13030, i.world_normal, _13032, _13033, _13034, _13035, _13036, _13037, _13038, _13039, _13040, _13041, _13042, _13043, _13044, _13045, _13046, _13047, _13048, _13049, _13050);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5637 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5637;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6289 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6294 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6289 > 0.0005000000237487256526947021484375)\n    {\n        if (_6294)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6289;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6289;\n        }\n    }\n    bool _6344 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6344)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6375 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6375)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6294 || _6344) || _6375)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5657 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5660 = _5657.x;\n    float _5662 = _5657.z;\n    vec2 e = vec2(_5660, _5662);\n    if (_5657.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5662)) * ((_5660 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5660)) * ((_5662 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10924 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10929 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10934 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10939 = fa_light_texel(param_3);\n    bool _10942 = _10939.z < 0.5;\n    bool _10950;\n    if (!_10942)\n    {\n        _10950 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10950 = _10942;\n    }\n    if (_10950)\n    {\n        return vec3(0.0);\n    }\n    float _10957 = max(_10924.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10960 = _10929.xyz;\n    vec3 _10964 = _10924.xyz;\n    vec3 _10968 = (fa_world_pos - _10964) / vec3(_10957);\n    vec3 _10977 = min(_10968 + vec3(0.5), (_10960 - vec3(0.5)) - _10968);\n    float _10986 = min(_10977.x, min(_10977.y, _10977.z));\n    if (!(_10986 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11001 = _10960 - vec3(1.0);\n    vec3 _11002 = clamp(_10968, vec3(0.0), _11001);\n    vec3 _11010 = min(floor(_11002), max(_10960 - vec3(2.0), vec3(0.0)));\n    vec3 _11014 = _11002 - _11010;\n    vec3 _11025 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10957));\n    int _11030 = int(_10934.y + 0.5);\n    float _11035 = 0.3257350027561187744140625 * n.y;\n    float _11039 = 0.3257350027561187744140625 * n.z;\n    float _11043 = 0.3257350027561187744140625 * n.x;\n    float _11050 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11057 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11066 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11073 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11086 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11093 = 8 + int(_10939.w);\n    float _11120;\n    float _11133;\n    float _11147;\n    for (int k = 0; k < _11093; k++)\n    {\n        float _11106 = float(k & 1);\n        float _11110 = float((k >> 1) & 1);\n        float _11114 = float((k >> 2) & 1);\n        if (_11106 > 0.5)\n        {\n            _11120 = _11014.x;\n        }\n        else\n        {\n            _11120 = 1.0 - _11014.x;\n        }\n        if (_11110 > 0.5)\n        {\n            _11133 = _11014.y;\n        }\n        else\n        {\n            _11133 = 1.0 - _11014.y;\n        }\n        if (_11114 > 0.5)\n        {\n            _11147 = _11014.z;\n        }\n        else\n        {\n            _11147 = 1.0 - _11014.z;\n        }\n        float _11157 = (_11120 * _11133) * _11147;\n        if (!(_11157 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11170 = min(_11010 + vec3(_11106, _11110, _11114), _11001);\n        int _11190 = int(((_10934.x + _11170.x) + (_10929.x * (_11170.y + (_10929.y * _11170.z)))) + 0.5);\n        vec2 _11204 = vec2(float(_11190 % _11030) * 10.0, 1024.0 + (float(_11190 / _11030) * 11.0));\n        vec2 param_4 = _11204 + vec2(9.5, 10.5);\n        vec4 _11212 = fa_gi_fetch(param_4);\n        bool _11215 = _11212.y < 0.5;\n        bool _11224;\n        if (!_11215)\n        {\n            _11224 = _11212.x > _10939.y;\n        }\n        else\n        {\n            _11224 = _11215;\n        }\n        if (_11224)\n        {\n            continue;\n        }\n        vec3 _11236 = _11025 - (_10964 + (_11170 * _10957));\n        float _11239 = length(_11236);\n        vec3 _11245 = _11236 / vec3(max(_11239, 9.9999997473787516355514526367188e-05));\n        float _11255 = max(9.9999997473787516355514526367188e-05, (dot(-_11245, n) + 1.0) * 0.5);\n        float w = _11157 * (_11255 * _11255);\n        vec3 param_5 = _11245;\n        vec2 param_6 = (_11204 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11274 = fa_gi_fetch(param_6);\n        float _11281 = _11239 / max(_10934.z, 9.9999997473787516355514526367188e-05);\n        float _11284 = _11274.x;\n        if (_11281 > _11284)\n        {\n            float _11297 = max(_11274.y - (_11284 * _11284), 0.0);\n            float _11302 = _11281 - _11284;\n            float _11311 = _11297 / max(_11297 + (_11302 * _11302), 9.9999999600419720025001879548654e-13);\n            w *= ((_11311 * _11311) * _11311);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11204 + vec2(0.5, 10.5);\n        vec2 param_8 = _11204 + vec2(1.5, 10.5);\n        vec2 param_9 = _11204 + vec2(2.5, 10.5);\n        vec2 param_10 = _11204 + vec2(3.5, 10.5);\n        vec2 param_11 = _11204 + vec2(4.5, 10.5);\n        vec2 param_12 = _11204 + vec2(5.5, 10.5);\n        vec2 param_13 = _11204 + vec2(6.5, 10.5);\n        vec2 param_14 = _11204 + vec2(7.5, 10.5);\n        vec2 param_15 = _11204 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11035)) + (fa_gi_fetch(param_9).xyz * _11039)) + (fa_gi_fetch(param_10).xyz * _11043)) + (fa_gi_fetch(param_11).xyz * _11050)) + (fa_gi_fetch(param_12).xyz * _11057)) + (fa_gi_fetch(param_13).xyz * _11066)) + (fa_gi_fetch(param_14).xyz * _11073)) + (fa_gi_fetch(param_15).xyz * _11086)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10986 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11435;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11435 = _10939.x;\n    }\n    else\n    {\n        _11435 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10934.w * _11435);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11456 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11464;\n    if (_11456)\n    {\n        _11464 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11464 = _11456;\n    }\n    vec4 _11465;\n    if (_11464)\n    {\n        _11465 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11465 = fa_mesh_fs_params[0];\n    }\n    vec3 _11477 = normalize(_11465.xyz - fa_world_pos);\n    int _11482 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11487 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11487) && (k < 8); k++)\n    {\n        int param = _11482 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11477;\n        vec3 _11512 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11517 = param_3 * left;\n        acc += (_11512 * _11517);\n        left -= _11517;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11546 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11546;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11587 = vec4(fa_world_pos, 1.0);\n        vec2 _11606 = vec2(dot(fa_mesh_fs_params[26], _11587), dot(fa_mesh_fs_params[27], _11587)) / vec2(max(dot(fa_mesh_fs_params[28], _11587), 9.9999997473787516355514526367188e-05));\n        float _11615;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11615 = (_11606.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11615 = 0.5 - (_11606.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11606.x * 0.5) + 0.5, _11615) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (fa_mesh_fs_params[53].y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) != 0;\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    int param = li;\n    if (!fa_light_reaches(param))\n    {\n        return 0.0;\n    }\n    float _8472;\n    if (fa_lm.z > 0.5)\n    {\n        _8472 = 0.0;\n    }\n    else\n    {\n        _8472 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8482 = _8472 < 1.0;\n    bool _8488;\n    if (_8482)\n    {\n        int param_1 = li;\n        _8488 = fa_light_baked(param_1);\n    }\n    else\n    {\n        _8488 = _8482;\n    }\n    return _8488 ? _8472 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8743 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8749;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8749 = normalize(_8743);\n    }\n    else\n    {\n        _8749 = normalize(_8743 - world_pos);\n    }\n    vec3 _8764;\n    if (dot(gn, _8749) < 0.0)\n    {\n        _8764 = -gn;\n    }\n    else\n    {\n        _8764 = gn;\n    }\n    return _8764;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1064 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1077 = (c - (ru * hx)) - p;\n        vec3 _1083 = ru * (2.0 * hx);\n        float _1089 = max(dot(_1083, _1083), 9.9999999392252902907785028219223e-09);\n        float _1093 = dot(_1077, _1083);\n        float t = clamp((-_1093) / _1089, 0.0, 1.0);\n        if (_1064)\n        {\n            float _1108 = dot(r, _1083);\n            float _1114 = _1089 - (_1108 * _1108);\n            if (abs(_1114) > (9.9999997473787516355514526367188e-06 * _1089))\n            {\n                t = clamp(((dot(r, _1077) * _1108) - _1093) / _1114, 0.0, 1.0);\n            }\n        }\n        return (p + _1077) + (_1083 * t);\n    }\n    vec3 q = p;\n    float _1146 = dot(r, axis);\n    bool _1154;\n    if (_1064)\n    {\n        _1154 = abs(_1146) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1154 = _1064;\n    }\n    if (_1154)\n    {\n        float _1164 = dot(c - p, axis) / _1146;\n        if (_1164 > 0.0)\n        {\n            q = p + (r * _1164);\n        }\n    }\n    vec3 _1177 = q - c;\n    vec2 xy = vec2(dot(_1177, ru), dot(_1177, uu));\n    if (shape > 0.5)\n    {\n        float _1192 = length(xy);\n        if (_1192 > hx)\n        {\n            xy *= (hx / _1192);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _725 = abs(d);\n    float _727 = _725.x;\n    float _729 = _725.y;\n    bool _730 = _727 >= _729;\n    bool _738;\n    if (_730)\n    {\n        _738 = _727 >= _725.z;\n    }\n    else\n    {\n        _738 = _730;\n    }\n    int _739;\n    if (_738)\n    {\n        _739 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _753;\n        if (_729 >= _725.z)\n        {\n            _753 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _753 = (d.z > 0.0) ? 4 : 5;\n        }\n        _739 = _753;\n    }\n    return _739;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _984 = dot(d, right);\n    float _988 = dot(d, up);\n    float _999;\n    if (((_984 * _984) + (_988 * _988)) > 1.0000000133514319600180897396058e-10)\n    {\n        _999 = atan(_988, _984) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _999 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_999 - floor(_999)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1230 = fa_light_base(param);\n    bool _1234 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1230;\n    vec4 _1238 = fa_light_texel(param_1);\n    int param_2 = _1230 + 1;\n    vec4 _1243 = fa_light_texel(param_2);\n    float _1246 = _1243.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1258 = _1234 && (_1246 > 2.5);\n    fa_light_is_area = _1258;\n    bool _1260 = _1246 < 0.5;\n    vec3 l;\n    if (_1260)\n    {\n        l = normalize(_1238.xyz);\n        if (_1234)\n        {\n            int param_3 = _1230 + 6;\n            vec4 _1274 = fa_light_texel(param_3);\n            if (_1274.z > 0.5)\n            {\n                int param_4 = _1230 + 4;\n                vec4 _1284 = fa_light_texel(param_4);\n                int param_5 = _1230 + 5;\n                vec4 _1289 = fa_light_texel(param_5);\n                vec2 param_6 = _1274.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1284.xyz) * _1284.w, (-dot(world_pos, _1289.xyz)) * _1289.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1319 = _1238.xyz;\n        vec3 _1321 = _1319 - world_pos;\n        vec3 to_light = _1321;\n        float _1324 = length(_1321);\n        float reach = _1324;\n        bool front = true;\n        if (_1258)\n        {\n            int param_8 = _1230 + 7;\n            reach = max(_1324 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1230 + 4;\n            vec4 _1347 = fa_light_texel(param_9);\n            int param_10 = _1230 + 5;\n            vec4 _1352 = fa_light_texel(param_10);\n            int param_11 = _1230 + 6;\n            vec4 _1357 = fa_light_texel(param_11);\n            float _1358 = _1357.w;\n            int param_12 = _1230 + 2;\n            vec3 _1365 = normalize(fa_light_texel(param_12).xyz);\n            bool _1367 = _1358 > 1.5;\n            bool _1375;\n            if (!_1367)\n            {\n                _1375 = dot(_1365, to_light) < 0.0;\n            }\n            else\n            {\n                _1375 = _1367;\n            }\n            front = _1375;\n            vec3 r = vec3(0.0);\n            bool _1382 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1393;\n            if (_1382)\n            {\n                _1393 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1393 = _1382;\n            }\n            vec4 _1394;\n            if (_1393)\n            {\n                _1394 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1394 = fa_mesh_fs_params[0];\n            }\n            vec3 _1407 = _1394.xyz - world_pos;\n            bool _1411 = dot(n, n) > 0.5;\n            bool _1419;\n            if (_1411)\n            {\n                _1419 = dot(_1407, _1407) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1419 = _1411;\n            }\n            if (_1419)\n            {\n                r = reflect(-normalize(_1407), normalize(n));\n            }\n            vec3 param_13 = _1319;\n            vec3 param_14 = _1365;\n            vec3 param_15 = _1347.xyz;\n            vec3 param_16 = _1352.xyz;\n            float param_17 = _1347.w;\n            float param_18 = _1352.w;\n            float param_19 = _1358;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1455 = length(to_light);\n        dist = _1455;\n        l = to_light / vec3(max(_1455, 9.9999997473787516355514526367188e-05));\n        float _1469 = reach / max(_1238.w, 0.001000000047497451305389404296875);\n        float _1475 = clamp(1.0 - (_1469 * _1469), 0.0, 1.0);\n        float _1477;\n        if (front)\n        {\n            _1477 = _1475 * _1475;\n        }\n        else\n        {\n            _1477 = 0.0;\n        }\n        atten = _1477;\n        bool _1488 = _1246 < 2.5;\n        if ((_1246 > 1.5) && _1488)\n        {\n            int param_22 = _1230 + 2;\n            vec4 _1496 = fa_light_texel(param_22);\n            float _1506 = _1496.w;\n            int param_23 = _1230 + 3;\n            vec4 _1511 = fa_light_texel(param_23);\n            float _1512 = _1511.x;\n            float cos_inner = _1512;\n            if (_1512 > 1.5)\n            {\n                cos_inner = mix(_1506, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1506, cos_inner, dot(-l, normalize(_1496.xyz)));\n        }\n        if (_1234 && (_1246 < 1.5))\n        {\n            int param_24 = _1230 + 6;\n            vec4 _1536 = fa_light_texel(param_24);\n            if (_1536.z > 0.5)\n            {\n                vec3 _1544 = -to_light;\n                int param_25 = _1230 + 4;\n                int param_26 = _1230 + 5;\n                vec3 _1558 = fa_light_texel(param_25).xyz;\n                vec3 _1562 = fa_light_texel(param_26).xyz;\n                vec3 _1571 = vec3(dot(_1544, _1558), dot(_1544, _1562), dot(_1544, cross(_1558, _1562)));\n                vec3 param_27 = _1571;\n                int _1575 = fa_cube_face(param_27);\n                int param_28 = _1575;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1602 = vec2(dot(_1571, cross(param_29, param_30)), dot(_1571, param_30)) / vec2(max(dot(_1571, param_29), 9.9999997473787516355514526367188e-05));\n                int _1606 = _1575 / 3;\n                vec2 param_31 = _1536.xy + (vec2(float(_1575 - (_1606 * 3)), float(_1606)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1602.x), 0.5 - (0.5 * _1602.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1230 + 7;\n            vec4 _1636 = fa_light_texel(param_33);\n            if (_1636.z > 0.5)\n            {\n                int param_34 = _1230 + 2;\n                int param_35 = _1230 + 4;\n                int param_36 = _1230 + 5;\n                vec2 param_37 = _1636.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1234 && _1488)\n            {\n                int param_42 = _1230 + 6;\n                vec4 _1683 = fa_light_texel(param_42);\n                int param_43 = _1230 + 7;\n                vec4 _1688 = fa_light_texel(param_43);\n                bool _1691 = _1683.z > 0.5;\n                bool _1698;\n                if (!_1691)\n                {\n                    _1698 = _1688.z > 0.5;\n                }\n                else\n                {\n                    _1698 = _1691;\n                }\n                if (_1698)\n                {\n                    int param_44 = _1230 + 2;\n                    vec4 _1705 = fa_light_texel(param_44);\n                    vec3 _1709 = normalize(_1705.xyz);\n                    int param_45 = _1230 + 4;\n                    vec4 _1714 = fa_light_texel(param_45);\n                    int param_46 = _1230 + 5;\n                    vec4 _1719 = fa_light_texel(param_46);\n                    if (_1691)\n                    {\n                        vec3 _1727 = -to_light;\n                        float _1734 = _1705.w;\n                        float _1750 = 0.5 / max(dot(_1727, _1709) * (sqrt(max(1.0 - (_1734 * _1734), 0.0)) / max(_1734, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1683.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1727, _1714.xyz) * _1750), 0.5 - (dot(_1727, _1719.xyz) * _1750));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1688.z > 0.5)\n                    {\n                        vec2 param_49 = _1688.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1709;\n                        vec3 param_52 = _1714.xyz;\n                        vec3 param_53 = _1719.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13011 = _1243.xyz * atten;\n    if (_1234)\n    {\n        _13011 *= fa_light_tint;\n    }\n    int _1819;\n    if (_1260)\n    {\n        _1819 = 0;\n    }\n    else\n    {\n        _1819 = ((_1246 > 1.5) && (_1246 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13011, atten, 1.0, dist, _1819);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2563;\n    if (i == 0)\n    {\n        _2563 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2581;\n        if (i == 1)\n        {\n            _2581 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2589;\n            if (i == 2)\n            {\n                _2589 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2589 = fa_shadows[24].w;\n            }\n            _2581 = _2589;\n        }\n        _2563 = _2581;\n    }\n    return _2563;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3032 = fa_vsm_texel(param);\n    int _3035 = entry & 3;\n    float _3038;\n    if (_3035 == 0)\n    {\n        _3038 = _3032.x;\n    }\n    else\n    {\n        float _3046;\n        if (_3035 == 1)\n        {\n            _3046 = _3032.y;\n        }\n        else\n        {\n            float _3054;\n            if (_3035 == 2)\n            {\n                _3054 = _3032.z;\n            }\n            else\n            {\n                _3054 = _3032.w;\n            }\n            _3046 = _3054;\n        }\n        _3038 = _3046;\n    }\n    return _3038;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3081 = 0.125 * exp2(float(level));\n    float _3087 = exp2(float(got - level));\n    float _3110 = _3081 * _3087;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3081)) + vec2(0.5))) / vec2(_3087)) * _3110), _3110, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3129 = 0.125 * exp2(float(level));\n    vec2 _3138 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3129));\n    float _3140 = _3138.x;\n    bool _3141 = _3140 < 0.0;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3138.y < 0.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3140 >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    bool _3162;\n    if (!_3155)\n    {\n        _3162 = _3138.y >= 64.0;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3178 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3138)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3178.y * 64) + _3178.x;\n    float _3190 = fa_vsm_entry(param, param_1);\n    if (_3190 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3202 = (int(_3190 + 0.5) >> 14) & 15;\n    if (_3202 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3202;\n        vec2 param_4 = _3138;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3190);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3138 * _3129), _3129, _3190);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3239 = int(found.w + 0.5);\n    int _3247 = (_3239 & 16383) - 1;\n    int _3253 = int(fa_shadows[44].w + 0.5);\n    float _3257 = found.z * 0.0078125;\n    float _3262;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3262 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3262 = found.z * 0.01171875;\n    }\n    float _3275 = _3262 * b.z;\n    int _3301 = _3247 / _3253;\n    vec2 _3312 = vec2(float(_3247 - (_3301 * _3253)), float(_3301)) * 136.0;\n    uv = ((_3312 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3275)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3312 + vec2(0.5)) / fa_shadows[46].xy, (_3312 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3346 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3351;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3351 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3351 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3275)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3351 * (1.0 + (0.5 * b.w))) / _3346), _3257, _3346, ((_3257 * min(b.w, 3.0)) * 0.5) / _3346);\n    fa_vsm_fresh = float(_3239 >> 18);\n    return (_3239 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2879 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2884 = clamp(dot(n, l), 0.0, 1.0);\n    float _2890 = sqrt(1.0 - (_2884 * _2884));\n    float _2898 = min(_2890 / max(_2884, 0.20000000298023223876953125), 4.0);\n    float _2903;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2903 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2903 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2928 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2903 * _2890)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2928.xy;\n    z = vec4(0.0);\n    float _2936 = _2928.x;\n    bool _2939 = _2936 < rect.x;\n    bool _2948;\n    if (!_2939)\n    {\n        _2948 = _2936 > rect.z;\n    }\n    else\n    {\n        _2948 = _2939;\n    }\n    bool _2957;\n    if (!_2948)\n    {\n        _2957 = _2928.y < rect.y;\n    }\n    else\n    {\n        _2957 = _2948;\n    }\n    bool _2966;\n    if (!_2957)\n    {\n        _2966 = _2928.y > rect.w;\n    }\n    else\n    {\n        _2966 = _2957;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2928.z > 1.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return false;\n    }\n    float _2982;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2982 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2982 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2928.z - ((_2982 * (1.0 + (0.5 * _2898))) / _2879), fa_shadows[ci * 1 + 20].x, _2879, ((fa_shadows[ci * 1 + 20].x * min(_2898, 3.0)) * 0.5) / _2879);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2622 = fa_shadow_depth(param, param_1);\n    float _2626;\n    if (conv.x < 0.5)\n    {\n        _2626 = _2622;\n    }\n    else\n    {\n        _2626 = (conv.y * conv.z) / (conv.z - (_2622 * (conv.z - conv.y)));\n    }\n    return _2626;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2524;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2524 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2524 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2524, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2672 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2678 = vec2(cos(_2672), sin(_2672));\n    vec2 dir = _2678;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2687;\n        if (k < 0.0)\n        {\n            _2687 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2687 = k;\n        }\n        float _2710 = clamp((_2687 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2728 = sqrt((float(i) + 0.5) * 0.0625) * _2710;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2728));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2742 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2742 < (zr - (_2728 * plane)))\n            {\n                sum += _2742;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2770 = sum / cnt;\n        float _2780;\n        if (k < 0.0)\n        {\n            _2780 = (-k) / max(_2770, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2780 = k;\n        }\n        fa_shadow_want = ((max(zr - _2770, 0.0) * unit) * _2780) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2678;\n    }\n    float lit = 0.0;\n    int _2814 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2814; i_1++)\n    {\n        float _2833 = sqrt((float(i_1) + 0.5) / float(_2814)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2833));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2833 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2814);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4335 = int(fa_shadows[25].x + 0.5);\n    if (_4335 < 1)\n    {\n        return 1.0;\n    }\n    bool _4344 = fa_shadows[29].y > 0.5;\n    float _4354 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4357;\n    if (_4344)\n    {\n        _4357 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4335 - 1;\n        _4357 = fa_shadow_split_at(param);\n    }\n    if (_4354 > _4357)\n    {\n        return 1.0;\n    }\n    int _4379 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4344)\n    {\n        int _4396 = int(fa_shadows[45].w + 0.5);\n        float _4411 = log2(max(((fa_shadows[45].x * _4354) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4416 = clamp(int(floor(_4411)), 0, _4396);\n        own = _4416;\n        if (((fa_shadows[25].y > 0.0) && (_4411 > 0.0)) && (_4416 < _4396))\n        {\n            t = clamp((fract(_4411) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4441 = (_4379 == 2) && (own < _4396);\n        wide = _4441;\n        int _4443;\n        if (_4441)\n        {\n            _4443 = min((own + 2), _4396);\n        }\n        else\n        {\n            _4443 = own;\n        }\n        m = _4443;\n        end = _4396 + 1;\n        tries = _4396 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4459 = _4335 > 1;\n        bool _4466;\n        if (_4459)\n        {\n            _4466 = _4354 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4466 = _4459;\n        }\n        if (_4466)\n        {\n            m = 1;\n        }\n        bool _4470 = _4335 > 2;\n        bool _4477;\n        if (_4470)\n        {\n            _4477 = _4354 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4477 = _4470;\n        }\n        if (_4477)\n        {\n            m = 2;\n        }\n        bool _4481 = _4335 > 3;\n        bool _4488;\n        if (_4481)\n        {\n            _4488 = _4354 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4488 = _4481;\n        }\n        if (_4488)\n        {\n            m = 3;\n        }\n        int _4492 = min(_4335, 4);\n        end = _4492;\n        tries = _4492;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4344)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4528 = clamp(dot(n, l), 0.0, 1.0);\n        float _4534 = sqrt(1.0 - (_4528 * _4528));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4534, min(_4534 / max(_4528, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4627;\n    int _4698;\n    float _4726;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4344)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4581 = fa_vsm_page_at(param_1, param_2);\n            float _4583 = _4581.w;\n            bool _4584 = _4583 >= 0.0;\n            has = _4584;\n            none = (_4583 > (-1.5)) && (!_4584);\n            if (_4584)\n            {\n                vec4 param_3 = _4581;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4604 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4604;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4620 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4620;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4627 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4627 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4379;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4627;\n            float _4669 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4669;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4698 = end;\n            }\n            else\n            {\n                _4698 = m + 1;\n            }\n            m = _4698;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4344)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4726 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4726 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4745 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4726, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4354 - (fa_shadow_split_at(param_29) - _4745)) / _4745, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4344)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4344)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4794 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4354 - (fa_shadows[24].x - _4794)) / _4794, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4815;\n        if ((found + 1) < _4335)\n        {\n            _4815 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4815 = 1.0;\n        }\n        s = mix(s, _4815, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4987 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4993;\n    if (_4987)\n    {\n        _4993 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4993 = _4987;\n    }\n    if (_4993)\n    {\n        float _5007 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5015 = vec4(fa_world_pos, 1.0);\n        float _5021 = dot(fa_mesh_fs_params[28], _5015);\n        if (_5021 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5040 = vec2(dot(fa_mesh_fs_params[26], _5015), dot(fa_mesh_fs_params[27], _5015)) / vec2(_5021);\n            float _5045 = (_5040.x * 0.5) + 0.5;\n            float _5049;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5049 = (_5040.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5049 = 0.5 - (_5040.y * 0.5);\n            }\n            bool _5065 = _5045 >= 0.0;\n            bool _5071;\n            if (_5065)\n            {\n                _5071 = _5045 < 1.0;\n            }\n            else\n            {\n                _5071 = _5065;\n            }\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5049 >= 0.0;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5049 < 1.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            if (_5083)\n            {\n                vec4 _5108 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5045, _5049) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5111 = _5108.w > 0.5;\n                bool _5127;\n                if (_5111)\n                {\n                    _5127 = abs(_5007 - _5108.x) <= (((0.00200000009499490261077880859375 * _5007) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5127 = _5111;\n                }\n                if (_5127)\n                {\n                    rt_hit = true;\n                    rt_vis = _5108.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5134 = !rt_hit;\n    bool _5141;\n    if (!_5134)\n    {\n        _5141 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5141 = _5134;\n    }\n    if (_5141)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5150 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5150;\n    }\n    if (rt_hit)\n    {\n        float _5157;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5157 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5157 = rt_vis;\n        }\n        return _5157;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5180 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5183 = _5180.w > 0.5;\n    bool _5193;\n    if (_5183)\n    {\n        _5193 = abs(d - _5180.x) <= tol;\n    }\n    else\n    {\n        _5193 = _5183;\n    }\n    if (_5193)\n    {\n        best = min(best, mod(floor(_5180.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3410 = int(face.y + 0.5);\n    int _3421 = 32 >> _3410;\n    int _3424 = 32 >> ((want < _3410) ? _3410 : want);\n    int n = _3424;\n    vec2 _3436 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3448 = ivec2(clamp(floor(_3436 * float(_3424)), vec2(0.0), vec2(float(_3424 - 1))));\n    ivec2 page = _3448;\n    int _3466 = (((((_3421 * _3421) - (_3424 * _3424)) * 4) / 3) + (_3448.y * _3424)) + _3448.x;\n    int param = int(face.x + 0.5) + (_3466 >> 2);\n    vec4 _3476 = fa_light_texel(param);\n    int _3479 = _3466 & 3;\n    float _3483;\n    if (_3479 == 0)\n    {\n        _3483 = _3476.x;\n    }\n    else\n    {\n        float _3491;\n        if (_3479 == 1)\n        {\n            _3491 = _3476.y;\n        }\n        else\n        {\n            float _3499;\n            if (_3479 == 2)\n            {\n                _3499 = _3476.z;\n            }\n            else\n            {\n                _3499 = _3476.w;\n            }\n            _3491 = _3499;\n        }\n        _3483 = _3491;\n    }\n    if (_3483 < 0.5)\n    {\n        return -1;\n    }\n    int _3518 = int(_3483 + 0.5);\n    int _3522 = (_3518 >> 14) & 15;\n    int _3524 = 32 >> _3522;\n    n = _3524;\n    float _3527 = float(_3524);\n    page = ivec2(clamp(floor(_3436 * _3527), vec2(0.0), vec2(float(_3524 - 1))));\n    int _3539 = (_3518 & 16383) - 1;\n    int _3544 = int(fa_shadows[44].w + 0.5);\n    float _3555 = ((2.0 * face.z) * q.z) / (_3527 * 128.0);\n    float _3560;\n    if (biases.y > 0.0)\n    {\n        _3560 = biases.y;\n    }\n    else\n    {\n        _3560 = 1.5 * _3555;\n    }\n    vec3 _3574 = q + (dq * _3560);\n    float _3582 = _3574.z;\n    int _3602 = _3539 / _3544;\n    vec2 _3612 = vec2(float(_3539 - (_3602 * _3544)), float(_3602)) * 136.0;\n    uv = ((_3612 + vec2(4.0)) + clamp(((((_3574.xy / vec2((2.0 * face.z) * max(_3582, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3612 + vec2(0.5)) / fa_shadows[46].xy, (_3612 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3642;\n    if (biases.x > 0.0)\n    {\n        _3642 = biases.x;\n    }\n    else\n    {\n        _3642 = 1.5 * _3555;\n    }\n    z = vec4(_3582 - (_3642 * (1.0 + (0.5 * biases.z))), _3555, (_3555 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3518 >> 18);\n    return _3522;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3676 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3696 = fa_light_texel(param);\n    float _3697 = _3696.x;\n    if (_3697 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3706 = int(_3697 + 0.5);\n    int param_1 = _3706;\n    vec4 _3710 = fa_light_texel(param_1);\n    int param_2 = _3706 + 1;\n    vec4 _3715 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3718 = _3710.y;\n    if (_3718 > 0.0)\n    {\n        float _3735 = 1.0 - smoothstep(0.75 * _3718, _3718, length(world - fa_shadows[27].xyz));\n        fade = _3735;\n        if (_3735 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3743 = _3710.x;\n    bool _3744 = _3743 > 2.5;\n    int face = 0;\n    bool _3748 = _3743 > 3.5;\n    bool _3760;\n    if (!_3748)\n    {\n        bool _3753 = !_3744;\n        bool _3759;\n        if (_3753)\n        {\n            _3759 = _3743 > 1.5;\n        }\n        else\n        {\n            _3759 = _3753;\n        }\n        _3760 = _3759;\n    }\n    else\n    {\n        _3760 = _3748;\n    }\n    if (_3760)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3774 = clamp(dot(n, l), 0.0, 1.0);\n    float _3780 = sqrt(1.0 - (_3774 * _3774));\n    int _3785 = int(_3710.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3744)\n    {\n        int param_4 = _3706 + 2;\n        vec4 _3804 = fa_light_texel(param_4);\n        int param_5 = (_3706 + 3) + face;\n        vec4 _3811 = fa_light_texel(param_5);\n        if (_3811.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3822 = world - lpos;\n        vec3 axis;\n        if (_3748)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3822;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3780;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3706 + 4;\n            vec3 _3852 = fa_light_texel(param_12).xyz;\n            int param_13 = _3706 + 5;\n            vec3 _3858 = fa_light_texel(param_13).xyz;\n            int param_14 = _3706 + 6;\n            vec3 _3864 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3822, _3852), dot(_3822, _3858), dot(_3822, _3864));\n            vec3 _3884 = vec3(dot(n, _3852), dot(n, _3858), dot(n, _3864));\n            axis = _3884;\n            dq = _3884 * _3780;\n        }\n        planes = _3804.xy;\n        bool _3894 = q.z < _3804.x;\n        bool _3903;\n        if (!_3894)\n        {\n            _3903 = q.z > planes.y;\n        }\n        else\n        {\n            _3903 = _3894;\n        }\n        bool _3916;\n        if (!_3903)\n        {\n            _3916 = abs(q.x) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3916 = _3903;\n        }\n        bool _3929;\n        if (!_3916)\n        {\n            _3929 = abs(q.y) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3929 = _3916;\n        }\n        if (_3929)\n        {\n            return 1.0;\n        }\n        float _3936 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3715.xy, min(sqrt(1.0 - (_3936 * _3936)) / max(abs(dot(n, _3822)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3811.xy, _3804.w, 0.0);\n        int _4009 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3804.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3715.z)), int(_3811.z + 0.5), 5);\n        own = _4009;\n        bool _4014 = (_3785 == 2) && (_4009 < 5);\n        wide = _4014;\n        tries = _4014 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4023 = (_3706 + 2) + (face * 6);\n        int param_15 = _4023;\n        int param_16 = _4023 + 1;\n        int param_17 = _4023 + 3;\n        vec4 _4037 = fa_light_texel(param_17);\n        int param_18 = _4023 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4023 + 5;\n        vec4 _4046 = fa_light_texel(param_19);\n        float _4058 = _4046.x * max(dot(_4037, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4075 = clamp(dot(n, _4037.xyz), -1.0, 1.0);\n        float _4094 = min(sqrt(1.0 - (_4075 * _4075)) / max(abs(dot(n, world - lpos)) / max(dot(_4037, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4097 = _3715.y;\n        float _4099;\n        if (_4097 > 0.0)\n        {\n            _4099 = _4097;\n        }\n        else\n        {\n            _4099 = 1.5 * _4058;\n        }\n        vec4 _4119 = vec4(world + (n * (_4099 * _3780)), 1.0);\n        float _4123 = dot(_4037, _4119);\n        if (_4123 < _4046.y)\n        {\n            return 1.0;\n        }\n        vec2 _4140 = vec2(dot(fa_light_texel(param_15), _4119), dot(fa_light_texel(param_16), _4119)) / vec2(_4123);\n        uv = _4140;\n        bool _4145 = _4140.x < rect.x;\n        bool _4154;\n        if (!_4145)\n        {\n            _4154 = uv.x > rect.z;\n        }\n        else\n        {\n            _4154 = _4145;\n        }\n        bool _4163;\n        if (!_4154)\n        {\n            _4163 = uv.y < rect.y;\n        }\n        else\n        {\n            _4163 = _4154;\n        }\n        bool _4172;\n        if (!_4163)\n        {\n            _4172 = uv.y > rect.w;\n        }\n        else\n        {\n            _4172 = _4163;\n        }\n        if (_4172)\n        {\n            return 1.0;\n        }\n        float _4178 = _3715.x;\n        float _4180;\n        if (_4178 > 0.0)\n        {\n            _4180 = _4178;\n        }\n        else\n        {\n            _4180 = 1.5 * _4058;\n        }\n        z = vec4(_4123 - (_4180 * (1.0 + (0.5 * _4094))), _4058, (_4058 * min(_4094, 3.0)) * 0.5, 0.0);\n        planes = _4046.yz;\n    }\n    float s = -1.0;\n    int _4220;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4252;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3744)\n        {\n            if (wide)\n            {\n                _4220 = min((own + 2), 5);\n            }\n            else\n            {\n                _4220 = own;\n            }\n            int param_20 = _4220;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4241 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4241;\n            if (_4241 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4252 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4252 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3785;\n        float param_37 = _3710.w;\n        float param_38 = _4252;\n        float _4295 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4295 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4295;\n        if (_3744)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4315;\n    if (s < 0.0)\n    {\n        _4315 = 1.0;\n    }\n    else\n    {\n        _4315 = mix(1.0, s, fade);\n    }\n    return _4315;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5213 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5219;\n    if (_5213)\n    {\n        _5219 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5219 = _5213;\n    }\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    if (_5225)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5237 = fa_light_texel(param);\n        float _5238 = _5237.z;\n        if (_5238 > 0.5)\n        {\n            traced = true;\n            float _5251 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5257 = ((0.00200000009499490261077880859375 * _5251) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5263 = vec4(world, 1.0);\n            float _5268 = dot(fa_mesh_fs_params[28], _5263);\n            if (_5268 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5285 = vec2(dot(fa_mesh_fs_params[26], _5263), dot(fa_mesh_fs_params[27], _5263)) / vec2(_5268);\n                float _5290 = (_5285.x * 0.5) + 0.5;\n                float _5294;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5294 = (_5285.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5294 = 0.5 - (_5285.y * 0.5);\n                }\n                bool _5310 = _5290 >= 0.0;\n                bool _5316;\n                if (_5310)\n                {\n                    _5316 = _5290 < 1.0;\n                }\n                else\n                {\n                    _5316 = _5310;\n                }\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5294 >= 0.0;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5294 < 1.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                if (_5328)\n                {\n                    ivec2 _5335 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5346 = clamp(ivec2(vec2(_5290, _5294) * fa_mesh_fs_params[24].zw), ivec2(0), _5335 - ivec2(1));\n                    float _5350;\n                    if (_5238 < 1.5)\n                    {\n                        _5350 = 1.0;\n                    }\n                    else\n                    {\n                        _5350 = (_5238 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5365 = texelFetch(fa_screen_tex_fa_shadow_smp, _5346, 0);\n                    bool _5368 = _5365.w > 0.5;\n                    bool _5378;\n                    if (_5368)\n                    {\n                        _5378 = abs(_5251 - _5365.x) <= _5257;\n                    }\n                    else\n                    {\n                        _5378 = _5368;\n                    }\n                    if (_5378)\n                    {\n                        best = mod(floor(_5365.z / _5350), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5346 + ivec2(-1);\n                        ivec2 param_2 = _5335;\n                        float param_3 = _5251;\n                        float param_4 = _5257;\n                        float param_5 = _5350;\n                        float param_6 = best;\n                        float _5403 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5403;\n                        ivec2 param_7 = _5346 + ivec2(0, -1);\n                        ivec2 param_8 = _5335;\n                        float param_9 = _5251;\n                        float param_10 = _5257;\n                        float param_11 = _5350;\n                        float param_12 = _5403;\n                        float _5418 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5418;\n                        ivec2 param_13 = _5346 + ivec2(1, -1);\n                        ivec2 param_14 = _5335;\n                        float param_15 = _5251;\n                        float param_16 = _5257;\n                        float param_17 = _5350;\n                        float param_18 = _5418;\n                        float _5433 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5433;\n                        ivec2 param_19 = _5346 + ivec2(-1, 0);\n                        ivec2 param_20 = _5335;\n                        float param_21 = _5251;\n                        float param_22 = _5257;\n                        float param_23 = _5350;\n                        float param_24 = _5433;\n                        float _5448 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5448;\n                        ivec2 param_25 = _5346 + ivec2(1, 0);\n                        ivec2 param_26 = _5335;\n                        float param_27 = _5251;\n                        float param_28 = _5257;\n                        float param_29 = _5350;\n                        float param_30 = _5448;\n                        float _5463 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5463;\n                        ivec2 param_31 = _5346 + ivec2(-1, 1);\n                        ivec2 param_32 = _5335;\n                        float param_33 = _5251;\n                        float param_34 = _5257;\n                        float param_35 = _5350;\n                        float param_36 = _5463;\n                        float _5478 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5478;\n                        ivec2 param_37 = _5346 + ivec2(0, 1);\n                        ivec2 param_38 = _5335;\n                        float param_39 = _5251;\n                        float param_40 = _5257;\n                        float param_41 = _5350;\n                        float param_42 = _5478;\n                        float _5493 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5493;\n                        ivec2 param_43 = _5346 + ivec2(1);\n                        ivec2 param_44 = _5335;\n                        float param_45 = _5251;\n                        float param_46 = _5257;\n                        float param_47 = _5350;\n                        float param_48 = _5493;\n                        float _5508 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5508;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5511 = !traced;\n    bool _5518;\n    if (!_5511)\n    {\n        _5518 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5518 = _5511;\n    }\n    if (_5518)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5531 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5531;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7663 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7670;\n    if (!_7663)\n    {\n        _7670 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7670 = _7663;\n    }\n    if (_7670)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7683 = fa_light_texel(param);\n    float _7684 = _7683.y;\n    float len = _7684;\n    if (_7684 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7694 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7702;\n    if (_7694)\n    {\n        _7702 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7702 = _7694;\n    }\n    vec4 _7703;\n    if (_7702)\n    {\n        _7703 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7703 = fa_mesh_fs_params[0];\n    }\n    float _7714 = length(world - _7703.xyz);\n    float _7723 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7714);\n    if (_7723 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7729 = len;\n    float _7732 = min(_7729, 0.89999997615814208984375 * dist);\n    len = _7732;\n    float _7737 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7714);\n    float _7742 = _7737 + (0.5 * _7732);\n    vec3 _7748 = world + (gn * _7737);\n    float _7750 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7811;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7765 = (float(k) + _7750) * 0.083333335816860198974609375;\n        vec3 _7773 = _7748 + (l * (_7765 * len));\n        vec4 _7779 = vec4(_7773, 1.0);\n        float _7784 = dot(fa_mesh_fs_params[28], _7779);\n        if (_7784 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7802 = vec2(dot(fa_mesh_fs_params[26], _7779), dot(fa_mesh_fs_params[27], _7779)) / vec2(_7784);\n        float _7806 = _7802.x * 0.5;\n        float _7807 = _7806 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7811 = (_7802.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7811 = 0.5 - (_7802.y * 0.5);\n        }\n        bool _7827 = _7807 < 0.0;\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7807 >= 1.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7811 < 0.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        bool _7848;\n        if (!_7841)\n        {\n            _7848 = _7811 >= 1.0;\n        }\n        else\n        {\n            _7848 = _7841;\n        }\n        if (_7848)\n        {\n            break;\n        }\n        vec4 _7872 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7807, _7811) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7872.w < 0.5)\n        {\n            continue;\n        }\n        float _7890 = (dot(fa_mesh_fs_params[29].xyz, _7773) + fa_mesh_fs_params[29].w) - _7872.x;\n        if ((_7890 > _7737) && (_7890 < _7742))\n        {\n            occ = max(occ, (1.0 - (_7765 * _7765)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7807, 0.5 - _7806), min(_7811, 1.0 - _7811))));\n        }\n    }\n    return 1.0 - (occ * _7723);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8555 = fa_baked_keep(param);\n    if (_8555 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8581 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13094 = _8581.color;\n    float _13095 = _8581.attenuation;\n    float _13096 = _8581.shadow;\n    bool _8585 = shadow_always || fa_light_is_area;\n    bool _8592;\n    if (!_8585)\n    {\n        _8592 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8592 = _8585;\n    }\n    bool _8601;\n    if (!_8592)\n    {\n        _8601 = dot(seen, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8601 = _8592;\n    }\n    bool _8610;\n    if (!_8601)\n    {\n        _8610 = dot(coat, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8610 = _8601;\n    }\n    bool _8617;\n    if (_8610)\n    {\n        _8617 = _8581.type == 0;\n    }\n    else\n    {\n        _8617 = _8610;\n    }\n    if (_8617 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8581.direction;\n        float _8628 = fa_shadow_factor(param_5, param_6);\n        _13096 = _8628;\n        _13094 *= _8628;\n    }\n    else\n    {\n        bool _8643;\n        if (_8610)\n        {\n            _8643 = _8581.type != 0;\n        }\n        else\n        {\n            _8643 = _8610;\n        }\n        bool _8649;\n        if (_8643)\n        {\n            _8649 = _13095 > 0.0;\n        }\n        else\n        {\n            _8649 = _8643;\n        }\n        if (_8649)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8581.direction;\n            float _8668 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13096 = _8668;\n            _13094 *= _8668;\n        }\n    }\n    bool _8682;\n    if (_8610)\n    {\n        _8682 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8682 = _8610;\n    }\n    bool _8688;\n    if (_8682)\n    {\n        _8688 = _13095 > 0.0;\n    }\n    else\n    {\n        _8688 = _8682;\n    }\n    if (_8688)\n    {\n        float _8695;\n        if (_8581.type == 0)\n        {\n            _8695 = 1000000000.0;\n        }\n        else\n        {\n            _8695 = _8581._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8581.direction;\n        float param_18 = _8695;\n        float _8713 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13096 *= _8713;\n        _13094 *= _8713;\n    }\n    float _8726 = _13095;\n    float _8727 = _8726 * _8555;\n    _13095 = _8727;\n    vec3 _8731 = _13094;\n    vec3 _8732 = _8731 * _8555;\n    _13094 = _8732;\n    return LightSample(_8581.direction, _8732, _8727, _13096, _8581._distance, _8581.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8803 = v - (n * dot(v, n));\n    vec3 t = _8803;\n    float _8807 = dot(_8803, _8803);\n    float l2 = _8807;\n    if (_8807 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8817;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8817 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8817 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8817;\n        l2 = dot(_8817, _8817);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9204;\n    if ((j == 0) || (j == 7))\n    {\n        _9204 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9214;\n        if ((j == 3) || (j == 4))\n        {\n            _9214 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9214 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9204 = _9214;\n    }\n    float _9235;\n    if ((j == 1) || (j == 2))\n    {\n        _9235 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 5) || (j == 6))\n        {\n            _9244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9244 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9235 = _9244;\n    }\n    return (pc + (ex * _9204)) + (ey * _9235);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8852 = dot(a, a);\n    float _8856 = dot(b, b);\n    if ((_8852 < 1.0000000195414813782625560981111e-24) || (_8856 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8870 = a * inversesqrt(_8852);\n    vec3 _8875 = b * inversesqrt(_8856);\n    float _8879 = dot(_8870, _8875);\n    float _8882 = abs(_8879);\n    float g = (((((((((((0.0416471660137176513671875 * _8882) - 0.1924748718738555908203125) * _8882) + 0.4179156124591827392578125) * _8882) - 0.616057217121124267578125) * _8882) + 0.777722418308258056640625) * _8882) - 0.999542415142059326171875) * _8882) + 1.570791721343994140625;\n    if (_8879 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8879 * _8879), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8870, _8875) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8939 = a.z > 0.0;\n    bool _8943 = b.z > 0.0;\n    if (_8939 && _8943)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8939 != _8943)\n        {\n            vec3 _8978 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8978.z = 0.0;\n            if (_8939)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8978;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8978;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8978;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8978;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9027 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9053 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9079 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9105 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9027;\n    vec3 param_1 = _9053;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9053;\n    vec3 param_7 = _9079;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9079;\n    vec3 param_13 = _9105;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9105;\n    vec3 param_19 = _9027;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9273 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9291;\n    for (int k = 0; k < (2 * _9273); k++)\n    {\n        bool _9288 = k >= _9273;\n        if (_9288)\n        {\n            _9291 = k - _9273;\n        }\n        else\n        {\n            _9291 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9273 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9337 = 2 * _9291;\n            int param_4 = _9337 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9337 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9337 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9374 = bvec4(_9288);\n        vec4 param_16 = vec4(_9374.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9374.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9374.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9374.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9385 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9288)\n        {\n            vec2 _13418 = sum;\n            _13418.y = _13418.y + _9385;\n            sum = _13418;\n        }\n        else\n        {\n            vec2 _13421 = sum;\n            _13421.x = _13421.x + _9385;\n            sum = _13421;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9409 = fa_light_base(param);\n    int param_1 = _9409;\n    int param_2 = _9409 + 1;\n    int param_3 = _9409 + 2;\n    int param_4 = _9409 + 4;\n    vec4 _9431 = fa_light_texel(param_4);\n    int param_5 = _9409 + 5;\n    vec4 _9436 = fa_light_texel(param_5);\n    int param_6 = _9409 + 6;\n    vec4 _9441 = fa_light_texel(param_6);\n    float _9442 = _9441.w;\n    vec3 _9447 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9449 = _9442 < 1.5;\n    bool _9456;\n    if (_9449)\n    {\n        _9456 = dot(normalize(fa_light_texel(param_3).xyz), _9447) >= 0.0;\n    }\n    else\n    {\n        _9456 = _9449;\n    }\n    if (_9456)\n    {\n        return vec3(0.0);\n    }\n    bool _9465 = (_9442 > 0.5) && _9449;\n    float _9469 = _9465 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9472 = _9431.xyz;\n    float _9474 = _9431.w;\n    vec3 _9480 = _9436.xyz;\n    float _9482 = _9436.w;\n    vec3 up = _9480 * (_9482 * _9469);\n    float _9488;\n    if (_9465)\n    {\n        _9488 = (3.1415927410125732421875 * _9474) * _9474;\n    }\n    else\n    {\n        _9488 = (4.0 * _9474) * _9482;\n    }\n    if (_9442 > 1.5)\n    {\n        vec3 _9514 = cross(_9472, -_9447);\n        vec3 perp = _9514;\n        float _9518 = dot(_9514, _9514);\n        vec3 _9521;\n        if (_9518 > 1.0000000133514319600180897396058e-10)\n        {\n            _9521 = perp * inversesqrt(_9518);\n        }\n        else\n        {\n            _9521 = _9480;\n        }\n        perp = _9521;\n        up = _9521 * _9482;\n    }\n    float _9542 = max(_9488, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9552 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9552;\n    vec3 param_10 = n;\n    vec3 param_11 = _9447;\n    vec3 param_12 = _9552;\n    vec3 param_13 = n;\n    vec3 param_14 = _9472 * (_9474 * _9469);\n    vec3 param_15 = _9552;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9583 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9583;\n    vec2 param_21 = _9583 + vec2(64.0, 0.0);\n    vec4 _9593 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9442;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9605 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9605.x) + (((f0 * _9593.x) + ((vec3(f90) - f0) * _9593.y)) * _9605.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9447, _9447)) + _9542) / _9542) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7274 = 1.0 / alpha;\n    return ((2.0 + _7274) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7274)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7309 = max(dot(L.nc, l), 0.0);\n    float _7315 = max(dot(L.nc, h), 0.0);\n    float _7324 = ((_7315 * _7315) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7324) * _7324)) * (0.5 / max(mix((2.0 * _7309) * L.coat_ndv, _7309 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7309)) * _7309;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9642;\n    if (L.sheen_on)\n    {\n        _9642 = L.sheen_scale;\n    }\n    else\n    {\n        _9642 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9642);\n    vec3 _9655 = normalize(l + v);\n    int param = li;\n    vec3 _9666 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9675 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9655), 0.0);\n        float param_3 = _9675;\n        float param_4 = ndv;\n        result += ((L.sheen * _9666) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9675)) * _9675) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9655;\n        float param_8 = max(dot(v, _9655), 0.0);\n        result += (_9666 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7177 = tdh / at;\n    float _7181 = bdh / ab;\n    float _7193 = ((_7177 * _7177) + (_7181 * _7181)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7193) * _7193);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7377 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7381 = max(_7377 * 0.25, 1.0);\n    float _7403 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7407 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7403) * pow(sqrt(max(1.0 - (_7403 * _7403), 0.0)), _7377)) * (_7377 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7407) * pow(sqrt(max(1.0 - (_7407 * _7407), 0.0)), _7381)) * (_7381 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7454 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7467 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7533 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7533) * _7533);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7467;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7454));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6441 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6444 = _6441.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6444 * _6444, exp2((-9.27999973297119140625) * ndv)) * _6444) + _6441.y)) + _6441.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5876 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5883 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5890 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5896 = dot(bx.xyz, d);\n    float _5900 = dot(by.xyz, d);\n    float _5904 = dot(bz.xyz, d);\n    float _5910;\n    if (_5896 > 9.9999999747524270787835121154785e-07)\n    {\n        _5910 = (1.0 - _5876) / _5896;\n    }\n    else\n    {\n        float _5924;\n        if (_5896 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5924 = ((-1.0) - _5876) / _5896;\n        }\n        else\n        {\n            _5924 = 1000000015047466219876688855040.0;\n        }\n        _5910 = _5924;\n    }\n    float tx = _5910;\n    float _5941;\n    if (_5900 > 9.9999999747524270787835121154785e-07)\n    {\n        _5941 = (1.0 - _5883) / _5900;\n    }\n    else\n    {\n        float _5954;\n        if (_5900 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5954 = ((-1.0) - _5883) / _5900;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0;\n        }\n        _5941 = _5954;\n    }\n    float ty = _5941;\n    float _5970;\n    if (_5904 > 9.9999999747524270787835121154785e-07)\n    {\n        _5970 = (1.0 - _5890) / _5904;\n    }\n    else\n    {\n        float _5983;\n        if (_5904 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5983 = ((-1.0) - _5890) / _5904;\n        }\n        else\n        {\n            _5983 = 1000000015047466219876688855040.0;\n        }\n        _5970 = _5983;\n    }\n    float _5995 = tx;\n    float _5998 = (_5995 > 0.0) ? _5995 : 1000000015047466219876688855040.0;\n    tx = _5998;\n    float _5999 = ty;\n    float _6002 = (_5999 > 0.0) ? _5999 : 1000000015047466219876688855040.0;\n    ty = _6002;\n    float _6012 = min(_5998, min(_6002, (_5970 > 0.0) ? _5970 : 1000000015047466219876688855040.0));\n    if (_6012 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6028 = (fa_world_pos + (d * _6012)) - posw.xyz;\n    vec3 _6033;\n    if (dot(_6028, _6028) > 1.0000000133514319600180897396058e-10)\n    {\n        _6033 = normalize(_6028);\n    }\n    else\n    {\n        _6033 = d;\n    }\n    return _6033;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5709;\n    if (lv == 0)\n    {\n        _5709 = 0.0;\n    }\n    else\n    {\n        _5709 = res + 2.0;\n    }\n    float _5719;\n    if (lv == 0)\n    {\n        _5719 = 0.0;\n    }\n    else\n    {\n        _5719 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5709, _5719)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5765;\n    if (res > 64.5)\n    {\n        _5765 = 5.0;\n    }\n    else\n    {\n        _5765 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5780 = clamp(rough, 0.0, 1.0) * (_5765 - 1.0);\n    int _5787 = int(min(floor(_5780), _5765 - 2.0));\n    float _5792 = _5780 - float(_5787);\n    vec3 param = d;\n    vec2 _5796 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5787;\n    vec2 param_4 = _5796;\n    vec3 _5806 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5792 < 0.00200000009499490261077880859375)\n    {\n        return _5806;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5787 + 1;\n    vec2 param_8 = _5796;\n    return mix(_5806, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5792));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6059 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6063 = _6059 > 0.0005000000237487256526947021484375;\n    bool _6069;\n    if (_6063)\n    {\n        _6069 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6069 = _6063;\n    }\n    if (_6069)\n    {\n        float _6075 = rough * rough;\n        float _6104 = 0.60000002384185791015625 * _6075;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6075)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6104, 0.0500000007450580596923828125 + _6104, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6075 * 0.60000002384185791015625)) * _6059;\n    }\n    vec4 _6168;\n    vec4 _6189;\n    vec4 _6203;\n    vec4 _6217;\n    vec4 _6231;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6059;\n        bool _6158;\n        if (_6063)\n        {\n            _6158 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6158 = _6063;\n        }\n        bool run = _6158;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6168 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6168 = fa_mesh_fs_params[47];\n            }\n            origin = _6168.xy;\n            res = _6168.z;\n            wgt = _6168.w;\n            run = _6168.w > 0.0;\n            if (t == 1)\n            {\n                _6189 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6189 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6203 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6203 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6217 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6217 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6231 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6231 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6189;\n                vec4 param_2 = _6203;\n                vec4 param_3 = _6217;\n                vec4 param_4 = _6231;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6997 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6997, _6997) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6997), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7025;\n            if (L.aniso >= 0.0)\n            {\n                _7025 = L.b;\n            }\n            else\n            {\n                _7025 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7025, v), _7025), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7056 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7056.x) + (vec3(L.f90) * _7056.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7126 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7126.x) + _7126.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7993 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7997 = fa_xm_origin(param_1);\n    vec2 _8003 = (uv * _7993) - vec2(0.5);\n    vec2 _8006 = fract(_8003);\n    vec2 _8009 = floor(_8003);\n    vec2 param_2 = _7993;\n    vec2 param_3 = _7997;\n    vec2 param_4 = _8009;\n    vec2 param_5 = _7993;\n    vec2 param_6 = _7997;\n    vec2 param_7 = _8009 + vec2(1.0, 0.0);\n    vec2 param_8 = _7993;\n    vec2 param_9 = _7997;\n    vec2 param_10 = _8009 + vec2(0.0, 1.0);\n    vec2 param_11 = _7993;\n    vec2 param_12 = _7997;\n    vec2 param_13 = _8009 + vec2(1.0);\n    vec3 _8051 = vec3(_8006.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8051), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8051), vec3(_8006.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8070 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8074 = clamp(lod, 0.0, _8070);\n    int _8078 = int(floor(_8074));\n    int param = _8078;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8088 = float(_8078);\n    float _8089 = _8074 - _8088;\n    bool _8091 = _8089 > 0.001000000047497451305389404296875;\n    bool _8098;\n    if (_8091)\n    {\n        _8098 = _8088 < _8070;\n    }\n    else\n    {\n        _8098 = _8091;\n    }\n    if (_8098)\n    {\n        int param_2 = _8078 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8089));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8124 = fa_env_brdf(param, param_1);\n    vec3 _8148 = ((vec3(1.0) - clamp((f0 * _8124.x) + (vec3(f90) * _8124.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8148;\n    float _8154 = max(s.thickness, 0.0);\n    bool _8159 = _8154 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8159)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8154);\n    }\n    bool _8184 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8190;\n    if (_8184)\n    {\n        _8190 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8190 = _8184;\n    }\n    bool _8197;\n    if (!_8190)\n    {\n        _8197 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8197 = _8190;\n    }\n    if (_8197)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8212 = vec4(fa_world_pos, 1.0);\n    float _8217 = dot(fa_mesh_fs_params[28], _8212);\n    vec2 uv0 = vec2(0.5);\n    if (_8217 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8235 = vec2(dot(fa_mesh_fs_params[26], _8212), dot(fa_mesh_fs_params[27], _8212)) / vec2(_8217);\n        float _8243;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8243 = (_8235.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8243 = 0.5 - (_8235.y * 0.5);\n        }\n        uv0 = vec2((_8235.x * 0.5) + 0.5, _8243);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8264 = fa_xm_size(param_2);\n        vec2 _8272 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8264);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8272), 0).w > 0.5)\n        {\n            int _8292 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8315 = abs(dx) > _8292;\n                    bool _8323;\n                    if (!_8315)\n                    {\n                        _8323 = abs(dy) > _8292;\n                    }\n                    else\n                    {\n                        _8323 = _8315;\n                    }\n                    if (_8323)\n                    {\n                        continue;\n                    }\n                    vec4 _8344 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8272 + vec2(float(dx), float(dy)), vec2(0.0), _8264 - vec2(1.0))), 0);\n                    if (_8344.w > 0.5)\n                    {\n                        acc += _8344.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8148 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8159)\n    {\n        vec4 _8392 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8154), 1.0);\n        float _8397 = dot(fa_mesh_fs_params[28], _8392);\n        uv = vec2(0.5);\n        if (_8397 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8414 = vec2(dot(fa_mesh_fs_params[26], _8392), dot(fa_mesh_fs_params[27], _8392)) / vec2(_8397);\n            float _8422;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8422 = (_8414.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8422 = 0.5 - (_8414.y * 0.5);\n            }\n            uv = vec2((_8414.x * 0.5) + 0.5, _8422);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4859 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4862;\n            if (_4859 == 0)\n            {\n                _4862 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4870;\n                if (_4859 == 1)\n                {\n                    _4870 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4878;\n                    if (_4859 == 2)\n                    {\n                        _4878 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4886;\n                        if (_4859 == 3)\n                        {\n                            _4886 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4896 = bvec3(_4859 == 4);\n                            _4886 = vec3(_4896.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4896.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4896.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4878 = _4886;\n                    }\n                    _4870 = _4878;\n                }\n                _4862 = _4870;\n            }\n            paint = mix(_4862, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4918 = int(fa_shadows[25].x + 0.5);\n    float _4928 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4931 = _4918 > 0;\n    bool _4940;\n    if (_4931)\n    {\n        int param = _4918 - 1;\n        _4940 = _4928 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4940 = _4931;\n    }\n    if (_4940)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4944 = _4918 > 1;\n        bool _4951;\n        if (_4944)\n        {\n            _4951 = _4928 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4951 = _4944;\n        }\n        if (_4951)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4955 = _4918 > 2;\n        bool _4962;\n        if (_4955)\n        {\n            _4962 = _4928 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4962 = _4955;\n        }\n        if (_4962)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4966 = _4918 > 3;\n        bool _4973;\n        if (_4966)\n        {\n            _4973 = _4928 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4973 = _4966;\n        }\n        if (_4973)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9809 = ivec2(frag) & ivec2(3);\n    int _9812 = _9809.x;\n    int _9815 = _9809.y;\n    int _9816 = _9815 & 1;\n    int _9829 = _9815 >> 1;\n    return (float((4 * ((2 * ((_9812 & 1) ^ _9816)) + _9816)) + ((2 * ((_9812 >> 1) ^ _9829)) + _9829)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9852 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9852)\n    {\n        vec3 param = c;\n        vec3 _9857 = fa_linear_to_srgb(param);\n        c = _9857;\n    }\n    float _9862 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9867;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9877;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9877 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9877 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9877, 0.0);\n        _9867 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9867 = 0.5;\n    }\n    c = floor((c * _9862) + vec3(_9867)) / vec3(_9862);\n    if (_9852)\n    {\n        vec3 param_2 = c;\n        vec3 _9907 = fa_srgb_to_linear(param_2);\n        c = _9907;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12615 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12615 = -_12615;\n    }\n    vec2 param = fa_uv;\n    vec2 _11721 = fa_retro_uv(param);\n    bool _11728 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11736;\n    if (_11728)\n    {\n        _11736 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11736 = _11728;\n    }\n    vec4 _11737;\n    if (_11736)\n    {\n        _11737 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11737 = fa_mesh_fs_params[0];\n    }\n    vec3 _11749 = normalize(_11737.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12615, fa_world_tangent, _11721, fa_vertex_color, _11749, gl_FrontFacing);\n    Surface _11757 = fa_standard_surface(param_2);\n    vec3 _12646 = _11757.albedo;\n    float _12647 = _11757.alpha;\n    vec3 _12648 = _11757.normal;\n    float _12649 = _11757.metallic;\n    float _12650 = _11757.roughness;\n    float _12651 = _11757.occlusion;\n    vec3 _12652 = _11757.emission;\n    float _12653 = _11757.clearcoat;\n    float _12654 = _11757.clearcoat_roughness;\n    vec3 _12655 = _11757.sheen_color;\n    float _12656 = _11757.sheen_roughness;\n    float _12657 = _11757.anisotropy;\n    float _12658 = _11757.anisotropy_rotation;\n    float _12659 = _11757.specular;\n    float _12660 = _11757.ior;\n    vec3 _12661 = _11757.specular_color;\n    float _12662 = _11757.transmission;\n    float _12663 = _11757.thickness;\n    vec3 _12664 = _11757.attenuation_color;\n    float _12665 = _11757.attenuation_distance;\n    float _12666 = _11757.hair;\n    float _12667 = _11757.hair_shift;\n    float _12668 = _11757.hair_secondary_shift;\n    vec3 _12669 = _11757.hair_secondary_color;\n    float _12670 = _11757.hair_wrap;\n    vec2 _12671 = _11757.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12615, fa_world_tangent, _11721, fa_vertex_color, _11749, gl_FrontFacing);\n    Surface param_4 = _11757;\n    surface(param_3, param_4);\n    _12646 = param_4.albedo;\n    _12647 = param_4.alpha;\n    _12648 = param_4.normal;\n    _12649 = param_4.metallic;\n    _12650 = param_4.roughness;\n    _12651 = param_4.occlusion;\n    _12652 = param_4.emission;\n    _12653 = param_4.clearcoat;\n    _12654 = param_4.clearcoat_roughness;\n    _12655 = param_4.sheen_color;\n    _12656 = param_4.sheen_roughness;\n    _12657 = param_4.anisotropy;\n    _12658 = param_4.anisotropy_rotation;\n    _12659 = param_4.specular;\n    _12660 = param_4.ior;\n    _12661 = param_4.specular_color;\n    _12662 = param_4.transmission;\n    _12663 = param_4.thickness;\n    _12664 = param_4.attenuation_color;\n    _12665 = param_4.attenuation_distance;\n    _12666 = param_4.hair;\n    _12667 = param_4.hair_shift;\n    _12668 = param_4.hair_secondary_shift;\n    _12669 = param_4.hair_secondary_color;\n    _12670 = param_4.hair_wrap;\n    _12671 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12615;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12646 = param_7;\n    _12648 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671);\n        vec3 param_10 = _12615;\n        fa_apply_weather(param_9, param_10);\n        _12646 = param_9.albedo;\n        _12647 = param_9.alpha;\n        _12648 = param_9.normal;\n        _12649 = param_9.metallic;\n        _12650 = param_9.roughness;\n        _12651 = param_9.occlusion;\n        _12652 = param_9.emission;\n        _12653 = param_9.clearcoat;\n        _12654 = param_9.clearcoat_roughness;\n        _12655 = param_9.sheen_color;\n        _12656 = param_9.sheen_roughness;\n        _12657 = param_9.anisotropy;\n        _12658 = param_9.anisotropy_rotation;\n        _12659 = param_9.specular;\n        _12660 = param_9.ior;\n        _12661 = param_9.specular_color;\n        _12662 = param_9.transmission;\n        _12663 = param_9.thickness;\n        _12664 = param_9.attenuation_color;\n        _12665 = param_9.attenuation_distance;\n        _12666 = param_9.hair;\n        _12667 = param_9.hair_shift;\n        _12668 = param_9.hair_secondary_shift;\n        _12669 = param_9.hair_secondary_color;\n        _12670 = param_9.hair_wrap;\n        _12671 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12646;\n    }\n    else\n    {\n        vec3 _11809 = normalize(_12648);\n        float _11816 = clamp(_12649, 0.0, 1.0);\n        float _11820 = clamp(_12650, 0.0500000007450580596923828125, 1.0);\n        float _11824 = _11820 * _11820;\n        float _11828 = _11824 * _11824;\n        float _11833 = max(dot(_11809, _11749), 9.9999997473787516355514526367188e-05);\n        float _11839 = 1.0 - _11816;\n        float _11840 = clamp(_12662, 0.0, 1.0) * _11839;\n        vec3 _11849 = (_12646 * _11839) * (1.0 - _11840);\n        vec3 _11856 = mix(vec3(0.039999999105930328369140625), _12646, vec3(_11816));\n        vec3 f0 = _11856;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _12615, fa_world_tangent, _11721, fa_vertex_color, _11749, gl_FrontFacing);\n        Surface param_12 = Surface(_12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671);\n        vec3 param_13 = _11809;\n        vec3 param_14 = _11749;\n        float param_15 = _11816;\n        float param_16 = _11820;\n        vec3 param_17 = _11856;\n        FaLayers _11872 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11809;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11849) * _12651;\n        if (_11872.on)\n        {\n            lit *= _11872.base_scale;\n        }\n        int _11894 = fa_cl_ndir + fa_cl_local;\n        vec3 _11947;\n        float _12018;\n        for (int ln = 0; ln < _11894; ln++)\n        {\n            int param_19 = ln;\n            int _11907 = fa_cl_light(param_19);\n            int param_20 = _11907;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _12615;\n            bool _11920 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11927;\n            if (_11920)\n            {\n                int param_21 = _11907;\n                _11927 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11927 = _11920;\n            }\n            if (_11927)\n            {\n                int param_22 = _11907;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _12615;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _11946;\n            if (_11872.on)\n            {\n                _11946 = _11872.coat > 0.0;\n            }\n            else\n            {\n                _11946 = _11872.on;\n            }\n            if (_11946)\n            {\n                _11947 = _11872.nc;\n            }\n            else\n            {\n                _11947 = _11809;\n            }\n            bool _11967;\n            if (!_11920)\n            {\n                _11967 = _11872.on && _11872.hair_on;\n            }\n            else\n            {\n                _11967 = _11920;\n            }\n            int param_25 = _11907;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _11809;\n            vec3 param_29 = _11947;\n            bool param_30 = _11967;\n            LightSample _11982 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _11989 = dot(_11809, _11982.direction);\n            float _11990 = max(_11989, 0.0);\n            float _11996 = _11982.attenuation * _11982.shadow;\n            vec3 _12001 = normalize(_11982.direction + _11749);\n            float _12006 = max(dot(_11809, _12001), 0.0);\n            float _12011 = max(dot(_11749, _12001), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11872.on)\n                {\n                    _12018 = _11872.f90;\n                }\n                else\n                {\n                    _12018 = 1.0;\n                }\n                int param_31 = _11907;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _11809;\n                vec3 param_34 = _11749;\n                vec3 param_35 = _11849;\n                vec3 param_36 = f0;\n                float param_37 = _12018;\n                float param_38 = _11820;\n                float param_39 = _11833;\n                float param_40 = _11996;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_11872.on)\n                {\n                    FaLayers param_41 = _11872;\n                    vec3 param_42 = area;\n                    int param_43 = _11907;\n                    vec3 param_44 = _11809;\n                    vec3 param_45 = _11749;\n                    vec3 param_46 = _11982.direction;\n                    float param_47 = _11833;\n                    float param_48 = _11996;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11872.on)\n                {\n                    FaLayers param_49 = _11872;\n                    vec3 param_50 = _11849;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _11809;\n                    vec3 param_53 = _11749;\n                    vec3 param_54 = _11982.direction;\n                    vec3 param_55 = _12001;\n                    float param_56 = _11990;\n                    float param_57 = _11833;\n                    float param_58 = _12006;\n                    float param_59 = _12011;\n                    float param_60 = _11824;\n                    float param_61 = _11828;\n                    int param_62 = _11907;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _11996));\n                }\n                else\n                {\n                    float _12120 = ((_12006 * _12006) * (_11828 - 1.0)) + 1.0;\n                    int param_63 = _11907;\n                    lit += (((_11849 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12011, 5.0))) * (((_11828 / ((3.1415927410125732421875 * _12120) * _12120)) * (0.5 / max(mix((2.0 * _11990) * _11833, _11990 + _11833, _11824), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11990))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_11990 * _11996));\n                }\n            }\n            if (_11920 && (!fa_light_is_area))\n            {\n                float _12188 = clamp(-_11989, 0.0, 1.0);\n                if (_12188 > 0.0)\n                {\n                    int param_64 = _11907;\n                    lit += (((_11849 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_11996 * _12188) * pow(clamp(dot(_11749, -_11982.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _11872;\n        vec3 param_66 = _11809;\n        vec3 param_67 = _11749;\n        vec3 param_68 = f0;\n        float param_69 = _11820;\n        float param_70 = _12651;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_11840 > 0.0)\n        {\n            float _12249;\n            if (_11872.on)\n            {\n                _12249 = _11872.f90;\n            }\n            else\n            {\n                _12249 = 1.0;\n            }\n            float _12257;\n            if (_11872.on)\n            {\n                _12257 = _11872.base_scale;\n            }\n            else\n            {\n                _12257 = 1.0;\n            }\n            Surface param_71 = Surface(_12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671);\n            vec3 param_72 = _11809;\n            vec3 param_73 = _11749;\n            float param_74 = _11820;\n            vec3 param_75 = f0;\n            float param_76 = _12249;\n            float param_77 = _12257;\n            float param_78 = _11840;\n            float param_79 = fa_tr_blend;\n            vec3 _12281 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _12281;\n        }\n        result = lit;\n    }\n    vec3 _12288 = result;\n    vec3 _12289 = _12288 + _12652;\n    result = _12289;\n    vec3 param_80 = _12289;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _12298 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12305;\n    if (!_12298)\n    {\n        _12305 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12305 = _12298;\n    }\n    if (_12305)\n    {\n        bool _12321;\n        if (_11728)\n        {\n            _12321 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12321 = _11728;\n        }\n        vec4 _12322;\n        if (_12321)\n        {\n            _12322 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12322 = fa_mesh_fs_params[0];\n        }\n        vec3 _12332 = fa_world_pos - _12322.xyz;\n        float _12338 = dot(_12332, fa_mesh_fs_params[9].xyz);\n        bool _12342 = fa_mesh_fs_params[9].w > 0.5;\n        float _12343;\n        if (_12342)\n        {\n            _12343 = _12338;\n        }\n        else\n        {\n            _12343 = length(_12332);\n        }\n        float _12355 = _12343 - fa_mesh_fs_params[8].x;\n        if (_12355 > 0.0)\n        {\n            float _12364 = fa_mesh_fs_params[7].w * _12355;\n            float tau = _12364 * _12364;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12380;\n                if (_12342)\n                {\n                    _12380 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12338);\n                }\n                else\n                {\n                    bool _12400;\n                    if (_11728)\n                    {\n                        _12400 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12400 = _11728;\n                    }\n                    vec4 _12401;\n                    if (_12400)\n                    {\n                        _12401 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12401 = fa_mesh_fs_params[0];\n                    }\n                    _12380 = _12401.y;\n                }\n                float _12420 = mix(_12380, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12343, 0.0, 1.0));\n                float _12424 = fa_world_pos.y - _12420;\n                float _12429 = _12420 - fa_mesh_fs_params[8].z;\n                float _12434 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12437 = _12429 <= 0.0;\n                bool _12438 = !_12437;\n                bool _12444;\n                if (_12438)\n                {\n                    _12444 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12444 = _12437;\n                }\n                float _12445;\n                if (_12444)\n                {\n                    _12445 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12445 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12429, 80.0));\n                }\n                bool _12472;\n                if (_12438)\n                {\n                    _12472 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12472 = _12437;\n                }\n                float _12473;\n                if (_12472)\n                {\n                    _12473 = fa_mesh_fs_params[8].y * _12429;\n                }\n                else\n                {\n                    _12473 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12429, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12498 = _12434 <= 0.0;\n                bool _12505;\n                if (!_12498)\n                {\n                    _12505 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12505 = _12498;\n                }\n                float _12506;\n                if (_12505)\n                {\n                    _12506 = fa_mesh_fs_params[8].y * _12434;\n                }\n                else\n                {\n                    _12506 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12434, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12533;\n                if (abs(_12424) < 0.001000000047497451305389404296875)\n                {\n                    _12533 = _12445;\n                }\n                else\n                {\n                    _12533 = (_12506 - _12473) / _12424;\n                }\n                tau += (_12355 * max(_12533, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12343 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12586 = 1.0 - fa_tr_blend;\n        result /= vec3(_12586);\n        _12647 *= _12586;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _12603 = fa_retro_depth(param_82);\n        result = _12603;\n    }\n    fa_frag_color = vec4(result, _12647);\n}\n\n",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _634 = _373.uv;\n    VertexData param_6 = _373;\n    vertex(param_6);\n    _634 = param_6.uv;\n    mat4 _381 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _388 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _407 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _388;\n    vec4 clip = _407;\n    vec4 param_7 = _407;\n    vec4 _413 = fa_retro_snap(param_7);\n    clip = _413;\n    vec2 param_8 = _634;\n    vec4 param_9 = _413;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_381 * _388).z;\n    fa_pre_r0 = vec3(_381[0].x, _381[1].x, _381[2].x);\n    fa_pre_r1 = vec3(_381[0].y, _381[1].y, _381[2].y);\n    fa_pre_r2 = vec3(_381[0].z, _381[1].z, _381[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _388).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _219;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _219 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _219 = uv;\n    }\n    return _219;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _205 = fa_srgb_to_linear(param_1);\n            c = _205;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _271 = fa_tex_fix(param_2, param_3);\n    vec4 _981 = base_t;\n    _981.x = _271.x;\n    _981.y = _271.y;\n    _981.z = _271.z;\n    base_t = _981;\n    vec4 _286 = (_981 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _924 = i.world_normal;\n    vec2 _947 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _325 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_325 * 2.0) - vec3(1.0);\n        bool _332 = fa_mesh_fs_params[57].w > 0.5;\n        bool _339;\n        if (_332)\n        {\n            _339 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _339 = _332;\n        }\n        if (_339)\n        {\n            _947 = m.xy;\n        }\n        else\n        {\n            vec3 _348 = m;\n            vec2 _350 = _348.xy * fa_mesh_fs_params[6].x;\n            vec3 _989 = _348;\n            _989.x = _350.x;\n            _989.y = _350.y;\n            m = _989;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _989;\n            _924 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _381 = fa_tex_fix(param_12, param_13);\n    vec4 _992 = mrt;\n    _992.x = _381.x;\n    _992.y = _381.y;\n    _992.z = _381.z;\n    mrt = _992;\n    vec4 _413 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _413.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _425 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _457 = fa_tex_fix(param_20, param_21);\n    float _929 = fa_mesh_fs_params[20].x;\n    float _930 = fa_mesh_fs_params[20].y;\n    float _933 = fa_mesh_fs_params[20].z;\n    float _932 = fa_mesh_fs_params[21].w;\n    float _935 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _929 *= _425.y;\n            _930 *= _425.z;\n            _932 *= _413.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _933 *= mrt.x;\n            _935 *= mrt.w;\n        }\n    }\n    return Surface(_286.xyz, _286.w, _924, clamp(fa_mesh_fs_params[5].x * _381.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _381.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_425.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _457), _929, _930, fa_mesh_fs_params[21].xyz, _932, _933, fa_mesh_fs_params[20].w, _935, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _947);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _795 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _795 = -_795;\n    }\n    vec2 param = fa_uv;\n    vec2 _627 = fa_retro_uv(param);\n    bool _635 = fa_mesh_fs_params[65].x > 0.0;\n    bool _643;\n    if (_635)\n    {\n        _643 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _643 = _635;\n    }\n    vec4 _644;\n    if (_643)\n    {\n        _644 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _644 = fa_mesh_fs_params[0];\n    }\n    vec3 _657 = normalize(_644.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _672 = normalize(param_3.normal);\n    vec3 _687 = normalize(vec3(dot(fa_pre_r0, _672), dot(fa_pre_r1, _672), dot(fa_pre_r2, _672)));\n    float _699 = _687.z;\n    vec2 e = _687.xy / vec2((abs(_687.x) + abs(_687.y)) + abs(_699));\n    if (_699 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _742 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _749;\n    if (_742)\n    {\n        _749 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _749 = _742;\n    }\n    if (_749)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_213",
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
            "inst_name": "_213",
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
            "inst_name": "_213",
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
            "inst_name": "_213",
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
