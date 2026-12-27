{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "4de4dc1943ee9575bb673d1c1fc47fdf863931344619976e7577d26804311d2a",
  "slang": "glsl430",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6969[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10249;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _10249 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10249 = uv;\n    }\n    return _10249;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1833 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1840;\n    if (!_1833)\n    {\n        _1840 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1840 = _1833;\n    }\n    bool _1848;\n    if (!_1840)\n    {\n        _1848 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1848 = _1840;\n    }\n    bool _1855;\n    if (!_1848)\n    {\n        _1855 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1855 = _1848;\n    }\n    bool _1862;\n    if (!_1855)\n    {\n        _1862 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1862 = _1855;\n    }\n    if (_1862)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1872 = vec4(world_pos, 1.0);\n    float _1878 = dot(fa_mesh_fs_params[16], _1872);\n    if (!(_1878 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1900 = vec2(dot(fa_mesh_fs_params[14], _1872), dot(fa_mesh_fs_params[15], _1872)) / vec2(_1878);\n    int _1904 = int(fa_mesh_fs_params[18].x);\n    int _1908 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1908) + clamp(int(floor(((_1900.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1908 - 1)) * _1904)) + clamp(int(floor(((_1900.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1904 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1984 = fa_cluster_texel(param);\n    return ivec2(int(_1984.x), int(_1984.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8948 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8951 = fwidth(_8948);\n    bool _8954 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8961;\n    if (!_8954)\n    {\n        _8961 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8961 = _8954;\n    }\n    if (_8961)\n    {\n        fa_rt_slope = min(1.5 * _8951, 0.100000001490116119384765625 * _8948);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8976 = fa_cluster_lookup(param);\n    fa_cl_slot = _8976.x;\n    fa_cl_local = _8976.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10233 = fa_linear_to_srgb(param);\n        c = _10233;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10241 = fa_srgb_to_linear(param_1);\n            c = _10241;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _683;\n    if (i.front_facing)\n    {\n        _683 = i.world_normal;\n    }\n    else\n    {\n        _683 = -i.world_normal;\n    }\n    vec3 _707 = normalize(i.world_tangent.xyz - (_683 * dot(_683, i.world_tangent.xyz)));\n    vec3 _734 = normalize(((_707 * m.x) + ((cross(_683, _707) * i.world_tangent.w) * m.y)) + (_683 * m.z));\n    vec3 _737;\n    if (i.front_facing)\n    {\n        _737 = _734;\n    }\n    else\n    {\n        _737 = -_734;\n    }\n    return _737;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _10395 = fa_tex_fix(param_2, param_3);\n    vec4 _13951 = base_t;\n    _13951.x = _10395.x;\n    _13951.y = _10395.y;\n    _13951.z = _10395.z;\n    base_t = _13951;\n    vec4 _10409 = (_13951 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13611 = i.world_normal;\n    vec2 _13634 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10444 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10444 * 2.0) - vec3(1.0);\n        bool _10451 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10458;\n        if (_10451)\n        {\n            _10458 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10458 = _10451;\n        }\n        if (_10458)\n        {\n            _13634 = m.xy;\n        }\n        else\n        {\n            vec3 _10467 = m;\n            vec2 _10469 = _10467.xy * fa_mesh_fs_params[6].x;\n            vec3 _13959 = _10467;\n            _13959.x = _10469.x;\n            _13959.y = _10469.y;\n            m = _13959;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13959;\n            _13611 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10499 = fa_tex_fix(param_12, param_13);\n    vec4 _13962 = mrt;\n    _13962.x = _10499.x;\n    _13962.y = _10499.y;\n    _13962.z = _10499.z;\n    mrt = _13962;\n    vec4 _10529 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10529.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10540 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10572 = fa_tex_fix(param_20, param_21);\n    float _13616 = fa_mesh_fs_params[20].x;\n    float _13617 = fa_mesh_fs_params[20].y;\n    float _13620 = fa_mesh_fs_params[20].z;\n    float _13619 = fa_mesh_fs_params[21].w;\n    float _13622 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13616 *= _10540.y;\n            _13617 *= _10540.z;\n            _13619 *= _10529.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13620 *= mrt.x;\n            _13622 *= mrt.w;\n        }\n    }\n    return Surface(_10409.xyz, _10409.w, _13611, clamp(fa_mesh_fs_params[5].x * _10499.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10499.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10540.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10572), _13616, _13617, fa_mesh_fs_params[21].xyz, _13619, _13620, fa_mesh_fs_params[20].w, _13622, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13634);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2064 = rect.zw - rect.xy;\n    vec2 _2068 = _2064 * atlas;\n    vec2 _2072 = ddx * _2068;\n    vec2 _2076 = ddy * _2068;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2064), clamp(0.5 * log2(max(max(dot(_2072, _2072), dot(_2076, _2076)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2109 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2116;\n    if (!_2109)\n    {\n        _2116 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2116 = _2109;\n    }\n    if (_2116)\n    {\n        return;\n    }\n    vec3 _2122 = dFdx(world_pos);\n    vec3 _2125 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2129 = fa_cluster_texel(param);\n    int _2133 = int(_2129.w);\n    if (_2133 < 1)\n    {\n        return;\n    }\n    int _2143 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2143;\n    vec4 _2147 = fa_light_texel(param_1);\n    vec2 _2150 = _2147.yz;\n    int _2154 = int(_2147.w);\n    int param_2 = _2143 + 1;\n    vec4 _2159 = fa_light_texel(param_2);\n    float _2160 = _2159.x;\n    int _2166 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2170 = int(_2129.z);\n    vec3 _2435;\n    for (int k = 0; k < _2133; k++)\n    {\n        int _2183 = _2170 + k;\n        int param_3 = _2154 + (_2183 >> 2);\n        int _2200 = (_2143 + 2) + (int(fa_light_texel(param_3)[_2183 & 3]) * 7);\n        int param_4 = _2200 + 6;\n        vec4 _2205 = fa_light_texel(param_4);\n        if (((int(_2205.w + 0.5) >> _2166) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2200;\n        vec4 _2220 = fa_light_texel(param_5);\n        int param_6 = _2200 + 1;\n        vec4 _2225 = fa_light_texel(param_6);\n        int param_7 = _2200 + 2;\n        vec4 _2230 = fa_light_texel(param_7);\n        vec3 _2233 = _2220.xyz;\n        float _2238 = dot(_2233, world_pos) + _2220.w;\n        vec3 _2240 = _2225.xyz;\n        float _2245 = dot(_2240, world_pos) + _2225.w;\n        vec3 _2247 = _2230.xyz;\n        float _2252 = dot(_2247, world_pos) + _2230.w;\n        bool _2257 = abs(_2238) > 0.5;\n        bool _2265;\n        if (!_2257)\n        {\n            _2265 = abs(_2245) > 0.5;\n        }\n        else\n        {\n            _2265 = _2257;\n        }\n        bool _2273;\n        if (!_2265)\n        {\n            _2273 = abs(_2252) > 0.5;\n        }\n        else\n        {\n            _2273 = _2265;\n        }\n        if (_2273)\n        {\n            continue;\n        }\n        float _2288 = clamp(dot(geo_normal, normalize(_2247)) * _2205.z, 0.0, 1.0);\n        if (_2288 <= 0.0)\n        {\n            continue;\n        }\n        float _2308 = (clamp((0.5 - abs(_2252)) * 10.0, 0.0, 1.0) * _2288) * _2205.x;\n        vec2 _2316 = vec2(_2238 + 0.5, 0.5 - _2245);\n        vec2 _2326 = vec2(dot(_2233, _2122), dot(_2240, _2122));\n        vec2 _2336 = vec2(dot(_2233, _2125), dot(_2240, _2125));\n        int param_8 = _2200 + 5;\n        vec4 _2341 = fa_light_texel(param_8);\n        int param_9 = _2200 + 3;\n        vec4 _2346 = fa_light_texel(param_9);\n        int param_10 = _2200 + 4;\n        vec4 _2351 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2341.xyz;\n        bool _2361 = _2346.z > _2346.x;\n        if (_2361)\n        {\n            vec4 param_11 = _2346;\n            vec2 param_12 = _2316;\n            vec2 param_13 = _2150;\n            vec2 param_14 = _2326;\n            vec2 param_15 = _2336;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2160 > 0.5) && (_2160 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2387 = fa_dc_to_linear(param_16);\n                vec4 _13712 = tx;\n                _13712.x = _2387.x;\n                _13712.y = _2387.y;\n                _13712.z = _2387.z;\n                tx = _13712;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2308 * tex_a) * _2341.w, 0.0, 1.0)));\n        if (_2351.z > _2351.x)\n        {\n            vec4 param_17 = _2351;\n            vec2 param_18 = _2316;\n            vec2 param_19 = _2150;\n            vec2 param_20 = _2326;\n            vec2 param_21 = _2336;\n            vec4 _2431 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2160 > 1.5)\n            {\n                vec3 param_22 = _2431.xyz;\n                vec3 _2441 = fa_dc_to_srgb(param_22);\n                _2435 = _2441;\n            }\n            else\n            {\n                _2435 = _2431.xyz;\n            }\n            vec3 _2450 = (_2435 * 2.0) - vec3(1.0);\n            vec2 _2455 = _2450.xy * _2205.y;\n            vec3 _2477 = (normalize(_2233) * _2455.x) + (normalize(_2240) * _2455.y);\n            vec3 _2480 = normalize(normal);\n            normal = normalize(mix(_2480, normalize((_2480 * max(_2450.z, 0.0500000007450580596923828125)) + (_2477 - (_2480 * dot(_2480, _2477)))), vec3(clamp(_2308 * (_2361 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10901 = ix < org.x;\n    bool _10910;\n    if (!_10901)\n    {\n        _10910 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10910 = _10901;\n    }\n    bool _10918;\n    if (!_10910)\n    {\n        _10918 = iz < org.y;\n    }\n    else\n    {\n        _10918 = _10910;\n    }\n    bool _10927;\n    if (!_10918)\n    {\n        _10927 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10927 = _10918;\n    }\n    if (_10927)\n    {\n        return 0.0;\n    }\n    int _10937 = ((ix & 31) * 32) + (iz & 31);\n    int _10942 = base + (_10937 >> 2);\n    vec4 _10953 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10942 & 1023, _10942 >> 10), 0);\n    int _10956 = _10937 & 3;\n    float _10960;\n    if (_10956 == 0)\n    {\n        _10960 = _10953.x;\n    }\n    else\n    {\n        float _10968;\n        if (_10956 == 1)\n        {\n            _10968 = _10953.y;\n        }\n        else\n        {\n            float _10976;\n            if (_10956 == 2)\n            {\n                _10976 = _10953.z;\n            }\n            else\n            {\n                _10976 = _10953.w;\n            }\n            _10968 = _10976;\n        }\n        _10960 = _10968;\n    }\n    return float(y < (_10960 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11006 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11011 = _11006.xz - vec2(0.5);\n    vec2 _11014 = floor(_11011);\n    vec2 _11018 = _11011 - _11014;\n    int _11022 = int(_11014.x);\n    int _11026 = int(_11014.y);\n    int _11030 = int(fa_mesh_fs_params[62].x);\n    ivec2 _11038 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _11022;\n    int param_1 = _11026;\n    float _11046 = _11006.y;\n    float param_2 = _11046;\n    int param_3 = _11030;\n    ivec2 param_4 = _11038;\n    int _11054 = _11022 + 1;\n    int param_5 = _11054;\n    int param_6 = _11026;\n    float param_7 = _11046;\n    int param_8 = _11030;\n    ivec2 param_9 = _11038;\n    int _11068 = _11026 + 1;\n    int param_10 = _11022;\n    int param_11 = _11068;\n    float param_12 = _11046;\n    int param_13 = _11030;\n    ivec2 param_14 = _11038;\n    int param_15 = _11054;\n    int param_16 = _11068;\n    float param_17 = _11046;\n    int param_18 = _11030;\n    ivec2 param_19 = _11038;\n    float _11098 = _11018.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11098), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11098), _11018.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10688 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10698 = _10688 + vec3(dot(_10688, _10688.yzx + vec3(33.3300018310546875)));\n    return fract((_10698.x + _10698.y) * _10698.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10712 = floor(p);\n    vec2 _10715 = fract(p);\n    vec2 _10723 = (_10715 * _10715) * (vec2(3.0) - (_10715 * 2.0));\n    vec2 _10728 = mod(_10712, vec2(period));\n    vec2 _10735 = mod(_10712 + vec2(1.0), vec2(period));\n    vec2 param = _10728;\n    vec2 param_1 = vec2(_10735.x, _10728.y);\n    float _10747 = _10723.x;\n    vec2 param_2 = vec2(_10728.x, _10735.y);\n    vec2 param_3 = _10735;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10747), mix(fa_hash21(param_2), fa_hash21(param_3), _10747), _10723.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10790 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10790 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10798 = xz * 3.0;\n    vec2 _10804 = mod(floor(_10798), vec2(3840.0));\n    vec2 param = _10804 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10822 = fract(_10798) - vec2(0.5);\n    vec2 param_1 = _10804 + vec2(3.0);\n    vec2 param_2 = _10804 + vec2(29.0);\n    vec2 _10840 = _10822 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10804 + vec2(17.0);\n    float _10852 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10855 = length(_10840);\n    float _10860 = _10855 - (_10852 * 0.3499999940395355224609375);\n    return (_10840 / vec2(max(_10855, 9.9999997473787516355514526367188e-05))) * ((sin(_10860 * 70.0) * (((1.0 - _10852) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10860)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10822.x), abs(_10822.y))))) * _10790);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11114 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _11114;\n    float _11118 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _11118;\n    float _11122 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _11122;\n    if (((_11114 <= 0.0) && (_11118 <= 0.0)) && (_11122 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11140 = 1.0 - fa_shelter(param);\n    float _11142 = wet;\n    float _11143 = _11142 * _11140;\n    wet = _11143;\n    float _11145 = snow;\n    float _11146 = _11145 * _11140;\n    snow = _11146;\n    float _11148 = pud;\n    float _11149 = _11148 * _11140;\n    pud = _11149;\n    if (((_11143 <= 0.0) && (_11146 <= 0.0)) && (_11149 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11164 = s.normal;\n    float _11168 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11164).y);\n    float _11171 = s.metallic;\n    float _11173 = 1.0 - clamp(_11171, 0.0, 1.0);\n    float _11177 = 1.0 - _11168;\n    float _11178 = wet * _11177;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11178) * _11173));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11178);\n    float _11201 = (0.300000011920928955078125 * _11178) * _11173;\n    if (_11201 > s.clearcoat)\n    {\n        s.clearcoat = _11201;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11214;\n    if (pud > 0.0)\n    {\n        _11214 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11214 = 0.0;\n    }\n    if (_11214 > 0.0)\n    {\n        vec2 _11232 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11232 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11232 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11265 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11214) * _11177;\n        if (_11265 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11265));\n            float _11280 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_11280 > 0.0)\n            {\n                vec2 param_5 = _11232;\n                float param_6 = _11280;\n                float param_7 = fa_footprint;\n                vec2 _11292 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11292.x, 0.0, _11292.y) * _11265);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11265));\n            s.metallic *= (1.0 - _11265);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11265);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11265);\n            s.clearcoat = max(s.clearcoat, _11265);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11168 * 0.949999988079071044921875));\n    s.metallic *= _11177;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11168);\n    s.clearcoat *= _11177;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6895 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6903 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6906 = int(_6895);\n    int _6909 = int(_6903);\n    float _6919 = _6903 - float(_6909);\n    int _6973 = (_6906 * 9) + _6909;\n    int _6993 = ((_6906 + 1) * 9) + _6909;\n    return mix(mix(_6969[_6973], _6969[_6973 + 1], _6919), mix(_6969[_6993], _6969[_6993 + 1], _6919), _6895 - float(_6906));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13520 = false;\n    float _13521 = 1.0;\n    float _13522 = 1.0;\n    float _13523 = 1.0;\n    float _13524 = 0.0;\n    float _13525 = 0.0;\n    float _13526 = 0.0;\n    float _13527 = 0.0;\n    float _13529 = 1.0;\n    bool _13530 = false;\n    vec3 _13531 = vec3(0.0);\n    float _13532 = 1.0;\n    float _13533 = 1.0;\n    float _13534 = 1.0;\n    float _13535 = 0.0;\n    float _13536 = 0.0;\n    vec3 _13537 = vec3(1.0, 0.0, 0.0);\n    vec3 _13538 = vec3(0.0, 0.0, 1.0);\n    float _13539 = 1.0;\n    float _13540 = 1.0;\n    bool _13541 = false;\n    float _13542 = 0.0;\n    vec3 _13543 = vec3(1.0, 0.0, 0.0);\n    float _13544 = 0.0;\n    float _13545 = 0.0;\n    vec3 _13546 = vec3(1.0);\n    float _13547 = 0.0;\n    float _7052 = clamp(s.specular, 0.0, 1.0);\n    float _7056 = clamp(s.ior, 1.0, 3.0);\n    bool _7061 = (_7052 != 1.0) || (_7056 != 1.5);\n    bool _7069;\n    if (!_7061)\n    {\n        _7069 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7069 = _7061;\n    }\n    if (_7069)\n    {\n        float _7077 = (_7056 - 1.0) / (_7056 + 1.0);\n        f0 = mix(min(vec3(_7077 * _7077) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7052, s.albedo, vec3(metallic));\n        _13521 = mix(_7052, 1.0, metallic);\n        _13520 = true;\n    }\n    float _7104 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7104 > 0.0)\n    {\n        float _7112 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13524 = _7104;\n        _13525 = _7112;\n        float _7119 = _7112 * _7112;\n        _13526 = _7119;\n        _13527 = _7119 * _7119;\n        float _7131 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13529 = _7131;\n        _13522 = 1.0 - (_7104 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7131, 0.0, 1.0), 5.0))));\n        _13520 = true;\n    }\n    vec3 _7150 = max(s.sheen_color, vec3(0.0));\n    float _7159 = max(_7150.x, max(_7150.y, _7150.z));\n    if (_7159 > 0.0)\n    {\n        float _7167 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13530 = true;\n        _13531 = _7150;\n        _13532 = _7167;\n        _13533 = _7167 * _7167;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7167;\n        float _7184 = fa_sheen_albedo(param, param_1);\n        _13535 = _7184;\n        _13534 = 1.0 - min(_7159 * _7184, 1.0);\n        _13520 = true;\n    }\n    _13523 = _13522 * _13534;\n    float _7203 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7203 != 0.0)\n    {\n        vec3 _7218 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7218;\n        if (dot(_7218, _7218) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7230 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7230.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7230.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7230.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7234 = t;\n        vec3 _7235 = normalize(_7234);\n        t = _7235;\n        vec3 _7260 = normalize((_7235 * cos(s.anisotropy_rotation)) + ((cross(n, _7235) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13537 = _7260;\n        _13538 = cross(n, _7260);\n        float _7270 = roughness * roughness;\n        float _7276 = mix(_7270, 1.0, _7203 * _7203);\n        bool _7278 = _7203 > 0.0;\n        _13539 = _7278 ? _7276 : _7270;\n        _13540 = _7278 ? _7270 : _7276;\n        _13536 = _7203;\n        _13520 = true;\n    }\n    float _7295 = clamp(s.hair, 0.0, 1.0);\n    if (_7295 > 0.0)\n    {\n        vec3 _7310 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7310;\n        if (dot(_7310, _7310) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7321 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7321.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7321.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7321.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7325 = t_1;\n        vec3 _7326 = normalize(_7325);\n        t_1 = _7326;\n        vec3 _7335 = cross(n, _7326) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13543 = normalize((t_1 * s.hair_flow.x) + (_7335 * s.hair_flow.y));\n        }\n        else\n        {\n            _13543 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7335 * sin(s.anisotropy_rotation)));\n        }\n        _13541 = true;\n        _13542 = _7295;\n        _13544 = clamp(s.hair_shift, -1.0, 1.0);\n        _13545 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13546 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13547 = clamp(s.hair_wrap, 0.0, 1.0) * _7295;\n        _13520 = true;\n    }\n    return FaLayers(_13520, _13521, _13522, _13523, _13524, _13525, _13526, _13527, i.world_normal, _13529, _13530, _13531, _13532, _13533, _13534, _13535, _13536, _13537, _13538, _13539, _13540, _13541, _13542, _13543, _13544, _13545, _13546, _13547);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6055 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6055;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6707 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6712 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6707 > 0.0005000000237487256526947021484375)\n    {\n        if (_6712)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6707;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6707;\n        }\n    }\n    bool _6762 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6762)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6793 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6793)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6712 || _6762) || _6793)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6075 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6078 = _6075.x;\n    float _6080 = _6075.z;\n    vec2 e = vec2(_6078, _6080);\n    if (_6075.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6080)) * ((_6078 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6078)) * ((_6080 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11380 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11385 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11390 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11395 = fa_light_texel(param_3);\n    bool _11398 = _11395.z < 0.5;\n    bool _11406;\n    if (!_11398)\n    {\n        _11406 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11406 = _11398;\n    }\n    if (_11406)\n    {\n        return vec3(0.0);\n    }\n    float _11413 = max(_11380.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11416 = _11385.xyz;\n    vec3 _11420 = _11380.xyz;\n    vec3 _11424 = (fa_world_pos - _11420) / vec3(_11413);\n    vec3 _11433 = min(_11424 + vec3(0.5), (_11416 - vec3(0.5)) - _11424);\n    float _11442 = min(_11433.x, min(_11433.y, _11433.z));\n    if (!(_11442 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11457 = _11416 - vec3(1.0);\n    vec3 _11458 = clamp(_11424, vec3(0.0), _11457);\n    vec3 _11466 = min(floor(_11458), max(_11416 - vec3(2.0), vec3(0.0)));\n    vec3 _11470 = _11458 - _11466;\n    vec3 _11481 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11413));\n    int _11486 = int(_11390.y + 0.5);\n    float _11491 = 0.3257350027561187744140625 * n.y;\n    float _11495 = 0.3257350027561187744140625 * n.z;\n    float _11499 = 0.3257350027561187744140625 * n.x;\n    float _11506 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11513 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11522 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11529 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11542 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11549 = 8 + int(_11395.w);\n    float _11576;\n    float _11589;\n    float _11603;\n    for (int k = 0; k < _11549; k++)\n    {\n        float _11562 = float(k & 1);\n        float _11566 = float((k >> 1) & 1);\n        float _11570 = float((k >> 2) & 1);\n        if (_11562 > 0.5)\n        {\n            _11576 = _11470.x;\n        }\n        else\n        {\n            _11576 = 1.0 - _11470.x;\n        }\n        if (_11566 > 0.5)\n        {\n            _11589 = _11470.y;\n        }\n        else\n        {\n            _11589 = 1.0 - _11470.y;\n        }\n        if (_11570 > 0.5)\n        {\n            _11603 = _11470.z;\n        }\n        else\n        {\n            _11603 = 1.0 - _11470.z;\n        }\n        float _11613 = (_11576 * _11589) * _11603;\n        if (!(_11613 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11626 = min(_11466 + vec3(_11562, _11566, _11570), _11457);\n        int _11646 = int(((_11390.x + _11626.x) + (_11385.x * (_11626.y + (_11385.y * _11626.z)))) + 0.5);\n        vec2 _11660 = vec2(float(_11646 % _11486) * 10.0, 1024.0 + (float(_11646 / _11486) * 11.0));\n        vec2 param_4 = _11660 + vec2(9.5, 10.5);\n        vec4 _11668 = fa_gi_fetch(param_4);\n        bool _11671 = _11668.y < 0.5;\n        bool _11680;\n        if (!_11671)\n        {\n            _11680 = _11668.x > _11395.y;\n        }\n        else\n        {\n            _11680 = _11671;\n        }\n        if (_11680)\n        {\n            continue;\n        }\n        vec3 _11692 = _11481 - (_11420 + (_11626 * _11413));\n        float _11695 = length(_11692);\n        vec3 _11701 = _11692 / vec3(max(_11695, 9.9999997473787516355514526367188e-05));\n        float _11711 = max(9.9999997473787516355514526367188e-05, (dot(-_11701, n) + 1.0) * 0.5);\n        float w = _11613 * (_11711 * _11711);\n        vec3 param_5 = _11701;\n        vec2 param_6 = (_11660 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11730 = fa_gi_fetch(param_6);\n        float _11737 = _11695 / max(_11390.z, 9.9999997473787516355514526367188e-05);\n        float _11740 = _11730.x;\n        if (_11737 > _11740)\n        {\n            float _11753 = max(_11730.y - (_11740 * _11740), 0.0);\n            float _11758 = _11737 - _11740;\n            float _11767 = _11753 / max(_11753 + (_11758 * _11758), 9.9999999600419720025001879548654e-13);\n            w *= ((_11767 * _11767) * _11767);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11660 + vec2(0.5, 10.5);\n        vec2 param_8 = _11660 + vec2(1.5, 10.5);\n        vec2 param_9 = _11660 + vec2(2.5, 10.5);\n        vec2 param_10 = _11660 + vec2(3.5, 10.5);\n        vec2 param_11 = _11660 + vec2(4.5, 10.5);\n        vec2 param_12 = _11660 + vec2(5.5, 10.5);\n        vec2 param_13 = _11660 + vec2(6.5, 10.5);\n        vec2 param_14 = _11660 + vec2(7.5, 10.5);\n        vec2 param_15 = _11660 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11491)) + (fa_gi_fetch(param_9).xyz * _11495)) + (fa_gi_fetch(param_10).xyz * _11499)) + (fa_gi_fetch(param_11).xyz * _11506)) + (fa_gi_fetch(param_12).xyz * _11513)) + (fa_gi_fetch(param_13).xyz * _11522)) + (fa_gi_fetch(param_14).xyz * _11529)) + (fa_gi_fetch(param_15).xyz * _11542)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11442 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11891;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11891 = _11395.x;\n    }\n    else\n    {\n        _11891 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11390.w * _11891);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11912 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11920;\n    if (_11912)\n    {\n        _11920 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11920 = _11912;\n    }\n    vec4 _11921;\n    if (_11920)\n    {\n        _11921 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11921 = fa_mesh_fs_params[0];\n    }\n    vec3 _11933 = normalize(_11921.xyz - fa_world_pos);\n    int _11938 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11943 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11943) && (k < 8); k++)\n    {\n        int param = _11938 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11933;\n        vec3 _11968 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11973 = param_3 * left;\n        acc += (_11968 * _11973);\n        left -= _11973;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _12002 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12002;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12043 = vec4(fa_world_pos, 1.0);\n        vec2 _12062 = vec2(dot(fa_mesh_fs_params[26], _12043), dot(fa_mesh_fs_params[27], _12043)) / vec2(max(dot(fa_mesh_fs_params[28], _12043), 9.9999997473787516355514526367188e-05));\n        float _12071;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12071 = (_12062.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12071 = 0.5 - (_12062.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12062.x * 0.5) + 0.5, _12071) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8881;\n    if (fa_lm.z > 0.5)\n    {\n        _8881 = 0.0;\n    }\n    else\n    {\n        _8881 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8894 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8881 >= 1.0) && (!_8894))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8909 = fa_light_texel(param_1);\n    bool _8924;\n    if (_8894)\n    {\n        _8924 = (int(_8909.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8924 = _8894;\n    }\n    if (_8924)\n    {\n        return 0.0;\n    }\n    bool _8929 = _8881 < 1.0;\n    bool _8935;\n    if (_8929)\n    {\n        _8935 = _8909.w > 0.5;\n    }\n    else\n    {\n        _8935 = _8929;\n    }\n    return _8935 ? _8881 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9197 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9203;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9203 = normalize(_9197);\n    }\n    else\n    {\n        _9203 = normalize(_9197 - world_pos);\n    }\n    vec3 _9218;\n    if (dot(gn, _9203) < 0.0)\n    {\n        _9218 = -gn;\n    }\n    else\n    {\n        _9218 = gn;\n    }\n    return _9218;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1061 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1074 = (c - (ru * hx)) - p;\n        vec3 _1080 = ru * (2.0 * hx);\n        float _1086 = max(dot(_1080, _1080), 9.9999999392252902907785028219223e-09);\n        float _1090 = dot(_1074, _1080);\n        float t = clamp((-_1090) / _1086, 0.0, 1.0);\n        if (_1061)\n        {\n            float _1105 = dot(r, _1080);\n            float _1111 = _1086 - (_1105 * _1105);\n            if (abs(_1111) > (9.9999997473787516355514526367188e-06 * _1086))\n            {\n                t = clamp(((dot(r, _1074) * _1105) - _1090) / _1111, 0.0, 1.0);\n            }\n        }\n        return (p + _1074) + (_1080 * t);\n    }\n    vec3 q = p;\n    float _1143 = dot(r, axis);\n    bool _1151;\n    if (_1061)\n    {\n        _1151 = abs(_1143) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1151 = _1061;\n    }\n    if (_1151)\n    {\n        float _1161 = dot(c - p, axis) / _1143;\n        if (_1161 > 0.0)\n        {\n            q = p + (r * _1161);\n        }\n    }\n    vec3 _1174 = q - c;\n    vec2 xy = vec2(dot(_1174, ru), dot(_1174, uu));\n    if (shape > 0.5)\n    {\n        float _1189 = length(xy);\n        if (_1189 > hx)\n        {\n            xy *= (hx / _1189);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _749 = abs(d);\n    float _751 = _749.x;\n    float _753 = _749.y;\n    bool _754 = _751 >= _753;\n    bool _762;\n    if (_754)\n    {\n        _762 = _751 >= _749.z;\n    }\n    else\n    {\n        _762 = _754;\n    }\n    int _763;\n    if (_762)\n    {\n        _763 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _776;\n        if (_753 >= _749.z)\n        {\n            _776 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _776 = (d.z > 0.0) ? 4 : 5;\n        }\n        _763 = _776;\n    }\n    return _763;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _980 = dot(d, right);\n    float _984 = dot(d, up);\n    float _995;\n    if (((_980 * _980) + (_984 * _984)) > 1.0000000133514319600180897396058e-10)\n    {\n        _995 = atan(_984, _980) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _995 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_995 - floor(_995)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1227 = fa_light_base(param);\n    bool _1231 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1227;\n    vec4 _1235 = fa_light_texel(param_1);\n    int param_2 = _1227 + 1;\n    vec4 _1240 = fa_light_texel(param_2);\n    float _1243 = _1240.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1253 = _1231 && (_1243 > 2.5);\n    fa_light_is_area = _1253;\n    bool _1255 = _1243 < 0.5;\n    vec3 l;\n    if (_1255)\n    {\n        l = normalize(_1235.xyz);\n        if (_1231)\n        {\n            int param_3 = _1227 + 6;\n            vec4 _1269 = fa_light_texel(param_3);\n            if (_1269.z > 0.5)\n            {\n                int param_4 = _1227 + 4;\n                vec4 _1279 = fa_light_texel(param_4);\n                int param_5 = _1227 + 5;\n                vec4 _1284 = fa_light_texel(param_5);\n                vec2 param_6 = _1269.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1279.xyz) * _1279.w, (-dot(world_pos, _1284.xyz)) * _1284.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1314 = _1235.xyz;\n        vec3 _1316 = _1314 - world_pos;\n        vec3 to_light = _1316;\n        float _1319 = length(_1316);\n        float reach = _1319;\n        bool front = true;\n        if (_1253)\n        {\n            int param_8 = _1227 + 7;\n            reach = max(_1319 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1227 + 4;\n            vec4 _1343 = fa_light_texel(param_9);\n            int param_10 = _1227 + 5;\n            vec4 _1348 = fa_light_texel(param_10);\n            int param_11 = _1227 + 6;\n            vec4 _1353 = fa_light_texel(param_11);\n            float _1354 = _1353.w;\n            int param_12 = _1227 + 2;\n            vec3 _1361 = normalize(fa_light_texel(param_12).xyz);\n            bool _1363 = _1354 > 1.5;\n            bool _1371;\n            if (!_1363)\n            {\n                _1371 = dot(_1361, to_light) < 0.0;\n            }\n            else\n            {\n                _1371 = _1363;\n            }\n            front = _1371;\n            vec3 r = vec3(0.0);\n            bool _1378 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1389;\n            if (_1378)\n            {\n                _1389 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1389 = _1378;\n            }\n            vec4 _1390;\n            if (_1389)\n            {\n                _1390 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1390 = fa_mesh_fs_params[0];\n            }\n            vec3 _1403 = _1390.xyz - world_pos;\n            bool _1407 = dot(n, n) > 0.5;\n            bool _1415;\n            if (_1407)\n            {\n                _1415 = dot(_1403, _1403) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1415 = _1407;\n            }\n            if (_1415)\n            {\n                r = reflect(-normalize(_1403), normalize(n));\n            }\n            vec3 param_13 = _1314;\n            vec3 param_14 = _1361;\n            vec3 param_15 = _1343.xyz;\n            vec3 param_16 = _1348.xyz;\n            float param_17 = _1343.w;\n            float param_18 = _1348.w;\n            float param_19 = _1354;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1451 = length(to_light);\n        dist = _1451;\n        l = to_light / vec3(max(_1451, 9.9999997473787516355514526367188e-05));\n        float _1465 = reach / max(_1235.w, 0.001000000047497451305389404296875);\n        float _1471 = clamp(1.0 - (_1465 * _1465), 0.0, 1.0);\n        float _1473;\n        if (front)\n        {\n            _1473 = _1471 * _1471;\n        }\n        else\n        {\n            _1473 = 0.0;\n        }\n        atten = _1473;\n        bool _1484 = _1243 < 2.5;\n        if ((_1243 > 1.5) && _1484)\n        {\n            int param_22 = _1227 + 2;\n            vec4 _1492 = fa_light_texel(param_22);\n            float _1502 = _1492.w;\n            int param_23 = _1227 + 3;\n            vec4 _1507 = fa_light_texel(param_23);\n            float _1508 = _1507.x;\n            float cos_inner = _1508;\n            if (_1508 > 1.5)\n            {\n                cos_inner = mix(_1502, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1502, cos_inner, dot(-l, normalize(_1492.xyz)));\n        }\n        if (_1231 && (_1243 < 1.5))\n        {\n            int param_24 = _1227 + 6;\n            vec4 _1532 = fa_light_texel(param_24);\n            if (_1532.z > 0.5)\n            {\n                vec3 _1540 = -to_light;\n                int param_25 = _1227 + 4;\n                int param_26 = _1227 + 5;\n                vec3 _1554 = fa_light_texel(param_25).xyz;\n                vec3 _1558 = fa_light_texel(param_26).xyz;\n                vec3 _1567 = vec3(dot(_1540, _1554), dot(_1540, _1558), dot(_1540, cross(_1554, _1558)));\n                vec3 param_27 = _1567;\n                int _1571 = fa_cube_face(param_27);\n                int param_28 = _1571;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1598 = vec2(dot(_1567, cross(param_29, param_30)), dot(_1567, param_30)) / vec2(max(dot(_1567, param_29), 9.9999997473787516355514526367188e-05));\n                int _1602 = _1571 / 3;\n                vec2 param_31 = _1532.xy + (vec2(float(_1571 - (_1602 * 3)), float(_1602)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1598.x), 0.5 - (0.5 * _1598.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1227 + 7;\n            vec4 _1632 = fa_light_texel(param_33);\n            if (_1632.z > 0.5)\n            {\n                int param_34 = _1227 + 2;\n                int param_35 = _1227 + 4;\n                int param_36 = _1227 + 5;\n                vec2 param_37 = _1632.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1231 && _1484)\n            {\n                int param_42 = _1227 + 6;\n                vec4 _1679 = fa_light_texel(param_42);\n                int param_43 = _1227 + 7;\n                vec4 _1684 = fa_light_texel(param_43);\n                bool _1687 = _1679.z > 0.5;\n                bool _1694;\n                if (!_1687)\n                {\n                    _1694 = _1684.z > 0.5;\n                }\n                else\n                {\n                    _1694 = _1687;\n                }\n                if (_1694)\n                {\n                    int param_44 = _1227 + 2;\n                    vec4 _1701 = fa_light_texel(param_44);\n                    vec3 _1705 = normalize(_1701.xyz);\n                    int param_45 = _1227 + 4;\n                    vec4 _1710 = fa_light_texel(param_45);\n                    int param_46 = _1227 + 5;\n                    vec4 _1715 = fa_light_texel(param_46);\n                    if (_1687)\n                    {\n                        vec3 _1723 = -to_light;\n                        float _1730 = _1701.w;\n                        float _1746 = 0.5 / max(dot(_1723, _1705) * (sqrt(max(1.0 - (_1730 * _1730), 0.0)) / max(_1730, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1679.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1723, _1710.xyz) * _1746), 0.5 - (dot(_1723, _1715.xyz) * _1746));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1684.z > 0.5)\n                    {\n                        vec2 param_49 = _1684.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1705;\n                        vec3 param_52 = _1710.xyz;\n                        vec3 param_53 = _1715.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13508 = _1240.xyz * atten;\n    if (_1231)\n    {\n        _13508 *= fa_light_tint;\n    }\n    int _1815;\n    if (_1255)\n    {\n        _1815 = 0;\n    }\n    else\n    {\n        _1815 = ((_1243 > 1.5) && (_1243 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13508, atten, 1.0, dist, _1815);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2559;\n    if (i == 0)\n    {\n        _2559 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2577;\n        if (i == 1)\n        {\n            _2577 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2585;\n            if (i == 2)\n            {\n                _2585 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2585 = fa_shadows[24].w;\n            }\n            _2577 = _2585;\n        }\n        _2559 = _2577;\n    }\n    return _2559;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3027 = fa_vsm_texel(param);\n    int _3030 = entry & 3;\n    float _3033;\n    if (_3030 == 0)\n    {\n        _3033 = _3027.x;\n    }\n    else\n    {\n        float _3041;\n        if (_3030 == 1)\n        {\n            _3041 = _3027.y;\n        }\n        else\n        {\n            float _3049;\n            if (_3030 == 2)\n            {\n                _3049 = _3027.z;\n            }\n            else\n            {\n                _3049 = _3027.w;\n            }\n            _3041 = _3049;\n        }\n        _3033 = _3041;\n    }\n    return _3033;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3076 = 0.125 * exp2(float(level));\n    float _3082 = exp2(float(got - level));\n    float _3105 = _3076 * _3082;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3076)) + vec2(0.5))) / vec2(_3082)) * _3105), _3105, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3124 = 0.125 * exp2(float(level));\n    vec2 _3133 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3124));\n    float _3135 = _3133.x;\n    bool _3136 = _3135 < 0.0;\n    bool _3143;\n    if (!_3136)\n    {\n        _3143 = _3133.y < 0.0;\n    }\n    else\n    {\n        _3143 = _3136;\n    }\n    bool _3150;\n    if (!_3143)\n    {\n        _3150 = _3135 >= 64.0;\n    }\n    else\n    {\n        _3150 = _3143;\n    }\n    bool _3157;\n    if (!_3150)\n    {\n        _3157 = _3133.y >= 64.0;\n    }\n    else\n    {\n        _3157 = _3150;\n    }\n    if (_3157)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3173 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3133)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3173.y * 64) + _3173.x;\n    float _3185 = fa_vsm_entry(param, param_1);\n    if (_3185 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3197 = (int(_3185 + 0.5) >> 14) & 15;\n    if (_3197 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3197;\n        vec2 param_4 = _3133;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3185);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3133 * _3124), _3124, _3185);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3234 = int(found.w + 0.5);\n    int _3242 = (_3234 & 16383) - 1;\n    int _3248 = int(fa_shadows[44].w + 0.5);\n    float _3252 = found.z * 0.0078125;\n    float _3257;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3257 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3257 = found.z * 0.01171875;\n    }\n    float _3270 = _3257 * b.z;\n    int _3296 = _3242 / _3248;\n    vec2 _3307 = vec2(float(_3242 - (_3296 * _3248)), float(_3296)) * 136.0;\n    uv = ((_3307 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3270)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3307 + vec2(0.5)) / fa_shadows[46].xy, (_3307 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3341 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3346;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3346 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3346 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3270)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3346 * (1.0 + (0.5 * b.w))) / _3341), _3252, _3341, ((_3252 * min(b.w, 3.0)) * 0.5) / _3341);\n    fa_vsm_fresh = float(_3234 >> 18);\n    return (_3234 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2874 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2879 = clamp(dot(n, l), 0.0, 1.0);\n    float _2885 = sqrt(1.0 - (_2879 * _2879));\n    float _2893 = min(_2885 / max(_2879, 0.20000000298023223876953125), 4.0);\n    float _2898;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2898 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2898 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2923 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2898 * _2885)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2923.xy;\n    z = vec4(0.0);\n    float _2931 = _2923.x;\n    bool _2934 = _2931 < rect.x;\n    bool _2943;\n    if (!_2934)\n    {\n        _2943 = _2931 > rect.z;\n    }\n    else\n    {\n        _2943 = _2934;\n    }\n    bool _2952;\n    if (!_2943)\n    {\n        _2952 = _2923.y < rect.y;\n    }\n    else\n    {\n        _2952 = _2943;\n    }\n    bool _2961;\n    if (!_2952)\n    {\n        _2961 = _2923.y > rect.w;\n    }\n    else\n    {\n        _2961 = _2952;\n    }\n    bool _2968;\n    if (!_2961)\n    {\n        _2968 = _2923.z > 1.0;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        return false;\n    }\n    float _2977;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2977 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2977 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2923.z - ((_2977 * (1.0 + (0.5 * _2893))) / _2874), fa_shadows[ci * 1 + 20].x, _2874, ((fa_shadows[ci * 1 + 20].x * min(_2893, 3.0)) * 0.5) / _2874);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2618 = fa_shadow_depth(param, param_1);\n    float _2622;\n    if (conv.x < 0.5)\n    {\n        _2622 = _2618;\n    }\n    else\n    {\n        _2622 = (conv.y * conv.z) / (conv.z - (_2618 * (conv.z - conv.y)));\n    }\n    return _2622;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2520;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2520 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2520 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2520, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2668 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2674 = vec2(cos(_2668), sin(_2668));\n    vec2 dir = _2674;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2683;\n        if (k < 0.0)\n        {\n            _2683 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2683 = k;\n        }\n        float _2705 = clamp((_2683 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2723 = sqrt((float(i) + 0.5) * 0.0625) * _2705;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2723));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2737 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2737 < (zr - (_2723 * plane)))\n            {\n                sum += _2737;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2765 = sum / cnt;\n        float _2775;\n        if (k < 0.0)\n        {\n            _2775 = (-k) / max(_2765, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2775 = k;\n        }\n        fa_shadow_want = ((max(zr - _2765, 0.0) * unit) * _2775) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2674;\n    }\n    float lit = 0.0;\n    int _2809 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2809; i_1++)\n    {\n        float _2828 = sqrt((float(i_1) + 0.5) / float(_2809)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2828));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2828 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2809);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4330 = int(fa_shadows[25].x + 0.5);\n    if (_4330 < 1)\n    {\n        return 1.0;\n    }\n    bool _4339 = fa_shadows[29].y > 0.5;\n    float _4349 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4352;\n    if (_4339)\n    {\n        _4352 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4330 - 1;\n        _4352 = fa_shadow_split_at(param);\n    }\n    if (_4349 > _4352)\n    {\n        return 1.0;\n    }\n    int _4374 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4339)\n    {\n        int _4391 = int(fa_shadows[45].w + 0.5);\n        float _4406 = log2(max(((fa_shadows[45].x * _4349) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4411 = clamp(int(floor(_4406)), 0, _4391);\n        own = _4411;\n        if (((fa_shadows[25].y > 0.0) && (_4406 > 0.0)) && (_4411 < _4391))\n        {\n            t = clamp((fract(_4406) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4436 = (_4374 == 2) && (own < _4391);\n        wide = _4436;\n        int _4438;\n        if (_4436)\n        {\n            _4438 = min((own + 2), _4391);\n        }\n        else\n        {\n            _4438 = own;\n        }\n        m = _4438;\n        end = _4391 + 1;\n        tries = _4391 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4454 = _4330 > 1;\n        bool _4461;\n        if (_4454)\n        {\n            _4461 = _4349 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4461 = _4454;\n        }\n        if (_4461)\n        {\n            m = 1;\n        }\n        bool _4465 = _4330 > 2;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4349 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 2;\n        }\n        bool _4476 = _4330 > 3;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4349 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 3;\n        }\n        int _4487 = min(_4330, 4);\n        end = _4487;\n        tries = _4487;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4339)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4523 = clamp(dot(n, l), 0.0, 1.0);\n        float _4529 = sqrt(1.0 - (_4523 * _4523));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4529, min(_4529 / max(_4523, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4622;\n    int _4693;\n    float _4721;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4339)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4576 = fa_vsm_page_at(param_1, param_2);\n            float _4578 = _4576.w;\n            bool _4579 = _4578 >= 0.0;\n            has = _4579;\n            none = (_4578 > (-1.5)) && (!_4579);\n            if (_4579)\n            {\n                vec4 param_3 = _4576;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4599 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4599;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4615 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4615;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4622 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4622 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4374;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4622;\n            float _4664 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4664;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4693 = end;\n            }\n            else\n            {\n                _4693 = m + 1;\n            }\n            m = _4693;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4339)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4721 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4721 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4740 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4721, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4349 - (fa_shadow_split_at(param_29) - _4740)) / _4740, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4339)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4339)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4789 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4349 - (fa_shadows[24].x - _4789)) / _4789, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4810;\n        if ((found + 1) < _4330)\n        {\n            _4810 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4810 = 1.0;\n        }\n        s = mix(s, _4810, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5000 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5006;\n    if (_5000)\n    {\n        _5006 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5006 = _5000;\n    }\n    if (_5006)\n    {\n        float _5020 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5028 = vec4(fa_world_pos, 1.0);\n        float _5034 = dot(fa_mesh_fs_params[28], _5028);\n        if (_5034 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5053 = vec2(dot(fa_mesh_fs_params[26], _5028), dot(fa_mesh_fs_params[27], _5028)) / vec2(_5034);\n            float _5058 = (_5053.x * 0.5) + 0.5;\n            float _5062;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5062 = (_5053.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5062 = 0.5 - (_5053.y * 0.5);\n            }\n            bool _5078 = _5058 >= 0.0;\n            bool _5084;\n            if (_5078)\n            {\n                _5084 = _5058 < 1.0;\n            }\n            else\n            {\n                _5084 = _5078;\n            }\n            bool _5090;\n            if (_5084)\n            {\n                _5090 = _5062 >= 0.0;\n            }\n            else\n            {\n                _5090 = _5084;\n            }\n            bool _5096;\n            if (_5090)\n            {\n                _5096 = _5062 < 1.0;\n            }\n            else\n            {\n                _5096 = _5090;\n            }\n            if (_5096)\n            {\n                ivec2 _5112 = clamp(ivec2(vec2(_5058, _5062) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5120 = texelFetch(fa_screen_tex_fa_shadow_smp, _5112, 0);\n                bool _5123 = _5120.w > 0.5;\n                bool _5139;\n                if (_5123)\n                {\n                    _5139 = abs(_5020 - _5120.x) <= (((0.00200000009499490261077880859375 * _5020) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5139 = _5123;\n                }\n                if (_5139)\n                {\n                    rt_hit = true;\n                    rt_vis = _5120.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5159 = texelFetch(fa_screen_tex_fa_shadow_smp, _5112 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5160 = _5159.x;\n                        if (_5160 < 16777214.0)\n                        {\n                            float param = _5160;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5173 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5173)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5186 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5186;\n    }\n    if (rt_hit)\n    {\n        float _5191;\n        if (_5173)\n        {\n            _5191 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5191 = rt_vis;\n        }\n        return _5191;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5209 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5216 = texelFetch(fa_screen_tex_fa_shadow_smp, _5209, 0);\n    bool _5219 = _5216.w > 0.5;\n    bool _5229;\n    if (_5219)\n    {\n        _5229 = abs(d - _5216.x) <= tol;\n    }\n    else\n    {\n        _5229 = _5219;\n    }\n    if (_5229)\n    {\n        best = min(best, mod(floor(_5216.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5209;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3405 = int(face.y + 0.5);\n    int _3416 = 32 >> _3405;\n    int _3419 = 32 >> ((want < _3405) ? _3405 : want);\n    int n = _3419;\n    vec2 _3431 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3443 = ivec2(clamp(floor(_3431 * float(_3419)), vec2(0.0), vec2(float(_3419 - 1))));\n    ivec2 page = _3443;\n    int _3461 = (((((_3416 * _3416) - (_3419 * _3419)) * 4) / 3) + (_3443.y * _3419)) + _3443.x;\n    int param = int(face.x + 0.5) + (_3461 >> 2);\n    vec4 _3471 = fa_light_texel(param);\n    int _3474 = _3461 & 3;\n    float _3478;\n    if (_3474 == 0)\n    {\n        _3478 = _3471.x;\n    }\n    else\n    {\n        float _3486;\n        if (_3474 == 1)\n        {\n            _3486 = _3471.y;\n        }\n        else\n        {\n            float _3494;\n            if (_3474 == 2)\n            {\n                _3494 = _3471.z;\n            }\n            else\n            {\n                _3494 = _3471.w;\n            }\n            _3486 = _3494;\n        }\n        _3478 = _3486;\n    }\n    if (_3478 < 0.5)\n    {\n        return -1;\n    }\n    int _3513 = int(_3478 + 0.5);\n    int _3517 = (_3513 >> 14) & 15;\n    int _3519 = 32 >> _3517;\n    n = _3519;\n    float _3522 = float(_3519);\n    page = ivec2(clamp(floor(_3431 * _3522), vec2(0.0), vec2(float(_3519 - 1))));\n    int _3534 = (_3513 & 16383) - 1;\n    int _3539 = int(fa_shadows[44].w + 0.5);\n    float _3550 = ((2.0 * face.z) * q.z) / (_3522 * 128.0);\n    float _3555;\n    if (biases.y > 0.0)\n    {\n        _3555 = biases.y;\n    }\n    else\n    {\n        _3555 = 1.5 * _3550;\n    }\n    vec3 _3569 = q + (dq * _3555);\n    float _3577 = _3569.z;\n    int _3597 = _3534 / _3539;\n    vec2 _3607 = vec2(float(_3534 - (_3597 * _3539)), float(_3597)) * 136.0;\n    uv = ((_3607 + vec2(4.0)) + clamp(((((_3569.xy / vec2((2.0 * face.z) * max(_3577, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3607 + vec2(0.5)) / fa_shadows[46].xy, (_3607 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3637;\n    if (biases.x > 0.0)\n    {\n        _3637 = biases.x;\n    }\n    else\n    {\n        _3637 = 1.5 * _3550;\n    }\n    z = vec4(_3577 - (_3637 * (1.0 + (0.5 * biases.z))), _3550, (_3550 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3513 >> 18);\n    return _3517;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3671 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3678;\n    if (!_3671)\n    {\n        _3678 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3678 = _3671;\n    }\n    if (_3678)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3691 = fa_light_texel(param);\n    float _3692 = _3691.x;\n    if (_3692 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3701 = int(_3692 + 0.5);\n    int param_1 = _3701;\n    vec4 _3705 = fa_light_texel(param_1);\n    int param_2 = _3701 + 1;\n    vec4 _3710 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3713 = _3705.y;\n    if (_3713 > 0.0)\n    {\n        float _3730 = 1.0 - smoothstep(0.75 * _3713, _3713, length(world - fa_shadows[27].xyz));\n        fade = _3730;\n        if (_3730 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3738 = _3705.x;\n    bool _3739 = _3738 > 2.5;\n    int face = 0;\n    bool _3743 = _3738 > 3.5;\n    bool _3755;\n    if (!_3743)\n    {\n        bool _3748 = !_3739;\n        bool _3754;\n        if (_3748)\n        {\n            _3754 = _3738 > 1.5;\n        }\n        else\n        {\n            _3754 = _3748;\n        }\n        _3755 = _3754;\n    }\n    else\n    {\n        _3755 = _3743;\n    }\n    if (_3755)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3769 = clamp(dot(n, l), 0.0, 1.0);\n    float _3775 = sqrt(1.0 - (_3769 * _3769));\n    int _3780 = int(_3705.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3739)\n    {\n        int param_4 = _3701 + 2;\n        vec4 _3799 = fa_light_texel(param_4);\n        int param_5 = (_3701 + 3) + face;\n        vec4 _3806 = fa_light_texel(param_5);\n        if (_3806.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3817 = world - lpos;\n        vec3 axis;\n        if (_3743)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3817;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3775;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3701 + 4;\n            vec3 _3847 = fa_light_texel(param_12).xyz;\n            int param_13 = _3701 + 5;\n            vec3 _3853 = fa_light_texel(param_13).xyz;\n            int param_14 = _3701 + 6;\n            vec3 _3859 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3817, _3847), dot(_3817, _3853), dot(_3817, _3859));\n            vec3 _3879 = vec3(dot(n, _3847), dot(n, _3853), dot(n, _3859));\n            axis = _3879;\n            dq = _3879 * _3775;\n        }\n        planes = _3799.xy;\n        bool _3889 = q.z < _3799.x;\n        bool _3898;\n        if (!_3889)\n        {\n            _3898 = q.z > planes.y;\n        }\n        else\n        {\n            _3898 = _3889;\n        }\n        bool _3911;\n        if (!_3898)\n        {\n            _3911 = abs(q.x) > (_3799.w * q.z);\n        }\n        else\n        {\n            _3911 = _3898;\n        }\n        bool _3924;\n        if (!_3911)\n        {\n            _3924 = abs(q.y) > (_3799.w * q.z);\n        }\n        else\n        {\n            _3924 = _3911;\n        }\n        if (_3924)\n        {\n            return 1.0;\n        }\n        float _3931 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3710.xy, min(sqrt(1.0 - (_3931 * _3931)) / max(abs(dot(n, _3817)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3806.xy, _3799.w, 0.0);\n        int _4004 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3799.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3710.z)), int(_3806.z + 0.5), 5);\n        own = _4004;\n        bool _4009 = (_3780 == 2) && (_4004 < 5);\n        wide = _4009;\n        tries = _4009 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4018 = (_3701 + 2) + (face * 6);\n        int param_15 = _4018;\n        int param_16 = _4018 + 1;\n        int param_17 = _4018 + 3;\n        vec4 _4032 = fa_light_texel(param_17);\n        int param_18 = _4018 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4018 + 5;\n        vec4 _4041 = fa_light_texel(param_19);\n        float _4053 = _4041.x * max(dot(_4032, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4070 = clamp(dot(n, _4032.xyz), -1.0, 1.0);\n        float _4089 = min(sqrt(1.0 - (_4070 * _4070)) / max(abs(dot(n, world - lpos)) / max(dot(_4032, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4092 = _3710.y;\n        float _4094;\n        if (_4092 > 0.0)\n        {\n            _4094 = _4092;\n        }\n        else\n        {\n            _4094 = 1.5 * _4053;\n        }\n        vec4 _4114 = vec4(world + (n * (_4094 * _3775)), 1.0);\n        float _4118 = dot(_4032, _4114);\n        if (_4118 < _4041.y)\n        {\n            return 1.0;\n        }\n        vec2 _4135 = vec2(dot(fa_light_texel(param_15), _4114), dot(fa_light_texel(param_16), _4114)) / vec2(_4118);\n        uv = _4135;\n        bool _4140 = _4135.x < rect.x;\n        bool _4149;\n        if (!_4140)\n        {\n            _4149 = uv.x > rect.z;\n        }\n        else\n        {\n            _4149 = _4140;\n        }\n        bool _4158;\n        if (!_4149)\n        {\n            _4158 = uv.y < rect.y;\n        }\n        else\n        {\n            _4158 = _4149;\n        }\n        bool _4167;\n        if (!_4158)\n        {\n            _4167 = uv.y > rect.w;\n        }\n        else\n        {\n            _4167 = _4158;\n        }\n        if (_4167)\n        {\n            return 1.0;\n        }\n        float _4173 = _3710.x;\n        float _4175;\n        if (_4173 > 0.0)\n        {\n            _4175 = _4173;\n        }\n        else\n        {\n            _4175 = 1.5 * _4053;\n        }\n        z = vec4(_4118 - (_4175 * (1.0 + (0.5 * _4089))), _4053, (_4053 * min(_4089, 3.0)) * 0.5, 0.0);\n        planes = _4041.yz;\n    }\n    float s = -1.0;\n    int _4215;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4247;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3739)\n        {\n            if (wide)\n            {\n                _4215 = min((own + 2), 5);\n            }\n            else\n            {\n                _4215 = own;\n            }\n            int param_20 = _4215;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4236 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4236;\n            if (_4236 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4247 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4247 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3780;\n        float param_37 = _3705.w;\n        float param_38 = _4247;\n        float _4290 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4290 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4290;\n        if (_3739)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4310;\n    if (s < 0.0)\n    {\n        _4310 = 1.0;\n    }\n    else\n    {\n        _4310 = mix(1.0, s, fade);\n    }\n    return _4310;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5592 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5598;\n    if (_5592)\n    {\n        _5598 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5598 = _5592;\n    }\n    bool _5604;\n    if (_5598)\n    {\n        _5604 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5604 = _5598;\n    }\n    if (_5604)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5616 = fa_light_texel(param);\n        float _5617 = _5616.z;\n        if (_5617 > 0.5)\n        {\n            traced = true;\n            float _5630 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5635 = fa_rt_slope;\n            float _5636 = ((0.00200000009499490261077880859375 * _5630) + 0.00999999977648258209228515625) + _5635;\n            vec4 _5642 = vec4(world, 1.0);\n            float _5647 = dot(fa_mesh_fs_params[28], _5642);\n            if (_5647 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5664 = vec2(dot(fa_mesh_fs_params[26], _5642), dot(fa_mesh_fs_params[27], _5642)) / vec2(_5647);\n                float _5669 = (_5664.x * 0.5) + 0.5;\n                float _5673;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5673 = (_5664.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5673 = 0.5 - (_5664.y * 0.5);\n                }\n                bool _5689 = _5669 >= 0.0;\n                bool _5695;\n                if (_5689)\n                {\n                    _5695 = _5669 < 1.0;\n                }\n                else\n                {\n                    _5695 = _5689;\n                }\n                bool _5701;\n                if (_5695)\n                {\n                    _5701 = _5673 >= 0.0;\n                }\n                else\n                {\n                    _5701 = _5695;\n                }\n                bool _5707;\n                if (_5701)\n                {\n                    _5707 = _5673 < 1.0;\n                }\n                else\n                {\n                    _5707 = _5701;\n                }\n                if (_5707)\n                {\n                    ivec2 _5714 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5725 = clamp(ivec2(vec2(_5669, _5673) * fa_mesh_fs_params[24].zw), ivec2(0), _5714 - ivec2(1));\n                    bool _5728 = _5617 < 1.5;\n                    float _5729;\n                    if (_5728)\n                    {\n                        _5729 = 1.0;\n                    }\n                    else\n                    {\n                        _5729 = (_5617 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5743 = texelFetch(fa_screen_tex_fa_shadow_smp, _5725, 0);\n                    bool _5746 = _5743.w > 0.5;\n                    bool _5756;\n                    if (_5746)\n                    {\n                        _5756 = abs(_5630 - _5743.x) <= _5636;\n                    }\n                    else\n                    {\n                        _5756 = _5746;\n                    }\n                    if (_5756)\n                    {\n                        best = mod(floor(_5743.z / _5729), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5725;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5725 + ivec2(-1);\n                        ivec2 param_2 = _5714;\n                        float param_3 = _5630;\n                        float param_4 = _5636;\n                        float param_5 = _5729;\n                        float param_6 = best;\n                        float _5781 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5781;\n                        ivec2 param_7 = _5725 + ivec2(0, -1);\n                        ivec2 param_8 = _5714;\n                        float param_9 = _5630;\n                        float param_10 = _5636;\n                        float param_11 = _5729;\n                        float param_12 = _5781;\n                        float _5795 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5795;\n                        ivec2 param_13 = _5725 + ivec2(1, -1);\n                        ivec2 param_14 = _5714;\n                        float param_15 = _5630;\n                        float param_16 = _5636;\n                        float param_17 = _5729;\n                        float param_18 = _5795;\n                        float _5809 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5809;\n                        ivec2 param_19 = _5725 + ivec2(-1, 0);\n                        ivec2 param_20 = _5714;\n                        float param_21 = _5630;\n                        float param_22 = _5636;\n                        float param_23 = _5729;\n                        float param_24 = _5809;\n                        float _5823 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5823;\n                        ivec2 param_25 = _5725 + ivec2(1, 0);\n                        ivec2 param_26 = _5714;\n                        float param_27 = _5630;\n                        float param_28 = _5636;\n                        float param_29 = _5729;\n                        float param_30 = _5823;\n                        float _5837 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5837;\n                        ivec2 param_31 = _5725 + ivec2(-1, 1);\n                        ivec2 param_32 = _5714;\n                        float param_33 = _5630;\n                        float param_34 = _5636;\n                        float param_35 = _5729;\n                        float param_36 = _5837;\n                        float _5851 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5851;\n                        ivec2 param_37 = _5725 + ivec2(0, 1);\n                        ivec2 param_38 = _5714;\n                        float param_39 = _5630;\n                        float param_40 = _5636;\n                        float param_41 = _5729;\n                        float param_42 = _5851;\n                        float _5865 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5865;\n                        ivec2 param_43 = _5725 + ivec2(1);\n                        ivec2 param_44 = _5714;\n                        float param_45 = _5630;\n                        float param_46 = _5636;\n                        float param_47 = _5729;\n                        float param_48 = _5865;\n                        float _5879 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5879;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5898 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5714.x, 0), 0);\n                        float _5902;\n                        if (_5728)\n                        {\n                            _5902 = _5898.y;\n                        }\n                        else\n                        {\n                            float _5910;\n                            if (_5617 < 2.5)\n                            {\n                                _5910 = _5898.z;\n                            }\n                            else\n                            {\n                                _5910 = _5898.w;\n                            }\n                            _5902 = _5910;\n                        }\n                        if (_5902 < 16777214.0)\n                        {\n                            float param_49 = _5902;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5929 = !traced;\n    bool _5936;\n    if (!_5929)\n    {\n        _5936 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5936 = _5929;\n    }\n    if (_5936)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5949 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5949;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8080 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8087;\n    if (!_8080)\n    {\n        _8087 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8087 = _8080;\n    }\n    if (_8087)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8100 = fa_light_texel(param);\n    float _8101 = _8100.y;\n    float len = _8101;\n    if (_8101 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8111 = fa_mesh_fs_params[65].x > 0.0;\n    bool _8119;\n    if (_8111)\n    {\n        _8119 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _8119 = _8111;\n    }\n    vec4 _8120;\n    if (_8119)\n    {\n        _8120 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _8120 = fa_mesh_fs_params[0];\n    }\n    float _8131 = length(world - _8120.xyz);\n    float _8140 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8131);\n    if (_8140 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8146 = len;\n    float _8149 = min(_8146, 0.89999997615814208984375 * dist);\n    len = _8149;\n    float _8154 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8131);\n    float _8159 = _8154 + (0.5 * _8149);\n    vec3 _8165 = world + (gn * _8154);\n    float _8167 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8228;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8182 = (float(k) + _8167) * 0.083333335816860198974609375;\n        vec3 _8190 = _8165 + (l * (_8182 * len));\n        vec4 _8196 = vec4(_8190, 1.0);\n        float _8201 = dot(fa_mesh_fs_params[28], _8196);\n        if (_8201 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8219 = vec2(dot(fa_mesh_fs_params[26], _8196), dot(fa_mesh_fs_params[27], _8196)) / vec2(_8201);\n        float _8223 = _8219.x * 0.5;\n        float _8224 = _8223 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8228 = (_8219.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8228 = 0.5 - (_8219.y * 0.5);\n        }\n        bool _8244 = _8224 < 0.0;\n        bool _8251;\n        if (!_8244)\n        {\n            _8251 = _8224 >= 1.0;\n        }\n        else\n        {\n            _8251 = _8244;\n        }\n        bool _8258;\n        if (!_8251)\n        {\n            _8258 = _8228 < 0.0;\n        }\n        else\n        {\n            _8258 = _8251;\n        }\n        bool _8265;\n        if (!_8258)\n        {\n            _8265 = _8228 >= 1.0;\n        }\n        else\n        {\n            _8265 = _8258;\n        }\n        if (_8265)\n        {\n            break;\n        }\n        vec4 _8289 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8224, _8228) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8289.w < 0.5)\n        {\n            continue;\n        }\n        float _8307 = (dot(fa_mesh_fs_params[29].xyz, _8190) + fa_mesh_fs_params[29].w) - _8289.x;\n        if ((_8307 > _8154) && (_8307 < _8159))\n        {\n            occ = max(occ, (1.0 - (_8182 * _8182)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8224, 0.5 - _8223), min(_8228, 1.0 - _8228))));\n        }\n    }\n    return 1.0 - (occ * _8140);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9002 = fa_baked_keep(param);\n    if (_9002 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9028 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13591 = _9028.color;\n    float _13592 = _9028.attenuation;\n    float _13593 = _9028.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9032 = shadow_always || fa_light_is_area;\n    bool _9039;\n    if (!_9032)\n    {\n        _9039 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9039 = _9032;\n    }\n    bool _9048;\n    if (!_9039)\n    {\n        _9048 = dot(seen, _9028.direction) > 0.0;\n    }\n    else\n    {\n        _9048 = _9039;\n    }\n    bool _9057;\n    if (!_9048)\n    {\n        _9057 = dot(coat, _9028.direction) > 0.0;\n    }\n    else\n    {\n        _9057 = _9048;\n    }\n    bool _9064;\n    if (_9057)\n    {\n        _9064 = _9028.type == 0;\n    }\n    else\n    {\n        _9064 = _9057;\n    }\n    if (_9064 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9028.direction;\n        float _9075 = fa_shadow_factor(param_5, param_6);\n        _13593 = _9075;\n        _13591 = (_13591 * _9075) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9092;\n        if (_9057)\n        {\n            _9092 = _9028.type != 0;\n        }\n        else\n        {\n            _9092 = _9057;\n        }\n        bool _9098;\n        if (_9092)\n        {\n            _9098 = _13592 > 0.0;\n        }\n        else\n        {\n            _9098 = _9092;\n        }\n        if (_9098)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9028.direction;\n            float _9117 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13593 = _9117;\n            _13591 = (_13591 * _9117) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9136;\n    if (_9057)\n    {\n        _9136 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9136 = _9057;\n    }\n    bool _9142;\n    if (_9136)\n    {\n        _9142 = _13592 > 0.0;\n    }\n    else\n    {\n        _9142 = _9136;\n    }\n    if (_9142)\n    {\n        float _9149;\n        if (_9028.type == 0)\n        {\n            _9149 = 1000000000.0;\n        }\n        else\n        {\n            _9149 = _9028._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9028.direction;\n        float param_18 = _9149;\n        float _9167 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13593 *= _9167;\n        _13591 *= _9167;\n    }\n    float _9180 = _13592;\n    float _9181 = _9180 * _9002;\n    _13592 = _9181;\n    vec3 _9185 = _13591;\n    vec3 _9186 = _9185 * _9002;\n    _13591 = _9186;\n    return LightSample(_9028.direction, _9186, _9181, _13593, _9028._distance, _9028.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9257 = v - (n * dot(v, n));\n    vec3 t = _9257;\n    float _9261 = dot(_9257, _9257);\n    float l2 = _9261;\n    if (_9261 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9271;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9271 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9271 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9271;\n        l2 = dot(_9271, _9271);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9658;\n    if ((j == 0) || (j == 7))\n    {\n        _9658 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9668;\n        if ((j == 3) || (j == 4))\n        {\n            _9668 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9668 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9658 = _9668;\n    }\n    float _9689;\n    if ((j == 1) || (j == 2))\n    {\n        _9689 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9698;\n        if ((j == 5) || (j == 6))\n        {\n            _9698 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9698 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9689 = _9698;\n    }\n    return (pc + (ex * _9658)) + (ey * _9689);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9306 = dot(a, a);\n    float _9310 = dot(b, b);\n    if ((_9306 < 1.0000000195414813782625560981111e-24) || (_9310 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9324 = a * inversesqrt(_9306);\n    vec3 _9329 = b * inversesqrt(_9310);\n    float _9333 = dot(_9324, _9329);\n    float _9336 = abs(_9333);\n    float g = (((((((((((0.0416471660137176513671875 * _9336) - 0.1924748718738555908203125) * _9336) + 0.4179156124591827392578125) * _9336) - 0.616057217121124267578125) * _9336) + 0.777722418308258056640625) * _9336) - 0.999542415142059326171875) * _9336) + 1.570791721343994140625;\n    if (_9333 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9333 * _9333), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9324, _9329) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9393 = a.z > 0.0;\n    bool _9397 = b.z > 0.0;\n    if (_9393 && _9397)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9393 != _9397)\n        {\n            vec3 _9432 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9432.z = 0.0;\n            if (_9393)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9432;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9432;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9432;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9432;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9481 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9507 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9533 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9559 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9481;\n    vec3 param_1 = _9507;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9507;\n    vec3 param_7 = _9533;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9533;\n    vec3 param_13 = _9559;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9559;\n    vec3 param_19 = _9481;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9727 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9745;\n    for (int k = 0; k < (2 * _9727); k++)\n    {\n        bool _9742 = k >= _9727;\n        if (_9742)\n        {\n            _9745 = k - _9727;\n        }\n        else\n        {\n            _9745 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9727 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9791 = 2 * _9745;\n            int param_4 = _9791 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9791 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9791 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9828 = bvec4(_9742);\n        vec4 param_16 = vec4(_9828.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9828.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9828.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9828.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9839 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9742)\n        {\n            vec2 _13928 = sum;\n            _13928.y = _13928.y + _9839;\n            sum = _13928;\n        }\n        else\n        {\n            vec2 _13931 = sum;\n            _13931.x = _13931.x + _9839;\n            sum = _13931;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9863 = fa_light_base(param);\n    int param_1 = _9863;\n    int param_2 = _9863 + 1;\n    int param_3 = _9863 + 2;\n    int param_4 = _9863 + 4;\n    vec4 _9885 = fa_light_texel(param_4);\n    int param_5 = _9863 + 5;\n    vec4 _9890 = fa_light_texel(param_5);\n    int param_6 = _9863 + 6;\n    vec4 _9895 = fa_light_texel(param_6);\n    float _9896 = _9895.w;\n    vec3 _9901 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9903 = _9896 < 1.5;\n    bool _9910;\n    if (_9903)\n    {\n        _9910 = dot(normalize(fa_light_texel(param_3).xyz), _9901) >= 0.0;\n    }\n    else\n    {\n        _9910 = _9903;\n    }\n    if (_9910)\n    {\n        return vec3(0.0);\n    }\n    bool _9919 = (_9896 > 0.5) && _9903;\n    float _9923 = _9919 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9926 = _9885.xyz;\n    float _9928 = _9885.w;\n    vec3 _9934 = _9890.xyz;\n    float _9936 = _9890.w;\n    vec3 up = _9934 * (_9936 * _9923);\n    float _9942;\n    if (_9919)\n    {\n        _9942 = (3.1415927410125732421875 * _9928) * _9928;\n    }\n    else\n    {\n        _9942 = (4.0 * _9928) * _9936;\n    }\n    if (_9896 > 1.5)\n    {\n        vec3 _9968 = cross(_9926, -_9901);\n        vec3 perp = _9968;\n        float _9972 = dot(_9968, _9968);\n        vec3 _9975;\n        if (_9972 > 1.0000000133514319600180897396058e-10)\n        {\n            _9975 = perp * inversesqrt(_9972);\n        }\n        else\n        {\n            _9975 = _9934;\n        }\n        perp = _9975;\n        up = _9975 * _9936;\n    }\n    float _9996 = max(_9942, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10006 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10006;\n    vec3 param_10 = n;\n    vec3 param_11 = _9901;\n    vec3 param_12 = _10006;\n    vec3 param_13 = n;\n    vec3 param_14 = _9926 * (_9928 * _9923);\n    vec3 param_15 = _10006;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10037 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10037;\n    vec2 param_21 = _10037 + vec2(64.0, 0.0);\n    vec4 _10047 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9896;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10059 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10059.x) + (((f0 * _10047.x) + ((vec3(f90) - f0) * _10047.y)) * _10059.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9901, _9901)) + _9996) / _9996) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7691 = 1.0 / alpha;\n    return ((2.0 + _7691) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7691)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7726 = max(dot(L.nc, l), 0.0);\n    float _7732 = max(dot(L.nc, h), 0.0);\n    float _7741 = ((_7732 * _7732) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7741) * _7741)) * (0.5 / max(mix((2.0 * _7726) * L.coat_ndv, _7726 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7726)) * _7726;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10096;\n    if (L.sheen_on)\n    {\n        _10096 = L.sheen_scale;\n    }\n    else\n    {\n        _10096 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10096);\n    vec3 _10109 = normalize(l + v);\n    int param = li;\n    vec3 _10120 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10129 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10109), 0.0);\n        float param_3 = _10129;\n        float param_4 = ndv;\n        result += ((L.sheen * _10120) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10129)) * _10129) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10109;\n        float param_8 = max(dot(v, _10109), 0.0);\n        result += (_10120 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7594 = tdh / at;\n    float _7598 = bdh / ab;\n    float _7610 = ((_7594 * _7594) + (_7598 * _7598)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7610) * _7610);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7794 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7798 = max(_7794 * 0.25, 1.0);\n    float _7820 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7824 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7820) * pow(sqrt(max(1.0 - (_7820 * _7820), 0.0)), _7794)) * (_7794 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7824) * pow(sqrt(max(1.0 - (_7824 * _7824), 0.0)), _7798)) * (_7798 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7871 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7884 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7950 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7950) * _7950);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7884 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7871);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7884;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7884 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7871, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7871));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5250 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5257 = texelFetch(fa_screen_tex_fa_shadow_smp, _5250, 0);\n    float _5263 = abs(d - _5257.x);\n    if ((_5257.w > 0.5) && (_5263 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5263;\n        fa_rt_many_px = _5250;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5280 = vec4(world, 1.0);\n    vec2 _5299 = vec2(dot(fa_mesh_fs_params[26], _5280), dot(fa_mesh_fs_params[27], _5280)) / vec2(max(dot(fa_mesh_fs_params[28], _5280), 9.9999997473787516355514526367188e-05));\n    float _5308;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5308 = (_5299.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5308 = 0.5 - (_5299.y * 0.5);\n    }\n    ivec2 _5326 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5337 = clamp(ivec2(vec2((_5299.x * 0.5) + 0.5, _5308) * fa_mesh_fs_params[24].zw), ivec2(0), _5326 - ivec2(1));\n    float _5346 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5337;\n    ivec2 param_1 = _5326;\n    float param_2 = _5346;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5346)))\n    {\n        ivec2 param_3 = _5337 + ivec2(-1, 0);\n        ivec2 param_4 = _5326;\n        float param_5 = _5346;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5337 + ivec2(1, 0);\n        ivec2 param_7 = _5326;\n        float param_8 = _5346;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5337 + ivec2(0, -1);\n        ivec2 param_10 = _5326;\n        float param_11 = _5346;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5337 + ivec2(0, 1);\n        ivec2 param_13 = _5326;\n        float param_14 = _5346;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5337 + ivec2(-1);\n        ivec2 param_16 = _5326;\n        float param_17 = _5346;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5337 + ivec2(1, -1);\n        ivec2 param_19 = _5326;\n        float param_20 = _5346;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5337 + ivec2(-1, 1);\n        ivec2 param_22 = _5326;\n        float param_23 = _5346;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5337 + ivec2(1);\n        ivec2 param_25 = _5326;\n        float param_26 = _5346;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5337 + ivec2(-2, 0);\n        ivec2 param_28 = _5326;\n        float param_29 = _5346;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5337 + ivec2(2, 0);\n        ivec2 param_31 = _5326;\n        float param_32 = _5346;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5337 + ivec2(0, -2);\n        ivec2 param_34 = _5326;\n        float param_35 = _5346;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5337 + ivec2(0, 2);\n        ivec2 param_37 = _5326;\n        float param_38 = _5346;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5337 + ivec2(-2);\n        ivec2 param_40 = _5326;\n        float param_41 = _5346;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5337 + ivec2(2, -2);\n        ivec2 param_43 = _5326;\n        float param_44 = _5346;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5337 + ivec2(-2, 2);\n        ivec2 param_46 = _5326;\n        float param_47 = _5346;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5337 + ivec2(2);\n        ivec2 param_49 = _5326;\n        float param_50 = _5346;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5337 + ivec2(-3, 0);\n        ivec2 param_52 = _5326;\n        float param_53 = _5346;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5337 + ivec2(3, 0);\n        ivec2 param_55 = _5326;\n        float param_56 = _5346;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5337 + ivec2(0, -3);\n        ivec2 param_58 = _5326;\n        float param_59 = _5346;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5337 + ivec2(0, 3);\n        ivec2 param_61 = _5326;\n        float param_62 = _5346;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5560 = _5326.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5560, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5560, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6859 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6862 = _6859.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6862 * _6862, exp2((-9.27999973297119140625) * ndv)) * _6862) + _6859.y)) + _6859.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6294 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6301 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6308 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6314 = dot(bx.xyz, d);\n    float _6318 = dot(by.xyz, d);\n    float _6322 = dot(bz.xyz, d);\n    float _6328;\n    if (_6314 > 9.9999999747524270787835121154785e-07)\n    {\n        _6328 = (1.0 - _6294) / _6314;\n    }\n    else\n    {\n        float _6342;\n        if (_6314 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6342 = ((-1.0) - _6294) / _6314;\n        }\n        else\n        {\n            _6342 = 1000000015047466219876688855040.0;\n        }\n        _6328 = _6342;\n    }\n    float tx = _6328;\n    float _6359;\n    if (_6318 > 9.9999999747524270787835121154785e-07)\n    {\n        _6359 = (1.0 - _6301) / _6318;\n    }\n    else\n    {\n        float _6372;\n        if (_6318 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6372 = ((-1.0) - _6301) / _6318;\n        }\n        else\n        {\n            _6372 = 1000000015047466219876688855040.0;\n        }\n        _6359 = _6372;\n    }\n    float ty = _6359;\n    float _6388;\n    if (_6322 > 9.9999999747524270787835121154785e-07)\n    {\n        _6388 = (1.0 - _6308) / _6322;\n    }\n    else\n    {\n        float _6401;\n        if (_6322 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6401 = ((-1.0) - _6308) / _6322;\n        }\n        else\n        {\n            _6401 = 1000000015047466219876688855040.0;\n        }\n        _6388 = _6401;\n    }\n    float _6413 = tx;\n    float _6416 = (_6413 > 0.0) ? _6413 : 1000000015047466219876688855040.0;\n    tx = _6416;\n    float _6417 = ty;\n    float _6420 = (_6417 > 0.0) ? _6417 : 1000000015047466219876688855040.0;\n    ty = _6420;\n    float _6430 = min(_6416, min(_6420, (_6388 > 0.0) ? _6388 : 1000000015047466219876688855040.0));\n    if (_6430 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6446 = (fa_world_pos + (d * _6430)) - posw.xyz;\n    vec3 _6451;\n    if (dot(_6446, _6446) > 1.0000000133514319600180897396058e-10)\n    {\n        _6451 = normalize(_6446);\n    }\n    else\n    {\n        _6451 = d;\n    }\n    return _6451;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6127;\n    if (lv == 0)\n    {\n        _6127 = 0.0;\n    }\n    else\n    {\n        _6127 = res + 2.0;\n    }\n    float _6137;\n    if (lv == 0)\n    {\n        _6137 = 0.0;\n    }\n    else\n    {\n        _6137 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6127, _6137)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6183;\n    if (res > 64.5)\n    {\n        _6183 = 5.0;\n    }\n    else\n    {\n        _6183 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6198 = clamp(rough, 0.0, 1.0) * (_6183 - 1.0);\n    int _6205 = int(min(floor(_6198), _6183 - 2.0));\n    float _6210 = _6198 - float(_6205);\n    vec3 param = d;\n    vec2 _6214 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6205;\n    vec2 param_4 = _6214;\n    vec3 _6224 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6210 < 0.00200000009499490261077880859375)\n    {\n        return _6224;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6205 + 1;\n    vec2 param_8 = _6214;\n    return mix(_6224, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6210));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6477 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6481 = _6477 > 0.0005000000237487256526947021484375;\n    bool _6487;\n    if (_6481)\n    {\n        _6487 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6487 = _6481;\n    }\n    if (_6487)\n    {\n        float _6493 = rough * rough;\n        float _6522 = 0.60000002384185791015625 * _6493;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6493)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6522, 0.0500000007450580596923828125 + _6522, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6493 * 0.60000002384185791015625)) * _6477;\n    }\n    vec4 _6586;\n    vec4 _6607;\n    vec4 _6621;\n    vec4 _6635;\n    vec4 _6649;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6477;\n        bool _6576;\n        if (_6481)\n        {\n            _6576 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6576 = _6481;\n        }\n        bool run = _6576;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6586 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6586 = fa_mesh_fs_params[47];\n            }\n            origin = _6586.xy;\n            res = _6586.z;\n            wgt = _6586.w;\n            run = _6586.w > 0.0;\n            if (t == 1)\n            {\n                _6607 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6607 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6621 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6621 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6635 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6635 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6649 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6649 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6607;\n                vec4 param_2 = _6621;\n                vec4 param_3 = _6635;\n                vec4 param_4 = _6649;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7414 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7414, _7414) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7414), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7442;\n            if (L.aniso >= 0.0)\n            {\n                _7442 = L.b;\n            }\n            else\n            {\n                _7442 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7442, v), _7442), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7473 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7473.x) + (vec3(L.f90) * _7473.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7543 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7543.x) + _7543.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8410 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8414 = fa_xm_origin(param_1);\n    vec2 _8420 = (uv * _8410) - vec2(0.5);\n    vec2 _8423 = fract(_8420);\n    vec2 _8426 = floor(_8420);\n    vec2 param_2 = _8410;\n    vec2 param_3 = _8414;\n    vec2 param_4 = _8426;\n    vec2 param_5 = _8410;\n    vec2 param_6 = _8414;\n    vec2 param_7 = _8426 + vec2(1.0, 0.0);\n    vec2 param_8 = _8410;\n    vec2 param_9 = _8414;\n    vec2 param_10 = _8426 + vec2(0.0, 1.0);\n    vec2 param_11 = _8410;\n    vec2 param_12 = _8414;\n    vec2 param_13 = _8426 + vec2(1.0);\n    vec3 _8468 = vec3(_8423.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8468), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8468), vec3(_8423.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8487 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8491 = clamp(lod, 0.0, _8487);\n    int _8495 = int(floor(_8491));\n    int param = _8495;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8505 = float(_8495);\n    float _8506 = _8491 - _8505;\n    bool _8508 = _8506 > 0.001000000047497451305389404296875;\n    bool _8515;\n    if (_8508)\n    {\n        _8515 = _8505 < _8487;\n    }\n    else\n    {\n        _8515 = _8508;\n    }\n    if (_8515)\n    {\n        int param_2 = _8495 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8506));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8541 = fa_env_brdf(param, param_1);\n    vec3 _8565 = ((vec3(1.0) - clamp((f0 * _8541.x) + (vec3(f90) * _8541.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8565;\n    float _8571 = max(s.thickness, 0.0);\n    bool _8576 = _8571 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8576)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8571);\n    }\n    bool _8601 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8607;\n    if (_8601)\n    {\n        _8607 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8607 = _8601;\n    }\n    bool _8614;\n    if (!_8607)\n    {\n        _8614 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8614 = _8607;\n    }\n    if (_8614)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8629 = vec4(fa_world_pos, 1.0);\n    float _8634 = dot(fa_mesh_fs_params[28], _8629);\n    vec2 uv0 = vec2(0.5);\n    if (_8634 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8652 = vec2(dot(fa_mesh_fs_params[26], _8629), dot(fa_mesh_fs_params[27], _8629)) / vec2(_8634);\n        float _8660;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8660 = (_8652.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8660 = 0.5 - (_8652.y * 0.5);\n        }\n        uv0 = vec2((_8652.x * 0.5) + 0.5, _8660);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8681 = fa_xm_size(param_2);\n        vec2 _8689 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8681);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8689), 0).w > 0.5)\n        {\n            int _8709 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8731 = abs(dx) > _8709;\n                    bool _8739;\n                    if (!_8731)\n                    {\n                        _8739 = abs(dy) > _8709;\n                    }\n                    else\n                    {\n                        _8739 = _8731;\n                    }\n                    if (_8739)\n                    {\n                        continue;\n                    }\n                    vec4 _8760 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8689 + vec2(float(dx), float(dy)), vec2(0.0), _8681 - vec2(1.0))), 0);\n                    if (_8760.w > 0.5)\n                    {\n                        acc += _8760.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8565 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8576)\n    {\n        vec4 _8808 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8571), 1.0);\n        float _8813 = dot(fa_mesh_fs_params[28], _8808);\n        uv = vec2(0.5);\n        if (_8813 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8830 = vec2(dot(fa_mesh_fs_params[26], _8808), dot(fa_mesh_fs_params[27], _8808)) / vec2(_8813);\n            float _8838;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8838 = (_8830.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8838 = 0.5 - (_8830.y * 0.5);\n            }\n            uv = vec2((_8830.x * 0.5) + 0.5, _8838);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4854 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4857;\n            if (_4854 == 0)\n            {\n                _4857 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4865;\n                if (_4854 == 1)\n                {\n                    _4865 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4873;\n                    if (_4854 == 2)\n                    {\n                        _4873 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4881;\n                        if (_4854 == 3)\n                        {\n                            _4881 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4891 = bvec3(_4854 == 4);\n                            _4881 = vec3(_4891.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4891.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4891.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4873 = _4881;\n                    }\n                    _4865 = _4873;\n                }\n                _4857 = _4865;\n            }\n            paint = mix(_4857, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4913 = int(fa_shadows[25].x + 0.5);\n    float _4923 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4926 = _4913 > 0;\n    bool _4935;\n    if (_4926)\n    {\n        int param = _4913 - 1;\n        _4935 = _4923 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4935 = _4926;\n    }\n    if (_4935)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4939 = _4913 > 1;\n        bool _4946;\n        if (_4939)\n        {\n            _4946 = _4923 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4946 = _4939;\n        }\n        if (_4946)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4950 = _4913 > 2;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4923 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4961 = _4913 > 3;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4923 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10265 = ivec2(frag) & ivec2(3);\n    int _10268 = _10265.x;\n    int _10271 = _10265.y;\n    int _10272 = _10271 & 1;\n    int _10285 = _10271 >> 1;\n    return (float((4 * ((2 * ((_10268 & 1) ^ _10272)) + _10272)) + ((2 * ((_10268 >> 1) ^ _10285)) + _10285)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10308 = fa_mesh_fs_params[54].z > 0.5;\n    if (_10308)\n    {\n        vec3 param = c;\n        vec3 _10313 = fa_linear_to_srgb(param);\n        c = _10313;\n    }\n    float _10318 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _10323;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _10333;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _10333 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10333 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10333, 0.0);\n        _10323 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10323 = 0.5;\n    }\n    c = floor((c * _10318) + vec3(_10323)) / vec3(_10318);\n    if (_10308)\n    {\n        vec3 param_2 = c;\n        vec3 _10363 = fa_srgb_to_linear(param_2);\n        c = _10363;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13112 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13112 = -_13112;\n    }\n    vec2 param = fa_uv;\n    vec2 _12177 = fa_retro_uv(param);\n    bool _12184 = fa_mesh_fs_params[65].x > 0.0;\n    bool _12192;\n    if (_12184)\n    {\n        _12192 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _12192 = _12184;\n    }\n    vec4 _12193;\n    if (_12192)\n    {\n        _12193 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _12193 = fa_mesh_fs_params[0];\n    }\n    vec3 _12205 = normalize(_12193.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13112, fa_world_tangent, _12177, fa_vertex_color, _12205, gl_FrontFacing);\n    Surface _12213 = fa_standard_surface(param_2);\n    vec3 _13143 = _12213.albedo;\n    float _13144 = _12213.alpha;\n    vec3 _13145 = _12213.normal;\n    float _13146 = _12213.metallic;\n    float _13147 = _12213.roughness;\n    float _13148 = _12213.occlusion;\n    vec3 _13149 = _12213.emission;\n    float _13150 = _12213.clearcoat;\n    float _13151 = _12213.clearcoat_roughness;\n    vec3 _13152 = _12213.sheen_color;\n    float _13153 = _12213.sheen_roughness;\n    float _13154 = _12213.anisotropy;\n    float _13155 = _12213.anisotropy_rotation;\n    float _13156 = _12213.specular;\n    float _13157 = _12213.ior;\n    vec3 _13158 = _12213.specular_color;\n    float _13159 = _12213.transmission;\n    float _13160 = _12213.thickness;\n    vec3 _13161 = _12213.attenuation_color;\n    float _13162 = _12213.attenuation_distance;\n    float _13163 = _12213.hair;\n    float _13164 = _12213.hair_shift;\n    float _13165 = _12213.hair_secondary_shift;\n    vec3 _13166 = _12213.hair_secondary_color;\n    float _13167 = _12213.hair_wrap;\n    vec2 _13168 = _12213.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13112, fa_world_tangent, _12177, fa_vertex_color, _12205, gl_FrontFacing);\n    Surface param_4 = _12213;\n    surface(param_3, param_4);\n    _13143 = param_4.albedo;\n    _13144 = param_4.alpha;\n    _13145 = param_4.normal;\n    _13146 = param_4.metallic;\n    _13147 = param_4.roughness;\n    _13148 = param_4.occlusion;\n    _13149 = param_4.emission;\n    _13150 = param_4.clearcoat;\n    _13151 = param_4.clearcoat_roughness;\n    _13152 = param_4.sheen_color;\n    _13153 = param_4.sheen_roughness;\n    _13154 = param_4.anisotropy;\n    _13155 = param_4.anisotropy_rotation;\n    _13156 = param_4.specular;\n    _13157 = param_4.ior;\n    _13158 = param_4.specular_color;\n    _13159 = param_4.transmission;\n    _13160 = param_4.thickness;\n    _13161 = param_4.attenuation_color;\n    _13162 = param_4.attenuation_distance;\n    _13163 = param_4.hair;\n    _13164 = param_4.hair_shift;\n    _13165 = param_4.hair_secondary_shift;\n    _13166 = param_4.hair_secondary_color;\n    _13167 = param_4.hair_wrap;\n    _13168 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13112;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13143 = param_7;\n    _13145 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166, _13167, _13168);\n        vec3 param_10 = _13112;\n        fa_apply_weather(param_9, param_10);\n        _13143 = param_9.albedo;\n        _13144 = param_9.alpha;\n        _13145 = param_9.normal;\n        _13146 = param_9.metallic;\n        _13147 = param_9.roughness;\n        _13148 = param_9.occlusion;\n        _13149 = param_9.emission;\n        _13150 = param_9.clearcoat;\n        _13151 = param_9.clearcoat_roughness;\n        _13152 = param_9.sheen_color;\n        _13153 = param_9.sheen_roughness;\n        _13154 = param_9.anisotropy;\n        _13155 = param_9.anisotropy_rotation;\n        _13156 = param_9.specular;\n        _13157 = param_9.ior;\n        _13158 = param_9.specular_color;\n        _13159 = param_9.transmission;\n        _13160 = param_9.thickness;\n        _13161 = param_9.attenuation_color;\n        _13162 = param_9.attenuation_distance;\n        _13163 = param_9.hair;\n        _13164 = param_9.hair_shift;\n        _13165 = param_9.hair_secondary_shift;\n        _13166 = param_9.hair_secondary_color;\n        _13167 = param_9.hair_wrap;\n        _13168 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13143;\n    }\n    else\n    {\n        vec3 _12265 = normalize(_13145);\n        float _12272 = clamp(_13146, 0.0, 1.0);\n        float _12276 = clamp(_13147, 0.0500000007450580596923828125, 1.0);\n        float _12280 = _12276 * _12276;\n        float _12284 = _12280 * _12280;\n        float _12289 = max(dot(_12265, _12205), 9.9999997473787516355514526367188e-05);\n        float _12295 = 1.0 - _12272;\n        float _12296 = clamp(_13159, 0.0, 1.0) * _12295;\n        vec3 _12305 = (_13143 * _12295) * (1.0 - _12296);\n        vec3 _12312 = mix(vec3(0.039999999105930328369140625), _13143, vec3(_12272));\n        vec3 f0 = _12312;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _13112, fa_world_tangent, _12177, fa_vertex_color, _12205, gl_FrontFacing);\n        Surface param_12 = Surface(_13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166, _13167, _13168);\n        vec3 param_13 = _12265;\n        vec3 param_14 = _12205;\n        float param_15 = _12272;\n        float param_16 = _12276;\n        vec3 param_17 = _12312;\n        FaLayers _12328 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _12265;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _12305) * _13148;\n        if (_12328.on)\n        {\n            lit *= _12328.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _12426;\n        float _12497;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _12369 = fa_cl_light(param_19);\n            int param_20 = _12369;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            bool _12383 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _12390;\n            if (_12383)\n            {\n                int param_21 = _12369;\n                _12390 = !fa_light_looped(param_21);\n            }\n            else\n            {\n                _12390 = _12383;\n            }\n            if (_12390)\n            {\n                continue;\n            }\n            vec3 sgn = _13112;\n            bool _12399 = fa_mesh_fs_params[58].x > 0.0;\n            bool _12406;\n            if (_12399)\n            {\n                int param_22 = _12369;\n                _12406 = fa_light_type(param_22) < 2.5;\n            }\n            else\n            {\n                _12406 = _12399;\n            }\n            if (_12406)\n            {\n                int param_23 = _12369;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _13112;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            bool _12425;\n            if (_12328.on)\n            {\n                _12425 = _12328.coat > 0.0;\n            }\n            else\n            {\n                _12425 = _12328.on;\n            }\n            if (_12425)\n            {\n                _12426 = _12328.nc;\n            }\n            else\n            {\n                _12426 = _12265;\n            }\n            bool _12446;\n            if (!_12399)\n            {\n                _12446 = _12328.on && _12328.hair_on;\n            }\n            else\n            {\n                _12446 = _12399;\n            }\n            int param_26 = _12369;\n            vec3 param_27 = fa_world_pos;\n            vec3 param_28 = sgn;\n            vec3 param_29 = _12265;\n            vec3 param_30 = _12426;\n            bool param_31 = _12446;\n            LightSample _12461 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31);\n            float _12468 = dot(_12265, _12461.direction);\n            float _12469 = max(_12468, 0.0);\n            float _12475 = _12461.attenuation * _12461.shadow;\n            vec3 _12480 = normalize(_12461.direction + _12205);\n            float _12485 = max(dot(_12265, _12480), 0.0);\n            float _12490 = max(dot(_12205, _12480), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12328.on)\n                {\n                    _12497 = _12328.f90;\n                }\n                else\n                {\n                    _12497 = 1.0;\n                }\n                int param_32 = _12369;\n                vec3 param_33 = fa_world_pos;\n                vec3 param_34 = _12265;\n                vec3 param_35 = _12205;\n                vec3 param_36 = _12305;\n                vec3 param_37 = f0;\n                float param_38 = _12497;\n                float param_39 = _12276;\n                float param_40 = _12289;\n                float param_41 = _12475;\n                vec3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                if (_12328.on)\n                {\n                    FaLayers param_42 = _12328;\n                    vec3 param_43 = area;\n                    int param_44 = _12369;\n                    vec3 param_45 = _12265;\n                    vec3 param_46 = _12205;\n                    vec3 param_47 = _12461.direction;\n                    float param_48 = _12289;\n                    float param_49 = _12475;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_12328.on)\n                {\n                    FaLayers param_50 = _12328;\n                    vec3 param_51 = _12305;\n                    vec3 param_52 = f0;\n                    vec3 param_53 = _12265;\n                    vec3 param_54 = _12205;\n                    vec3 param_55 = _12461.direction;\n                    vec3 param_56 = _12480;\n                    float param_57 = _12469;\n                    float param_58 = _12289;\n                    float param_59 = _12485;\n                    float param_60 = _12490;\n                    float param_61 = _12280;\n                    float param_62 = _12284;\n                    int param_63 = _12369;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63) * fa_light_tint) * _12475));\n                }\n                else\n                {\n                    float _12601 = ((_12485 * _12485) * (_12284 - 1.0)) + 1.0;\n                    int param_64 = _12369;\n                    lit += (((_12305 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12490, 5.0))) * (((_12284 / ((3.1415927410125732421875 * _12601) * _12601)) * (0.5 / max(mix((2.0 * _12469) * _12289, _12469 + _12289, _12280), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12469))) * (fa_light_rgb(param_64) * fa_light_tint)) * (_12469 * _12475));\n                }\n            }\n            if (_12399 && (!fa_light_is_area))\n            {\n                float _12669 = clamp(-_12468, 0.0, 1.0);\n                if (_12669 > 0.0)\n                {\n                    int param_65 = _12369;\n                    lit += (((_12305 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_65) * fa_light_tint)) * (((_12475 * _12669) * pow(clamp(dot(_12205, -_12461.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_66 = fa_world_pos;\n            vec3 param_67 = _12305;\n            vec3 param_68 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _12721 = fa_rt_many(param_66, param_67, param_68);\n            lit += _12721;\n        }\n        FaLayers param_69 = _12328;\n        vec3 param_70 = _12265;\n        vec3 param_71 = _12205;\n        vec3 param_72 = f0;\n        float param_73 = _12276;\n        float param_74 = _13148;\n        lit += fa_layers_ibl(param_69, param_70, param_71, param_72, param_73, param_74);\n        if (_12296 > 0.0)\n        {\n            float _12746;\n            if (_12328.on)\n            {\n                _12746 = _12328.f90;\n            }\n            else\n            {\n                _12746 = 1.0;\n            }\n            float _12754;\n            if (_12328.on)\n            {\n                _12754 = _12328.base_scale;\n            }\n            else\n            {\n                _12754 = 1.0;\n            }\n            Surface param_75 = Surface(_13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166, _13167, _13168);\n            vec3 param_76 = _12265;\n            vec3 param_77 = _12205;\n            float param_78 = _12276;\n            vec3 param_79 = f0;\n            float param_80 = _12746;\n            float param_81 = _12754;\n            float param_82 = _12296;\n            float param_83 = fa_tr_blend;\n            vec3 _12778 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _12778;\n        }\n        result = lit;\n    }\n    vec3 _12785 = result;\n    vec3 _12786 = _12785 + _13149;\n    result = _12786;\n    vec3 param_84 = _12786;\n    vec3 param_85 = fa_world_pos;\n    result = fa_shadow_debug(param_84, param_85);\n    bool _12795 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12802;\n    if (!_12795)\n    {\n        _12802 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12802 = _12795;\n    }\n    if (_12802)\n    {\n        bool _12818;\n        if (_12184)\n        {\n            _12818 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12818 = _12184;\n        }\n        vec4 _12819;\n        if (_12818)\n        {\n            _12819 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12819 = fa_mesh_fs_params[0];\n        }\n        vec3 _12829 = fa_world_pos - _12819.xyz;\n        float _12835 = dot(_12829, fa_mesh_fs_params[9].xyz);\n        bool _12839 = fa_mesh_fs_params[9].w > 0.5;\n        float _12840;\n        if (_12839)\n        {\n            _12840 = _12835;\n        }\n        else\n        {\n            _12840 = length(_12829);\n        }\n        float _12852 = _12840 - fa_mesh_fs_params[8].x;\n        if (_12852 > 0.0)\n        {\n            float _12861 = fa_mesh_fs_params[7].w * _12852;\n            float tau = _12861 * _12861;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12877;\n                if (_12839)\n                {\n                    _12877 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12835);\n                }\n                else\n                {\n                    bool _12897;\n                    if (_12184)\n                    {\n                        _12897 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12897 = _12184;\n                    }\n                    vec4 _12898;\n                    if (_12897)\n                    {\n                        _12898 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12898 = fa_mesh_fs_params[0];\n                    }\n                    _12877 = _12898.y;\n                }\n                float _12917 = mix(_12877, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12840, 0.0, 1.0));\n                float _12921 = fa_world_pos.y - _12917;\n                float _12926 = _12917 - fa_mesh_fs_params[8].z;\n                float _12931 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12934 = _12926 <= 0.0;\n                bool _12935 = !_12934;\n                bool _12941;\n                if (_12935)\n                {\n                    _12941 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12941 = _12934;\n                }\n                float _12942;\n                if (_12941)\n                {\n                    _12942 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12942 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12926, 80.0));\n                }\n                bool _12969;\n                if (_12935)\n                {\n                    _12969 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12969 = _12934;\n                }\n                float _12970;\n                if (_12969)\n                {\n                    _12970 = fa_mesh_fs_params[8].y * _12926;\n                }\n                else\n                {\n                    _12970 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12926, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12995 = _12931 <= 0.0;\n                bool _13002;\n                if (!_12995)\n                {\n                    _13002 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13002 = _12995;\n                }\n                float _13003;\n                if (_13002)\n                {\n                    _13003 = fa_mesh_fs_params[8].y * _12931;\n                }\n                else\n                {\n                    _13003 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12931, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13030;\n                if (abs(_12921) < 0.001000000047497451305389404296875)\n                {\n                    _13030 = _12942;\n                }\n                else\n                {\n                    _13030 = (_13003 - _12970) / _12921;\n                }\n                tau += (_12852 * max(_13030, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12840 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13083 = 1.0 - fa_tr_blend;\n        result /= vec3(_13083);\n        _13144 *= _13083;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_86 = result;\n        vec3 _13100 = fa_retro_depth(param_86);\n        result = _13100;\n    }\n    fa_frag_color = vec4(result, _13144);\n}\n\n",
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
            "inst_name": "_874",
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
            "inst_name": "_2571",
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
            "inst_name": "_10186",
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
            "inst_name": "_874",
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
            "inst_name": "_2571",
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
            "inst_name": "_10186",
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
            "inst_name": "_874",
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
            "inst_name": "_2571",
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
            "inst_name": "_10186",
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
            "inst_name": "_874",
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
            "inst_name": "_2571",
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
            "inst_name": "_10186",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _220;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _273 = fa_tex_fix(param_2, param_3);\n    vec4 _983 = base_t;\n    _983.x = _273.x;\n    _983.y = _273.y;\n    _983.z = _273.z;\n    base_t = _983;\n    vec4 _288 = (_983 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _926 = i.world_normal;\n    vec2 _949 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _326 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_326 * 2.0) - vec3(1.0);\n        bool _334 = fa_mesh_fs_params[57].w > 0.5;\n        bool _341;\n        if (_334)\n        {\n            _341 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _949 = m.xy;\n        }\n        else\n        {\n            vec3 _350 = m;\n            vec2 _352 = _350.xy * fa_mesh_fs_params[6].x;\n            vec3 _991 = _350;\n            _991.x = _352.x;\n            _991.y = _352.y;\n            m = _991;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _991;\n            _926 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _383 = fa_tex_fix(param_12, param_13);\n    vec4 _994 = mrt;\n    _994.x = _383.x;\n    _994.y = _383.y;\n    _994.z = _383.z;\n    mrt = _994;\n    vec4 _415 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _459 = fa_tex_fix(param_20, param_21);\n    float _931 = fa_mesh_fs_params[20].x;\n    float _932 = fa_mesh_fs_params[20].y;\n    float _935 = fa_mesh_fs_params[20].z;\n    float _934 = fa_mesh_fs_params[21].w;\n    float _937 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _931 *= _427.y;\n            _932 *= _427.z;\n            _934 *= _415.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _935 *= mrt.x;\n            _937 *= mrt.w;\n        }\n    }\n    return Surface(_288.xyz, _288.w, _926, clamp(fa_mesh_fs_params[5].x * _383.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _383.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_427.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _459), _931, _932, fa_mesh_fs_params[21].xyz, _934, _935, fa_mesh_fs_params[20].w, _937, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _949);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _797 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _797 = -_797;\n    }\n    vec2 param = fa_uv;\n    vec2 _629 = fa_retro_uv(param);\n    bool _637 = fa_mesh_fs_params[65].x > 0.0;\n    bool _645;\n    if (_637)\n    {\n        _645 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _645 = _637;\n    }\n    vec4 _646;\n    if (_645)\n    {\n        _646 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _646 = fa_mesh_fs_params[0];\n    }\n    vec3 _659 = normalize(_646.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _674 = normalize(param_3.normal);\n    vec3 _689 = normalize(vec3(dot(fa_pre_r0, _674), dot(fa_pre_r1, _674), dot(fa_pre_r2, _674)));\n    float _701 = _689.z;\n    vec2 e = _689.xy / vec2((abs(_689.x) + abs(_689.y)) + abs(_701));\n    if (_701 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _744 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _751;\n    if (_744)\n    {\n        _751 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _751 = _744;\n    }\n    if (_751)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
