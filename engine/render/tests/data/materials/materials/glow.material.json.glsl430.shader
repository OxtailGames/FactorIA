{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "glsl430",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6507[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9702;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9702 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9702 = uv;\n    }\n    return _9702;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1804 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    bool _1819;\n    if (!_1811)\n    {\n        _1819 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1819 = _1811;\n    }\n    bool _1826;\n    if (!_1819)\n    {\n        _1826 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1826 = _1819;\n    }\n    bool _1833;\n    if (!_1826)\n    {\n        _1833 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1833 = _1826;\n    }\n    if (_1833)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1843 = vec4(world_pos, 1.0);\n    float _1849 = dot(fa_mesh_fs_params[16], _1843);\n    if (!(_1849 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1871 = vec2(dot(fa_mesh_fs_params[14], _1843), dot(fa_mesh_fs_params[15], _1843)) / vec2(_1849);\n    int _1875 = int(fa_mesh_fs_params[18].x);\n    int _1879 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1879) + clamp(int(floor(((_1871.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1879 - 1)) * _1875)) + clamp(int(floor(((_1871.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1875 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    return ivec2(int(_1955.x), int(_1955.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8449 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8452 = fwidth(_8449);\n    bool _8455 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8462;\n    if (!_8455)\n    {\n        _8462 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8462 = _8455;\n    }\n    if (_8462)\n    {\n        fa_rt_slope = min(1.5 * _8452, 0.100000001490116119384765625 * _8449);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8477 = fa_cluster_lookup(param);\n    fa_cl_slot = _8477.x;\n    fa_cl_local = _8477.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9686 = fa_linear_to_srgb(param);\n        c = _9686;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9694 = fa_srgb_to_linear(param_1);\n            c = _9694;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _651;\n    if (i.front_facing)\n    {\n        _651 = i.world_normal;\n    }\n    else\n    {\n        _651 = -i.world_normal;\n    }\n    vec3 _675 = normalize(i.world_tangent.xyz - (_651 * dot(_651, i.world_tangent.xyz)));\n    vec3 _702 = normalize(((_675 * m.x) + ((cross(_651, _675) * i.world_tangent.w) * m.y)) + (_651 * m.z));\n    vec3 _705;\n    if (i.front_facing)\n    {\n        _705 = _702;\n    }\n    else\n    {\n        _705 = -_702;\n    }\n    return _705;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9848 = fa_tex_fix(param_2, param_3);\n    vec4 _13315 = base_t;\n    _13315.x = _9848.x;\n    _13315.y = _9848.y;\n    _13315.z = _9848.z;\n    base_t = _13315;\n    vec4 _9862 = (_13315 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12988 = i.world_normal;\n    vec2 _13011 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9897 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9897 * 2.0) - vec3(1.0);\n        bool _9904 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9911;\n        if (_9904)\n        {\n            _9911 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9911 = _9904;\n        }\n        if (_9911)\n        {\n            _13011 = m.xy;\n        }\n        else\n        {\n            vec3 _9920 = m;\n            vec2 _9922 = _9920.xy * fa_mesh_fs_params[6].x;\n            vec3 _13323 = _9920;\n            _13323.x = _9922.x;\n            _13323.y = _9922.y;\n            m = _13323;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13323;\n            _12988 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9952 = fa_tex_fix(param_12, param_13);\n    vec4 _13326 = mrt;\n    _13326.x = _9952.x;\n    _13326.y = _9952.y;\n    _13326.z = _9952.z;\n    mrt = _13326;\n    vec4 _9982 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9982.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9993 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10025 = fa_tex_fix(param_20, param_21);\n    float _12993 = fa_mesh_fs_params[20].x;\n    float _12994 = fa_mesh_fs_params[20].y;\n    float _12997 = fa_mesh_fs_params[20].z;\n    float _12996 = fa_mesh_fs_params[21].w;\n    float _12999 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12993 *= _9993.y;\n            _12994 *= _9993.z;\n            _12996 *= _9982.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12997 *= mrt.x;\n            _12999 *= mrt.w;\n        }\n    }\n    return Surface(_9862.xyz, _9862.w, _12988, clamp(fa_mesh_fs_params[5].x * _9952.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9952.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9993.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10025), _12993, _12994, fa_mesh_fs_params[21].xyz, _12996, _12997, fa_mesh_fs_params[20].w, _12999, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13011);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2035 = rect.zw - rect.xy;\n    vec2 _2039 = _2035 * atlas;\n    vec2 _2043 = ddx * _2039;\n    vec2 _2047 = ddy * _2039;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2035), clamp(0.5 * log2(max(max(dot(_2043, _2043), dot(_2047, _2047)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2080 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2087;\n    if (!_2080)\n    {\n        _2087 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2087 = _2080;\n    }\n    if (_2087)\n    {\n        return;\n    }\n    vec3 _2093 = dFdx(world_pos);\n    vec3 _2096 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2100 = fa_cluster_texel(param);\n    int _2104 = int(_2100.w);\n    if (_2104 < 1)\n    {\n        return;\n    }\n    int _2114 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2114;\n    vec4 _2118 = fa_light_texel(param_1);\n    vec2 _2121 = _2118.yz;\n    int _2125 = int(_2118.w);\n    int param_2 = _2114 + 1;\n    vec4 _2130 = fa_light_texel(param_2);\n    float _2131 = _2130.x;\n    int _2137 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2141 = int(_2100.z);\n    vec3 _2406;\n    for (int k = 0; k < _2104; k++)\n    {\n        int _2154 = _2141 + k;\n        int param_3 = _2125 + (_2154 >> 2);\n        int _2171 = (_2114 + 2) + (int(fa_light_texel(param_3)[_2154 & 3]) * 7);\n        int param_4 = _2171 + 6;\n        vec4 _2176 = fa_light_texel(param_4);\n        if (((int(_2176.w + 0.5) >> _2137) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2171;\n        vec4 _2191 = fa_light_texel(param_5);\n        int param_6 = _2171 + 1;\n        vec4 _2196 = fa_light_texel(param_6);\n        int param_7 = _2171 + 2;\n        vec4 _2201 = fa_light_texel(param_7);\n        vec3 _2204 = _2191.xyz;\n        float _2209 = dot(_2204, world_pos) + _2191.w;\n        vec3 _2211 = _2196.xyz;\n        float _2216 = dot(_2211, world_pos) + _2196.w;\n        vec3 _2218 = _2201.xyz;\n        float _2223 = dot(_2218, world_pos) + _2201.w;\n        bool _2228 = abs(_2209) > 0.5;\n        bool _2236;\n        if (!_2228)\n        {\n            _2236 = abs(_2216) > 0.5;\n        }\n        else\n        {\n            _2236 = _2228;\n        }\n        bool _2244;\n        if (!_2236)\n        {\n            _2244 = abs(_2223) > 0.5;\n        }\n        else\n        {\n            _2244 = _2236;\n        }\n        if (_2244)\n        {\n            continue;\n        }\n        float _2259 = clamp(dot(geo_normal, normalize(_2218)) * _2176.z, 0.0, 1.0);\n        if (_2259 <= 0.0)\n        {\n            continue;\n        }\n        float _2279 = (clamp((0.5 - abs(_2223)) * 10.0, 0.0, 1.0) * _2259) * _2176.x;\n        vec2 _2287 = vec2(_2209 + 0.5, 0.5 - _2216);\n        vec2 _2297 = vec2(dot(_2204, _2093), dot(_2211, _2093));\n        vec2 _2307 = vec2(dot(_2204, _2096), dot(_2211, _2096));\n        int param_8 = _2171 + 5;\n        vec4 _2312 = fa_light_texel(param_8);\n        int param_9 = _2171 + 3;\n        vec4 _2317 = fa_light_texel(param_9);\n        int param_10 = _2171 + 4;\n        vec4 _2322 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2312.xyz;\n        bool _2332 = _2317.z > _2317.x;\n        if (_2332)\n        {\n            vec4 param_11 = _2317;\n            vec2 param_12 = _2287;\n            vec2 param_13 = _2121;\n            vec2 param_14 = _2297;\n            vec2 param_15 = _2307;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2131 > 0.5) && (_2131 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2358 = fa_dc_to_linear(param_16);\n                vec4 _13089 = tx;\n                _13089.x = _2358.x;\n                _13089.y = _2358.y;\n                _13089.z = _2358.z;\n                tx = _13089;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2279 * tex_a) * _2312.w, 0.0, 1.0)));\n        if (_2322.z > _2322.x)\n        {\n            vec4 param_17 = _2322;\n            vec2 param_18 = _2287;\n            vec2 param_19 = _2121;\n            vec2 param_20 = _2297;\n            vec2 param_21 = _2307;\n            vec4 _2402 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2131 > 1.5)\n            {\n                vec3 param_22 = _2402.xyz;\n                vec3 _2412 = fa_dc_to_srgb(param_22);\n                _2406 = _2412;\n            }\n            else\n            {\n                _2406 = _2402.xyz;\n            }\n            vec3 _2421 = (_2406 * 2.0) - vec3(1.0);\n            vec2 _2426 = _2421.xy * _2176.y;\n            vec3 _2448 = (normalize(_2204) * _2426.x) + (normalize(_2211) * _2426.y);\n            vec3 _2451 = normalize(normal);\n            normal = normalize(mix(_2451, normalize((_2451 * max(_2421.z, 0.0500000007450580596923828125)) + (_2448 - (_2451 * dot(_2451, _2448)))), vec3(clamp(_2279 * (_2332 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10354 = ix < org.x;\n    bool _10363;\n    if (!_10354)\n    {\n        _10363 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10363 = _10354;\n    }\n    bool _10371;\n    if (!_10363)\n    {\n        _10371 = iz < org.y;\n    }\n    else\n    {\n        _10371 = _10363;\n    }\n    bool _10380;\n    if (!_10371)\n    {\n        _10380 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10380 = _10371;\n    }\n    if (_10380)\n    {\n        return 0.0;\n    }\n    int _10390 = ((ix & 31) * 32) + (iz & 31);\n    int _10395 = base + (_10390 >> 2);\n    vec4 _10406 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10395 & 1023, _10395 >> 10), 0);\n    int _10409 = _10390 & 3;\n    float _10413;\n    if (_10409 == 0)\n    {\n        _10413 = _10406.x;\n    }\n    else\n    {\n        float _10421;\n        if (_10409 == 1)\n        {\n            _10421 = _10406.y;\n        }\n        else\n        {\n            float _10429;\n            if (_10409 == 2)\n            {\n                _10429 = _10406.z;\n            }\n            else\n            {\n                _10429 = _10406.w;\n            }\n            _10421 = _10429;\n        }\n        _10413 = _10421;\n    }\n    return float(y < (_10413 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10459 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10464 = _10459.xz - vec2(0.5);\n    vec2 _10467 = floor(_10464);\n    vec2 _10471 = _10464 - _10467;\n    int _10475 = int(_10467.x);\n    int _10479 = int(_10467.y);\n    int _10483 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10491 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10475;\n    int param_1 = _10479;\n    float _10499 = _10459.y;\n    float param_2 = _10499;\n    int param_3 = _10483;\n    ivec2 param_4 = _10491;\n    int _10507 = _10475 + 1;\n    int param_5 = _10507;\n    int param_6 = _10479;\n    float param_7 = _10499;\n    int param_8 = _10483;\n    ivec2 param_9 = _10491;\n    int _10521 = _10479 + 1;\n    int param_10 = _10475;\n    int param_11 = _10521;\n    float param_12 = _10499;\n    int param_13 = _10483;\n    ivec2 param_14 = _10491;\n    int param_15 = _10507;\n    int param_16 = _10521;\n    float param_17 = _10499;\n    int param_18 = _10483;\n    ivec2 param_19 = _10491;\n    float _10551 = _10471.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10551), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10551), _10471.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10141 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10151 = _10141 + vec3(dot(_10141, _10141.yzx + vec3(33.3300018310546875)));\n    return fract((_10151.x + _10151.y) * _10151.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10165 = floor(p);\n    vec2 _10168 = fract(p);\n    vec2 _10176 = (_10168 * _10168) * (vec2(3.0) - (_10168 * 2.0));\n    vec2 _10181 = mod(_10165, vec2(period));\n    vec2 _10188 = mod(_10165 + vec2(1.0), vec2(period));\n    vec2 param = _10181;\n    vec2 param_1 = vec2(_10188.x, _10181.y);\n    float _10200 = _10176.x;\n    vec2 param_2 = vec2(_10181.x, _10188.y);\n    vec2 param_3 = _10188;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10200), mix(fa_hash21(param_2), fa_hash21(param_3), _10200), _10176.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10243 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10243 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10251 = xz * 3.0;\n    vec2 _10257 = mod(floor(_10251), vec2(3840.0));\n    vec2 param = _10257 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10275 = fract(_10251) - vec2(0.5);\n    vec2 param_1 = _10257 + vec2(3.0);\n    vec2 param_2 = _10257 + vec2(29.0);\n    vec2 _10293 = _10275 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10257 + vec2(17.0);\n    float _10305 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10308 = length(_10293);\n    float _10313 = _10308 - (_10305 * 0.3499999940395355224609375);\n    return (_10293 / vec2(max(_10308, 9.9999997473787516355514526367188e-05))) * ((sin(_10313 * 70.0) * (((1.0 - _10305) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10313)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10275.x), abs(_10275.y))))) * _10243);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10567 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10567;\n    float _10571 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10571;\n    float _10575 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10575;\n    if (((_10567 <= 0.0) && (_10571 <= 0.0)) && (_10575 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10593 = 1.0 - fa_shelter(param);\n    float _10595 = wet;\n    float _10596 = _10595 * _10593;\n    wet = _10596;\n    float _10598 = snow;\n    float _10599 = _10598 * _10593;\n    snow = _10599;\n    float _10601 = pud;\n    float _10602 = _10601 * _10593;\n    pud = _10602;\n    if (((_10596 <= 0.0) && (_10599 <= 0.0)) && (_10602 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10617 = s.normal;\n    float _10621 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10617).y);\n    float _10624 = s.metallic;\n    float _10626 = 1.0 - clamp(_10624, 0.0, 1.0);\n    float _10630 = 1.0 - _10621;\n    float _10631 = wet * _10630;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10631) * _10626));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10631);\n    float _10654 = (0.300000011920928955078125 * _10631) * _10626;\n    if (_10654 > s.clearcoat)\n    {\n        s.clearcoat = _10654;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10667;\n    if (pud > 0.0)\n    {\n        _10667 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10667 = 0.0;\n    }\n    if (_10667 > 0.0)\n    {\n        vec2 _10685 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10685 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10685 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10718 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10667) * _10630;\n        if (_10718 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10718));\n            float _10733 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10733 > 0.0)\n            {\n                vec2 param_5 = _10685;\n                float param_6 = _10733;\n                float param_7 = fa_footprint;\n                vec2 _10745 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10745.x, 0.0, _10745.y) * _10718);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10718));\n            s.metallic *= (1.0 - _10718);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10718);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10718);\n            s.clearcoat = max(s.clearcoat, _10718);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10621 * 0.949999988079071044921875));\n    s.metallic *= _10630;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10621);\n    s.clearcoat *= _10630;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6432 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6440 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6443 = int(_6432);\n    int _6446 = int(_6440);\n    float _6456 = _6440 - float(_6446);\n    int _6511 = (_6443 * 9) + _6446;\n    int _6531 = ((_6443 + 1) * 9) + _6446;\n    return mix(mix(_6507[_6511], _6507[_6511 + 1], _6456), mix(_6507[_6531], _6507[_6531 + 1], _6456), _6432 - float(_6443));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12897 = false;\n    float _12898 = 1.0;\n    float _12899 = 1.0;\n    float _12900 = 1.0;\n    float _12901 = 0.0;\n    float _12902 = 0.0;\n    float _12903 = 0.0;\n    float _12904 = 0.0;\n    float _12906 = 1.0;\n    bool _12907 = false;\n    vec3 _12908 = vec3(0.0);\n    float _12909 = 1.0;\n    float _12910 = 1.0;\n    float _12911 = 1.0;\n    float _12912 = 0.0;\n    float _12913 = 0.0;\n    vec3 _12914 = vec3(1.0, 0.0, 0.0);\n    vec3 _12915 = vec3(0.0, 0.0, 1.0);\n    float _12916 = 1.0;\n    float _12917 = 1.0;\n    bool _12918 = false;\n    float _12919 = 0.0;\n    vec3 _12920 = vec3(1.0, 0.0, 0.0);\n    float _12921 = 0.0;\n    float _12922 = 0.0;\n    vec3 _12923 = vec3(1.0);\n    float _12924 = 0.0;\n    float _6590 = clamp(s.specular, 0.0, 1.0);\n    float _6594 = clamp(s.ior, 1.0, 3.0);\n    bool _6599 = (_6590 != 1.0) || (_6594 != 1.5);\n    bool _6607;\n    if (!_6599)\n    {\n        _6607 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6607 = _6599;\n    }\n    if (_6607)\n    {\n        float _6615 = (_6594 - 1.0) / (_6594 + 1.0);\n        f0 = mix(min(vec3(_6615 * _6615) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6590, s.albedo, vec3(metallic));\n        _12898 = mix(_6590, 1.0, metallic);\n        _12897 = true;\n    }\n    float _6642 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6642 > 0.0)\n    {\n        float _6650 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12901 = _6642;\n        _12902 = _6650;\n        float _6657 = _6650 * _6650;\n        _12903 = _6657;\n        _12904 = _6657 * _6657;\n        float _6669 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12906 = _6669;\n        _12899 = 1.0 - (_6642 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6669, 0.0, 1.0), 5.0))));\n        _12897 = true;\n    }\n    vec3 _6688 = max(s.sheen_color, vec3(0.0));\n    float _6697 = max(_6688.x, max(_6688.y, _6688.z));\n    if (_6697 > 0.0)\n    {\n        float _6705 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12907 = true;\n        _12908 = _6688;\n        _12909 = _6705;\n        _12910 = _6705 * _6705;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6705;\n        float _6722 = fa_sheen_albedo(param, param_1);\n        _12912 = _6722;\n        _12911 = 1.0 - min(_6697 * _6722, 1.0);\n        _12897 = true;\n    }\n    _12900 = _12899 * _12911;\n    float _6741 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6741 != 0.0)\n    {\n        vec3 _6756 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6756;\n        if (dot(_6756, _6756) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6768 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6768.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6768.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6768.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6772 = t;\n        vec3 _6773 = normalize(_6772);\n        t = _6773;\n        vec3 _6798 = normalize((_6773 * cos(s.anisotropy_rotation)) + ((cross(n, _6773) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12914 = _6798;\n        _12915 = cross(n, _6798);\n        float _6808 = roughness * roughness;\n        float _6814 = mix(_6808, 1.0, _6741 * _6741);\n        bool _6816 = _6741 > 0.0;\n        _12916 = _6816 ? _6814 : _6808;\n        _12917 = _6816 ? _6808 : _6814;\n        _12913 = _6741;\n        _12897 = true;\n    }\n    float _6833 = clamp(s.hair, 0.0, 1.0);\n    if (_6833 > 0.0)\n    {\n        vec3 _6848 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6848;\n        if (dot(_6848, _6848) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6859 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6859.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6859.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6859.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6863 = t_1;\n        vec3 _6864 = normalize(_6863);\n        t_1 = _6864;\n        vec3 _6873 = cross(n, _6864) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12920 = normalize((t_1 * s.hair_flow.x) + (_6873 * s.hair_flow.y));\n        }\n        else\n        {\n            _12920 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6873 * sin(s.anisotropy_rotation)));\n        }\n        _12918 = true;\n        _12919 = _6833;\n        _12921 = clamp(s.hair_shift, -1.0, 1.0);\n        _12922 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12923 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12924 = clamp(s.hair_wrap, 0.0, 1.0) * _6833;\n        _12897 = true;\n    }\n    return FaLayers(_12897, _12898, _12899, _12900, _12901, _12902, _12903, _12904, i.world_normal, _12906, _12907, _12908, _12909, _12910, _12911, _12912, _12913, _12914, _12915, _12916, _12917, _12918, _12919, _12920, _12921, _12922, _12923, _12924);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5592 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5592;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6244 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6249 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6244 > 0.0005000000237487256526947021484375)\n    {\n        if (_6249)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6244;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6244;\n        }\n    }\n    bool _6299 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6299)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6330 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6330)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6249 || _6299) || _6330)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5612 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5615 = _5612.x;\n    float _5617 = _5612.z;\n    vec2 e = vec2(_5615, _5617);\n    if (_5612.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5617)) * ((_5615 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5615)) * ((_5617 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10833 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10838 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10843 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10848 = fa_light_texel(param_3);\n    bool _10851 = _10848.z < 0.5;\n    bool _10859;\n    if (!_10851)\n    {\n        _10859 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10859 = _10851;\n    }\n    if (_10859)\n    {\n        return vec3(0.0);\n    }\n    float _10866 = max(_10833.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10869 = _10838.xyz;\n    vec3 _10873 = _10833.xyz;\n    vec3 _10877 = (fa_world_pos - _10873) / vec3(_10866);\n    vec3 _10886 = min(_10877 + vec3(0.5), (_10869 - vec3(0.5)) - _10877);\n    float _10895 = min(_10886.x, min(_10886.y, _10886.z));\n    if (!(_10895 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10910 = _10869 - vec3(1.0);\n    vec3 _10911 = clamp(_10877, vec3(0.0), _10910);\n    vec3 _10919 = min(floor(_10911), max(_10869 - vec3(2.0), vec3(0.0)));\n    vec3 _10923 = _10911 - _10919;\n    vec3 _10934 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10866));\n    int _10939 = int(_10843.y + 0.5);\n    float _10944 = 0.3257350027561187744140625 * n.y;\n    float _10948 = 0.3257350027561187744140625 * n.z;\n    float _10952 = 0.3257350027561187744140625 * n.x;\n    float _10959 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10966 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10975 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10982 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10995 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11002 = 8 + int(_10848.w);\n    float _11029;\n    float _11042;\n    float _11056;\n    for (int k = 0; k < _11002; k++)\n    {\n        float _11015 = float(k & 1);\n        float _11019 = float((k >> 1) & 1);\n        float _11023 = float((k >> 2) & 1);\n        if (_11015 > 0.5)\n        {\n            _11029 = _10923.x;\n        }\n        else\n        {\n            _11029 = 1.0 - _10923.x;\n        }\n        if (_11019 > 0.5)\n        {\n            _11042 = _10923.y;\n        }\n        else\n        {\n            _11042 = 1.0 - _10923.y;\n        }\n        if (_11023 > 0.5)\n        {\n            _11056 = _10923.z;\n        }\n        else\n        {\n            _11056 = 1.0 - _10923.z;\n        }\n        float _11066 = (_11029 * _11042) * _11056;\n        if (!(_11066 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11079 = min(_10919 + vec3(_11015, _11019, _11023), _10910);\n        int _11099 = int(((_10843.x + _11079.x) + (_10838.x * (_11079.y + (_10838.y * _11079.z)))) + 0.5);\n        vec2 _11113 = vec2(float(_11099 % _10939) * 10.0, 1024.0 + (float(_11099 / _10939) * 11.0));\n        vec2 param_4 = _11113 + vec2(9.5, 10.5);\n        vec4 _11121 = fa_gi_fetch(param_4);\n        bool _11124 = _11121.y < 0.5;\n        bool _11133;\n        if (!_11124)\n        {\n            _11133 = _11121.x > _10848.y;\n        }\n        else\n        {\n            _11133 = _11124;\n        }\n        if (_11133)\n        {\n            continue;\n        }\n        vec3 _11145 = _10934 - (_10873 + (_11079 * _10866));\n        float _11148 = length(_11145);\n        vec3 _11154 = _11145 / vec3(max(_11148, 9.9999997473787516355514526367188e-05));\n        float _11164 = max(9.9999997473787516355514526367188e-05, (dot(-_11154, n) + 1.0) * 0.5);\n        float w = _11066 * (_11164 * _11164);\n        vec3 param_5 = _11154;\n        vec2 param_6 = (_11113 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11183 = fa_gi_fetch(param_6);\n        float _11190 = _11148 / max(_10843.z, 9.9999997473787516355514526367188e-05);\n        float _11193 = _11183.x;\n        if (_11190 > _11193)\n        {\n            float _11206 = max(_11183.y - (_11193 * _11193), 0.0);\n            float _11211 = _11190 - _11193;\n            float _11220 = _11206 / max(_11206 + (_11211 * _11211), 9.9999999600419720025001879548654e-13);\n            w *= ((_11220 * _11220) * _11220);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11113 + vec2(0.5, 10.5);\n        vec2 param_8 = _11113 + vec2(1.5, 10.5);\n        vec2 param_9 = _11113 + vec2(2.5, 10.5);\n        vec2 param_10 = _11113 + vec2(3.5, 10.5);\n        vec2 param_11 = _11113 + vec2(4.5, 10.5);\n        vec2 param_12 = _11113 + vec2(5.5, 10.5);\n        vec2 param_13 = _11113 + vec2(6.5, 10.5);\n        vec2 param_14 = _11113 + vec2(7.5, 10.5);\n        vec2 param_15 = _11113 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10944)) + (fa_gi_fetch(param_9).xyz * _10948)) + (fa_gi_fetch(param_10).xyz * _10952)) + (fa_gi_fetch(param_11).xyz * _10959)) + (fa_gi_fetch(param_12).xyz * _10966)) + (fa_gi_fetch(param_13).xyz * _10975)) + (fa_gi_fetch(param_14).xyz * _10982)) + (fa_gi_fetch(param_15).xyz * _10995)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10895 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11344;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11344 = _10848.x;\n    }\n    else\n    {\n        _11344 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10843.w * _11344);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11365 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11373;\n    if (_11365)\n    {\n        _11373 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11373 = _11365;\n    }\n    vec4 _11374;\n    if (_11373)\n    {\n        _11374 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11374 = fa_mesh_fs_params[0];\n    }\n    vec3 _11386 = normalize(_11374.xyz - fa_world_pos);\n    int _11391 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11396 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11396) && (k < 8); k++)\n    {\n        int param = _11391 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11386;\n        vec3 _11421 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11426 = param_3 * left;\n        acc += (_11421 * _11426);\n        left -= _11426;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11455 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11455;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11497 = vec4(fa_world_pos, 1.0);\n        vec2 _11516 = vec2(dot(fa_mesh_fs_params[26], _11497), dot(fa_mesh_fs_params[27], _11497)) / vec2(max(dot(fa_mesh_fs_params[28], _11497), 9.9999997473787516355514526367188e-05));\n        float _11525;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11525 = (_11516.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11525 = 0.5 - (_11516.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11516.x * 0.5) + 0.5, _11525) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8420;\n    if (fa_lm.z > 0.5)\n    {\n        _8420 = 0.0;\n    }\n    else\n    {\n        _8420 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8430 = _8420 < 1.0;\n    bool _8436;\n    if (_8430)\n    {\n        int param = li;\n        _8436 = fa_light_baked(param);\n    }\n    else\n    {\n        _8436 = _8430;\n    }\n    return _8436 ? _8420 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8650 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8656;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8656 = normalize(_8650);\n    }\n    else\n    {\n        _8656 = normalize(_8650 - world_pos);\n    }\n    vec3 _8671;\n    if (dot(gn, _8656) < 0.0)\n    {\n        _8671 = -gn;\n    }\n    else\n    {\n        _8671 = gn;\n    }\n    return _8671;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1030 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1043 = (c - (ru * hx)) - p;\n        vec3 _1049 = ru * (2.0 * hx);\n        float _1055 = max(dot(_1049, _1049), 9.9999999392252902907785028219223e-09);\n        float _1059 = dot(_1043, _1049);\n        float t = clamp((-_1059) / _1055, 0.0, 1.0);\n        if (_1030)\n        {\n            float _1074 = dot(r, _1049);\n            float _1080 = _1055 - (_1074 * _1074);\n            if (abs(_1080) > (9.9999997473787516355514526367188e-06 * _1055))\n            {\n                t = clamp(((dot(r, _1043) * _1074) - _1059) / _1080, 0.0, 1.0);\n            }\n        }\n        return (p + _1043) + (_1049 * t);\n    }\n    vec3 q = p;\n    float _1112 = dot(r, axis);\n    bool _1120;\n    if (_1030)\n    {\n        _1120 = abs(_1112) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1120 = _1030;\n    }\n    if (_1120)\n    {\n        float _1130 = dot(c - p, axis) / _1112;\n        if (_1130 > 0.0)\n        {\n            q = p + (r * _1130);\n        }\n    }\n    vec3 _1143 = q - c;\n    vec2 xy = vec2(dot(_1143, ru), dot(_1143, uu));\n    if (shape > 0.5)\n    {\n        float _1158 = length(xy);\n        if (_1158 > hx)\n        {\n            xy *= (hx / _1158);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _717 = abs(d);\n    float _719 = _717.x;\n    float _721 = _717.y;\n    bool _722 = _719 >= _721;\n    bool _730;\n    if (_722)\n    {\n        _730 = _719 >= _717.z;\n    }\n    else\n    {\n        _730 = _722;\n    }\n    int _731;\n    if (_730)\n    {\n        _731 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _745;\n        if (_721 >= _717.z)\n        {\n            _745 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _745 = (d.z > 0.0) ? 4 : 5;\n        }\n        _731 = _745;\n    }\n    return _731;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _950 = dot(d, right);\n    float _954 = dot(d, up);\n    float _965;\n    if (((_950 * _950) + (_954 * _954)) > 1.0000000133514319600180897396058e-10)\n    {\n        _965 = atan(_954, _950) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _965 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_965 - floor(_965)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1196 = fa_light_base(param);\n    bool _1200 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1196;\n    vec4 _1204 = fa_light_texel(param_1);\n    int param_2 = _1196 + 1;\n    vec4 _1209 = fa_light_texel(param_2);\n    float _1212 = _1209.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1224 = _1200 && (_1212 > 2.5);\n    fa_light_is_area = _1224;\n    bool _1226 = _1212 < 0.5;\n    vec3 l;\n    if (_1226)\n    {\n        l = normalize(_1204.xyz);\n        if (_1200)\n        {\n            int param_3 = _1196 + 6;\n            vec4 _1240 = fa_light_texel(param_3);\n            if (_1240.z > 0.5)\n            {\n                int param_4 = _1196 + 4;\n                vec4 _1250 = fa_light_texel(param_4);\n                int param_5 = _1196 + 5;\n                vec4 _1255 = fa_light_texel(param_5);\n                vec2 param_6 = _1240.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1250.xyz) * _1250.w, (-dot(world_pos, _1255.xyz)) * _1255.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1285 = _1204.xyz;\n        vec3 _1287 = _1285 - world_pos;\n        vec3 to_light = _1287;\n        float _1290 = length(_1287);\n        float reach = _1290;\n        bool front = true;\n        if (_1224)\n        {\n            int param_8 = _1196 + 7;\n            reach = max(_1290 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1196 + 4;\n            vec4 _1314 = fa_light_texel(param_9);\n            int param_10 = _1196 + 5;\n            vec4 _1319 = fa_light_texel(param_10);\n            int param_11 = _1196 + 6;\n            vec4 _1324 = fa_light_texel(param_11);\n            float _1325 = _1324.w;\n            int param_12 = _1196 + 2;\n            vec3 _1332 = normalize(fa_light_texel(param_12).xyz);\n            bool _1334 = _1325 > 1.5;\n            bool _1342;\n            if (!_1334)\n            {\n                _1342 = dot(_1332, to_light) < 0.0;\n            }\n            else\n            {\n                _1342 = _1334;\n            }\n            front = _1342;\n            vec3 r = vec3(0.0);\n            bool _1349 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1360;\n            if (_1349)\n            {\n                _1360 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1360 = _1349;\n            }\n            vec4 _1361;\n            if (_1360)\n            {\n                _1361 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1361 = fa_mesh_fs_params[0];\n            }\n            vec3 _1374 = _1361.xyz - world_pos;\n            bool _1378 = dot(n, n) > 0.5;\n            bool _1386;\n            if (_1378)\n            {\n                _1386 = dot(_1374, _1374) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1386 = _1378;\n            }\n            if (_1386)\n            {\n                r = reflect(-normalize(_1374), normalize(n));\n            }\n            vec3 param_13 = _1285;\n            vec3 param_14 = _1332;\n            vec3 param_15 = _1314.xyz;\n            vec3 param_16 = _1319.xyz;\n            float param_17 = _1314.w;\n            float param_18 = _1319.w;\n            float param_19 = _1325;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1422 = length(to_light);\n        dist = _1422;\n        l = to_light / vec3(max(_1422, 9.9999997473787516355514526367188e-05));\n        float _1436 = reach / max(_1204.w, 0.001000000047497451305389404296875);\n        float _1442 = clamp(1.0 - (_1436 * _1436), 0.0, 1.0);\n        float _1444;\n        if (front)\n        {\n            _1444 = _1442 * _1442;\n        }\n        else\n        {\n            _1444 = 0.0;\n        }\n        atten = _1444;\n        bool _1455 = _1212 < 2.5;\n        if ((_1212 > 1.5) && _1455)\n        {\n            int param_22 = _1196 + 2;\n            vec4 _1463 = fa_light_texel(param_22);\n            float _1473 = _1463.w;\n            int param_23 = _1196 + 3;\n            vec4 _1478 = fa_light_texel(param_23);\n            float _1479 = _1478.x;\n            float cos_inner = _1479;\n            if (_1479 > 1.5)\n            {\n                cos_inner = mix(_1473, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1473, cos_inner, dot(-l, normalize(_1463.xyz)));\n        }\n        if (_1200 && (_1212 < 1.5))\n        {\n            int param_24 = _1196 + 6;\n            vec4 _1503 = fa_light_texel(param_24);\n            if (_1503.z > 0.5)\n            {\n                vec3 _1511 = -to_light;\n                int param_25 = _1196 + 4;\n                int param_26 = _1196 + 5;\n                vec3 _1525 = fa_light_texel(param_25).xyz;\n                vec3 _1529 = fa_light_texel(param_26).xyz;\n                vec3 _1538 = vec3(dot(_1511, _1525), dot(_1511, _1529), dot(_1511, cross(_1525, _1529)));\n                vec3 param_27 = _1538;\n                int _1542 = fa_cube_face(param_27);\n                int param_28 = _1542;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1569 = vec2(dot(_1538, cross(param_29, param_30)), dot(_1538, param_30)) / vec2(max(dot(_1538, param_29), 9.9999997473787516355514526367188e-05));\n                int _1573 = _1542 / 3;\n                vec2 param_31 = _1503.xy + (vec2(float(_1542 - (_1573 * 3)), float(_1573)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1569.x), 0.5 - (0.5 * _1569.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1196 + 7;\n            vec4 _1603 = fa_light_texel(param_33);\n            if (_1603.z > 0.5)\n            {\n                int param_34 = _1196 + 2;\n                int param_35 = _1196 + 4;\n                int param_36 = _1196 + 5;\n                vec2 param_37 = _1603.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1200 && _1455)\n            {\n                int param_42 = _1196 + 6;\n                vec4 _1650 = fa_light_texel(param_42);\n                int param_43 = _1196 + 7;\n                vec4 _1655 = fa_light_texel(param_43);\n                bool _1658 = _1650.z > 0.5;\n                bool _1665;\n                if (!_1658)\n                {\n                    _1665 = _1655.z > 0.5;\n                }\n                else\n                {\n                    _1665 = _1658;\n                }\n                if (_1665)\n                {\n                    int param_44 = _1196 + 2;\n                    vec4 _1672 = fa_light_texel(param_44);\n                    vec3 _1676 = normalize(_1672.xyz);\n                    int param_45 = _1196 + 4;\n                    vec4 _1681 = fa_light_texel(param_45);\n                    int param_46 = _1196 + 5;\n                    vec4 _1686 = fa_light_texel(param_46);\n                    if (_1658)\n                    {\n                        vec3 _1694 = -to_light;\n                        float _1701 = _1672.w;\n                        float _1717 = 0.5 / max(dot(_1694, _1676) * (sqrt(max(1.0 - (_1701 * _1701), 0.0)) / max(_1701, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1650.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1694, _1681.xyz) * _1717), 0.5 - (dot(_1694, _1686.xyz) * _1717));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1655.z > 0.5)\n                    {\n                        vec2 param_49 = _1655.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1676;\n                        vec3 param_52 = _1681.xyz;\n                        vec3 param_53 = _1686.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12885 = _1209.xyz * atten;\n    if (_1200)\n    {\n        _12885 *= fa_light_tint;\n    }\n    int _1786;\n    if (_1226)\n    {\n        _1786 = 0;\n    }\n    else\n    {\n        _1786 = ((_1212 > 1.5) && (_1212 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12885, atten, 1.0, dist, _1786);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2530;\n    if (i == 0)\n    {\n        _2530 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2548;\n        if (i == 1)\n        {\n            _2548 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2556;\n            if (i == 2)\n            {\n                _2556 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2556 = fa_shadows[24].w;\n            }\n            _2548 = _2556;\n        }\n        _2530 = _2548;\n    }\n    return _2530;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2993 = fa_vsm_texel(param);\n    int _2996 = entry & 3;\n    float _2999;\n    if (_2996 == 0)\n    {\n        _2999 = _2993.x;\n    }\n    else\n    {\n        float _3007;\n        if (_2996 == 1)\n        {\n            _3007 = _2993.y;\n        }\n        else\n        {\n            float _3015;\n            if (_2996 == 2)\n            {\n                _3015 = _2993.z;\n            }\n            else\n            {\n                _3015 = _2993.w;\n            }\n            _3007 = _3015;\n        }\n        _2999 = _3007;\n    }\n    return _2999;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3042 = 0.125 * exp2(float(level));\n    float _3048 = exp2(float(got - level));\n    float _3071 = _3042 * _3048;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3042)) + vec2(0.5))) / vec2(_3048)) * _3071), _3071, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3090 = 0.125 * exp2(float(level));\n    vec2 _3099 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3090));\n    float _3101 = _3099.x;\n    bool _3102 = _3101 < 0.0;\n    bool _3109;\n    if (!_3102)\n    {\n        _3109 = _3099.y < 0.0;\n    }\n    else\n    {\n        _3109 = _3102;\n    }\n    bool _3116;\n    if (!_3109)\n    {\n        _3116 = _3101 >= 64.0;\n    }\n    else\n    {\n        _3116 = _3109;\n    }\n    bool _3123;\n    if (!_3116)\n    {\n        _3123 = _3099.y >= 64.0;\n    }\n    else\n    {\n        _3123 = _3116;\n    }\n    if (_3123)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3139 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3099)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3139.y * 64) + _3139.x;\n    float _3151 = fa_vsm_entry(param, param_1);\n    if (_3151 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3163 = (int(_3151 + 0.5) >> 14) & 15;\n    if (_3163 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3163;\n        vec2 param_4 = _3099;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3151);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3099 * _3090), _3090, _3151);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3200 = int(found.w + 0.5);\n    int _3208 = (_3200 & 16383) - 1;\n    int _3214 = int(fa_shadows[44].w + 0.5);\n    float _3218 = found.z * 0.0078125;\n    float _3223;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3223 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3223 = found.z * 0.01171875;\n    }\n    float _3236 = _3223 * b.z;\n    int _3262 = _3208 / _3214;\n    vec2 _3273 = vec2(float(_3208 - (_3262 * _3214)), float(_3262)) * 136.0;\n    uv = ((_3273 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3236)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3273 + vec2(0.5)) / fa_shadows[46].xy, (_3273 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3307 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3312;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3312 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3236)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3312 * (1.0 + (0.5 * b.w))) / _3307), _3218, _3307, ((_3218 * min(b.w, 3.0)) * 0.5) / _3307);\n    fa_vsm_fresh = float(_3200 >> 18);\n    return (_3200 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2840 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2845 = clamp(dot(n, l), 0.0, 1.0);\n    float _2851 = sqrt(1.0 - (_2845 * _2845));\n    float _2859 = min(_2851 / max(_2845, 0.20000000298023223876953125), 4.0);\n    float _2864;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2864 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2864 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2889 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2864 * _2851)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2889.xy;\n    z = vec4(0.0);\n    float _2897 = _2889.x;\n    bool _2900 = _2897 < rect.x;\n    bool _2909;\n    if (!_2900)\n    {\n        _2909 = _2897 > rect.z;\n    }\n    else\n    {\n        _2909 = _2900;\n    }\n    bool _2918;\n    if (!_2909)\n    {\n        _2918 = _2889.y < rect.y;\n    }\n    else\n    {\n        _2918 = _2909;\n    }\n    bool _2927;\n    if (!_2918)\n    {\n        _2927 = _2889.y > rect.w;\n    }\n    else\n    {\n        _2927 = _2918;\n    }\n    bool _2934;\n    if (!_2927)\n    {\n        _2934 = _2889.z > 1.0;\n    }\n    else\n    {\n        _2934 = _2927;\n    }\n    if (_2934)\n    {\n        return false;\n    }\n    float _2943;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2943 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2943 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2889.z - ((_2943 * (1.0 + (0.5 * _2859))) / _2840), fa_shadows[ci * 1 + 20].x, _2840, ((fa_shadows[ci * 1 + 20].x * min(_2859, 3.0)) * 0.5) / _2840);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2589 = fa_shadow_depth(param, param_1);\n    float _2593;\n    if (conv.x < 0.5)\n    {\n        _2593 = _2589;\n    }\n    else\n    {\n        _2593 = (conv.y * conv.z) / (conv.z - (_2589 * (conv.z - conv.y)));\n    }\n    return _2593;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2491;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2491 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2491 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2491, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2639 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2645 = vec2(cos(_2639), sin(_2639));\n    vec2 dir = _2645;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2654;\n        if (k < 0.0)\n        {\n            _2654 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2654 = k;\n        }\n        float _2677 = clamp((_2654 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2695 = sqrt((float(i) + 0.5) * 0.0625) * _2677;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2695));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2709 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2709 < (zr - (_2695 * plane)))\n            {\n                sum += _2709;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2737 = sum / cnt;\n        float _2747;\n        if (k < 0.0)\n        {\n            _2747 = (-k) / max(_2737, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2747 = k;\n        }\n        fa_shadow_want = ((max(zr - _2737, 0.0) * unit) * _2747) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2645;\n    }\n    float lit = 0.0;\n    int _2775 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2775; i_1++)\n    {\n        float _2794 = sqrt((float(i_1) + 0.5) / float(_2775)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2794));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2794 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2775);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4292 = int(fa_shadows[25].x + 0.5);\n    if (_4292 < 1)\n    {\n        return 1.0;\n    }\n    bool _4301 = fa_shadows[29].y > 0.5;\n    float _4311 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4314;\n    if (_4301)\n    {\n        _4314 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4292 - 1;\n        _4314 = fa_shadow_split_at(param);\n    }\n    if (_4311 > _4314)\n    {\n        return 1.0;\n    }\n    int _4336 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4301)\n    {\n        int _4353 = int(fa_shadows[45].w + 0.5);\n        float _4368 = log2(max(((fa_shadows[45].x * _4311) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4373 = clamp(int(floor(_4368)), 0, _4353);\n        own = _4373;\n        if (((fa_shadows[25].y > 0.0) && (_4368 > 0.0)) && (_4373 < _4353))\n        {\n            t = clamp((fract(_4368) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4398 = (_4336 == 2) && (own < _4353);\n        wide = _4398;\n        int _4400;\n        if (_4398)\n        {\n            _4400 = min((own + 2), _4353);\n        }\n        else\n        {\n            _4400 = own;\n        }\n        m = _4400;\n        end = _4353 + 1;\n        tries = _4353 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4416 = _4292 > 1;\n        bool _4423;\n        if (_4416)\n        {\n            _4423 = _4311 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4423 = _4416;\n        }\n        if (_4423)\n        {\n            m = 1;\n        }\n        bool _4427 = _4292 > 2;\n        bool _4434;\n        if (_4427)\n        {\n            _4434 = _4311 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4434 = _4427;\n        }\n        if (_4434)\n        {\n            m = 2;\n        }\n        bool _4438 = _4292 > 3;\n        bool _4445;\n        if (_4438)\n        {\n            _4445 = _4311 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4445 = _4438;\n        }\n        if (_4445)\n        {\n            m = 3;\n        }\n        int _4449 = min(_4292, 4);\n        end = _4449;\n        tries = _4449;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4301)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4485 = clamp(dot(n, l), 0.0, 1.0);\n        float _4491 = sqrt(1.0 - (_4485 * _4485));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4491, min(_4491 / max(_4485, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _4653;\n    float _4681;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4301)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4538 = fa_vsm_page_at(param_1, param_2);\n            float _4540 = _4538.w;\n            bool _4541 = _4540 >= 0.0;\n            has = _4541;\n            none = (_4540 > (-1.5)) && (!_4541);\n            if (_4541)\n            {\n                vec4 param_3 = _4538;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4561 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4561;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4577 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4577;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4336;\n            float param_25 = fa_shadows[25].w;\n            float _4611 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _4611;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4620 = (v >= 0.0) && (v < 1.0);\n            bool _4631;\n            if (_4620)\n            {\n                _4631 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _4631 = _4620;\n            }\n            if (!_4631)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4653 = end;\n            }\n            else\n            {\n                _4653 = m + 1;\n            }\n            m = _4653;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4301)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4681 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _4681 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4700 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _4681, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_4311 - (fa_shadow_split_at(param_28) - _4700)) / _4700, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4301)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4301)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4749 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4311 - (fa_shadows[24].x - _4749)) / _4749, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4770;\n        if ((found + 1) < _4292)\n        {\n            _4770 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4770 = 1.0;\n        }\n        s = mix(s, _4770, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4942 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4948;\n    if (_4942)\n    {\n        _4948 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4948 = _4942;\n    }\n    if (_4948)\n    {\n        float _4962 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4970 = vec4(fa_world_pos, 1.0);\n        float _4976 = dot(fa_mesh_fs_params[28], _4970);\n        if (_4976 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4995 = vec2(dot(fa_mesh_fs_params[26], _4970), dot(fa_mesh_fs_params[27], _4970)) / vec2(_4976);\n            float _5000 = (_4995.x * 0.5) + 0.5;\n            float _5004;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5004 = (_4995.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5004 = 0.5 - (_4995.y * 0.5);\n            }\n            bool _5020 = _5000 >= 0.0;\n            bool _5026;\n            if (_5020)\n            {\n                _5026 = _5000 < 1.0;\n            }\n            else\n            {\n                _5026 = _5020;\n            }\n            bool _5032;\n            if (_5026)\n            {\n                _5032 = _5004 >= 0.0;\n            }\n            else\n            {\n                _5032 = _5026;\n            }\n            bool _5038;\n            if (_5032)\n            {\n                _5038 = _5004 < 1.0;\n            }\n            else\n            {\n                _5038 = _5032;\n            }\n            if (_5038)\n            {\n                vec4 _5063 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5000, _5004) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5066 = _5063.w > 0.5;\n                bool _5082;\n                if (_5066)\n                {\n                    _5082 = abs(_4962 - _5063.x) <= (((0.00200000009499490261077880859375 * _4962) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5082 = _5066;\n                }\n                if (_5082)\n                {\n                    rt_hit = true;\n                    rt_vis = _5063.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5089 = !rt_hit;\n    bool _5096;\n    if (!_5089)\n    {\n        _5096 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5096 = _5089;\n    }\n    if (_5096)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5105 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5105;\n    }\n    if (rt_hit)\n    {\n        float _5112;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5112 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5112 = rt_vis;\n        }\n        return _5112;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5135 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5138 = _5135.w > 0.5;\n    bool _5148;\n    if (_5138)\n    {\n        _5148 = abs(d - _5135.x) <= tol;\n    }\n    else\n    {\n        _5148 = _5138;\n    }\n    if (_5148)\n    {\n        best = min(best, mod(floor(_5135.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3371 = int(face.y + 0.5);\n    int _3382 = 32 >> _3371;\n    int _3385 = 32 >> ((want < _3371) ? _3371 : want);\n    int n = _3385;\n    vec2 _3397 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3409 = ivec2(clamp(floor(_3397 * float(_3385)), vec2(0.0), vec2(float(_3385 - 1))));\n    ivec2 page = _3409;\n    int _3427 = (((((_3382 * _3382) - (_3385 * _3385)) * 4) / 3) + (_3409.y * _3385)) + _3409.x;\n    int param = int(face.x + 0.5) + (_3427 >> 2);\n    vec4 _3437 = fa_light_texel(param);\n    int _3440 = _3427 & 3;\n    float _3444;\n    if (_3440 == 0)\n    {\n        _3444 = _3437.x;\n    }\n    else\n    {\n        float _3452;\n        if (_3440 == 1)\n        {\n            _3452 = _3437.y;\n        }\n        else\n        {\n            float _3460;\n            if (_3440 == 2)\n            {\n                _3460 = _3437.z;\n            }\n            else\n            {\n                _3460 = _3437.w;\n            }\n            _3452 = _3460;\n        }\n        _3444 = _3452;\n    }\n    if (_3444 < 0.5)\n    {\n        return -1;\n    }\n    int _3479 = int(_3444 + 0.5);\n    int _3483 = (_3479 >> 14) & 15;\n    int _3485 = 32 >> _3483;\n    n = _3485;\n    float _3488 = float(_3485);\n    page = ivec2(clamp(floor(_3397 * _3488), vec2(0.0), vec2(float(_3485 - 1))));\n    int _3500 = (_3479 & 16383) - 1;\n    int _3505 = int(fa_shadows[44].w + 0.5);\n    float _3516 = ((2.0 * face.z) * q.z) / (_3488 * 128.0);\n    float _3521;\n    if (biases.y > 0.0)\n    {\n        _3521 = biases.y;\n    }\n    else\n    {\n        _3521 = 1.5 * _3516;\n    }\n    vec3 _3535 = q + (dq * _3521);\n    float _3543 = _3535.z;\n    int _3563 = _3500 / _3505;\n    vec2 _3573 = vec2(float(_3500 - (_3563 * _3505)), float(_3563)) * 136.0;\n    uv = ((_3573 + vec2(4.0)) + clamp(((((_3535.xy / vec2((2.0 * face.z) * max(_3543, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3573 + vec2(0.5)) / fa_shadows[46].xy, (_3573 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3603;\n    if (biases.x > 0.0)\n    {\n        _3603 = biases.x;\n    }\n    else\n    {\n        _3603 = 1.5 * _3516;\n    }\n    z = vec4(_3543 - (_3603 * (1.0 + (0.5 * biases.z))), _3516, (_3516 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3479 >> 18);\n    return _3483;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3637 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3644;\n    if (!_3637)\n    {\n        _3644 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3644 = _3637;\n    }\n    if (_3644)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3657 = fa_light_texel(param);\n    float _3658 = _3657.x;\n    if (_3658 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3667 = int(_3658 + 0.5);\n    int param_1 = _3667;\n    vec4 _3671 = fa_light_texel(param_1);\n    int param_2 = _3667 + 1;\n    vec4 _3676 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3679 = _3671.y;\n    if (_3679 > 0.0)\n    {\n        float _3696 = 1.0 - smoothstep(0.75 * _3679, _3679, length(world - fa_shadows[27].xyz));\n        fade = _3696;\n        if (_3696 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3704 = _3671.x;\n    bool _3705 = _3704 > 2.5;\n    int face = 0;\n    bool _3709 = _3704 > 3.5;\n    bool _3721;\n    if (!_3709)\n    {\n        bool _3714 = !_3705;\n        bool _3720;\n        if (_3714)\n        {\n            _3720 = _3704 > 1.5;\n        }\n        else\n        {\n            _3720 = _3714;\n        }\n        _3721 = _3720;\n    }\n    else\n    {\n        _3721 = _3709;\n    }\n    if (_3721)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3735 = clamp(dot(n, l), 0.0, 1.0);\n    float _3741 = sqrt(1.0 - (_3735 * _3735));\n    int _3746 = int(_3671.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3705)\n    {\n        int param_4 = _3667 + 2;\n        vec4 _3765 = fa_light_texel(param_4);\n        int param_5 = (_3667 + 3) + face;\n        vec4 _3772 = fa_light_texel(param_5);\n        if (_3772.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3783 = world - lpos;\n        vec3 axis;\n        if (_3709)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3783;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3741;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3667 + 4;\n            vec3 _3813 = fa_light_texel(param_12).xyz;\n            int param_13 = _3667 + 5;\n            vec3 _3819 = fa_light_texel(param_13).xyz;\n            int param_14 = _3667 + 6;\n            vec3 _3825 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3783, _3813), dot(_3783, _3819), dot(_3783, _3825));\n            vec3 _3845 = vec3(dot(n, _3813), dot(n, _3819), dot(n, _3825));\n            axis = _3845;\n            dq = _3845 * _3741;\n        }\n        planes = _3765.xy;\n        bool _3855 = q.z < _3765.x;\n        bool _3864;\n        if (!_3855)\n        {\n            _3864 = q.z > planes.y;\n        }\n        else\n        {\n            _3864 = _3855;\n        }\n        bool _3877;\n        if (!_3864)\n        {\n            _3877 = abs(q.x) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3877 = _3864;\n        }\n        bool _3890;\n        if (!_3877)\n        {\n            _3890 = abs(q.y) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3890 = _3877;\n        }\n        if (_3890)\n        {\n            return 1.0;\n        }\n        float _3897 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3676.xy, min(sqrt(1.0 - (_3897 * _3897)) / max(abs(dot(n, _3783)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3772.xy, _3765.w, 0.0);\n        int _3970 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3765.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3676.z)), int(_3772.z + 0.5), 5);\n        own = _3970;\n        bool _3975 = (_3746 == 2) && (_3970 < 5);\n        wide = _3975;\n        tries = _3975 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3984 = (_3667 + 2) + (face * 6);\n        int param_15 = _3984;\n        int param_16 = _3984 + 1;\n        int param_17 = _3984 + 3;\n        vec4 _3998 = fa_light_texel(param_17);\n        int param_18 = _3984 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3984 + 5;\n        vec4 _4007 = fa_light_texel(param_19);\n        float _4019 = _4007.x * max(dot(_3998, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4036 = clamp(dot(n, _3998.xyz), -1.0, 1.0);\n        float _4055 = min(sqrt(1.0 - (_4036 * _4036)) / max(abs(dot(n, world - lpos)) / max(dot(_3998, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4058 = _3676.y;\n        float _4060;\n        if (_4058 > 0.0)\n        {\n            _4060 = _4058;\n        }\n        else\n        {\n            _4060 = 1.5 * _4019;\n        }\n        vec4 _4080 = vec4(world + (n * (_4060 * _3741)), 1.0);\n        float _4084 = dot(_3998, _4080);\n        if (_4084 < _4007.y)\n        {\n            return 1.0;\n        }\n        vec2 _4101 = vec2(dot(fa_light_texel(param_15), _4080), dot(fa_light_texel(param_16), _4080)) / vec2(_4084);\n        uv = _4101;\n        bool _4106 = _4101.x < rect.x;\n        bool _4115;\n        if (!_4106)\n        {\n            _4115 = uv.x > rect.z;\n        }\n        else\n        {\n            _4115 = _4106;\n        }\n        bool _4124;\n        if (!_4115)\n        {\n            _4124 = uv.y < rect.y;\n        }\n        else\n        {\n            _4124 = _4115;\n        }\n        bool _4133;\n        if (!_4124)\n        {\n            _4133 = uv.y > rect.w;\n        }\n        else\n        {\n            _4133 = _4124;\n        }\n        if (_4133)\n        {\n            return 1.0;\n        }\n        float _4139 = _3676.x;\n        float _4141;\n        if (_4139 > 0.0)\n        {\n            _4141 = _4139;\n        }\n        else\n        {\n            _4141 = 1.5 * _4019;\n        }\n        z = vec4(_4084 - (_4141 * (1.0 + (0.5 * _4055))), _4019, (_4019 * min(_4055, 3.0)) * 0.5, 0.0);\n        planes = _4007.yz;\n    }\n    float s = -1.0;\n    int _4181;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3705)\n        {\n            if (wide)\n            {\n                _4181 = min((own + 2), 5);\n            }\n            else\n            {\n                _4181 = own;\n            }\n            int param_20 = _4181;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4202 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4202;\n            if (_4202 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3746;\n        float param_37 = _3671.w;\n        float _4241 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _4246 = _4241 < 1.0;\n            bool _4257;\n            if (_4246)\n            {\n                _4257 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _4257 = _4246;\n            }\n            if (!_4257)\n            {\n                continue;\n            }\n        }\n        s = _4241;\n        if (_3705)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4272;\n    if (s < 0.0)\n    {\n        _4272 = 1.0;\n    }\n    else\n    {\n        _4272 = mix(1.0, s, fade);\n    }\n    return _4272;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5168 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5174;\n    if (_5168)\n    {\n        _5174 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5174 = _5168;\n    }\n    bool _5180;\n    if (_5174)\n    {\n        _5180 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5180 = _5174;\n    }\n    if (_5180)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5192 = fa_light_texel(param);\n        float _5193 = _5192.z;\n        if (_5193 > 0.5)\n        {\n            traced = true;\n            float _5206 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5212 = ((0.00200000009499490261077880859375 * _5206) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5218 = vec4(world, 1.0);\n            float _5223 = dot(fa_mesh_fs_params[28], _5218);\n            if (_5223 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5240 = vec2(dot(fa_mesh_fs_params[26], _5218), dot(fa_mesh_fs_params[27], _5218)) / vec2(_5223);\n                float _5245 = (_5240.x * 0.5) + 0.5;\n                float _5249;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5249 = (_5240.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5249 = 0.5 - (_5240.y * 0.5);\n                }\n                bool _5265 = _5245 >= 0.0;\n                bool _5271;\n                if (_5265)\n                {\n                    _5271 = _5245 < 1.0;\n                }\n                else\n                {\n                    _5271 = _5265;\n                }\n                bool _5277;\n                if (_5271)\n                {\n                    _5277 = _5249 >= 0.0;\n                }\n                else\n                {\n                    _5277 = _5271;\n                }\n                bool _5283;\n                if (_5277)\n                {\n                    _5283 = _5249 < 1.0;\n                }\n                else\n                {\n                    _5283 = _5277;\n                }\n                if (_5283)\n                {\n                    ivec2 _5290 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5301 = clamp(ivec2(vec2(_5245, _5249) * fa_mesh_fs_params[24].zw), ivec2(0), _5290 - ivec2(1));\n                    float _5305;\n                    if (_5193 < 1.5)\n                    {\n                        _5305 = 1.0;\n                    }\n                    else\n                    {\n                        _5305 = (_5193 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5320 = texelFetch(fa_screen_tex_fa_shadow_smp, _5301, 0);\n                    bool _5323 = _5320.w > 0.5;\n                    bool _5333;\n                    if (_5323)\n                    {\n                        _5333 = abs(_5206 - _5320.x) <= _5212;\n                    }\n                    else\n                    {\n                        _5333 = _5323;\n                    }\n                    if (_5333)\n                    {\n                        best = mod(floor(_5320.z / _5305), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5301 + ivec2(-1);\n                        ivec2 param_2 = _5290;\n                        float param_3 = _5206;\n                        float param_4 = _5212;\n                        float param_5 = _5305;\n                        float param_6 = best;\n                        float _5358 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5358;\n                        ivec2 param_7 = _5301 + ivec2(0, -1);\n                        ivec2 param_8 = _5290;\n                        float param_9 = _5206;\n                        float param_10 = _5212;\n                        float param_11 = _5305;\n                        float param_12 = _5358;\n                        float _5373 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5373;\n                        ivec2 param_13 = _5301 + ivec2(1, -1);\n                        ivec2 param_14 = _5290;\n                        float param_15 = _5206;\n                        float param_16 = _5212;\n                        float param_17 = _5305;\n                        float param_18 = _5373;\n                        float _5388 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5388;\n                        ivec2 param_19 = _5301 + ivec2(-1, 0);\n                        ivec2 param_20 = _5290;\n                        float param_21 = _5206;\n                        float param_22 = _5212;\n                        float param_23 = _5305;\n                        float param_24 = _5388;\n                        float _5403 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5403;\n                        ivec2 param_25 = _5301 + ivec2(1, 0);\n                        ivec2 param_26 = _5290;\n                        float param_27 = _5206;\n                        float param_28 = _5212;\n                        float param_29 = _5305;\n                        float param_30 = _5403;\n                        float _5418 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5418;\n                        ivec2 param_31 = _5301 + ivec2(-1, 1);\n                        ivec2 param_32 = _5290;\n                        float param_33 = _5206;\n                        float param_34 = _5212;\n                        float param_35 = _5305;\n                        float param_36 = _5418;\n                        float _5433 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5433;\n                        ivec2 param_37 = _5301 + ivec2(0, 1);\n                        ivec2 param_38 = _5290;\n                        float param_39 = _5206;\n                        float param_40 = _5212;\n                        float param_41 = _5305;\n                        float param_42 = _5433;\n                        float _5448 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5448;\n                        ivec2 param_43 = _5301 + ivec2(1);\n                        ivec2 param_44 = _5290;\n                        float param_45 = _5206;\n                        float param_46 = _5212;\n                        float param_47 = _5305;\n                        float param_48 = _5448;\n                        float _5463 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5463;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5466 = !traced;\n    bool _5473;\n    if (!_5466)\n    {\n        _5473 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5473 = _5466;\n    }\n    if (_5473)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5486 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5486;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7618 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7625;\n    if (!_7618)\n    {\n        _7625 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7625 = _7618;\n    }\n    if (_7625)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7638 = fa_light_texel(param);\n    float _7639 = _7638.y;\n    float len = _7639;\n    if (_7639 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7649 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7657;\n    if (_7649)\n    {\n        _7657 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7657 = _7649;\n    }\n    vec4 _7658;\n    if (_7657)\n    {\n        _7658 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7658 = fa_mesh_fs_params[0];\n    }\n    float _7669 = length(world - _7658.xyz);\n    float _7678 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7669);\n    if (_7678 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7684 = len;\n    float _7687 = min(_7684, 0.89999997615814208984375 * dist);\n    len = _7687;\n    float _7692 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7669);\n    float _7697 = _7692 + (0.5 * _7687);\n    vec3 _7703 = world + (gn * _7692);\n    float _7705 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7766;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7720 = (float(k) + _7705) * 0.083333335816860198974609375;\n        vec3 _7728 = _7703 + (l * (_7720 * len));\n        vec4 _7734 = vec4(_7728, 1.0);\n        float _7739 = dot(fa_mesh_fs_params[28], _7734);\n        if (_7739 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7757 = vec2(dot(fa_mesh_fs_params[26], _7734), dot(fa_mesh_fs_params[27], _7734)) / vec2(_7739);\n        float _7761 = _7757.x * 0.5;\n        float _7762 = _7761 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7766 = (_7757.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7766 = 0.5 - (_7757.y * 0.5);\n        }\n        bool _7782 = _7762 < 0.0;\n        bool _7789;\n        if (!_7782)\n        {\n            _7789 = _7762 >= 1.0;\n        }\n        else\n        {\n            _7789 = _7782;\n        }\n        bool _7796;\n        if (!_7789)\n        {\n            _7796 = _7766 < 0.0;\n        }\n        else\n        {\n            _7796 = _7789;\n        }\n        bool _7803;\n        if (!_7796)\n        {\n            _7803 = _7766 >= 1.0;\n        }\n        else\n        {\n            _7803 = _7796;\n        }\n        if (_7803)\n        {\n            break;\n        }\n        vec4 _7827 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7762, _7766) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7827.w < 0.5)\n        {\n            continue;\n        }\n        float _7845 = (dot(fa_mesh_fs_params[29].xyz, _7728) + fa_mesh_fs_params[29].w) - _7827.x;\n        if ((_7845 > _7692) && (_7845 < _7697))\n        {\n            occ = max(occ, (1.0 - (_7720 * _7720)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7762, 0.5 - _7761), min(_7766, 1.0 - _7766))));\n        }\n    }\n    return 1.0 - (occ * _7678);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _8503 = fa_baked_keep(param);\n    if (_8503 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8529 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12968 = _8529.color;\n    float _12969 = _8529.attenuation;\n    float _12970 = _8529.shadow;\n    bool _8532 = _8529.type == 0;\n    if (_8532 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8529.direction;\n        float _8543 = fa_shadow_factor(param_5, param_6);\n        _12970 = _8543;\n        _12968 *= _8543;\n    }\n    else\n    {\n        bool _8554 = _8529.type != 0;\n        bool _8560;\n        if (_8554)\n        {\n            _8560 = _12969 > 0.0;\n        }\n        else\n        {\n            _8560 = _8554;\n        }\n        if (_8560)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8529.direction;\n            float _8579 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12970 = _8579;\n            _12968 *= _8579;\n        }\n    }\n    bool _8589 = fa_mesh_fs_params[24].x > 0.5;\n    bool _8595;\n    if (_8589)\n    {\n        _8595 = _12969 > 0.0;\n    }\n    else\n    {\n        _8595 = _8589;\n    }\n    if (_8595)\n    {\n        float _8602;\n        if (_8532)\n        {\n            _8602 = 1000000000.0;\n        }\n        else\n        {\n            _8602 = _8529._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8529.direction;\n        float param_18 = _8602;\n        float _8620 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12970 *= _8620;\n        _12968 *= _8620;\n    }\n    float _8633 = _12969;\n    float _8634 = _8633 * _8503;\n    _12969 = _8634;\n    vec3 _8638 = _12968;\n    vec3 _8639 = _8638 * _8503;\n    _12968 = _8639;\n    return LightSample(_8529.direction, _8639, _8634, _12970, _8529._distance, _8529.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8710 = v - (n * dot(v, n));\n    vec3 t = _8710;\n    float _8714 = dot(_8710, _8710);\n    float l2 = _8714;\n    if (_8714 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8724;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8724 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8724 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8724;\n        l2 = dot(_8724, _8724);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9111;\n    if ((j == 0) || (j == 7))\n    {\n        _9111 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9121;\n        if ((j == 3) || (j == 4))\n        {\n            _9121 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9121 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9111 = _9121;\n    }\n    float _9142;\n    if ((j == 1) || (j == 2))\n    {\n        _9142 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9151;\n        if ((j == 5) || (j == 6))\n        {\n            _9151 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9151 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9142 = _9151;\n    }\n    return (pc + (ex * _9111)) + (ey * _9142);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8759 = dot(a, a);\n    float _8763 = dot(b, b);\n    if ((_8759 < 1.0000000195414813782625560981111e-24) || (_8763 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8777 = a * inversesqrt(_8759);\n    vec3 _8782 = b * inversesqrt(_8763);\n    float _8786 = dot(_8777, _8782);\n    float _8789 = abs(_8786);\n    float g = (((((((((((0.0416471660137176513671875 * _8789) - 0.1924748718738555908203125) * _8789) + 0.4179156124591827392578125) * _8789) - 0.616057217121124267578125) * _8789) + 0.777722418308258056640625) * _8789) - 0.999542415142059326171875) * _8789) + 1.570791721343994140625;\n    if (_8786 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8786 * _8786), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8777, _8782) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8846 = a.z > 0.0;\n    bool _8850 = b.z > 0.0;\n    if (_8846 && _8850)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8846 != _8850)\n        {\n            vec3 _8885 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8885.z = 0.0;\n            if (_8846)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8885;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8885;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8885;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8885;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8934 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8960 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8986 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9012 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8934;\n    vec3 param_1 = _8960;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8960;\n    vec3 param_7 = _8986;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8986;\n    vec3 param_13 = _9012;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9012;\n    vec3 param_19 = _8934;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9180 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9198;\n    for (int k = 0; k < (2 * _9180); k++)\n    {\n        bool _9195 = k >= _9180;\n        if (_9195)\n        {\n            _9198 = k - _9180;\n        }\n        else\n        {\n            _9198 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9180 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9244 = 2 * _9198;\n            int param_4 = _9244 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9244 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9244 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9281 = bvec4(_9195);\n        vec4 param_16 = vec4(_9281.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9281.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9281.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9281.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9292 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9195)\n        {\n            vec2 _13292 = sum;\n            _13292.y = _13292.y + _9292;\n            sum = _13292;\n        }\n        else\n        {\n            vec2 _13295 = sum;\n            _13295.x = _13295.x + _9292;\n            sum = _13295;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9316 = fa_light_base(param);\n    int param_1 = _9316;\n    int param_2 = _9316 + 1;\n    int param_3 = _9316 + 2;\n    int param_4 = _9316 + 4;\n    vec4 _9338 = fa_light_texel(param_4);\n    int param_5 = _9316 + 5;\n    vec4 _9343 = fa_light_texel(param_5);\n    int param_6 = _9316 + 6;\n    vec4 _9348 = fa_light_texel(param_6);\n    float _9349 = _9348.w;\n    vec3 _9354 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9356 = _9349 < 1.5;\n    bool _9363;\n    if (_9356)\n    {\n        _9363 = dot(normalize(fa_light_texel(param_3).xyz), _9354) >= 0.0;\n    }\n    else\n    {\n        _9363 = _9356;\n    }\n    if (_9363)\n    {\n        return vec3(0.0);\n    }\n    bool _9372 = (_9349 > 0.5) && _9356;\n    float _9376 = _9372 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9379 = _9338.xyz;\n    float _9381 = _9338.w;\n    vec3 _9387 = _9343.xyz;\n    float _9389 = _9343.w;\n    vec3 up = _9387 * (_9389 * _9376);\n    float _9395;\n    if (_9372)\n    {\n        _9395 = (3.1415927410125732421875 * _9381) * _9381;\n    }\n    else\n    {\n        _9395 = (4.0 * _9381) * _9389;\n    }\n    if (_9349 > 1.5)\n    {\n        vec3 _9421 = cross(_9379, -_9354);\n        vec3 perp = _9421;\n        float _9425 = dot(_9421, _9421);\n        vec3 _9428;\n        if (_9425 > 1.0000000133514319600180897396058e-10)\n        {\n            _9428 = perp * inversesqrt(_9425);\n        }\n        else\n        {\n            _9428 = _9387;\n        }\n        perp = _9428;\n        up = _9428 * _9389;\n    }\n    float _9449 = max(_9395, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9459 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9459;\n    vec3 param_10 = n;\n    vec3 param_11 = _9354;\n    vec3 param_12 = _9459;\n    vec3 param_13 = n;\n    vec3 param_14 = _9379 * (_9381 * _9376);\n    vec3 param_15 = _9459;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9490 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9490;\n    vec2 param_21 = _9490 + vec2(64.0, 0.0);\n    vec4 _9500 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9349;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9512 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9512.x) + (((f0 * _9500.x) + ((vec3(f90) - f0) * _9500.y)) * _9512.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9354, _9354)) + _9449) / _9449) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7229 = 1.0 / alpha;\n    return ((2.0 + _7229) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7229)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7264 = max(dot(L.nc, l), 0.0);\n    float _7270 = max(dot(L.nc, h), 0.0);\n    float _7279 = ((_7270 * _7270) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7279) * _7279)) * (0.5 / max(mix((2.0 * _7264) * L.coat_ndv, _7264 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7264)) * _7264;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9549;\n    if (L.sheen_on)\n    {\n        _9549 = L.sheen_scale;\n    }\n    else\n    {\n        _9549 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9549);\n    vec3 _9562 = normalize(l + v);\n    int param = li;\n    vec3 _9573 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9582 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9562), 0.0);\n        float param_3 = _9582;\n        float param_4 = ndv;\n        result += ((L.sheen * _9573) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9582)) * _9582) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9562;\n        float param_8 = max(dot(v, _9562), 0.0);\n        result += (_9573 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7132 = tdh / at;\n    float _7136 = bdh / ab;\n    float _7148 = ((_7132 * _7132) + (_7136 * _7136)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7148) * _7148);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7332 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7336 = max(_7332 * 0.25, 1.0);\n    float _7358 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7362 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7358) * pow(sqrt(max(1.0 - (_7358 * _7358), 0.0)), _7332)) * (_7332 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7362) * pow(sqrt(max(1.0 - (_7362 * _7362), 0.0)), _7336)) * (_7336 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7409 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7422 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7488 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7488) * _7488);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7422 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7409);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7422;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7422 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7409, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7409));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6396 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6399 = _6396.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6399 * _6399, exp2((-9.27999973297119140625) * ndv)) * _6399) + _6396.y)) + _6396.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5831 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5838 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5845 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5851 = dot(bx.xyz, d);\n    float _5855 = dot(by.xyz, d);\n    float _5859 = dot(bz.xyz, d);\n    float _5865;\n    if (_5851 > 9.9999999747524270787835121154785e-07)\n    {\n        _5865 = (1.0 - _5831) / _5851;\n    }\n    else\n    {\n        float _5879;\n        if (_5851 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5879 = ((-1.0) - _5831) / _5851;\n        }\n        else\n        {\n            _5879 = 1000000015047466219876688855040.0;\n        }\n        _5865 = _5879;\n    }\n    float tx = _5865;\n    float _5896;\n    if (_5855 > 9.9999999747524270787835121154785e-07)\n    {\n        _5896 = (1.0 - _5838) / _5855;\n    }\n    else\n    {\n        float _5909;\n        if (_5855 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5909 = ((-1.0) - _5838) / _5855;\n        }\n        else\n        {\n            _5909 = 1000000015047466219876688855040.0;\n        }\n        _5896 = _5909;\n    }\n    float ty = _5896;\n    float _5925;\n    if (_5859 > 9.9999999747524270787835121154785e-07)\n    {\n        _5925 = (1.0 - _5845) / _5859;\n    }\n    else\n    {\n        float _5938;\n        if (_5859 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5938 = ((-1.0) - _5845) / _5859;\n        }\n        else\n        {\n            _5938 = 1000000015047466219876688855040.0;\n        }\n        _5925 = _5938;\n    }\n    float _5950 = tx;\n    float _5953 = (_5950 > 0.0) ? _5950 : 1000000015047466219876688855040.0;\n    tx = _5953;\n    float _5954 = ty;\n    float _5957 = (_5954 > 0.0) ? _5954 : 1000000015047466219876688855040.0;\n    ty = _5957;\n    float _5967 = min(_5953, min(_5957, (_5925 > 0.0) ? _5925 : 1000000015047466219876688855040.0));\n    if (_5967 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5983 = (fa_world_pos + (d * _5967)) - posw.xyz;\n    vec3 _5988;\n    if (dot(_5983, _5983) > 1.0000000133514319600180897396058e-10)\n    {\n        _5988 = normalize(_5983);\n    }\n    else\n    {\n        _5988 = d;\n    }\n    return _5988;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5664;\n    if (lv == 0)\n    {\n        _5664 = 0.0;\n    }\n    else\n    {\n        _5664 = res + 2.0;\n    }\n    float _5674;\n    if (lv == 0)\n    {\n        _5674 = 0.0;\n    }\n    else\n    {\n        _5674 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5664, _5674)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5720;\n    if (res > 64.5)\n    {\n        _5720 = 5.0;\n    }\n    else\n    {\n        _5720 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5735 = clamp(rough, 0.0, 1.0) * (_5720 - 1.0);\n    int _5742 = int(min(floor(_5735), _5720 - 2.0));\n    float _5747 = _5735 - float(_5742);\n    vec3 param = d;\n    vec2 _5751 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5742;\n    vec2 param_4 = _5751;\n    vec3 _5761 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5747 < 0.00200000009499490261077880859375)\n    {\n        return _5761;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5742 + 1;\n    vec2 param_8 = _5751;\n    return mix(_5761, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5747));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6014 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6018 = _6014 > 0.0005000000237487256526947021484375;\n    bool _6024;\n    if (_6018)\n    {\n        _6024 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6024 = _6018;\n    }\n    if (_6024)\n    {\n        float _6030 = rough * rough;\n        float _6059 = 0.60000002384185791015625 * _6030;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6030)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6059, 0.0500000007450580596923828125 + _6059, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6030 * 0.60000002384185791015625)) * _6014;\n    }\n    vec4 _6123;\n    vec4 _6144;\n    vec4 _6158;\n    vec4 _6172;\n    vec4 _6186;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6014;\n        bool _6113;\n        if (_6018)\n        {\n            _6113 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6113 = _6018;\n        }\n        bool run = _6113;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6123 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6123 = fa_mesh_fs_params[47];\n            }\n            origin = _6123.xy;\n            res = _6123.z;\n            wgt = _6123.w;\n            run = _6123.w > 0.0;\n            if (t == 1)\n            {\n                _6144 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6144 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6158 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6158 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6172 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6172 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6186 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6186 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6144;\n                vec4 param_2 = _6158;\n                vec4 param_3 = _6172;\n                vec4 param_4 = _6186;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6952 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6952, _6952) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6952), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6980;\n            if (L.aniso >= 0.0)\n            {\n                _6980 = L.b;\n            }\n            else\n            {\n                _6980 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6980, v), _6980), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7011 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7011.x) + (vec3(L.f90) * _7011.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7081 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7081.x) + _7081.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7948 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7952 = fa_xm_origin(param_1);\n    vec2 _7958 = (uv * _7948) - vec2(0.5);\n    vec2 _7961 = fract(_7958);\n    vec2 _7964 = floor(_7958);\n    vec2 param_2 = _7948;\n    vec2 param_3 = _7952;\n    vec2 param_4 = _7964;\n    vec2 param_5 = _7948;\n    vec2 param_6 = _7952;\n    vec2 param_7 = _7964 + vec2(1.0, 0.0);\n    vec2 param_8 = _7948;\n    vec2 param_9 = _7952;\n    vec2 param_10 = _7964 + vec2(0.0, 1.0);\n    vec2 param_11 = _7948;\n    vec2 param_12 = _7952;\n    vec2 param_13 = _7964 + vec2(1.0);\n    vec3 _8006 = vec3(_7961.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8006), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8006), vec3(_7961.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8025 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8029 = clamp(lod, 0.0, _8025);\n    int _8033 = int(floor(_8029));\n    int param = _8033;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8043 = float(_8033);\n    float _8044 = _8029 - _8043;\n    bool _8046 = _8044 > 0.001000000047497451305389404296875;\n    bool _8053;\n    if (_8046)\n    {\n        _8053 = _8043 < _8025;\n    }\n    else\n    {\n        _8053 = _8046;\n    }\n    if (_8053)\n    {\n        int param_2 = _8033 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8044));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8079 = fa_env_brdf(param, param_1);\n    vec3 _8103 = ((vec3(1.0) - clamp((f0 * _8079.x) + (vec3(f90) * _8079.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8103;\n    float _8109 = max(s.thickness, 0.0);\n    bool _8114 = _8109 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8114)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8109);\n    }\n    bool _8139 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8145;\n    if (_8139)\n    {\n        _8145 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8145 = _8139;\n    }\n    bool _8152;\n    if (!_8145)\n    {\n        _8152 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8152 = _8145;\n    }\n    if (_8152)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8167 = vec4(fa_world_pos, 1.0);\n    float _8172 = dot(fa_mesh_fs_params[28], _8167);\n    vec2 uv0 = vec2(0.5);\n    if (_8172 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8190 = vec2(dot(fa_mesh_fs_params[26], _8167), dot(fa_mesh_fs_params[27], _8167)) / vec2(_8172);\n        float _8198;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8198 = (_8190.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8198 = 0.5 - (_8190.y * 0.5);\n        }\n        uv0 = vec2((_8190.x * 0.5) + 0.5, _8198);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8219 = fa_xm_size(param_2);\n        vec2 _8227 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8219);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8227), 0).w > 0.5)\n        {\n            int _8247 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8270 = abs(dx) > _8247;\n                    bool _8278;\n                    if (!_8270)\n                    {\n                        _8278 = abs(dy) > _8247;\n                    }\n                    else\n                    {\n                        _8278 = _8270;\n                    }\n                    if (_8278)\n                    {\n                        continue;\n                    }\n                    vec4 _8299 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8227 + vec2(float(dx), float(dy)), vec2(0.0), _8219 - vec2(1.0))), 0);\n                    if (_8299.w > 0.5)\n                    {\n                        acc += _8299.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8103 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8114)\n    {\n        vec4 _8347 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8109), 1.0);\n        float _8352 = dot(fa_mesh_fs_params[28], _8347);\n        uv = vec2(0.5);\n        if (_8352 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8369 = vec2(dot(fa_mesh_fs_params[26], _8347), dot(fa_mesh_fs_params[27], _8347)) / vec2(_8352);\n            float _8377;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8377 = (_8369.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8377 = 0.5 - (_8369.y * 0.5);\n            }\n            uv = vec2((_8369.x * 0.5) + 0.5, _8377);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4814 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4817;\n            if (_4814 == 0)\n            {\n                _4817 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4825;\n                if (_4814 == 1)\n                {\n                    _4825 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4833;\n                    if (_4814 == 2)\n                    {\n                        _4833 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4841;\n                        if (_4814 == 3)\n                        {\n                            _4841 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4851 = bvec3(_4814 == 4);\n                            _4841 = vec3(_4851.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4851.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4851.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4833 = _4841;\n                    }\n                    _4825 = _4833;\n                }\n                _4817 = _4825;\n            }\n            paint = mix(_4817, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4873 = int(fa_shadows[25].x + 0.5);\n    float _4883 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4886 = _4873 > 0;\n    bool _4895;\n    if (_4886)\n    {\n        int param = _4873 - 1;\n        _4895 = _4883 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4895 = _4886;\n    }\n    if (_4895)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4899 = _4873 > 1;\n        bool _4906;\n        if (_4899)\n        {\n            _4906 = _4883 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4906 = _4899;\n        }\n        if (_4906)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4910 = _4873 > 2;\n        bool _4917;\n        if (_4910)\n        {\n            _4917 = _4883 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4917 = _4910;\n        }\n        if (_4917)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4921 = _4873 > 3;\n        bool _4928;\n        if (_4921)\n        {\n            _4928 = _4883 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4928 = _4921;\n        }\n        if (_4928)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9718 = ivec2(frag) & ivec2(3);\n    int _9721 = _9718.x;\n    int _9724 = _9718.y;\n    int _9725 = _9724 & 1;\n    int _9738 = _9724 >> 1;\n    return (float((4 * ((2 * ((_9721 & 1) ^ _9725)) + _9725)) + ((2 * ((_9721 >> 1) ^ _9738)) + _9738)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9761 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9761)\n    {\n        vec3 param = c;\n        vec3 _9766 = fa_linear_to_srgb(param);\n        c = _9766;\n    }\n    float _9771 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9776;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9786;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9786 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9786 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9786, 0.0);\n        _9776 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9776 = 0.5;\n    }\n    c = floor((c * _9771) + vec3(_9776)) / vec3(_9771);\n    if (_9761)\n    {\n        vec3 param_2 = c;\n        vec3 _9816 = fa_srgb_to_linear(param_2);\n        c = _9816;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12489 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12489 = -_12489;\n    }\n    vec2 param = fa_uv;\n    vec2 _11631 = fa_retro_uv(param);\n    bool _11638 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11646;\n    if (_11638)\n    {\n        _11646 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11646 = _11638;\n    }\n    vec4 _11647;\n    if (_11646)\n    {\n        _11647 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11647 = fa_mesh_fs_params[0];\n    }\n    vec3 _11659 = normalize(_11647.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing);\n    Surface _11667 = fa_standard_surface(param_2);\n    vec3 _12520 = _11667.albedo;\n    float _12521 = _11667.alpha;\n    vec3 _12522 = _11667.normal;\n    float _12523 = _11667.metallic;\n    float _12524 = _11667.roughness;\n    float _12525 = _11667.occlusion;\n    vec3 _12526 = _11667.emission;\n    float _12527 = _11667.clearcoat;\n    float _12528 = _11667.clearcoat_roughness;\n    vec3 _12529 = _11667.sheen_color;\n    float _12530 = _11667.sheen_roughness;\n    float _12531 = _11667.anisotropy;\n    float _12532 = _11667.anisotropy_rotation;\n    float _12533 = _11667.specular;\n    float _12534 = _11667.ior;\n    vec3 _12535 = _11667.specular_color;\n    float _12536 = _11667.transmission;\n    float _12537 = _11667.thickness;\n    vec3 _12538 = _11667.attenuation_color;\n    float _12539 = _11667.attenuation_distance;\n    float _12540 = _11667.hair;\n    float _12541 = _11667.hair_shift;\n    float _12542 = _11667.hair_secondary_shift;\n    vec3 _12543 = _11667.hair_secondary_color;\n    float _12544 = _11667.hair_wrap;\n    vec2 _12545 = _11667.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing);\n    Surface param_4 = _11667;\n    surface(param_3, param_4);\n    _12520 = param_4.albedo;\n    _12521 = param_4.alpha;\n    _12522 = param_4.normal;\n    _12523 = param_4.metallic;\n    _12524 = param_4.roughness;\n    _12525 = param_4.occlusion;\n    _12526 = param_4.emission;\n    _12527 = param_4.clearcoat;\n    _12528 = param_4.clearcoat_roughness;\n    _12529 = param_4.sheen_color;\n    _12530 = param_4.sheen_roughness;\n    _12531 = param_4.anisotropy;\n    _12532 = param_4.anisotropy_rotation;\n    _12533 = param_4.specular;\n    _12534 = param_4.ior;\n    _12535 = param_4.specular_color;\n    _12536 = param_4.transmission;\n    _12537 = param_4.thickness;\n    _12538 = param_4.attenuation_color;\n    _12539 = param_4.attenuation_distance;\n    _12540 = param_4.hair;\n    _12541 = param_4.hair_shift;\n    _12542 = param_4.hair_secondary_shift;\n    _12543 = param_4.hair_secondary_color;\n    _12544 = param_4.hair_wrap;\n    _12545 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12489;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12520 = param_7;\n    _12522 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545);\n        vec3 param_10 = _12489;\n        fa_apply_weather(param_9, param_10);\n        _12520 = param_9.albedo;\n        _12521 = param_9.alpha;\n        _12522 = param_9.normal;\n        _12523 = param_9.metallic;\n        _12524 = param_9.roughness;\n        _12525 = param_9.occlusion;\n        _12526 = param_9.emission;\n        _12527 = param_9.clearcoat;\n        _12528 = param_9.clearcoat_roughness;\n        _12529 = param_9.sheen_color;\n        _12530 = param_9.sheen_roughness;\n        _12531 = param_9.anisotropy;\n        _12532 = param_9.anisotropy_rotation;\n        _12533 = param_9.specular;\n        _12534 = param_9.ior;\n        _12535 = param_9.specular_color;\n        _12536 = param_9.transmission;\n        _12537 = param_9.thickness;\n        _12538 = param_9.attenuation_color;\n        _12539 = param_9.attenuation_distance;\n        _12540 = param_9.hair;\n        _12541 = param_9.hair_shift;\n        _12542 = param_9.hair_secondary_shift;\n        _12543 = param_9.hair_secondary_color;\n        _12544 = param_9.hair_wrap;\n        _12545 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12520;\n    }\n    else\n    {\n        vec3 _11719 = normalize(_12522);\n        float _11726 = clamp(_12523, 0.0, 1.0);\n        float _11730 = clamp(_12524, 0.0500000007450580596923828125, 1.0);\n        float _11734 = _11730 * _11730;\n        float _11738 = _11734 * _11734;\n        float _11743 = max(dot(_11719, _11659), 9.9999997473787516355514526367188e-05);\n        float _11749 = 1.0 - _11726;\n        float _11750 = clamp(_12536, 0.0, 1.0) * _11749;\n        vec3 _11759 = (_12520 * _11749) * (1.0 - _11750);\n        vec3 _11766 = mix(vec3(0.039999999105930328369140625), _12520, vec3(_11726));\n        vec3 f0 = _11766;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing);\n        Surface param_12 = Surface(_12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545);\n        vec3 param_13 = _11719;\n        vec3 param_14 = _11659;\n        float param_15 = _11726;\n        float param_16 = _11730;\n        vec3 param_17 = _11766;\n        FaLayers _11782 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11719;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11759) * _12525;\n        if (_11782.on)\n        {\n            lit *= _11782.base_scale;\n        }\n        int _11804 = fa_cl_ndir + fa_cl_local;\n        float _11892;\n        for (int ln = 0; ln < _11804; ln++)\n        {\n            int param_19 = ln;\n            int _11817 = fa_cl_light(param_19);\n            int param_20 = _11817;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _12489;\n            bool _11830 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11837;\n            if (_11830)\n            {\n                int param_21 = _11817;\n                _11837 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11837 = _11830;\n            }\n            if (_11837)\n            {\n                int param_22 = _11817;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _12489;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11817;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11856 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11863 = dot(_11719, _11856.direction);\n            float _11864 = max(_11863, 0.0);\n            float _11870 = _11856.attenuation * _11856.shadow;\n            vec3 _11875 = normalize(_11856.direction + _11659);\n            float _11880 = max(dot(_11719, _11875), 0.0);\n            float _11885 = max(dot(_11659, _11875), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11782.on)\n                {\n                    _11892 = _11782.f90;\n                }\n                else\n                {\n                    _11892 = 1.0;\n                }\n                int param_28 = _11817;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _11719;\n                vec3 param_31 = _11659;\n                vec3 param_32 = _11759;\n                vec3 param_33 = f0;\n                float param_34 = _11892;\n                float param_35 = _11730;\n                float param_36 = _11743;\n                float param_37 = _11870;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11782.on)\n                {\n                    FaLayers param_38 = _11782;\n                    vec3 param_39 = area;\n                    int param_40 = _11817;\n                    vec3 param_41 = _11719;\n                    vec3 param_42 = _11659;\n                    vec3 param_43 = _11856.direction;\n                    float param_44 = _11743;\n                    float param_45 = _11870;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11782.on)\n                {\n                    FaLayers param_46 = _11782;\n                    vec3 param_47 = _11759;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _11719;\n                    vec3 param_50 = _11659;\n                    vec3 param_51 = _11856.direction;\n                    vec3 param_52 = _11875;\n                    float param_53 = _11864;\n                    float param_54 = _11743;\n                    float param_55 = _11880;\n                    float param_56 = _11885;\n                    float param_57 = _11734;\n                    float param_58 = _11738;\n                    int param_59 = _11817;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11870));\n                }\n                else\n                {\n                    float _11994 = ((_11880 * _11880) * (_11738 - 1.0)) + 1.0;\n                    int param_60 = _11817;\n                    lit += (((_11759 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11885, 5.0))) * (((_11738 / ((3.1415927410125732421875 * _11994) * _11994)) * (0.5 / max(mix((2.0 * _11864) * _11743, _11864 + _11743, _11734), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11864))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11864 * _11870));\n                }\n            }\n            if (_11830 && (!fa_light_is_area))\n            {\n                float _12062 = clamp(-_11863, 0.0, 1.0);\n                if (_12062 > 0.0)\n                {\n                    int param_61 = _11817;\n                    lit += (((_11759 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11870 * _12062) * pow(clamp(dot(_11659, -_11856.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _11782;\n        vec3 param_63 = _11719;\n        vec3 param_64 = _11659;\n        vec3 param_65 = f0;\n        float param_66 = _11730;\n        float param_67 = _12525;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11750 > 0.0)\n        {\n            float _12123;\n            if (_11782.on)\n            {\n                _12123 = _11782.f90;\n            }\n            else\n            {\n                _12123 = 1.0;\n            }\n            float _12131;\n            if (_11782.on)\n            {\n                _12131 = _11782.base_scale;\n            }\n            else\n            {\n                _12131 = 1.0;\n            }\n            Surface param_68 = Surface(_12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545);\n            vec3 param_69 = _11719;\n            vec3 param_70 = _11659;\n            float param_71 = _11730;\n            vec3 param_72 = f0;\n            float param_73 = _12123;\n            float param_74 = _12131;\n            float param_75 = _11750;\n            float param_76 = fa_tr_blend;\n            vec3 _12155 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _12155;\n        }\n        result = lit;\n    }\n    vec3 _12162 = result;\n    vec3 _12163 = _12162 + _12526;\n    result = _12163;\n    vec3 param_77 = _12163;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _12172 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12179;\n    if (!_12172)\n    {\n        _12179 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12179 = _12172;\n    }\n    if (_12179)\n    {\n        bool _12195;\n        if (_11638)\n        {\n            _12195 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12195 = _11638;\n        }\n        vec4 _12196;\n        if (_12195)\n        {\n            _12196 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12196 = fa_mesh_fs_params[0];\n        }\n        vec3 _12206 = fa_world_pos - _12196.xyz;\n        float _12212 = dot(_12206, fa_mesh_fs_params[9].xyz);\n        bool _12216 = fa_mesh_fs_params[9].w > 0.5;\n        float _12217;\n        if (_12216)\n        {\n            _12217 = _12212;\n        }\n        else\n        {\n            _12217 = length(_12206);\n        }\n        float _12229 = _12217 - fa_mesh_fs_params[8].x;\n        if (_12229 > 0.0)\n        {\n            float _12238 = fa_mesh_fs_params[7].w * _12229;\n            float tau = _12238 * _12238;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12254;\n                if (_12216)\n                {\n                    _12254 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12212);\n                }\n                else\n                {\n                    bool _12274;\n                    if (_11638)\n                    {\n                        _12274 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12274 = _11638;\n                    }\n                    vec4 _12275;\n                    if (_12274)\n                    {\n                        _12275 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12275 = fa_mesh_fs_params[0];\n                    }\n                    _12254 = _12275.y;\n                }\n                float _12294 = mix(_12254, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12217, 0.0, 1.0));\n                float _12298 = fa_world_pos.y - _12294;\n                float _12303 = _12294 - fa_mesh_fs_params[8].z;\n                float _12308 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12311 = _12303 <= 0.0;\n                bool _12312 = !_12311;\n                bool _12318;\n                if (_12312)\n                {\n                    _12318 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12318 = _12311;\n                }\n                float _12319;\n                if (_12318)\n                {\n                    _12319 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12319 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12303, 80.0));\n                }\n                bool _12346;\n                if (_12312)\n                {\n                    _12346 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12346 = _12311;\n                }\n                float _12347;\n                if (_12346)\n                {\n                    _12347 = fa_mesh_fs_params[8].y * _12303;\n                }\n                else\n                {\n                    _12347 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12303, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12372 = _12308 <= 0.0;\n                bool _12379;\n                if (!_12372)\n                {\n                    _12379 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12379 = _12372;\n                }\n                float _12380;\n                if (_12379)\n                {\n                    _12380 = fa_mesh_fs_params[8].y * _12308;\n                }\n                else\n                {\n                    _12380 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12308, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12407;\n                if (abs(_12298) < 0.001000000047497451305389404296875)\n                {\n                    _12407 = _12319;\n                }\n                else\n                {\n                    _12407 = (_12380 - _12347) / _12298;\n                }\n                tau += (_12229 * max(_12407, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12217 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12460 = 1.0 - fa_tr_blend;\n        result /= vec3(_12460);\n        _12521 *= _12460;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _12477 = fa_retro_depth(param_79);\n        result = _12477;\n    }\n    fa_frag_color = vec4(result, _12521);\n}\n\n",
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
            "inst_name": "_843",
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
            "inst_name": "_2542",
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
            "inst_name": "_9639",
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
            "inst_name": "_843",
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
            "inst_name": "_2542",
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
            "inst_name": "_9639",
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
            "inst_name": "_843",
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
            "inst_name": "_2542",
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
            "inst_name": "_9639",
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
            "inst_name": "_843",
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
            "inst_name": "_2542",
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
            "inst_name": "_9639",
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
