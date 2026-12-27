{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "glsl430",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _448 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _448 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _337 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _337;\n    vec4 param_7 = _337;\n    vec4 _340 = fa_retro_snap(param_7);\n    clip = _340;\n    vec2 param_8 = _448;\n    vec4 param_9 = _340;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6507[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9703;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9703 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9703 = uv;\n    }\n    return _9703;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1804 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    bool _1819;\n    if (!_1811)\n    {\n        _1819 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1819 = _1811;\n    }\n    bool _1826;\n    if (!_1819)\n    {\n        _1826 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1826 = _1819;\n    }\n    bool _1833;\n    if (!_1826)\n    {\n        _1833 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1833 = _1826;\n    }\n    if (_1833)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1843 = vec4(world_pos, 1.0);\n    float _1849 = dot(fa_mesh_fs_params[16], _1843);\n    if (!(_1849 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1871 = vec2(dot(fa_mesh_fs_params[14], _1843), dot(fa_mesh_fs_params[15], _1843)) / vec2(_1849);\n    int _1875 = int(fa_mesh_fs_params[18].x);\n    int _1879 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1879) + clamp(int(floor(((_1871.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1879 - 1)) * _1875)) + clamp(int(floor(((_1871.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1875 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1955 = fa_cluster_texel(param);\n    return ivec2(int(_1955.x), int(_1955.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8449 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8452 = fwidth(_8449);\n    bool _8455 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8462;\n    if (!_8455)\n    {\n        _8462 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8462 = _8455;\n    }\n    if (_8462)\n    {\n        fa_rt_slope = min(1.5 * _8452, 0.100000001490116119384765625 * _8449);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8477 = fa_cluster_lookup(param);\n    fa_cl_slot = _8477.x;\n    fa_cl_local = _8477.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9687 = fa_linear_to_srgb(param);\n        c = _9687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9695 = fa_srgb_to_linear(param_1);\n            c = _9695;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _651;\n    if (i.front_facing)\n    {\n        _651 = i.world_normal;\n    }\n    else\n    {\n        _651 = -i.world_normal;\n    }\n    vec3 _675 = normalize(i.world_tangent.xyz - (_651 * dot(_651, i.world_tangent.xyz)));\n    vec3 _702 = normalize(((_675 * m.x) + ((cross(_651, _675) * i.world_tangent.w) * m.y)) + (_651 * m.z));\n    vec3 _705;\n    if (i.front_facing)\n    {\n        _705 = _702;\n    }\n    else\n    {\n        _705 = -_702;\n    }\n    return _705;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9849 = fa_tex_fix(param_2, param_3);\n    vec4 _13319 = base_t;\n    _13319.x = _9849.x;\n    _13319.y = _9849.y;\n    _13319.z = _9849.z;\n    base_t = _13319;\n    vec4 _9863 = (_13319 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12992 = i.world_normal;\n    vec2 _13015 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9898 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9898 * 2.0) - vec3(1.0);\n        bool _9905 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9912;\n        if (_9905)\n        {\n            _9912 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9912 = _9905;\n        }\n        if (_9912)\n        {\n            _13015 = m.xy;\n        }\n        else\n        {\n            vec3 _9921 = m;\n            vec2 _9923 = _9921.xy * fa_mesh_fs_params[6].x;\n            vec3 _13327 = _9921;\n            _13327.x = _9923.x;\n            _13327.y = _9923.y;\n            m = _13327;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13327;\n            _12992 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9953 = fa_tex_fix(param_12, param_13);\n    vec4 _13330 = mrt;\n    _13330.x = _9953.x;\n    _13330.y = _9953.y;\n    _13330.z = _9953.z;\n    mrt = _13330;\n    vec4 _9983 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9983.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9994 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10026 = fa_tex_fix(param_20, param_21);\n    float _12997 = fa_mesh_fs_params[20].x;\n    float _12998 = fa_mesh_fs_params[20].y;\n    float _13001 = fa_mesh_fs_params[20].z;\n    float _13000 = fa_mesh_fs_params[21].w;\n    float _13003 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12997 *= _9994.y;\n            _12998 *= _9994.z;\n            _13000 *= _9983.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13001 *= mrt.x;\n            _13003 *= mrt.w;\n        }\n    }\n    return Surface(_9863.xyz, _9863.w, _12992, clamp(fa_mesh_fs_params[5].x * _9953.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9953.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9994.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10026), _12997, _12998, fa_mesh_fs_params[21].xyz, _13000, _13001, fa_mesh_fs_params[20].w, _13003, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13015);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2035 = rect.zw - rect.xy;\n    vec2 _2039 = _2035 * atlas;\n    vec2 _2043 = ddx * _2039;\n    vec2 _2047 = ddy * _2039;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2035), clamp(0.5 * log2(max(max(dot(_2043, _2043), dot(_2047, _2047)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2080 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2087;\n    if (!_2080)\n    {\n        _2087 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2087 = _2080;\n    }\n    if (_2087)\n    {\n        return;\n    }\n    vec3 _2093 = dFdx(world_pos);\n    vec3 _2096 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2100 = fa_cluster_texel(param);\n    int _2104 = int(_2100.w);\n    if (_2104 < 1)\n    {\n        return;\n    }\n    int _2114 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2114;\n    vec4 _2118 = fa_light_texel(param_1);\n    vec2 _2121 = _2118.yz;\n    int _2125 = int(_2118.w);\n    int param_2 = _2114 + 1;\n    vec4 _2130 = fa_light_texel(param_2);\n    float _2131 = _2130.x;\n    int _2137 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2141 = int(_2100.z);\n    vec3 _2406;\n    for (int k = 0; k < _2104; k++)\n    {\n        int _2154 = _2141 + k;\n        int param_3 = _2125 + (_2154 >> 2);\n        int _2171 = (_2114 + 2) + (int(fa_light_texel(param_3)[_2154 & 3]) * 7);\n        int param_4 = _2171 + 6;\n        vec4 _2176 = fa_light_texel(param_4);\n        if (((int(_2176.w + 0.5) >> _2137) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2171;\n        vec4 _2191 = fa_light_texel(param_5);\n        int param_6 = _2171 + 1;\n        vec4 _2196 = fa_light_texel(param_6);\n        int param_7 = _2171 + 2;\n        vec4 _2201 = fa_light_texel(param_7);\n        vec3 _2204 = _2191.xyz;\n        float _2209 = dot(_2204, world_pos) + _2191.w;\n        vec3 _2211 = _2196.xyz;\n        float _2216 = dot(_2211, world_pos) + _2196.w;\n        vec3 _2218 = _2201.xyz;\n        float _2223 = dot(_2218, world_pos) + _2201.w;\n        bool _2228 = abs(_2209) > 0.5;\n        bool _2236;\n        if (!_2228)\n        {\n            _2236 = abs(_2216) > 0.5;\n        }\n        else\n        {\n            _2236 = _2228;\n        }\n        bool _2244;\n        if (!_2236)\n        {\n            _2244 = abs(_2223) > 0.5;\n        }\n        else\n        {\n            _2244 = _2236;\n        }\n        if (_2244)\n        {\n            continue;\n        }\n        float _2259 = clamp(dot(geo_normal, normalize(_2218)) * _2176.z, 0.0, 1.0);\n        if (_2259 <= 0.0)\n        {\n            continue;\n        }\n        float _2279 = (clamp((0.5 - abs(_2223)) * 10.0, 0.0, 1.0) * _2259) * _2176.x;\n        vec2 _2287 = vec2(_2209 + 0.5, 0.5 - _2216);\n        vec2 _2297 = vec2(dot(_2204, _2093), dot(_2211, _2093));\n        vec2 _2307 = vec2(dot(_2204, _2096), dot(_2211, _2096));\n        int param_8 = _2171 + 5;\n        vec4 _2312 = fa_light_texel(param_8);\n        int param_9 = _2171 + 3;\n        vec4 _2317 = fa_light_texel(param_9);\n        int param_10 = _2171 + 4;\n        vec4 _2322 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2312.xyz;\n        bool _2332 = _2317.z > _2317.x;\n        if (_2332)\n        {\n            vec4 param_11 = _2317;\n            vec2 param_12 = _2287;\n            vec2 param_13 = _2121;\n            vec2 param_14 = _2297;\n            vec2 param_15 = _2307;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2131 > 0.5) && (_2131 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2358 = fa_dc_to_linear(param_16);\n                vec4 _13093 = tx;\n                _13093.x = _2358.x;\n                _13093.y = _2358.y;\n                _13093.z = _2358.z;\n                tx = _13093;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2279 * tex_a) * _2312.w, 0.0, 1.0)));\n        if (_2322.z > _2322.x)\n        {\n            vec4 param_17 = _2322;\n            vec2 param_18 = _2287;\n            vec2 param_19 = _2121;\n            vec2 param_20 = _2297;\n            vec2 param_21 = _2307;\n            vec4 _2402 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2131 > 1.5)\n            {\n                vec3 param_22 = _2402.xyz;\n                vec3 _2412 = fa_dc_to_srgb(param_22);\n                _2406 = _2412;\n            }\n            else\n            {\n                _2406 = _2402.xyz;\n            }\n            vec3 _2421 = (_2406 * 2.0) - vec3(1.0);\n            vec2 _2426 = _2421.xy * _2176.y;\n            vec3 _2448 = (normalize(_2204) * _2426.x) + (normalize(_2211) * _2426.y);\n            vec3 _2451 = normalize(normal);\n            normal = normalize(mix(_2451, normalize((_2451 * max(_2421.z, 0.0500000007450580596923828125)) + (_2448 - (_2451 * dot(_2451, _2448)))), vec3(clamp(_2279 * (_2332 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10355 = ix < org.x;\n    bool _10364;\n    if (!_10355)\n    {\n        _10364 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10364 = _10355;\n    }\n    bool _10372;\n    if (!_10364)\n    {\n        _10372 = iz < org.y;\n    }\n    else\n    {\n        _10372 = _10364;\n    }\n    bool _10381;\n    if (!_10372)\n    {\n        _10381 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10381 = _10372;\n    }\n    if (_10381)\n    {\n        return 0.0;\n    }\n    int _10391 = ((ix & 31) * 32) + (iz & 31);\n    int _10396 = base + (_10391 >> 2);\n    vec4 _10407 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10396 & 1023, _10396 >> 10), 0);\n    int _10410 = _10391 & 3;\n    float _10414;\n    if (_10410 == 0)\n    {\n        _10414 = _10407.x;\n    }\n    else\n    {\n        float _10422;\n        if (_10410 == 1)\n        {\n            _10422 = _10407.y;\n        }\n        else\n        {\n            float _10430;\n            if (_10410 == 2)\n            {\n                _10430 = _10407.z;\n            }\n            else\n            {\n                _10430 = _10407.w;\n            }\n            _10422 = _10430;\n        }\n        _10414 = _10422;\n    }\n    return float(y < (_10414 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10460 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10465 = _10460.xz - vec2(0.5);\n    vec2 _10468 = floor(_10465);\n    vec2 _10472 = _10465 - _10468;\n    int _10476 = int(_10468.x);\n    int _10480 = int(_10468.y);\n    int _10484 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10492 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10476;\n    int param_1 = _10480;\n    float _10500 = _10460.y;\n    float param_2 = _10500;\n    int param_3 = _10484;\n    ivec2 param_4 = _10492;\n    int _10508 = _10476 + 1;\n    int param_5 = _10508;\n    int param_6 = _10480;\n    float param_7 = _10500;\n    int param_8 = _10484;\n    ivec2 param_9 = _10492;\n    int _10522 = _10480 + 1;\n    int param_10 = _10476;\n    int param_11 = _10522;\n    float param_12 = _10500;\n    int param_13 = _10484;\n    ivec2 param_14 = _10492;\n    int param_15 = _10508;\n    int param_16 = _10522;\n    float param_17 = _10500;\n    int param_18 = _10484;\n    ivec2 param_19 = _10492;\n    float _10552 = _10472.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10552), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10552), _10472.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10142 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10152 = _10142 + vec3(dot(_10142, _10142.yzx + vec3(33.3300018310546875)));\n    return fract((_10152.x + _10152.y) * _10152.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10166 = floor(p);\n    vec2 _10169 = fract(p);\n    vec2 _10177 = (_10169 * _10169) * (vec2(3.0) - (_10169 * 2.0));\n    vec2 _10182 = mod(_10166, vec2(period));\n    vec2 _10189 = mod(_10166 + vec2(1.0), vec2(period));\n    vec2 param = _10182;\n    vec2 param_1 = vec2(_10189.x, _10182.y);\n    float _10201 = _10177.x;\n    vec2 param_2 = vec2(_10182.x, _10189.y);\n    vec2 param_3 = _10189;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10201), mix(fa_hash21(param_2), fa_hash21(param_3), _10201), _10177.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10244 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10244 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10252 = xz * 3.0;\n    vec2 _10258 = mod(floor(_10252), vec2(3840.0));\n    vec2 param = _10258 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10276 = fract(_10252) - vec2(0.5);\n    vec2 param_1 = _10258 + vec2(3.0);\n    vec2 param_2 = _10258 + vec2(29.0);\n    vec2 _10294 = _10276 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10258 + vec2(17.0);\n    float _10306 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10309 = length(_10294);\n    float _10314 = _10309 - (_10306 * 0.3499999940395355224609375);\n    return (_10294 / vec2(max(_10309, 9.9999997473787516355514526367188e-05))) * ((sin(_10314 * 70.0) * (((1.0 - _10306) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10314)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10276.x), abs(_10276.y))))) * _10244);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10568 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10568;\n    float _10572 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10572;\n    float _10576 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10576;\n    if (((_10568 <= 0.0) && (_10572 <= 0.0)) && (_10576 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10594 = 1.0 - fa_shelter(param);\n    float _10596 = wet;\n    float _10597 = _10596 * _10594;\n    wet = _10597;\n    float _10599 = snow;\n    float _10600 = _10599 * _10594;\n    snow = _10600;\n    float _10602 = pud;\n    float _10603 = _10602 * _10594;\n    pud = _10603;\n    if (((_10597 <= 0.0) && (_10600 <= 0.0)) && (_10603 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10618 = s.normal;\n    float _10622 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10618).y);\n    float _10625 = s.metallic;\n    float _10627 = 1.0 - clamp(_10625, 0.0, 1.0);\n    float _10631 = 1.0 - _10622;\n    float _10632 = wet * _10631;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10632) * _10627));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10632);\n    float _10655 = (0.300000011920928955078125 * _10632) * _10627;\n    if (_10655 > s.clearcoat)\n    {\n        s.clearcoat = _10655;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10668;\n    if (pud > 0.0)\n    {\n        _10668 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10668 = 0.0;\n    }\n    if (_10668 > 0.0)\n    {\n        vec2 _10686 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10686 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10686 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10719 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10668) * _10631;\n        if (_10719 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10719));\n            float _10734 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10734 > 0.0)\n            {\n                vec2 param_5 = _10686;\n                float param_6 = _10734;\n                float param_7 = fa_footprint;\n                vec2 _10746 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10746.x, 0.0, _10746.y) * _10719);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10719));\n            s.metallic *= (1.0 - _10719);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10719);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10719);\n            s.clearcoat = max(s.clearcoat, _10719);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10622 * 0.949999988079071044921875));\n    s.metallic *= _10631;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10622);\n    s.clearcoat *= _10631;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6432 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6440 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6443 = int(_6432);\n    int _6446 = int(_6440);\n    float _6456 = _6440 - float(_6446);\n    int _6511 = (_6443 * 9) + _6446;\n    int _6531 = ((_6443 + 1) * 9) + _6446;\n    return mix(mix(_6507[_6511], _6507[_6511 + 1], _6456), mix(_6507[_6531], _6507[_6531 + 1], _6456), _6432 - float(_6443));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12901 = false;\n    float _12902 = 1.0;\n    float _12903 = 1.0;\n    float _12904 = 1.0;\n    float _12905 = 0.0;\n    float _12906 = 0.0;\n    float _12907 = 0.0;\n    float _12908 = 0.0;\n    float _12910 = 1.0;\n    bool _12911 = false;\n    vec3 _12912 = vec3(0.0);\n    float _12913 = 1.0;\n    float _12914 = 1.0;\n    float _12915 = 1.0;\n    float _12916 = 0.0;\n    float _12917 = 0.0;\n    vec3 _12918 = vec3(1.0, 0.0, 0.0);\n    vec3 _12919 = vec3(0.0, 0.0, 1.0);\n    float _12920 = 1.0;\n    float _12921 = 1.0;\n    bool _12922 = false;\n    float _12923 = 0.0;\n    vec3 _12924 = vec3(1.0, 0.0, 0.0);\n    float _12925 = 0.0;\n    float _12926 = 0.0;\n    vec3 _12927 = vec3(1.0);\n    float _12928 = 0.0;\n    float _6590 = clamp(s.specular, 0.0, 1.0);\n    float _6594 = clamp(s.ior, 1.0, 3.0);\n    bool _6599 = (_6590 != 1.0) || (_6594 != 1.5);\n    bool _6607;\n    if (!_6599)\n    {\n        _6607 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6607 = _6599;\n    }\n    if (_6607)\n    {\n        float _6615 = (_6594 - 1.0) / (_6594 + 1.0);\n        f0 = mix(min(vec3(_6615 * _6615) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6590, s.albedo, vec3(metallic));\n        _12902 = mix(_6590, 1.0, metallic);\n        _12901 = true;\n    }\n    float _6642 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6642 > 0.0)\n    {\n        float _6650 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12905 = _6642;\n        _12906 = _6650;\n        float _6657 = _6650 * _6650;\n        _12907 = _6657;\n        _12908 = _6657 * _6657;\n        float _6669 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12910 = _6669;\n        _12903 = 1.0 - (_6642 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6669, 0.0, 1.0), 5.0))));\n        _12901 = true;\n    }\n    vec3 _6688 = max(s.sheen_color, vec3(0.0));\n    float _6697 = max(_6688.x, max(_6688.y, _6688.z));\n    if (_6697 > 0.0)\n    {\n        float _6705 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12911 = true;\n        _12912 = _6688;\n        _12913 = _6705;\n        _12914 = _6705 * _6705;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6705;\n        float _6722 = fa_sheen_albedo(param, param_1);\n        _12916 = _6722;\n        _12915 = 1.0 - min(_6697 * _6722, 1.0);\n        _12901 = true;\n    }\n    _12904 = _12903 * _12915;\n    float _6741 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6741 != 0.0)\n    {\n        vec3 _6756 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6756;\n        if (dot(_6756, _6756) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6768 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6768.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6768.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6768.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6772 = t;\n        vec3 _6773 = normalize(_6772);\n        t = _6773;\n        vec3 _6798 = normalize((_6773 * cos(s.anisotropy_rotation)) + ((cross(n, _6773) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12918 = _6798;\n        _12919 = cross(n, _6798);\n        float _6808 = roughness * roughness;\n        float _6814 = mix(_6808, 1.0, _6741 * _6741);\n        bool _6816 = _6741 > 0.0;\n        _12920 = _6816 ? _6814 : _6808;\n        _12921 = _6816 ? _6808 : _6814;\n        _12917 = _6741;\n        _12901 = true;\n    }\n    float _6833 = clamp(s.hair, 0.0, 1.0);\n    if (_6833 > 0.0)\n    {\n        vec3 _6848 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6848;\n        if (dot(_6848, _6848) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6859 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6859.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6859.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6859.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6863 = t_1;\n        vec3 _6864 = normalize(_6863);\n        t_1 = _6864;\n        vec3 _6873 = cross(n, _6864) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12924 = normalize((t_1 * s.hair_flow.x) + (_6873 * s.hair_flow.y));\n        }\n        else\n        {\n            _12924 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6873 * sin(s.anisotropy_rotation)));\n        }\n        _12922 = true;\n        _12923 = _6833;\n        _12925 = clamp(s.hair_shift, -1.0, 1.0);\n        _12926 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12927 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12928 = clamp(s.hair_wrap, 0.0, 1.0) * _6833;\n        _12901 = true;\n    }\n    return FaLayers(_12901, _12902, _12903, _12904, _12905, _12906, _12907, _12908, i.world_normal, _12910, _12911, _12912, _12913, _12914, _12915, _12916, _12917, _12918, _12919, _12920, _12921, _12922, _12923, _12924, _12925, _12926, _12927, _12928);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5592 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5592;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6244 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6249 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6244 > 0.0005000000237487256526947021484375)\n    {\n        if (_6249)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6244;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6244;\n        }\n    }\n    bool _6299 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6299)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6330 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6330)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6249 || _6299) || _6330)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5612 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5615 = _5612.x;\n    float _5617 = _5612.z;\n    vec2 e = vec2(_5615, _5617);\n    if (_5612.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5617)) * ((_5615 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5615)) * ((_5617 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10834 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10839 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10844 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10849 = fa_light_texel(param_3);\n    bool _10852 = _10849.z < 0.5;\n    bool _10860;\n    if (!_10852)\n    {\n        _10860 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10860 = _10852;\n    }\n    if (_10860)\n    {\n        return vec3(0.0);\n    }\n    float _10867 = max(_10834.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10870 = _10839.xyz;\n    vec3 _10874 = _10834.xyz;\n    vec3 _10878 = (fa_world_pos - _10874) / vec3(_10867);\n    vec3 _10887 = min(_10878 + vec3(0.5), (_10870 - vec3(0.5)) - _10878);\n    float _10896 = min(_10887.x, min(_10887.y, _10887.z));\n    if (!(_10896 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10911 = _10870 - vec3(1.0);\n    vec3 _10912 = clamp(_10878, vec3(0.0), _10911);\n    vec3 _10920 = min(floor(_10912), max(_10870 - vec3(2.0), vec3(0.0)));\n    vec3 _10924 = _10912 - _10920;\n    vec3 _10935 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10867));\n    int _10940 = int(_10844.y + 0.5);\n    float _10945 = 0.3257350027561187744140625 * n.y;\n    float _10949 = 0.3257350027561187744140625 * n.z;\n    float _10953 = 0.3257350027561187744140625 * n.x;\n    float _10960 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10967 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10976 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10983 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10996 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11003 = 8 + int(_10849.w);\n    float _11030;\n    float _11043;\n    float _11057;\n    for (int k = 0; k < _11003; k++)\n    {\n        float _11016 = float(k & 1);\n        float _11020 = float((k >> 1) & 1);\n        float _11024 = float((k >> 2) & 1);\n        if (_11016 > 0.5)\n        {\n            _11030 = _10924.x;\n        }\n        else\n        {\n            _11030 = 1.0 - _10924.x;\n        }\n        if (_11020 > 0.5)\n        {\n            _11043 = _10924.y;\n        }\n        else\n        {\n            _11043 = 1.0 - _10924.y;\n        }\n        if (_11024 > 0.5)\n        {\n            _11057 = _10924.z;\n        }\n        else\n        {\n            _11057 = 1.0 - _10924.z;\n        }\n        float _11067 = (_11030 * _11043) * _11057;\n        if (!(_11067 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11080 = min(_10920 + vec3(_11016, _11020, _11024), _10911);\n        int _11100 = int(((_10844.x + _11080.x) + (_10839.x * (_11080.y + (_10839.y * _11080.z)))) + 0.5);\n        vec2 _11114 = vec2(float(_11100 % _10940) * 10.0, 1024.0 + (float(_11100 / _10940) * 11.0));\n        vec2 param_4 = _11114 + vec2(9.5, 10.5);\n        vec4 _11122 = fa_gi_fetch(param_4);\n        bool _11125 = _11122.y < 0.5;\n        bool _11134;\n        if (!_11125)\n        {\n            _11134 = _11122.x > _10849.y;\n        }\n        else\n        {\n            _11134 = _11125;\n        }\n        if (_11134)\n        {\n            continue;\n        }\n        vec3 _11146 = _10935 - (_10874 + (_11080 * _10867));\n        float _11149 = length(_11146);\n        vec3 _11155 = _11146 / vec3(max(_11149, 9.9999997473787516355514526367188e-05));\n        float _11165 = max(9.9999997473787516355514526367188e-05, (dot(-_11155, n) + 1.0) * 0.5);\n        float w = _11067 * (_11165 * _11165);\n        vec3 param_5 = _11155;\n        vec2 param_6 = (_11114 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11184 = fa_gi_fetch(param_6);\n        float _11191 = _11149 / max(_10844.z, 9.9999997473787516355514526367188e-05);\n        float _11194 = _11184.x;\n        if (_11191 > _11194)\n        {\n            float _11207 = max(_11184.y - (_11194 * _11194), 0.0);\n            float _11212 = _11191 - _11194;\n            float _11221 = _11207 / max(_11207 + (_11212 * _11212), 9.9999999600419720025001879548654e-13);\n            w *= ((_11221 * _11221) * _11221);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11114 + vec2(0.5, 10.5);\n        vec2 param_8 = _11114 + vec2(1.5, 10.5);\n        vec2 param_9 = _11114 + vec2(2.5, 10.5);\n        vec2 param_10 = _11114 + vec2(3.5, 10.5);\n        vec2 param_11 = _11114 + vec2(4.5, 10.5);\n        vec2 param_12 = _11114 + vec2(5.5, 10.5);\n        vec2 param_13 = _11114 + vec2(6.5, 10.5);\n        vec2 param_14 = _11114 + vec2(7.5, 10.5);\n        vec2 param_15 = _11114 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10945)) + (fa_gi_fetch(param_9).xyz * _10949)) + (fa_gi_fetch(param_10).xyz * _10953)) + (fa_gi_fetch(param_11).xyz * _10960)) + (fa_gi_fetch(param_12).xyz * _10967)) + (fa_gi_fetch(param_13).xyz * _10976)) + (fa_gi_fetch(param_14).xyz * _10983)) + (fa_gi_fetch(param_15).xyz * _10996)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10896 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11345;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11345 = _10849.x;\n    }\n    else\n    {\n        _11345 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10844.w * _11345);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11366 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11374;\n    if (_11366)\n    {\n        _11374 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11374 = _11366;\n    }\n    vec4 _11375;\n    if (_11374)\n    {\n        _11375 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11375 = fa_mesh_fs_params[0];\n    }\n    vec3 _11387 = normalize(_11375.xyz - fa_world_pos);\n    int _11392 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11397 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11397) && (k < 8); k++)\n    {\n        int param = _11392 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11387;\n        vec3 _11422 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11427 = param_3 * left;\n        acc += (_11422 * _11427);\n        left -= _11427;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11456 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11456;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11498 = vec4(fa_world_pos, 1.0);\n        vec2 _11517 = vec2(dot(fa_mesh_fs_params[26], _11498), dot(fa_mesh_fs_params[27], _11498)) / vec2(max(dot(fa_mesh_fs_params[28], _11498), 9.9999997473787516355514526367188e-05));\n        float _11526;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11526 = (_11517.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11526 = 0.5 - (_11517.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11517.x * 0.5) + 0.5, _11526) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8420;\n    if (fa_lm.z > 0.5)\n    {\n        _8420 = 0.0;\n    }\n    else\n    {\n        _8420 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8430 = _8420 < 1.0;\n    bool _8436;\n    if (_8430)\n    {\n        int param = li;\n        _8436 = fa_light_baked(param);\n    }\n    else\n    {\n        _8436 = _8430;\n    }\n    return _8436 ? _8420 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8650 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8656;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8656 = normalize(_8650);\n    }\n    else\n    {\n        _8656 = normalize(_8650 - world_pos);\n    }\n    vec3 _8671;\n    if (dot(gn, _8656) < 0.0)\n    {\n        _8671 = -gn;\n    }\n    else\n    {\n        _8671 = gn;\n    }\n    return _8671;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1030 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1043 = (c - (ru * hx)) - p;\n        vec3 _1049 = ru * (2.0 * hx);\n        float _1055 = max(dot(_1049, _1049), 9.9999999392252902907785028219223e-09);\n        float _1059 = dot(_1043, _1049);\n        float t = clamp((-_1059) / _1055, 0.0, 1.0);\n        if (_1030)\n        {\n            float _1074 = dot(r, _1049);\n            float _1080 = _1055 - (_1074 * _1074);\n            if (abs(_1080) > (9.9999997473787516355514526367188e-06 * _1055))\n            {\n                t = clamp(((dot(r, _1043) * _1074) - _1059) / _1080, 0.0, 1.0);\n            }\n        }\n        return (p + _1043) + (_1049 * t);\n    }\n    vec3 q = p;\n    float _1112 = dot(r, axis);\n    bool _1120;\n    if (_1030)\n    {\n        _1120 = abs(_1112) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1120 = _1030;\n    }\n    if (_1120)\n    {\n        float _1130 = dot(c - p, axis) / _1112;\n        if (_1130 > 0.0)\n        {\n            q = p + (r * _1130);\n        }\n    }\n    vec3 _1143 = q - c;\n    vec2 xy = vec2(dot(_1143, ru), dot(_1143, uu));\n    if (shape > 0.5)\n    {\n        float _1158 = length(xy);\n        if (_1158 > hx)\n        {\n            xy *= (hx / _1158);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _717 = abs(d);\n    float _719 = _717.x;\n    float _721 = _717.y;\n    bool _722 = _719 >= _721;\n    bool _730;\n    if (_722)\n    {\n        _730 = _719 >= _717.z;\n    }\n    else\n    {\n        _730 = _722;\n    }\n    int _731;\n    if (_730)\n    {\n        _731 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _745;\n        if (_721 >= _717.z)\n        {\n            _745 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _745 = (d.z > 0.0) ? 4 : 5;\n        }\n        _731 = _745;\n    }\n    return _731;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _950 = dot(d, right);\n    float _954 = dot(d, up);\n    float _965;\n    if (((_950 * _950) + (_954 * _954)) > 1.0000000133514319600180897396058e-10)\n    {\n        _965 = atan(_954, _950) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _965 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_965 - floor(_965)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1196 = fa_light_base(param);\n    bool _1200 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1196;\n    vec4 _1204 = fa_light_texel(param_1);\n    int param_2 = _1196 + 1;\n    vec4 _1209 = fa_light_texel(param_2);\n    float _1212 = _1209.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1224 = _1200 && (_1212 > 2.5);\n    fa_light_is_area = _1224;\n    bool _1226 = _1212 < 0.5;\n    vec3 l;\n    if (_1226)\n    {\n        l = normalize(_1204.xyz);\n        if (_1200)\n        {\n            int param_3 = _1196 + 6;\n            vec4 _1240 = fa_light_texel(param_3);\n            if (_1240.z > 0.5)\n            {\n                int param_4 = _1196 + 4;\n                vec4 _1250 = fa_light_texel(param_4);\n                int param_5 = _1196 + 5;\n                vec4 _1255 = fa_light_texel(param_5);\n                vec2 param_6 = _1240.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1250.xyz) * _1250.w, (-dot(world_pos, _1255.xyz)) * _1255.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1285 = _1204.xyz;\n        vec3 _1287 = _1285 - world_pos;\n        vec3 to_light = _1287;\n        float _1290 = length(_1287);\n        float reach = _1290;\n        bool front = true;\n        if (_1224)\n        {\n            int param_8 = _1196 + 7;\n            reach = max(_1290 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1196 + 4;\n            vec4 _1314 = fa_light_texel(param_9);\n            int param_10 = _1196 + 5;\n            vec4 _1319 = fa_light_texel(param_10);\n            int param_11 = _1196 + 6;\n            vec4 _1324 = fa_light_texel(param_11);\n            float _1325 = _1324.w;\n            int param_12 = _1196 + 2;\n            vec3 _1332 = normalize(fa_light_texel(param_12).xyz);\n            bool _1334 = _1325 > 1.5;\n            bool _1342;\n            if (!_1334)\n            {\n                _1342 = dot(_1332, to_light) < 0.0;\n            }\n            else\n            {\n                _1342 = _1334;\n            }\n            front = _1342;\n            vec3 r = vec3(0.0);\n            bool _1349 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1360;\n            if (_1349)\n            {\n                _1360 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1360 = _1349;\n            }\n            vec4 _1361;\n            if (_1360)\n            {\n                _1361 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1361 = fa_mesh_fs_params[0];\n            }\n            vec3 _1374 = _1361.xyz - world_pos;\n            bool _1378 = dot(n, n) > 0.5;\n            bool _1386;\n            if (_1378)\n            {\n                _1386 = dot(_1374, _1374) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1386 = _1378;\n            }\n            if (_1386)\n            {\n                r = reflect(-normalize(_1374), normalize(n));\n            }\n            vec3 param_13 = _1285;\n            vec3 param_14 = _1332;\n            vec3 param_15 = _1314.xyz;\n            vec3 param_16 = _1319.xyz;\n            float param_17 = _1314.w;\n            float param_18 = _1319.w;\n            float param_19 = _1325;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1422 = length(to_light);\n        dist = _1422;\n        l = to_light / vec3(max(_1422, 9.9999997473787516355514526367188e-05));\n        float _1436 = reach / max(_1204.w, 0.001000000047497451305389404296875);\n        float _1442 = clamp(1.0 - (_1436 * _1436), 0.0, 1.0);\n        float _1444;\n        if (front)\n        {\n            _1444 = _1442 * _1442;\n        }\n        else\n        {\n            _1444 = 0.0;\n        }\n        atten = _1444;\n        bool _1455 = _1212 < 2.5;\n        if ((_1212 > 1.5) && _1455)\n        {\n            int param_22 = _1196 + 2;\n            vec4 _1463 = fa_light_texel(param_22);\n            float _1473 = _1463.w;\n            int param_23 = _1196 + 3;\n            vec4 _1478 = fa_light_texel(param_23);\n            float _1479 = _1478.x;\n            float cos_inner = _1479;\n            if (_1479 > 1.5)\n            {\n                cos_inner = mix(_1473, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1473, cos_inner, dot(-l, normalize(_1463.xyz)));\n        }\n        if (_1200 && (_1212 < 1.5))\n        {\n            int param_24 = _1196 + 6;\n            vec4 _1503 = fa_light_texel(param_24);\n            if (_1503.z > 0.5)\n            {\n                vec3 _1511 = -to_light;\n                int param_25 = _1196 + 4;\n                int param_26 = _1196 + 5;\n                vec3 _1525 = fa_light_texel(param_25).xyz;\n                vec3 _1529 = fa_light_texel(param_26).xyz;\n                vec3 _1538 = vec3(dot(_1511, _1525), dot(_1511, _1529), dot(_1511, cross(_1525, _1529)));\n                vec3 param_27 = _1538;\n                int _1542 = fa_cube_face(param_27);\n                int param_28 = _1542;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1569 = vec2(dot(_1538, cross(param_29, param_30)), dot(_1538, param_30)) / vec2(max(dot(_1538, param_29), 9.9999997473787516355514526367188e-05));\n                int _1573 = _1542 / 3;\n                vec2 param_31 = _1503.xy + (vec2(float(_1542 - (_1573 * 3)), float(_1573)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1569.x), 0.5 - (0.5 * _1569.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1196 + 7;\n            vec4 _1603 = fa_light_texel(param_33);\n            if (_1603.z > 0.5)\n            {\n                int param_34 = _1196 + 2;\n                int param_35 = _1196 + 4;\n                int param_36 = _1196 + 5;\n                vec2 param_37 = _1603.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1200 && _1455)\n            {\n                int param_42 = _1196 + 6;\n                vec4 _1650 = fa_light_texel(param_42);\n                int param_43 = _1196 + 7;\n                vec4 _1655 = fa_light_texel(param_43);\n                bool _1658 = _1650.z > 0.5;\n                bool _1665;\n                if (!_1658)\n                {\n                    _1665 = _1655.z > 0.5;\n                }\n                else\n                {\n                    _1665 = _1658;\n                }\n                if (_1665)\n                {\n                    int param_44 = _1196 + 2;\n                    vec4 _1672 = fa_light_texel(param_44);\n                    vec3 _1676 = normalize(_1672.xyz);\n                    int param_45 = _1196 + 4;\n                    vec4 _1681 = fa_light_texel(param_45);\n                    int param_46 = _1196 + 5;\n                    vec4 _1686 = fa_light_texel(param_46);\n                    if (_1658)\n                    {\n                        vec3 _1694 = -to_light;\n                        float _1701 = _1672.w;\n                        float _1717 = 0.5 / max(dot(_1694, _1676) * (sqrt(max(1.0 - (_1701 * _1701), 0.0)) / max(_1701, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1650.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1694, _1681.xyz) * _1717), 0.5 - (dot(_1694, _1686.xyz) * _1717));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1655.z > 0.5)\n                    {\n                        vec2 param_49 = _1655.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1676;\n                        vec3 param_52 = _1681.xyz;\n                        vec3 param_53 = _1686.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12889 = _1209.xyz * atten;\n    if (_1200)\n    {\n        _12889 *= fa_light_tint;\n    }\n    int _1786;\n    if (_1226)\n    {\n        _1786 = 0;\n    }\n    else\n    {\n        _1786 = ((_1212 > 1.5) && (_1212 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12889, atten, 1.0, dist, _1786);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2530;\n    if (i == 0)\n    {\n        _2530 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2548;\n        if (i == 1)\n        {\n            _2548 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2556;\n            if (i == 2)\n            {\n                _2556 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2556 = fa_shadows[24].w;\n            }\n            _2548 = _2556;\n        }\n        _2530 = _2548;\n    }\n    return _2530;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2993 = fa_vsm_texel(param);\n    int _2996 = entry & 3;\n    float _2999;\n    if (_2996 == 0)\n    {\n        _2999 = _2993.x;\n    }\n    else\n    {\n        float _3007;\n        if (_2996 == 1)\n        {\n            _3007 = _2993.y;\n        }\n        else\n        {\n            float _3015;\n            if (_2996 == 2)\n            {\n                _3015 = _2993.z;\n            }\n            else\n            {\n                _3015 = _2993.w;\n            }\n            _3007 = _3015;\n        }\n        _2999 = _3007;\n    }\n    return _2999;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3042 = 0.125 * exp2(float(level));\n    float _3048 = exp2(float(got - level));\n    float _3071 = _3042 * _3048;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3042)) + vec2(0.5))) / vec2(_3048)) * _3071), _3071, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3090 = 0.125 * exp2(float(level));\n    vec2 _3099 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3090));\n    float _3101 = _3099.x;\n    bool _3102 = _3101 < 0.0;\n    bool _3109;\n    if (!_3102)\n    {\n        _3109 = _3099.y < 0.0;\n    }\n    else\n    {\n        _3109 = _3102;\n    }\n    bool _3116;\n    if (!_3109)\n    {\n        _3116 = _3101 >= 64.0;\n    }\n    else\n    {\n        _3116 = _3109;\n    }\n    bool _3123;\n    if (!_3116)\n    {\n        _3123 = _3099.y >= 64.0;\n    }\n    else\n    {\n        _3123 = _3116;\n    }\n    if (_3123)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3139 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3099)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3139.y * 64) + _3139.x;\n    float _3151 = fa_vsm_entry(param, param_1);\n    if (_3151 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3163 = (int(_3151 + 0.5) >> 14) & 15;\n    if (_3163 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3163;\n        vec2 param_4 = _3099;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3151);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3099 * _3090), _3090, _3151);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3200 = int(found.w + 0.5);\n    int _3208 = (_3200 & 16383) - 1;\n    int _3214 = int(fa_shadows[44].w + 0.5);\n    float _3218 = found.z * 0.0078125;\n    float _3223;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3223 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3223 = found.z * 0.01171875;\n    }\n    float _3236 = _3223 * b.z;\n    int _3262 = _3208 / _3214;\n    vec2 _3273 = vec2(float(_3208 - (_3262 * _3214)), float(_3262)) * 136.0;\n    uv = ((_3273 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3236)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3273 + vec2(0.5)) / fa_shadows[46].xy, (_3273 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3307 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3312;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3312 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3236)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3312 * (1.0 + (0.5 * b.w))) / _3307), _3218, _3307, ((_3218 * min(b.w, 3.0)) * 0.5) / _3307);\n    fa_vsm_fresh = float(_3200 >> 18);\n    return (_3200 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2840 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2845 = clamp(dot(n, l), 0.0, 1.0);\n    float _2851 = sqrt(1.0 - (_2845 * _2845));\n    float _2859 = min(_2851 / max(_2845, 0.20000000298023223876953125), 4.0);\n    float _2864;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2864 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2864 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2889 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2864 * _2851)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2889.xy;\n    z = vec4(0.0);\n    float _2897 = _2889.x;\n    bool _2900 = _2897 < rect.x;\n    bool _2909;\n    if (!_2900)\n    {\n        _2909 = _2897 > rect.z;\n    }\n    else\n    {\n        _2909 = _2900;\n    }\n    bool _2918;\n    if (!_2909)\n    {\n        _2918 = _2889.y < rect.y;\n    }\n    else\n    {\n        _2918 = _2909;\n    }\n    bool _2927;\n    if (!_2918)\n    {\n        _2927 = _2889.y > rect.w;\n    }\n    else\n    {\n        _2927 = _2918;\n    }\n    bool _2934;\n    if (!_2927)\n    {\n        _2934 = _2889.z > 1.0;\n    }\n    else\n    {\n        _2934 = _2927;\n    }\n    if (_2934)\n    {\n        return false;\n    }\n    float _2943;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2943 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2943 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2889.z - ((_2943 * (1.0 + (0.5 * _2859))) / _2840), fa_shadows[ci * 1 + 20].x, _2840, ((fa_shadows[ci * 1 + 20].x * min(_2859, 3.0)) * 0.5) / _2840);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2589 = fa_shadow_depth(param, param_1);\n    float _2593;\n    if (conv.x < 0.5)\n    {\n        _2593 = _2589;\n    }\n    else\n    {\n        _2593 = (conv.y * conv.z) / (conv.z - (_2589 * (conv.z - conv.y)));\n    }\n    return _2593;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2491;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2491 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2491 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2491, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2639 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2645 = vec2(cos(_2639), sin(_2639));\n    vec2 dir = _2645;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2654;\n        if (k < 0.0)\n        {\n            _2654 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2654 = k;\n        }\n        float _2677 = clamp((_2654 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2695 = sqrt((float(i) + 0.5) * 0.0625) * _2677;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2695));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2709 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2709 < (zr - (_2695 * plane)))\n            {\n                sum += _2709;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2737 = sum / cnt;\n        float _2747;\n        if (k < 0.0)\n        {\n            _2747 = (-k) / max(_2737, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2747 = k;\n        }\n        fa_shadow_want = ((max(zr - _2737, 0.0) * unit) * _2747) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2645;\n    }\n    float lit = 0.0;\n    int _2775 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2775; i_1++)\n    {\n        float _2794 = sqrt((float(i_1) + 0.5) / float(_2775)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2794));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2794 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2775);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4292 = int(fa_shadows[25].x + 0.5);\n    if (_4292 < 1)\n    {\n        return 1.0;\n    }\n    bool _4301 = fa_shadows[29].y > 0.5;\n    float _4311 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4314;\n    if (_4301)\n    {\n        _4314 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4292 - 1;\n        _4314 = fa_shadow_split_at(param);\n    }\n    if (_4311 > _4314)\n    {\n        return 1.0;\n    }\n    int _4336 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4301)\n    {\n        int _4353 = int(fa_shadows[45].w + 0.5);\n        float _4368 = log2(max(((fa_shadows[45].x * _4311) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4373 = clamp(int(floor(_4368)), 0, _4353);\n        own = _4373;\n        if (((fa_shadows[25].y > 0.0) && (_4368 > 0.0)) && (_4373 < _4353))\n        {\n            t = clamp((fract(_4368) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4398 = (_4336 == 2) && (own < _4353);\n        wide = _4398;\n        int _4400;\n        if (_4398)\n        {\n            _4400 = min((own + 2), _4353);\n        }\n        else\n        {\n            _4400 = own;\n        }\n        m = _4400;\n        end = _4353 + 1;\n        tries = _4353 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4416 = _4292 > 1;\n        bool _4423;\n        if (_4416)\n        {\n            _4423 = _4311 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4423 = _4416;\n        }\n        if (_4423)\n        {\n            m = 1;\n        }\n        bool _4427 = _4292 > 2;\n        bool _4434;\n        if (_4427)\n        {\n            _4434 = _4311 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4434 = _4427;\n        }\n        if (_4434)\n        {\n            m = 2;\n        }\n        bool _4438 = _4292 > 3;\n        bool _4445;\n        if (_4438)\n        {\n            _4445 = _4311 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4445 = _4438;\n        }\n        if (_4445)\n        {\n            m = 3;\n        }\n        int _4449 = min(_4292, 4);\n        end = _4449;\n        tries = _4449;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4301)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4485 = clamp(dot(n, l), 0.0, 1.0);\n        float _4491 = sqrt(1.0 - (_4485 * _4485));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4491, min(_4491 / max(_4485, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _4653;\n    float _4681;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4301)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4538 = fa_vsm_page_at(param_1, param_2);\n            float _4540 = _4538.w;\n            bool _4541 = _4540 >= 0.0;\n            has = _4541;\n            none = (_4540 > (-1.5)) && (!_4541);\n            if (_4541)\n            {\n                vec4 param_3 = _4538;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4561 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4561;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4577 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4577;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4336;\n            float param_25 = fa_shadows[25].w;\n            float _4611 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _4611;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4620 = (v >= 0.0) && (v < 1.0);\n            bool _4631;\n            if (_4620)\n            {\n                _4631 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _4631 = _4620;\n            }\n            if (!_4631)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4653 = end;\n            }\n            else\n            {\n                _4653 = m + 1;\n            }\n            m = _4653;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4301)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4681 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _4681 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4700 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _4681, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_4311 - (fa_shadow_split_at(param_28) - _4700)) / _4700, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4301)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4301)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4749 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4311 - (fa_shadows[24].x - _4749)) / _4749, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4770;\n        if ((found + 1) < _4292)\n        {\n            _4770 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4770 = 1.0;\n        }\n        s = mix(s, _4770, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4942 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4948;\n    if (_4942)\n    {\n        _4948 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4948 = _4942;\n    }\n    if (_4948)\n    {\n        float _4962 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4970 = vec4(fa_world_pos, 1.0);\n        float _4976 = dot(fa_mesh_fs_params[28], _4970);\n        if (_4976 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4995 = vec2(dot(fa_mesh_fs_params[26], _4970), dot(fa_mesh_fs_params[27], _4970)) / vec2(_4976);\n            float _5000 = (_4995.x * 0.5) + 0.5;\n            float _5004;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5004 = (_4995.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5004 = 0.5 - (_4995.y * 0.5);\n            }\n            bool _5020 = _5000 >= 0.0;\n            bool _5026;\n            if (_5020)\n            {\n                _5026 = _5000 < 1.0;\n            }\n            else\n            {\n                _5026 = _5020;\n            }\n            bool _5032;\n            if (_5026)\n            {\n                _5032 = _5004 >= 0.0;\n            }\n            else\n            {\n                _5032 = _5026;\n            }\n            bool _5038;\n            if (_5032)\n            {\n                _5038 = _5004 < 1.0;\n            }\n            else\n            {\n                _5038 = _5032;\n            }\n            if (_5038)\n            {\n                vec4 _5063 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5000, _5004) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5066 = _5063.w > 0.5;\n                bool _5082;\n                if (_5066)\n                {\n                    _5082 = abs(_4962 - _5063.x) <= (((0.00200000009499490261077880859375 * _4962) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5082 = _5066;\n                }\n                if (_5082)\n                {\n                    rt_hit = true;\n                    rt_vis = _5063.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5089 = !rt_hit;\n    bool _5096;\n    if (!_5089)\n    {\n        _5096 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5096 = _5089;\n    }\n    if (_5096)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5105 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5105;\n    }\n    if (rt_hit)\n    {\n        float _5112;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5112 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5112 = rt_vis;\n        }\n        return _5112;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5135 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5138 = _5135.w > 0.5;\n    bool _5148;\n    if (_5138)\n    {\n        _5148 = abs(d - _5135.x) <= tol;\n    }\n    else\n    {\n        _5148 = _5138;\n    }\n    if (_5148)\n    {\n        best = min(best, mod(floor(_5135.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3371 = int(face.y + 0.5);\n    int _3382 = 32 >> _3371;\n    int _3385 = 32 >> ((want < _3371) ? _3371 : want);\n    int n = _3385;\n    vec2 _3397 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3409 = ivec2(clamp(floor(_3397 * float(_3385)), vec2(0.0), vec2(float(_3385 - 1))));\n    ivec2 page = _3409;\n    int _3427 = (((((_3382 * _3382) - (_3385 * _3385)) * 4) / 3) + (_3409.y * _3385)) + _3409.x;\n    int param = int(face.x + 0.5) + (_3427 >> 2);\n    vec4 _3437 = fa_light_texel(param);\n    int _3440 = _3427 & 3;\n    float _3444;\n    if (_3440 == 0)\n    {\n        _3444 = _3437.x;\n    }\n    else\n    {\n        float _3452;\n        if (_3440 == 1)\n        {\n            _3452 = _3437.y;\n        }\n        else\n        {\n            float _3460;\n            if (_3440 == 2)\n            {\n                _3460 = _3437.z;\n            }\n            else\n            {\n                _3460 = _3437.w;\n            }\n            _3452 = _3460;\n        }\n        _3444 = _3452;\n    }\n    if (_3444 < 0.5)\n    {\n        return -1;\n    }\n    int _3479 = int(_3444 + 0.5);\n    int _3483 = (_3479 >> 14) & 15;\n    int _3485 = 32 >> _3483;\n    n = _3485;\n    float _3488 = float(_3485);\n    page = ivec2(clamp(floor(_3397 * _3488), vec2(0.0), vec2(float(_3485 - 1))));\n    int _3500 = (_3479 & 16383) - 1;\n    int _3505 = int(fa_shadows[44].w + 0.5);\n    float _3516 = ((2.0 * face.z) * q.z) / (_3488 * 128.0);\n    float _3521;\n    if (biases.y > 0.0)\n    {\n        _3521 = biases.y;\n    }\n    else\n    {\n        _3521 = 1.5 * _3516;\n    }\n    vec3 _3535 = q + (dq * _3521);\n    float _3543 = _3535.z;\n    int _3563 = _3500 / _3505;\n    vec2 _3573 = vec2(float(_3500 - (_3563 * _3505)), float(_3563)) * 136.0;\n    uv = ((_3573 + vec2(4.0)) + clamp(((((_3535.xy / vec2((2.0 * face.z) * max(_3543, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3573 + vec2(0.5)) / fa_shadows[46].xy, (_3573 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3603;\n    if (biases.x > 0.0)\n    {\n        _3603 = biases.x;\n    }\n    else\n    {\n        _3603 = 1.5 * _3516;\n    }\n    z = vec4(_3543 - (_3603 * (1.0 + (0.5 * biases.z))), _3516, (_3516 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3479 >> 18);\n    return _3483;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3637 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3644;\n    if (!_3637)\n    {\n        _3644 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3644 = _3637;\n    }\n    if (_3644)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3657 = fa_light_texel(param);\n    float _3658 = _3657.x;\n    if (_3658 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3667 = int(_3658 + 0.5);\n    int param_1 = _3667;\n    vec4 _3671 = fa_light_texel(param_1);\n    int param_2 = _3667 + 1;\n    vec4 _3676 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3679 = _3671.y;\n    if (_3679 > 0.0)\n    {\n        float _3696 = 1.0 - smoothstep(0.75 * _3679, _3679, length(world - fa_shadows[27].xyz));\n        fade = _3696;\n        if (_3696 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3704 = _3671.x;\n    bool _3705 = _3704 > 2.5;\n    int face = 0;\n    bool _3709 = _3704 > 3.5;\n    bool _3721;\n    if (!_3709)\n    {\n        bool _3714 = !_3705;\n        bool _3720;\n        if (_3714)\n        {\n            _3720 = _3704 > 1.5;\n        }\n        else\n        {\n            _3720 = _3714;\n        }\n        _3721 = _3720;\n    }\n    else\n    {\n        _3721 = _3709;\n    }\n    if (_3721)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3735 = clamp(dot(n, l), 0.0, 1.0);\n    float _3741 = sqrt(1.0 - (_3735 * _3735));\n    int _3746 = int(_3671.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3705)\n    {\n        int param_4 = _3667 + 2;\n        vec4 _3765 = fa_light_texel(param_4);\n        int param_5 = (_3667 + 3) + face;\n        vec4 _3772 = fa_light_texel(param_5);\n        if (_3772.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3783 = world - lpos;\n        vec3 axis;\n        if (_3709)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3783;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3741;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3667 + 4;\n            vec3 _3813 = fa_light_texel(param_12).xyz;\n            int param_13 = _3667 + 5;\n            vec3 _3819 = fa_light_texel(param_13).xyz;\n            int param_14 = _3667 + 6;\n            vec3 _3825 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3783, _3813), dot(_3783, _3819), dot(_3783, _3825));\n            vec3 _3845 = vec3(dot(n, _3813), dot(n, _3819), dot(n, _3825));\n            axis = _3845;\n            dq = _3845 * _3741;\n        }\n        planes = _3765.xy;\n        bool _3855 = q.z < _3765.x;\n        bool _3864;\n        if (!_3855)\n        {\n            _3864 = q.z > planes.y;\n        }\n        else\n        {\n            _3864 = _3855;\n        }\n        bool _3877;\n        if (!_3864)\n        {\n            _3877 = abs(q.x) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3877 = _3864;\n        }\n        bool _3890;\n        if (!_3877)\n        {\n            _3890 = abs(q.y) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3890 = _3877;\n        }\n        if (_3890)\n        {\n            return 1.0;\n        }\n        float _3897 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3676.xy, min(sqrt(1.0 - (_3897 * _3897)) / max(abs(dot(n, _3783)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3772.xy, _3765.w, 0.0);\n        int _3970 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3765.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3676.z)), int(_3772.z + 0.5), 5);\n        own = _3970;\n        bool _3975 = (_3746 == 2) && (_3970 < 5);\n        wide = _3975;\n        tries = _3975 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3984 = (_3667 + 2) + (face * 6);\n        int param_15 = _3984;\n        int param_16 = _3984 + 1;\n        int param_17 = _3984 + 3;\n        vec4 _3998 = fa_light_texel(param_17);\n        int param_18 = _3984 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3984 + 5;\n        vec4 _4007 = fa_light_texel(param_19);\n        float _4019 = _4007.x * max(dot(_3998, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4036 = clamp(dot(n, _3998.xyz), -1.0, 1.0);\n        float _4055 = min(sqrt(1.0 - (_4036 * _4036)) / max(abs(dot(n, world - lpos)) / max(dot(_3998, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4058 = _3676.y;\n        float _4060;\n        if (_4058 > 0.0)\n        {\n            _4060 = _4058;\n        }\n        else\n        {\n            _4060 = 1.5 * _4019;\n        }\n        vec4 _4080 = vec4(world + (n * (_4060 * _3741)), 1.0);\n        float _4084 = dot(_3998, _4080);\n        if (_4084 < _4007.y)\n        {\n            return 1.0;\n        }\n        vec2 _4101 = vec2(dot(fa_light_texel(param_15), _4080), dot(fa_light_texel(param_16), _4080)) / vec2(_4084);\n        uv = _4101;\n        bool _4106 = _4101.x < rect.x;\n        bool _4115;\n        if (!_4106)\n        {\n            _4115 = uv.x > rect.z;\n        }\n        else\n        {\n            _4115 = _4106;\n        }\n        bool _4124;\n        if (!_4115)\n        {\n            _4124 = uv.y < rect.y;\n        }\n        else\n        {\n            _4124 = _4115;\n        }\n        bool _4133;\n        if (!_4124)\n        {\n            _4133 = uv.y > rect.w;\n        }\n        else\n        {\n            _4133 = _4124;\n        }\n        if (_4133)\n        {\n            return 1.0;\n        }\n        float _4139 = _3676.x;\n        float _4141;\n        if (_4139 > 0.0)\n        {\n            _4141 = _4139;\n        }\n        else\n        {\n            _4141 = 1.5 * _4019;\n        }\n        z = vec4(_4084 - (_4141 * (1.0 + (0.5 * _4055))), _4019, (_4019 * min(_4055, 3.0)) * 0.5, 0.0);\n        planes = _4007.yz;\n    }\n    float s = -1.0;\n    int _4181;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3705)\n        {\n            if (wide)\n            {\n                _4181 = min((own + 2), 5);\n            }\n            else\n            {\n                _4181 = own;\n            }\n            int param_20 = _4181;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4202 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4202;\n            if (_4202 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3746;\n        float param_37 = _3671.w;\n        float _4241 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _4246 = _4241 < 1.0;\n            bool _4257;\n            if (_4246)\n            {\n                _4257 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _4257 = _4246;\n            }\n            if (!_4257)\n            {\n                continue;\n            }\n        }\n        s = _4241;\n        if (_3705)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4272;\n    if (s < 0.0)\n    {\n        _4272 = 1.0;\n    }\n    else\n    {\n        _4272 = mix(1.0, s, fade);\n    }\n    return _4272;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5168 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5174;\n    if (_5168)\n    {\n        _5174 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5174 = _5168;\n    }\n    bool _5180;\n    if (_5174)\n    {\n        _5180 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5180 = _5174;\n    }\n    if (_5180)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5192 = fa_light_texel(param);\n        float _5193 = _5192.z;\n        if (_5193 > 0.5)\n        {\n            traced = true;\n            float _5206 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5212 = ((0.00200000009499490261077880859375 * _5206) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5218 = vec4(world, 1.0);\n            float _5223 = dot(fa_mesh_fs_params[28], _5218);\n            if (_5223 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5240 = vec2(dot(fa_mesh_fs_params[26], _5218), dot(fa_mesh_fs_params[27], _5218)) / vec2(_5223);\n                float _5245 = (_5240.x * 0.5) + 0.5;\n                float _5249;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5249 = (_5240.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5249 = 0.5 - (_5240.y * 0.5);\n                }\n                bool _5265 = _5245 >= 0.0;\n                bool _5271;\n                if (_5265)\n                {\n                    _5271 = _5245 < 1.0;\n                }\n                else\n                {\n                    _5271 = _5265;\n                }\n                bool _5277;\n                if (_5271)\n                {\n                    _5277 = _5249 >= 0.0;\n                }\n                else\n                {\n                    _5277 = _5271;\n                }\n                bool _5283;\n                if (_5277)\n                {\n                    _5283 = _5249 < 1.0;\n                }\n                else\n                {\n                    _5283 = _5277;\n                }\n                if (_5283)\n                {\n                    ivec2 _5290 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5301 = clamp(ivec2(vec2(_5245, _5249) * fa_mesh_fs_params[24].zw), ivec2(0), _5290 - ivec2(1));\n                    float _5305;\n                    if (_5193 < 1.5)\n                    {\n                        _5305 = 1.0;\n                    }\n                    else\n                    {\n                        _5305 = (_5193 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5320 = texelFetch(fa_screen_tex_fa_shadow_smp, _5301, 0);\n                    bool _5323 = _5320.w > 0.5;\n                    bool _5333;\n                    if (_5323)\n                    {\n                        _5333 = abs(_5206 - _5320.x) <= _5212;\n                    }\n                    else\n                    {\n                        _5333 = _5323;\n                    }\n                    if (_5333)\n                    {\n                        best = mod(floor(_5320.z / _5305), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5301 + ivec2(-1);\n                        ivec2 param_2 = _5290;\n                        float param_3 = _5206;\n                        float param_4 = _5212;\n                        float param_5 = _5305;\n                        float param_6 = best;\n                        float _5358 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5358;\n                        ivec2 param_7 = _5301 + ivec2(0, -1);\n                        ivec2 param_8 = _5290;\n                        float param_9 = _5206;\n                        float param_10 = _5212;\n                        float param_11 = _5305;\n                        float param_12 = _5358;\n                        float _5373 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5373;\n                        ivec2 param_13 = _5301 + ivec2(1, -1);\n                        ivec2 param_14 = _5290;\n                        float param_15 = _5206;\n                        float param_16 = _5212;\n                        float param_17 = _5305;\n                        float param_18 = _5373;\n                        float _5388 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5388;\n                        ivec2 param_19 = _5301 + ivec2(-1, 0);\n                        ivec2 param_20 = _5290;\n                        float param_21 = _5206;\n                        float param_22 = _5212;\n                        float param_23 = _5305;\n                        float param_24 = _5388;\n                        float _5403 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5403;\n                        ivec2 param_25 = _5301 + ivec2(1, 0);\n                        ivec2 param_26 = _5290;\n                        float param_27 = _5206;\n                        float param_28 = _5212;\n                        float param_29 = _5305;\n                        float param_30 = _5403;\n                        float _5418 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5418;\n                        ivec2 param_31 = _5301 + ivec2(-1, 1);\n                        ivec2 param_32 = _5290;\n                        float param_33 = _5206;\n                        float param_34 = _5212;\n                        float param_35 = _5305;\n                        float param_36 = _5418;\n                        float _5433 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5433;\n                        ivec2 param_37 = _5301 + ivec2(0, 1);\n                        ivec2 param_38 = _5290;\n                        float param_39 = _5206;\n                        float param_40 = _5212;\n                        float param_41 = _5305;\n                        float param_42 = _5433;\n                        float _5448 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5448;\n                        ivec2 param_43 = _5301 + ivec2(1);\n                        ivec2 param_44 = _5290;\n                        float param_45 = _5206;\n                        float param_46 = _5212;\n                        float param_47 = _5305;\n                        float param_48 = _5448;\n                        float _5463 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5463;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5466 = !traced;\n    bool _5473;\n    if (!_5466)\n    {\n        _5473 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5473 = _5466;\n    }\n    if (_5473)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5486 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5486;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7618 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7625;\n    if (!_7618)\n    {\n        _7625 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7625 = _7618;\n    }\n    if (_7625)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7638 = fa_light_texel(param);\n    float _7639 = _7638.y;\n    float len = _7639;\n    if (_7639 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7649 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7657;\n    if (_7649)\n    {\n        _7657 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7657 = _7649;\n    }\n    vec4 _7658;\n    if (_7657)\n    {\n        _7658 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7658 = fa_mesh_fs_params[0];\n    }\n    float _7669 = length(world - _7658.xyz);\n    float _7678 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7669);\n    if (_7678 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7684 = len;\n    float _7687 = min(_7684, 0.89999997615814208984375 * dist);\n    len = _7687;\n    float _7692 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7669);\n    float _7697 = _7692 + (0.5 * _7687);\n    vec3 _7703 = world + (gn * _7692);\n    float _7705 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7766;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7720 = (float(k) + _7705) * 0.083333335816860198974609375;\n        vec3 _7728 = _7703 + (l * (_7720 * len));\n        vec4 _7734 = vec4(_7728, 1.0);\n        float _7739 = dot(fa_mesh_fs_params[28], _7734);\n        if (_7739 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7757 = vec2(dot(fa_mesh_fs_params[26], _7734), dot(fa_mesh_fs_params[27], _7734)) / vec2(_7739);\n        float _7761 = _7757.x * 0.5;\n        float _7762 = _7761 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7766 = (_7757.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7766 = 0.5 - (_7757.y * 0.5);\n        }\n        bool _7782 = _7762 < 0.0;\n        bool _7789;\n        if (!_7782)\n        {\n            _7789 = _7762 >= 1.0;\n        }\n        else\n        {\n            _7789 = _7782;\n        }\n        bool _7796;\n        if (!_7789)\n        {\n            _7796 = _7766 < 0.0;\n        }\n        else\n        {\n            _7796 = _7789;\n        }\n        bool _7803;\n        if (!_7796)\n        {\n            _7803 = _7766 >= 1.0;\n        }\n        else\n        {\n            _7803 = _7796;\n        }\n        if (_7803)\n        {\n            break;\n        }\n        vec4 _7827 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7762, _7766) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7827.w < 0.5)\n        {\n            continue;\n        }\n        float _7845 = (dot(fa_mesh_fs_params[29].xyz, _7728) + fa_mesh_fs_params[29].w) - _7827.x;\n        if ((_7845 > _7692) && (_7845 < _7697))\n        {\n            occ = max(occ, (1.0 - (_7720 * _7720)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7762, 0.5 - _7761), min(_7766, 1.0 - _7766))));\n        }\n    }\n    return 1.0 - (occ * _7678);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _8503 = fa_baked_keep(param);\n    if (_8503 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8529 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12972 = _8529.color;\n    float _12973 = _8529.attenuation;\n    float _12974 = _8529.shadow;\n    bool _8532 = _8529.type == 0;\n    if (_8532 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8529.direction;\n        float _8543 = fa_shadow_factor(param_5, param_6);\n        _12974 = _8543;\n        _12972 *= _8543;\n    }\n    else\n    {\n        bool _8554 = _8529.type != 0;\n        bool _8560;\n        if (_8554)\n        {\n            _8560 = _12973 > 0.0;\n        }\n        else\n        {\n            _8560 = _8554;\n        }\n        if (_8560)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8529.direction;\n            float _8579 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12974 = _8579;\n            _12972 *= _8579;\n        }\n    }\n    bool _8589 = fa_mesh_fs_params[24].x > 0.5;\n    bool _8595;\n    if (_8589)\n    {\n        _8595 = _12973 > 0.0;\n    }\n    else\n    {\n        _8595 = _8589;\n    }\n    if (_8595)\n    {\n        float _8602;\n        if (_8532)\n        {\n            _8602 = 1000000000.0;\n        }\n        else\n        {\n            _8602 = _8529._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8529.direction;\n        float param_18 = _8602;\n        float _8620 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12974 *= _8620;\n        _12972 *= _8620;\n    }\n    float _8633 = _12973;\n    float _8634 = _8633 * _8503;\n    _12973 = _8634;\n    vec3 _8638 = _12972;\n    vec3 _8639 = _8638 * _8503;\n    _12972 = _8639;\n    return LightSample(_8529.direction, _8639, _8634, _12974, _8529._distance, _8529.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8710 = v - (n * dot(v, n));\n    vec3 t = _8710;\n    float _8714 = dot(_8710, _8710);\n    float l2 = _8714;\n    if (_8714 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8724;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8724 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8724 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8724;\n        l2 = dot(_8724, _8724);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9111;\n    if ((j == 0) || (j == 7))\n    {\n        _9111 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9121;\n        if ((j == 3) || (j == 4))\n        {\n            _9121 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9121 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9111 = _9121;\n    }\n    float _9142;\n    if ((j == 1) || (j == 2))\n    {\n        _9142 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9151;\n        if ((j == 5) || (j == 6))\n        {\n            _9151 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9151 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9142 = _9151;\n    }\n    return (pc + (ex * _9111)) + (ey * _9142);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8759 = dot(a, a);\n    float _8763 = dot(b, b);\n    if ((_8759 < 1.0000000195414813782625560981111e-24) || (_8763 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8777 = a * inversesqrt(_8759);\n    vec3 _8782 = b * inversesqrt(_8763);\n    float _8786 = dot(_8777, _8782);\n    float _8789 = abs(_8786);\n    float g = (((((((((((0.0416471660137176513671875 * _8789) - 0.1924748718738555908203125) * _8789) + 0.4179156124591827392578125) * _8789) - 0.616057217121124267578125) * _8789) + 0.777722418308258056640625) * _8789) - 0.999542415142059326171875) * _8789) + 1.570791721343994140625;\n    if (_8786 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8786 * _8786), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8777, _8782) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8846 = a.z > 0.0;\n    bool _8850 = b.z > 0.0;\n    if (_8846 && _8850)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8846 != _8850)\n        {\n            vec3 _8885 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8885.z = 0.0;\n            if (_8846)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8885;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8885;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8885;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8885;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8934 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8960 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8986 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9012 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8934;\n    vec3 param_1 = _8960;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8960;\n    vec3 param_7 = _8986;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8986;\n    vec3 param_13 = _9012;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9012;\n    vec3 param_19 = _8934;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9180 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9198;\n    for (int k = 0; k < (2 * _9180); k++)\n    {\n        bool _9195 = k >= _9180;\n        if (_9195)\n        {\n            _9198 = k - _9180;\n        }\n        else\n        {\n            _9198 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9180 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9244 = 2 * _9198;\n            int param_4 = _9244 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9244 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9244 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9281 = bvec4(_9195);\n        vec4 param_16 = vec4(_9281.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9281.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9281.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9281.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9292 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9195)\n        {\n            vec2 _13296 = sum;\n            _13296.y = _13296.y + _9292;\n            sum = _13296;\n        }\n        else\n        {\n            vec2 _13299 = sum;\n            _13299.x = _13299.x + _9292;\n            sum = _13299;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9316 = fa_light_base(param);\n    int param_1 = _9316;\n    int param_2 = _9316 + 1;\n    int param_3 = _9316 + 2;\n    int param_4 = _9316 + 4;\n    vec4 _9338 = fa_light_texel(param_4);\n    int param_5 = _9316 + 5;\n    vec4 _9343 = fa_light_texel(param_5);\n    int param_6 = _9316 + 6;\n    vec4 _9348 = fa_light_texel(param_6);\n    float _9349 = _9348.w;\n    vec3 _9354 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9356 = _9349 < 1.5;\n    bool _9363;\n    if (_9356)\n    {\n        _9363 = dot(normalize(fa_light_texel(param_3).xyz), _9354) >= 0.0;\n    }\n    else\n    {\n        _9363 = _9356;\n    }\n    if (_9363)\n    {\n        return vec3(0.0);\n    }\n    bool _9372 = (_9349 > 0.5) && _9356;\n    float _9376 = _9372 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9379 = _9338.xyz;\n    float _9381 = _9338.w;\n    vec3 _9387 = _9343.xyz;\n    float _9389 = _9343.w;\n    vec3 up = _9387 * (_9389 * _9376);\n    float _9395;\n    if (_9372)\n    {\n        _9395 = (3.1415927410125732421875 * _9381) * _9381;\n    }\n    else\n    {\n        _9395 = (4.0 * _9381) * _9389;\n    }\n    if (_9349 > 1.5)\n    {\n        vec3 _9421 = cross(_9379, -_9354);\n        vec3 perp = _9421;\n        float _9425 = dot(_9421, _9421);\n        vec3 _9428;\n        if (_9425 > 1.0000000133514319600180897396058e-10)\n        {\n            _9428 = perp * inversesqrt(_9425);\n        }\n        else\n        {\n            _9428 = _9387;\n        }\n        perp = _9428;\n        up = _9428 * _9389;\n    }\n    float _9449 = max(_9395, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9459 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9459;\n    vec3 param_10 = n;\n    vec3 param_11 = _9354;\n    vec3 param_12 = _9459;\n    vec3 param_13 = n;\n    vec3 param_14 = _9379 * (_9381 * _9376);\n    vec3 param_15 = _9459;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9490 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9490;\n    vec2 param_21 = _9490 + vec2(64.0, 0.0);\n    vec4 _9500 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9349;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9512 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9512.x) + (((f0 * _9500.x) + ((vec3(f90) - f0) * _9500.y)) * _9512.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9354, _9354)) + _9449) / _9449) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7229 = 1.0 / alpha;\n    return ((2.0 + _7229) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7229)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7264 = max(dot(L.nc, l), 0.0);\n    float _7270 = max(dot(L.nc, h), 0.0);\n    float _7279 = ((_7270 * _7270) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7279) * _7279)) * (0.5 / max(mix((2.0 * _7264) * L.coat_ndv, _7264 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7264)) * _7264;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9549;\n    if (L.sheen_on)\n    {\n        _9549 = L.sheen_scale;\n    }\n    else\n    {\n        _9549 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9549);\n    vec3 _9562 = normalize(l + v);\n    int param = li;\n    vec3 _9573 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9582 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9562), 0.0);\n        float param_3 = _9582;\n        float param_4 = ndv;\n        result += ((L.sheen * _9573) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9582)) * _9582) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9562;\n        float param_8 = max(dot(v, _9562), 0.0);\n        result += (_9573 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7132 = tdh / at;\n    float _7136 = bdh / ab;\n    float _7148 = ((_7132 * _7132) + (_7136 * _7136)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7148) * _7148);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7332 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7336 = max(_7332 * 0.25, 1.0);\n    float _7358 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7362 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7358) * pow(sqrt(max(1.0 - (_7358 * _7358), 0.0)), _7332)) * (_7332 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7362) * pow(sqrt(max(1.0 - (_7362 * _7362), 0.0)), _7336)) * (_7336 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7409 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7422 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7488 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7488) * _7488);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7422 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7409);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7422;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7422 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7409, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7409));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6396 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6399 = _6396.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6399 * _6399, exp2((-9.27999973297119140625) * ndv)) * _6399) + _6396.y)) + _6396.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5831 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5838 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5845 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5851 = dot(bx.xyz, d);\n    float _5855 = dot(by.xyz, d);\n    float _5859 = dot(bz.xyz, d);\n    float _5865;\n    if (_5851 > 9.9999999747524270787835121154785e-07)\n    {\n        _5865 = (1.0 - _5831) / _5851;\n    }\n    else\n    {\n        float _5879;\n        if (_5851 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5879 = ((-1.0) - _5831) / _5851;\n        }\n        else\n        {\n            _5879 = 1000000015047466219876688855040.0;\n        }\n        _5865 = _5879;\n    }\n    float tx = _5865;\n    float _5896;\n    if (_5855 > 9.9999999747524270787835121154785e-07)\n    {\n        _5896 = (1.0 - _5838) / _5855;\n    }\n    else\n    {\n        float _5909;\n        if (_5855 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5909 = ((-1.0) - _5838) / _5855;\n        }\n        else\n        {\n            _5909 = 1000000015047466219876688855040.0;\n        }\n        _5896 = _5909;\n    }\n    float ty = _5896;\n    float _5925;\n    if (_5859 > 9.9999999747524270787835121154785e-07)\n    {\n        _5925 = (1.0 - _5845) / _5859;\n    }\n    else\n    {\n        float _5938;\n        if (_5859 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5938 = ((-1.0) - _5845) / _5859;\n        }\n        else\n        {\n            _5938 = 1000000015047466219876688855040.0;\n        }\n        _5925 = _5938;\n    }\n    float _5950 = tx;\n    float _5953 = (_5950 > 0.0) ? _5950 : 1000000015047466219876688855040.0;\n    tx = _5953;\n    float _5954 = ty;\n    float _5957 = (_5954 > 0.0) ? _5954 : 1000000015047466219876688855040.0;\n    ty = _5957;\n    float _5967 = min(_5953, min(_5957, (_5925 > 0.0) ? _5925 : 1000000015047466219876688855040.0));\n    if (_5967 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5983 = (fa_world_pos + (d * _5967)) - posw.xyz;\n    vec3 _5988;\n    if (dot(_5983, _5983) > 1.0000000133514319600180897396058e-10)\n    {\n        _5988 = normalize(_5983);\n    }\n    else\n    {\n        _5988 = d;\n    }\n    return _5988;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5664;\n    if (lv == 0)\n    {\n        _5664 = 0.0;\n    }\n    else\n    {\n        _5664 = res + 2.0;\n    }\n    float _5674;\n    if (lv == 0)\n    {\n        _5674 = 0.0;\n    }\n    else\n    {\n        _5674 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5664, _5674)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5720;\n    if (res > 64.5)\n    {\n        _5720 = 5.0;\n    }\n    else\n    {\n        _5720 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5735 = clamp(rough, 0.0, 1.0) * (_5720 - 1.0);\n    int _5742 = int(min(floor(_5735), _5720 - 2.0));\n    float _5747 = _5735 - float(_5742);\n    vec3 param = d;\n    vec2 _5751 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5742;\n    vec2 param_4 = _5751;\n    vec3 _5761 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5747 < 0.00200000009499490261077880859375)\n    {\n        return _5761;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5742 + 1;\n    vec2 param_8 = _5751;\n    return mix(_5761, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5747));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6014 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6018 = _6014 > 0.0005000000237487256526947021484375;\n    bool _6024;\n    if (_6018)\n    {\n        _6024 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6024 = _6018;\n    }\n    if (_6024)\n    {\n        float _6030 = rough * rough;\n        float _6059 = 0.60000002384185791015625 * _6030;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6030)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6059, 0.0500000007450580596923828125 + _6059, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6030 * 0.60000002384185791015625)) * _6014;\n    }\n    vec4 _6123;\n    vec4 _6144;\n    vec4 _6158;\n    vec4 _6172;\n    vec4 _6186;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6014;\n        bool _6113;\n        if (_6018)\n        {\n            _6113 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6113 = _6018;\n        }\n        bool run = _6113;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6123 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6123 = fa_mesh_fs_params[47];\n            }\n            origin = _6123.xy;\n            res = _6123.z;\n            wgt = _6123.w;\n            run = _6123.w > 0.0;\n            if (t == 1)\n            {\n                _6144 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6144 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6158 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6158 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6172 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6172 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6186 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6186 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6144;\n                vec4 param_2 = _6158;\n                vec4 param_3 = _6172;\n                vec4 param_4 = _6186;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6952 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6952, _6952) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6952), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6980;\n            if (L.aniso >= 0.0)\n            {\n                _6980 = L.b;\n            }\n            else\n            {\n                _6980 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6980, v), _6980), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7011 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7011.x) + (vec3(L.f90) * _7011.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7081 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7081.x) + _7081.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7948 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7952 = fa_xm_origin(param_1);\n    vec2 _7958 = (uv * _7948) - vec2(0.5);\n    vec2 _7961 = fract(_7958);\n    vec2 _7964 = floor(_7958);\n    vec2 param_2 = _7948;\n    vec2 param_3 = _7952;\n    vec2 param_4 = _7964;\n    vec2 param_5 = _7948;\n    vec2 param_6 = _7952;\n    vec2 param_7 = _7964 + vec2(1.0, 0.0);\n    vec2 param_8 = _7948;\n    vec2 param_9 = _7952;\n    vec2 param_10 = _7964 + vec2(0.0, 1.0);\n    vec2 param_11 = _7948;\n    vec2 param_12 = _7952;\n    vec2 param_13 = _7964 + vec2(1.0);\n    vec3 _8006 = vec3(_7961.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8006), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8006), vec3(_7961.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8025 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8029 = clamp(lod, 0.0, _8025);\n    int _8033 = int(floor(_8029));\n    int param = _8033;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8043 = float(_8033);\n    float _8044 = _8029 - _8043;\n    bool _8046 = _8044 > 0.001000000047497451305389404296875;\n    bool _8053;\n    if (_8046)\n    {\n        _8053 = _8043 < _8025;\n    }\n    else\n    {\n        _8053 = _8046;\n    }\n    if (_8053)\n    {\n        int param_2 = _8033 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8044));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8079 = fa_env_brdf(param, param_1);\n    vec3 _8103 = ((vec3(1.0) - clamp((f0 * _8079.x) + (vec3(f90) * _8079.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8103;\n    float _8109 = max(s.thickness, 0.0);\n    bool _8114 = _8109 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8114)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8109);\n    }\n    bool _8139 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8145;\n    if (_8139)\n    {\n        _8145 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8145 = _8139;\n    }\n    bool _8152;\n    if (!_8145)\n    {\n        _8152 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8152 = _8145;\n    }\n    if (_8152)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8167 = vec4(fa_world_pos, 1.0);\n    float _8172 = dot(fa_mesh_fs_params[28], _8167);\n    vec2 uv0 = vec2(0.5);\n    if (_8172 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8190 = vec2(dot(fa_mesh_fs_params[26], _8167), dot(fa_mesh_fs_params[27], _8167)) / vec2(_8172);\n        float _8198;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8198 = (_8190.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8198 = 0.5 - (_8190.y * 0.5);\n        }\n        uv0 = vec2((_8190.x * 0.5) + 0.5, _8198);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8219 = fa_xm_size(param_2);\n        vec2 _8227 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8219);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8227), 0).w > 0.5)\n        {\n            int _8247 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8270 = abs(dx) > _8247;\n                    bool _8278;\n                    if (!_8270)\n                    {\n                        _8278 = abs(dy) > _8247;\n                    }\n                    else\n                    {\n                        _8278 = _8270;\n                    }\n                    if (_8278)\n                    {\n                        continue;\n                    }\n                    vec4 _8299 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8227 + vec2(float(dx), float(dy)), vec2(0.0), _8219 - vec2(1.0))), 0);\n                    if (_8299.w > 0.5)\n                    {\n                        acc += _8299.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8103 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8114)\n    {\n        vec4 _8347 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8109), 1.0);\n        float _8352 = dot(fa_mesh_fs_params[28], _8347);\n        uv = vec2(0.5);\n        if (_8352 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8369 = vec2(dot(fa_mesh_fs_params[26], _8347), dot(fa_mesh_fs_params[27], _8347)) / vec2(_8352);\n            float _8377;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8377 = (_8369.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8377 = 0.5 - (_8369.y * 0.5);\n            }\n            uv = vec2((_8369.x * 0.5) + 0.5, _8377);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4814 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4817;\n            if (_4814 == 0)\n            {\n                _4817 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4825;\n                if (_4814 == 1)\n                {\n                    _4825 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4833;\n                    if (_4814 == 2)\n                    {\n                        _4833 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4841;\n                        if (_4814 == 3)\n                        {\n                            _4841 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4851 = bvec3(_4814 == 4);\n                            _4841 = vec3(_4851.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4851.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4851.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4833 = _4841;\n                    }\n                    _4825 = _4833;\n                }\n                _4817 = _4825;\n            }\n            paint = mix(_4817, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4873 = int(fa_shadows[25].x + 0.5);\n    float _4883 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4886 = _4873 > 0;\n    bool _4895;\n    if (_4886)\n    {\n        int param = _4873 - 1;\n        _4895 = _4883 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4895 = _4886;\n    }\n    if (_4895)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4899 = _4873 > 1;\n        bool _4906;\n        if (_4899)\n        {\n            _4906 = _4883 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4906 = _4899;\n        }\n        if (_4906)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4910 = _4873 > 2;\n        bool _4917;\n        if (_4910)\n        {\n            _4917 = _4883 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4917 = _4910;\n        }\n        if (_4917)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4921 = _4873 > 3;\n        bool _4928;\n        if (_4921)\n        {\n            _4928 = _4883 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4928 = _4921;\n        }\n        if (_4928)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9719 = ivec2(frag) & ivec2(3);\n    int _9722 = _9719.x;\n    int _9725 = _9719.y;\n    int _9726 = _9725 & 1;\n    int _9739 = _9725 >> 1;\n    return (float((4 * ((2 * ((_9722 & 1) ^ _9726)) + _9726)) + ((2 * ((_9722 >> 1) ^ _9739)) + _9739)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9762 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9762)\n    {\n        vec3 param = c;\n        vec3 _9767 = fa_linear_to_srgb(param);\n        c = _9767;\n    }\n    float _9772 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9777;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9787;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9787 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9787 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9787, 0.0);\n        _9777 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9777 = 0.5;\n    }\n    c = floor((c * _9772) + vec3(_9777)) / vec3(_9772);\n    if (_9762)\n    {\n        vec3 param_2 = c;\n        vec3 _9817 = fa_srgb_to_linear(param_2);\n        c = _9817;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12493 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12493 = -_12493;\n    }\n    vec2 param = fa_uv;\n    vec2 _11632 = fa_retro_uv(param);\n    bool _11639 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11647;\n    if (_11639)\n    {\n        _11647 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11647 = _11639;\n    }\n    vec4 _11648;\n    if (_11647)\n    {\n        _11648 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11648 = fa_mesh_fs_params[0];\n    }\n    vec3 _11660 = normalize(_11648.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12493, fa_world_tangent, _11632, fa_vertex_color, _11660, gl_FrontFacing);\n    Surface _11668 = fa_standard_surface(param_2);\n    vec3 _12524 = _11668.albedo;\n    float _12525 = _11668.alpha;\n    vec3 _12526 = _11668.normal;\n    float _12527 = _11668.metallic;\n    float _12528 = _11668.roughness;\n    float _12529 = _11668.occlusion;\n    vec3 _12530 = _11668.emission;\n    float _12531 = _11668.clearcoat;\n    float _12532 = _11668.clearcoat_roughness;\n    vec3 _12533 = _11668.sheen_color;\n    float _12534 = _11668.sheen_roughness;\n    float _12535 = _11668.anisotropy;\n    float _12536 = _11668.anisotropy_rotation;\n    float _12537 = _11668.specular;\n    float _12538 = _11668.ior;\n    vec3 _12539 = _11668.specular_color;\n    float _12540 = _11668.transmission;\n    float _12541 = _11668.thickness;\n    vec3 _12542 = _11668.attenuation_color;\n    float _12543 = _11668.attenuation_distance;\n    float _12544 = _11668.hair;\n    float _12545 = _11668.hair_shift;\n    float _12546 = _11668.hair_secondary_shift;\n    vec3 _12547 = _11668.hair_secondary_color;\n    float _12548 = _11668.hair_wrap;\n    vec2 _12549 = _11668.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12493, fa_world_tangent, _11632, fa_vertex_color, _11660, gl_FrontFacing);\n    Surface param_4 = _11668;\n    surface(param_3, param_4);\n    _12524 = param_4.albedo;\n    _12525 = param_4.alpha;\n    _12526 = param_4.normal;\n    _12527 = param_4.metallic;\n    _12528 = param_4.roughness;\n    _12529 = param_4.occlusion;\n    _12530 = param_4.emission;\n    _12531 = param_4.clearcoat;\n    _12532 = param_4.clearcoat_roughness;\n    _12533 = param_4.sheen_color;\n    _12534 = param_4.sheen_roughness;\n    _12535 = param_4.anisotropy;\n    _12536 = param_4.anisotropy_rotation;\n    _12537 = param_4.specular;\n    _12538 = param_4.ior;\n    _12539 = param_4.specular_color;\n    _12540 = param_4.transmission;\n    _12541 = param_4.thickness;\n    _12542 = param_4.attenuation_color;\n    _12543 = param_4.attenuation_distance;\n    _12544 = param_4.hair;\n    _12545 = param_4.hair_shift;\n    _12546 = param_4.hair_secondary_shift;\n    _12547 = param_4.hair_secondary_color;\n    _12548 = param_4.hair_wrap;\n    _12549 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12493;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12524 = param_7;\n    _12526 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545, _12546, _12547, _12548, _12549);\n        vec3 param_10 = _12493;\n        fa_apply_weather(param_9, param_10);\n        _12524 = param_9.albedo;\n        _12525 = param_9.alpha;\n        _12526 = param_9.normal;\n        _12527 = param_9.metallic;\n        _12528 = param_9.roughness;\n        _12529 = param_9.occlusion;\n        _12530 = param_9.emission;\n        _12531 = param_9.clearcoat;\n        _12532 = param_9.clearcoat_roughness;\n        _12533 = param_9.sheen_color;\n        _12534 = param_9.sheen_roughness;\n        _12535 = param_9.anisotropy;\n        _12536 = param_9.anisotropy_rotation;\n        _12537 = param_9.specular;\n        _12538 = param_9.ior;\n        _12539 = param_9.specular_color;\n        _12540 = param_9.transmission;\n        _12541 = param_9.thickness;\n        _12542 = param_9.attenuation_color;\n        _12543 = param_9.attenuation_distance;\n        _12544 = param_9.hair;\n        _12545 = param_9.hair_shift;\n        _12546 = param_9.hair_secondary_shift;\n        _12547 = param_9.hair_secondary_color;\n        _12548 = param_9.hair_wrap;\n        _12549 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12524;\n    }\n    else\n    {\n        vec3 _11720 = normalize(_12526);\n        float _11727 = clamp(_12527, 0.0, 1.0);\n        float _11731 = clamp(_12528, 0.0500000007450580596923828125, 1.0);\n        float _11735 = _11731 * _11731;\n        float _11739 = _11735 * _11735;\n        float _11744 = max(dot(_11720, _11660), 9.9999997473787516355514526367188e-05);\n        float _11750 = 1.0 - _11727;\n        float _11751 = clamp(_12540, 0.0, 1.0) * _11750;\n        vec3 _11760 = (_12524 * _11750) * (1.0 - _11751);\n        vec3 _11767 = mix(vec3(0.039999999105930328369140625), _12524, vec3(_11727));\n        vec3 f0 = _11767;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _12493, fa_world_tangent, _11632, fa_vertex_color, _11660, gl_FrontFacing);\n        Surface param_12 = Surface(_12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545, _12546, _12547, _12548, _12549);\n        vec3 param_13 = _11720;\n        vec3 param_14 = _11660;\n        float param_15 = _11727;\n        float param_16 = _11731;\n        vec3 param_17 = _11767;\n        FaLayers _11783 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11720;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11760) * _12529;\n        if (_11783.on)\n        {\n            lit *= _11783.base_scale;\n        }\n        int _11805 = fa_cl_ndir + fa_cl_local;\n        float _11893;\n        for (int ln = 0; ln < _11805; ln++)\n        {\n            int param_19 = ln;\n            int _11818 = fa_cl_light(param_19);\n            int param_20 = _11818;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _12493;\n            bool _11831 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11838;\n            if (_11831)\n            {\n                int param_21 = _11818;\n                _11838 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11838 = _11831;\n            }\n            if (_11838)\n            {\n                int param_22 = _11818;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _12493;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11818;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11857 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11864 = dot(_11720, _11857.direction);\n            float _11865 = max(_11864, 0.0);\n            float _11871 = _11857.attenuation * _11857.shadow;\n            vec3 _11876 = normalize(_11857.direction + _11660);\n            float _11881 = max(dot(_11720, _11876), 0.0);\n            float _11886 = max(dot(_11660, _11876), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11783.on)\n                {\n                    _11893 = _11783.f90;\n                }\n                else\n                {\n                    _11893 = 1.0;\n                }\n                int param_28 = _11818;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _11720;\n                vec3 param_31 = _11660;\n                vec3 param_32 = _11760;\n                vec3 param_33 = f0;\n                float param_34 = _11893;\n                float param_35 = _11731;\n                float param_36 = _11744;\n                float param_37 = _11871;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11783.on)\n                {\n                    FaLayers param_38 = _11783;\n                    vec3 param_39 = area;\n                    int param_40 = _11818;\n                    vec3 param_41 = _11720;\n                    vec3 param_42 = _11660;\n                    vec3 param_43 = _11857.direction;\n                    float param_44 = _11744;\n                    float param_45 = _11871;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11783.on)\n                {\n                    FaLayers param_46 = _11783;\n                    vec3 param_47 = _11760;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _11720;\n                    vec3 param_50 = _11660;\n                    vec3 param_51 = _11857.direction;\n                    vec3 param_52 = _11876;\n                    float param_53 = _11865;\n                    float param_54 = _11744;\n                    float param_55 = _11881;\n                    float param_56 = _11886;\n                    float param_57 = _11735;\n                    float param_58 = _11739;\n                    int param_59 = _11818;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11871));\n                }\n                else\n                {\n                    float _11995 = ((_11881 * _11881) * (_11739 - 1.0)) + 1.0;\n                    int param_60 = _11818;\n                    lit += (((_11760 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11886, 5.0))) * (((_11739 / ((3.1415927410125732421875 * _11995) * _11995)) * (0.5 / max(mix((2.0 * _11865) * _11744, _11865 + _11744, _11735), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11865))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11865 * _11871));\n                }\n            }\n            if (_11831 && (!fa_light_is_area))\n            {\n                float _12063 = clamp(-_11864, 0.0, 1.0);\n                if (_12063 > 0.0)\n                {\n                    int param_61 = _11818;\n                    lit += (((_11760 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11871 * _12063) * pow(clamp(dot(_11660, -_11857.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _11783;\n        vec3 param_63 = _11720;\n        vec3 param_64 = _11660;\n        vec3 param_65 = f0;\n        float param_66 = _11731;\n        float param_67 = _12529;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11751 > 0.0)\n        {\n            float _12124;\n            if (_11783.on)\n            {\n                _12124 = _11783.f90;\n            }\n            else\n            {\n                _12124 = 1.0;\n            }\n            float _12132;\n            if (_11783.on)\n            {\n                _12132 = _11783.base_scale;\n            }\n            else\n            {\n                _12132 = 1.0;\n            }\n            Surface param_68 = Surface(_12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545, _12546, _12547, _12548, _12549);\n            vec3 param_69 = _11720;\n            vec3 param_70 = _11660;\n            float param_71 = _11731;\n            vec3 param_72 = f0;\n            float param_73 = _12124;\n            float param_74 = _12132;\n            float param_75 = _11751;\n            float param_76 = fa_tr_blend;\n            vec3 _12156 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _12156;\n        }\n        result = lit;\n    }\n    vec3 _12163 = result;\n    vec3 _12164 = _12163 + _12530;\n    result = _12164;\n    vec3 param_77 = _12164;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _12173 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12180;\n    if (!_12173)\n    {\n        _12180 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12180 = _12173;\n    }\n    if (_12180)\n    {\n        bool _12196;\n        if (_11639)\n        {\n            _12196 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12196 = _11639;\n        }\n        vec4 _12197;\n        if (_12196)\n        {\n            _12197 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12197 = fa_mesh_fs_params[0];\n        }\n        vec3 _12207 = fa_world_pos - _12197.xyz;\n        float _12213 = dot(_12207, fa_mesh_fs_params[9].xyz);\n        bool _12217 = fa_mesh_fs_params[9].w > 0.5;\n        float _12218;\n        if (_12217)\n        {\n            _12218 = _12213;\n        }\n        else\n        {\n            _12218 = length(_12207);\n        }\n        float _12230 = _12218 - fa_mesh_fs_params[8].x;\n        if (_12230 > 0.0)\n        {\n            float _12239 = fa_mesh_fs_params[7].w * _12230;\n            float tau = _12239 * _12239;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12255;\n                if (_12217)\n                {\n                    _12255 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12213);\n                }\n                else\n                {\n                    bool _12275;\n                    if (_11639)\n                    {\n                        _12275 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12275 = _11639;\n                    }\n                    vec4 _12276;\n                    if (_12275)\n                    {\n                        _12276 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12276 = fa_mesh_fs_params[0];\n                    }\n                    _12255 = _12276.y;\n                }\n                float _12295 = mix(_12255, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12218, 0.0, 1.0));\n                float _12299 = fa_world_pos.y - _12295;\n                float _12304 = _12295 - fa_mesh_fs_params[8].z;\n                float _12309 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12312 = _12304 <= 0.0;\n                bool _12313 = !_12312;\n                bool _12319;\n                if (_12313)\n                {\n                    _12319 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12319 = _12312;\n                }\n                float _12320;\n                if (_12319)\n                {\n                    _12320 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12320 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12304, 80.0));\n                }\n                bool _12347;\n                if (_12313)\n                {\n                    _12347 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12347 = _12312;\n                }\n                float _12348;\n                if (_12347)\n                {\n                    _12348 = fa_mesh_fs_params[8].y * _12304;\n                }\n                else\n                {\n                    _12348 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12304, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12373 = _12309 <= 0.0;\n                bool _12380;\n                if (!_12373)\n                {\n                    _12380 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12380 = _12373;\n                }\n                float _12381;\n                if (_12380)\n                {\n                    _12381 = fa_mesh_fs_params[8].y * _12309;\n                }\n                else\n                {\n                    _12381 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12309, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12408;\n                if (abs(_12299) < 0.001000000047497451305389404296875)\n                {\n                    _12408 = _12320;\n                }\n                else\n                {\n                    _12408 = (_12381 - _12348) / _12299;\n                }\n                tau += (_12230 * max(_12408, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12218 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12461 = 1.0 - fa_tr_blend;\n        result /= vec3(_12461);\n        _12525 *= _12461;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _12478 = fa_retro_depth(param_79);\n        result = _12478;\n    }\n    fa_frag_color = vec4(result, _12525);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_182",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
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
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _361 = int(fa_skin[0].y);\n    return (_361 == (-2)) ? fa_anim_header : _361;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _371 = fa_morph_header();\n    if (_371 < 0)\n    {\n        return;\n    }\n    int param = _371;\n    vec4 _380 = fa_pal_texel(param);\n    int _386 = min(int(_380.x), 64);\n    int _390 = int(_380.y);\n    int _395 = max(int(_380.z), 1);\n    int _399 = int(_380.w);\n    int _402 = _399 & 1;\n    int _403 = 1 + _402;\n    int _407 = _403 + ((_399 >> 1) & 1);\n    if (gl_VertexID >= _390)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _447;\n    for (int i = 0; i < _386; i++)\n    {\n        int param_1 = (_371 + 1) + (i >> 1);\n        vec4 _442 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _447 = _442.xy;\n        }\n        else\n        {\n            _447 = _442.zw;\n        }\n        int _465 = ((int(_447.x) * _390) + gl_VertexID) * _407;\n        int param_2 = _465;\n        int param_3 = _395;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _447.y);\n        if (shading)\n        {\n            if (_402 != 0)\n            {\n                int param_4 = _465 + 1;\n                int param_5 = _395;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _447.y);\n            }\n            if ((_399 & 2) != 0)\n            {\n                int param_6 = _465 + _403;\n                int param_7 = _395;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _447.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _524 = tangent;\n    vec3 _526 = _524.xyz + dt;\n    tangent.x = _526.x;\n    tangent.y = _526.y;\n    tangent.z = _526.z;\n    bool _540;\n    if (shading)\n    {\n        _540 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _540 = shading;\n    }\n    if (_540)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_399 & 2) != 0)\n        {\n            vec4 _556 = tangent;\n            vec4 _558 = tangent;\n            vec4 _563 = tangent;\n            vec3 _565 = _563.xyz * inversesqrt(max(dot(_556.xyz, _558.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _565.x;\n            tangent.y = _565.y;\n            tangent.z = _565.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _597 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _757 = _597.uv;\n    VertexData param_6 = _597;\n    vertex(param_6);\n    _757 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _628 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _628;\n    vec4 param_7 = _628;\n    vec4 _631 = fa_retro_snap(param_7);\n    clip = _631;\n    vec2 param_8 = _757;\n    vec4 param_9 = _631;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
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
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _335 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _335) & 65535u);\n    return float((weights[i >> 1] >> _335) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _382 = int(fa_skin[1].x);\n    if (_382 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _399 = uintBitsToFloat(weights[i]);\n            int _412 = base + ((int(joints[i]) + ((_399 < 0.0) ? 256 : 0)) * 3);\n            float _415 = abs(_399);\n            int param = _412;\n            r0 += (fa_pal_texel(param) * _415);\n            int param_1 = _412 + 1;\n            r1 += (fa_pal_texel(param_1) * _415);\n            int param_2 = _412 + 2;\n            r2 += (fa_pal_texel(param_2) * _415);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _382)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _466 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_466 == 0.0)\n            {\n                break;\n            }\n            int _477 = base + (param_6 * 3);\n            total += _466;\n            int param_7 = _477;\n            r0 += (fa_pal_texel(param_7) * _466);\n            int param_8 = _477 + 1;\n            r1 += (fa_pal_texel(param_8) * _466);\n            int param_9 = _477 + 2;\n            r2 += (fa_pal_texel(param_9) * _466);\n        }\n        if ((_382 < 8) && (total > 0.0))\n        {\n            vec4 _515 = vec4(total);\n            r0 /= _515;\n            r1 /= _515;\n            r2 /= _515;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _589 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _744 = _589.uv;\n    VertexData param_6 = _589;\n    vertex(param_6);\n    _744 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _620 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _620;\n    vec4 param_7 = _620;\n    vec4 _623 = fa_retro_snap(param_7);\n    clip = _623;\n    vec2 param_8 = _744;\n    vec4 param_9 = _623;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _705 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _705;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_201",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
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
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _620 = int(fa_skin[0].y);\n    return (_620 == (-2)) ? fa_anim_header : _620;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _630 = fa_morph_header();\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    vec4 _639 = fa_pal_texel(param);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (gl_VertexID >= _649)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + gl_VertexID) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _783 = tangent;\n    vec3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n    bool _799;\n    if (shading)\n    {\n        _799 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _799 = shading;\n    }\n    if (_799)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_658 & 2) != 0)\n        {\n            vec4 _815 = tangent;\n            vec4 _817 = tangent;\n            vec4 _822 = tangent;\n            vec3 _824 = _822.xyz * inversesqrt(max(dot(_815.xyz, _817.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _824.x;\n            tangent.y = _824.y;\n            tangent.z = _824.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _361 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _361) & 65535u);\n    return float((weights[i >> 1] >> _361) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _408 = int(fa_skin[1].x);\n    if (_408 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _425 = uintBitsToFloat(weights[i]);\n            int _438 = base + ((int(joints[i]) + ((_425 < 0.0) ? 256 : 0)) * 3);\n            float _441 = abs(_425);\n            int param = _438;\n            r0 += (fa_pal_texel(param) * _441);\n            int param_1 = _438 + 1;\n            r1 += (fa_pal_texel(param_1) * _441);\n            int param_2 = _438 + 2;\n            r2 += (fa_pal_texel(param_2) * _441);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _408)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _492 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_492 == 0.0)\n            {\n                break;\n            }\n            int _503 = base + (param_6 * 3);\n            total += _492;\n            int param_7 = _503;\n            r0 += (fa_pal_texel(param_7) * _492);\n            int param_8 = _503 + 1;\n            r1 += (fa_pal_texel(param_8) * _492);\n            int param_9 = _503 + 2;\n            r2 += (fa_pal_texel(param_9) * _492);\n        }\n        if ((_408 < 8) && (total > 0.0))\n        {\n            vec4 _541 = vec4(total);\n            r0 /= _541;\n            r1 /= _541;\n            r2 /= _541;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _856 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1026 = _856.uv;\n    VertexData param_6 = _856;\n    vertex(param_6);\n    _1026 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _887 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _887;\n    vec4 param_7 = _887;\n    vec4 _890 = fa_retro_snap(param_7);\n    clip = _890;\n    vec2 param_8 = _1026;\n    vec4 param_9 = _890;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _992 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _992;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_227",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_395",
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
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _647 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _647 = param_6.uv;\n    mat4 _398 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _405 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _424 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _405;\n    vec4 clip = _424;\n    vec4 param_7 = _424;\n    vec4 _430 = fa_retro_snap(param_7);\n    clip = _430;\n    vec2 param_8 = _647;\n    vec4 param_9 = _430;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_398 * _405).z;\n    fa_pre_r0 = vec3(_398[0].x, _398[1].x, _398[2].x);\n    fa_pre_r1 = vec3(_398[0].y, _398[1].y, _398[2].y);\n    fa_pre_r2 = vec3(_398[0].z, _398[1].z, _398[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _405).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _227;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _205 = fa_linear_to_srgb(param);\n        c = _205;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _273 = fa_tex_fix(param_2, param_3);\n    vec4 _987 = base_t;\n    _987.x = _273.x;\n    _987.y = _273.y;\n    _987.z = _273.z;\n    base_t = _987;\n    vec4 _289 = (_987 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _930 = i.world_normal;\n    vec2 _953 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _327 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_327 * 2.0) - vec3(1.0);\n        bool _335 = fa_mesh_fs_params[57].w > 0.5;\n        bool _342;\n        if (_335)\n        {\n            _342 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _342 = _335;\n        }\n        if (_342)\n        {\n            _953 = m.xy;\n        }\n        else\n        {\n            vec3 _351 = m;\n            vec2 _353 = _351.xy * fa_mesh_fs_params[6].x;\n            vec3 _995 = _351;\n            _995.x = _353.x;\n            _995.y = _353.y;\n            m = _995;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _995;\n            _930 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _384 = fa_tex_fix(param_12, param_13);\n    vec4 _998 = mrt;\n    _998.x = _384.x;\n    _998.y = _384.y;\n    _998.z = _384.z;\n    mrt = _998;\n    vec4 _416 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _416.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _428 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _460 = fa_tex_fix(param_20, param_21);\n    float _935 = fa_mesh_fs_params[20].x;\n    float _936 = fa_mesh_fs_params[20].y;\n    float _939 = fa_mesh_fs_params[20].z;\n    float _938 = fa_mesh_fs_params[21].w;\n    float _941 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _935 *= _428.y;\n            _936 *= _428.z;\n            _938 *= _416.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _939 *= mrt.x;\n            _941 *= mrt.w;\n        }\n    }\n    return Surface(_289.xyz, _289.w, _930, clamp(fa_mesh_fs_params[5].x * _384.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _384.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_428.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _460), _935, _936, fa_mesh_fs_params[21].xyz, _938, _939, fa_mesh_fs_params[20].w, _941, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _953);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _801 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _801 = -_801;\n    }\n    vec2 param = fa_uv;\n    vec2 _630 = fa_retro_uv(param);\n    bool _638 = fa_mesh_fs_params[65].x > 0.0;\n    bool _646;\n    if (_638)\n    {\n        _646 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _646 = _638;\n    }\n    vec4 _647;\n    if (_646)\n    {\n        _647 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _647 = fa_mesh_fs_params[0];\n    }\n    vec3 _660 = normalize(_647.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _630, fa_vertex_color, _660, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _630, fa_vertex_color, _660, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _675 = normalize(param_3.normal);\n    vec3 _690 = normalize(vec3(dot(fa_pre_r0, _675), dot(fa_pre_r1, _675), dot(fa_pre_r2, _675)));\n    float _702 = _690.z;\n    vec2 e = _690.xy / vec2((abs(_690.x) + abs(_690.y)) + abs(_702));\n    if (_702 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _745 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _752;\n    if (_745)\n    {\n        _752 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _752 = _745;\n    }\n    if (_752)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_204",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _387 = int(fa_skin[0].y);\n    return (_387 == (-2)) ? fa_anim_header : _387;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _397 = fa_morph_header();\n    if (_397 < 0)\n    {\n        return;\n    }\n    int param = _397;\n    vec4 _406 = fa_pal_texel(param);\n    int _412 = min(int(_406.x), 64);\n    int _416 = int(_406.y);\n    int _421 = max(int(_406.z), 1);\n    int _425 = int(_406.w);\n    int _428 = _425 & 1;\n    int _429 = 1 + _428;\n    int _433 = _429 + ((_425 >> 1) & 1);\n    if (gl_VertexID >= _416)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _473;\n    for (int i = 0; i < _412; i++)\n    {\n        int param_1 = (_397 + 1) + (i >> 1);\n        vec4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _416) + gl_VertexID) * _433;\n        int param_2 = _491;\n        int param_3 = _421;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_428 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _421;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_425 & 2) != 0)\n            {\n                int param_6 = _491 + _429;\n                int param_7 = _421;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _550 = tangent;\n    vec3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_425 & 2) != 0)\n        {\n            vec4 _582 = tangent;\n            vec4 _584 = tangent;\n            vec4 _589 = tangent;\n            vec3 _591 = _589.xyz * inversesqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _618 = fa_pal_texel(param);\n    int _623 = min(int(_618.x), 64);\n    int _627 = int(_618.y);\n    int _632 = max(int(_618.z), 1);\n    int _636 = int(_618.w);\n    int _644 = (1 + (_636 & 1)) + ((_636 >> 1) & 1);\n    if (gl_VertexID >= _627)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _675;\n    for (int i = 0; i < _623; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _670 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _675 = _670.xy;\n        }\n        else\n        {\n            _675 = _670.zw;\n        }\n        int param_2 = ((int(_675.x) * _627) + gl_VertexID) * _644;\n        int param_3 = _632;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _675.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _711 = int(fa_skin[0].z);\n    int hp = _711;\n    if (_711 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _824;\n    if (has_prev)\n    {\n        _824 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _824 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _839 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1118 = _839.uv;\n    VertexData param_6 = _839;\n    vertex(param_6);\n    _1118 = param_6.uv;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_7 = _873;\n    vec4 _879 = fa_retro_snap(param_7);\n    clip = _879;\n    vec2 param_8 = _1118;\n    vec4 param_9 = _879;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_824)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_239",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_820",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _410 = int(fa_skin[1].x);\n    if (_410 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _427 = uintBitsToFloat(weights[i]);\n            int _440 = base + ((int(joints[i]) + ((_427 < 0.0) ? 256 : 0)) * 3);\n            float _443 = abs(_427);\n            int param = _440;\n            r0 += (fa_pal_texel(param) * _443);\n            int param_1 = _440 + 1;\n            r1 += (fa_pal_texel(param_1) * _443);\n            int param_2 = _440 + 2;\n            r2 += (fa_pal_texel(param_2) * _443);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _410)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _494 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_494 == 0.0)\n            {\n                break;\n            }\n            int _505 = base + (param_6 * 3);\n            total += _494;\n            int param_7 = _505;\n            r0 += (fa_pal_texel(param_7) * _494);\n            int param_8 = _505 + 1;\n            r1 += (fa_pal_texel(param_8) * _494);\n            int param_9 = _505 + 2;\n            r2 += (fa_pal_texel(param_9) * _494);\n        }\n        if ((_410 < 8) && (total > 0.0))\n        {\n            vec4 _543 = vec4(total);\n            r0 /= _543;\n            r1 /= _543;\n            r2 /= _543;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _267 = cross(model[1].xyz, model[2].xyz);\n    float _271 = (dot(model[0].xyz, _267) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_267 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _271, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _271), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _628 = int(fa_skin[1].x);\n    if (_628 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _645 = uintBitsToFloat(weights[i]);\n            int _657 = base + ((int(joints[i]) + ((_645 < 0.0) ? 256 : 0)) * 3);\n            float _660 = abs(_645);\n            int param = _657;\n            r0 += (fa_prev_pal_texel(param) * _660);\n            int param_1 = _657 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _660);\n            int param_2 = _657 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _660);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _628)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _711 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_711 == 0.0)\n            {\n                break;\n            }\n            int _722 = base + (param_6 * 3);\n            total += _711;\n            int param_7 = _722;\n            r0 += (fa_prev_pal_texel(param_7) * _711);\n            int param_8 = _722 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _711);\n            int param_9 = _722 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _711);\n        }\n        if ((_628 < 8) && (total > 0.0))\n        {\n            vec4 _760 = vec4(total);\n            r0 /= _760;\n            r1 /= _760;\n            r2 /= _760;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1078 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1078;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _882;\n    if (has_prev)\n    {\n        _882 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _882 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _897 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1180 = _897.uv;\n    VertexData param_6 = _897;\n    vertex(param_6);\n    _1180 = param_6.uv;\n    mat4 _905 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _912 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _931 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _912;\n    vec4 clip = _931;\n    vec4 param_7 = _931;\n    vec4 _937 = fa_retro_snap(param_7);\n    clip = _937;\n    vec2 param_8 = _1180;\n    vec4 param_9 = _937;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_905 * _912).z;\n    fa_pre_r0 = vec3(_905[0].x, _905[1].x, _905[2].x);\n    fa_pre_r1 = vec3(_905[0].y, _905[1].y, _905[2].y);\n    fa_pre_r2 = vec3(_905[0].z, _905[1].z, _905[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_882)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _912).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1138 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1138;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_231",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_398",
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
            "inst_name": "_878",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _870 = int(fa_skin[0].y);\n    return (_870 == (-2)) ? fa_anim_header : _870;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _880 = fa_morph_header();\n    if (_880 < 0)\n    {\n        return;\n    }\n    int param = _880;\n    vec4 _889 = fa_pal_texel(param);\n    int _895 = min(int(_889.x), 64);\n    int _899 = int(_889.y);\n    int _904 = max(int(_889.z), 1);\n    int _908 = int(_889.w);\n    int _911 = _908 & 1;\n    int _912 = 1 + _911;\n    int _916 = _912 + ((_908 >> 1) & 1);\n    if (gl_VertexID >= _899)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _956;\n    for (int i = 0; i < _895; i++)\n    {\n        int param_1 = (_880 + 1) + (i >> 1);\n        vec4 _951 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _956 = _951.xy;\n        }\n        else\n        {\n            _956 = _951.zw;\n        }\n        int _974 = ((int(_956.x) * _899) + gl_VertexID) * _916;\n        int param_2 = _974;\n        int param_3 = _904;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _956.y);\n        if (shading)\n        {\n            if (_911 != 0)\n            {\n                int param_4 = _974 + 1;\n                int param_5 = _904;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _956.y);\n            }\n            if ((_908 & 2) != 0)\n            {\n                int param_6 = _974 + _912;\n                int param_7 = _904;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _956.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1033 = tangent;\n    vec3 _1035 = _1033.xyz + dt;\n    tangent.x = _1035.x;\n    tangent.y = _1035.y;\n    tangent.z = _1035.z;\n    bool _1049;\n    if (shading)\n    {\n        _1049 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1049 = shading;\n    }\n    if (_1049)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_908 & 2) != 0)\n        {\n            vec4 _1065 = tangent;\n            vec4 _1067 = tangent;\n            vec4 _1072 = tangent;\n            vec3 _1074 = _1072.xyz * inversesqrt(max(dot(_1065.xyz, _1067.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1074.x;\n            tangent.y = _1074.y;\n            tangent.z = _1074.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _298 = cross(model[1].xyz, model[2].xyz);\n    float _302 = (dot(model[0].xyz, _298) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_298 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _302, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _302), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1101 = fa_pal_texel(param);\n    int _1106 = min(int(_1101.x), 64);\n    int _1110 = int(_1101.y);\n    int _1115 = max(int(_1101.z), 1);\n    int _1119 = int(_1101.w);\n    int _1127 = (1 + (_1119 & 1)) + ((_1119 >> 1) & 1);\n    if (gl_VertexID >= _1110)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1158;\n    for (int i = 0; i < _1106; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1153 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1158 = _1153.xy;\n        }\n        else\n        {\n            _1158 = _1153.zw;\n        }\n        int param_2 = ((int(_1158.x) * _1110) + gl_VertexID) * _1127;\n        int param_3 = _1115;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1158.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1194 = int(fa_skin[0].z);\n    int hp = _1194;\n    if (_1194 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1497 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1497) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1302;\n    if (has_prev)\n    {\n        _1302 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1302 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1317 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1617 = _1317.uv;\n    VertexData param_6 = _1317;\n    vertex(param_6);\n    _1617 = param_6.uv;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_7 = _1351;\n    vec4 _1357 = fa_retro_snap(param_7);\n    clip = _1357;\n    vec2 param_8 = _1617;\n    vec4 param_9 = _1357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1302)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1579 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1579;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_262",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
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
            "inst_name": "_1298",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _284 = int(fa_skin[0].y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _294 = fa_morph_header();\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    vec4 _303 = fa_pal_texel(param);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (gl_VertexID >= _313)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        vec4 _365 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + gl_VertexID) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _447 = tangent;\n    vec3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_322 & 2) != 0)\n        {\n            vec4 _479 = tangent;\n            vec4 _481 = tangent;\n            vec4 _486 = tangent;\n            vec3 _488 = _486.xyz * inversesqrt(max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_127",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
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
            "inst_name": "_281",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _305 = int(fa_skin[1].x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = uintBitsToFloat(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0))\n        {\n            vec4 _438 = vec4(total);\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _566 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _566;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_116",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_210",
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
            "inst_name": "_292",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _331 = int(fa_skin[1].x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = uintBitsToFloat(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0))\n        {\n            vec4 _464 = vec4(total);\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _543 = int(fa_skin[0].y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _553 = fa_morph_header();\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    vec4 _562 = fa_pal_texel(param);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (gl_VertexID >= _572)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        vec4 _624 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + gl_VertexID) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _706 = tangent;\n    vec3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_581 & 2) != 0)\n        {\n            vec4 _738 = tangent;\n            vec4 _740 = tangent;\n            vec4 _745 = tangent;\n            vec3 _747 = _745.xyz * inversesqrt(max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _833 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _833;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_142",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_236",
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
            "inst_name": "_318",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
