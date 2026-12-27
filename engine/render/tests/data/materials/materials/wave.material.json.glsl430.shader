{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
  "slang": "glsl430",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _436 = _294.uv;\n    VertexData param_6 = _294;\n    vertex(param_6);\n    _436 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _325 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _325;\n    vec4 param_7 = _325;\n    vec4 _328 = fa_retro_snap(param_7);\n    clip = _328;\n    vec2 param_8 = _436;\n    vec4 param_9 = _328;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6524[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9747;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9747 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9747 = uv;\n    }\n    return _9747;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1809 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1816;\n    if (!_1809)\n    {\n        _1816 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1816 = _1809;\n    }\n    bool _1824;\n    if (!_1816)\n    {\n        _1824 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1824 = _1816;\n    }\n    bool _1831;\n    if (!_1824)\n    {\n        _1831 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1831 = _1824;\n    }\n    bool _1838;\n    if (!_1831)\n    {\n        _1838 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1838 = _1831;\n    }\n    if (_1838)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1848 = vec4(world_pos, 1.0);\n    float _1854 = dot(fa_mesh_fs_params[16], _1848);\n    if (!(_1854 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1876 = vec2(dot(fa_mesh_fs_params[14], _1848), dot(fa_mesh_fs_params[15], _1848)) / vec2(_1854);\n    int _1880 = int(fa_mesh_fs_params[18].x);\n    int _1884 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1884) + clamp(int(floor(((_1876.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1884 - 1)) * _1880)) + clamp(int(floor(((_1876.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1880 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1960 = fa_cluster_texel(param);\n    return ivec2(int(_1960.x), int(_1960.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8466 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8469 = fwidth(_8466);\n    bool _8472 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8479;\n    if (!_8472)\n    {\n        _8479 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8479 = _8472;\n    }\n    if (_8479)\n    {\n        fa_rt_slope = min(1.5 * _8469, 0.100000001490116119384765625 * _8466);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8494 = fa_cluster_lookup(param);\n    fa_cl_slot = _8494.x;\n    fa_cl_local = _8494.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9731 = fa_linear_to_srgb(param);\n        c = _9731;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9739 = fa_srgb_to_linear(param_1);\n            c = _9739;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _656;\n    if (i.front_facing)\n    {\n        _656 = i.world_normal;\n    }\n    else\n    {\n        _656 = -i.world_normal;\n    }\n    vec3 _680 = normalize(i.world_tangent.xyz - (_656 * dot(_656, i.world_tangent.xyz)));\n    vec3 _707 = normalize(((_680 * m.x) + ((cross(_656, _680) * i.world_tangent.w) * m.y)) + (_656 * m.z));\n    vec3 _710;\n    if (i.front_facing)\n    {\n        _710 = _707;\n    }\n    else\n    {\n        _710 = -_707;\n    }\n    return _710;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9893 = fa_tex_fix(param_2, param_3);\n    vec4 _13399 = base_t;\n    _13399.x = _9893.x;\n    _13399.y = _9893.y;\n    _13399.z = _9893.z;\n    base_t = _13399;\n    vec4 _9907 = (_13399 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13072 = i.world_normal;\n    vec2 _13095 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9942 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9942 * 2.0) - vec3(1.0);\n        bool _9949 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9956;\n        if (_9949)\n        {\n            _9956 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9956 = _9949;\n        }\n        if (_9956)\n        {\n            _13095 = m.xy;\n        }\n        else\n        {\n            vec3 _9965 = m;\n            vec2 _9967 = _9965.xy * fa_mesh_fs_params[6].x;\n            vec3 _13407 = _9965;\n            _13407.x = _9967.x;\n            _13407.y = _9967.y;\n            m = _13407;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13407;\n            _13072 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9997 = fa_tex_fix(param_12, param_13);\n    vec4 _13410 = mrt;\n    _13410.x = _9997.x;\n    _13410.y = _9997.y;\n    _13410.z = _9997.z;\n    mrt = _13410;\n    vec4 _10027 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10027.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10038 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10070 = fa_tex_fix(param_20, param_21);\n    float _13077 = fa_mesh_fs_params[20].x;\n    float _13078 = fa_mesh_fs_params[20].y;\n    float _13081 = fa_mesh_fs_params[20].z;\n    float _13080 = fa_mesh_fs_params[21].w;\n    float _13083 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13077 *= _10038.y;\n            _13078 *= _10038.z;\n            _13080 *= _10027.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13081 *= mrt.x;\n            _13083 *= mrt.w;\n        }\n    }\n    return Surface(_9907.xyz, _9907.w, _13072, clamp(fa_mesh_fs_params[5].x * _9997.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9997.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10038.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10070), _13077, _13078, fa_mesh_fs_params[21].xyz, _13080, _13081, fa_mesh_fs_params[20].w, _13083, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13095);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2040 = rect.zw - rect.xy;\n    vec2 _2044 = _2040 * atlas;\n    vec2 _2048 = ddx * _2044;\n    vec2 _2052 = ddy * _2044;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2040), clamp(0.5 * log2(max(max(dot(_2048, _2048), dot(_2052, _2052)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2085 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2092;\n    if (!_2085)\n    {\n        _2092 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2092 = _2085;\n    }\n    if (_2092)\n    {\n        return;\n    }\n    vec3 _2098 = dFdx(world_pos);\n    vec3 _2101 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2105 = fa_cluster_texel(param);\n    int _2109 = int(_2105.w);\n    if (_2109 < 1)\n    {\n        return;\n    }\n    int _2119 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2119;\n    vec4 _2123 = fa_light_texel(param_1);\n    vec2 _2126 = _2123.yz;\n    int _2130 = int(_2123.w);\n    int param_2 = _2119 + 1;\n    vec4 _2135 = fa_light_texel(param_2);\n    float _2136 = _2135.x;\n    int _2142 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2146 = int(_2105.z);\n    vec3 _2411;\n    for (int k = 0; k < _2109; k++)\n    {\n        int _2159 = _2146 + k;\n        int param_3 = _2130 + (_2159 >> 2);\n        int _2176 = (_2119 + 2) + (int(fa_light_texel(param_3)[_2159 & 3]) * 7);\n        int param_4 = _2176 + 6;\n        vec4 _2181 = fa_light_texel(param_4);\n        if (((int(_2181.w + 0.5) >> _2142) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2176;\n        vec4 _2196 = fa_light_texel(param_5);\n        int param_6 = _2176 + 1;\n        vec4 _2201 = fa_light_texel(param_6);\n        int param_7 = _2176 + 2;\n        vec4 _2206 = fa_light_texel(param_7);\n        vec3 _2209 = _2196.xyz;\n        float _2214 = dot(_2209, world_pos) + _2196.w;\n        vec3 _2216 = _2201.xyz;\n        float _2221 = dot(_2216, world_pos) + _2201.w;\n        vec3 _2223 = _2206.xyz;\n        float _2228 = dot(_2223, world_pos) + _2206.w;\n        bool _2233 = abs(_2214) > 0.5;\n        bool _2241;\n        if (!_2233)\n        {\n            _2241 = abs(_2221) > 0.5;\n        }\n        else\n        {\n            _2241 = _2233;\n        }\n        bool _2249;\n        if (!_2241)\n        {\n            _2249 = abs(_2228) > 0.5;\n        }\n        else\n        {\n            _2249 = _2241;\n        }\n        if (_2249)\n        {\n            continue;\n        }\n        float _2264 = clamp(dot(geo_normal, normalize(_2223)) * _2181.z, 0.0, 1.0);\n        if (_2264 <= 0.0)\n        {\n            continue;\n        }\n        float _2284 = (clamp((0.5 - abs(_2228)) * 10.0, 0.0, 1.0) * _2264) * _2181.x;\n        vec2 _2292 = vec2(_2214 + 0.5, 0.5 - _2221);\n        vec2 _2302 = vec2(dot(_2209, _2098), dot(_2216, _2098));\n        vec2 _2312 = vec2(dot(_2209, _2101), dot(_2216, _2101));\n        int param_8 = _2176 + 5;\n        vec4 _2317 = fa_light_texel(param_8);\n        int param_9 = _2176 + 3;\n        vec4 _2322 = fa_light_texel(param_9);\n        int param_10 = _2176 + 4;\n        vec4 _2327 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2317.xyz;\n        bool _2337 = _2322.z > _2322.x;\n        if (_2337)\n        {\n            vec4 param_11 = _2322;\n            vec2 param_12 = _2292;\n            vec2 param_13 = _2126;\n            vec2 param_14 = _2302;\n            vec2 param_15 = _2312;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2136 > 0.5) && (_2136 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2363 = fa_dc_to_linear(param_16);\n                vec4 _13173 = tx;\n                _13173.x = _2363.x;\n                _13173.y = _2363.y;\n                _13173.z = _2363.z;\n                tx = _13173;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2284 * tex_a) * _2317.w, 0.0, 1.0)));\n        if (_2327.z > _2327.x)\n        {\n            vec4 param_17 = _2327;\n            vec2 param_18 = _2292;\n            vec2 param_19 = _2126;\n            vec2 param_20 = _2302;\n            vec2 param_21 = _2312;\n            vec4 _2407 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2136 > 1.5)\n            {\n                vec3 param_22 = _2407.xyz;\n                vec3 _2417 = fa_dc_to_srgb(param_22);\n                _2411 = _2417;\n            }\n            else\n            {\n                _2411 = _2407.xyz;\n            }\n            vec3 _2426 = (_2411 * 2.0) - vec3(1.0);\n            vec2 _2431 = _2426.xy * _2181.y;\n            vec3 _2453 = (normalize(_2209) * _2431.x) + (normalize(_2216) * _2431.y);\n            vec3 _2456 = normalize(normal);\n            normal = normalize(mix(_2456, normalize((_2456 * max(_2426.z, 0.0500000007450580596923828125)) + (_2453 - (_2456 * dot(_2456, _2453)))), vec3(clamp(_2284 * (_2337 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10399 = ix < org.x;\n    bool _10408;\n    if (!_10399)\n    {\n        _10408 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10408 = _10399;\n    }\n    bool _10416;\n    if (!_10408)\n    {\n        _10416 = iz < org.y;\n    }\n    else\n    {\n        _10416 = _10408;\n    }\n    bool _10425;\n    if (!_10416)\n    {\n        _10425 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10425 = _10416;\n    }\n    if (_10425)\n    {\n        return 0.0;\n    }\n    int _10435 = ((ix & 31) * 32) + (iz & 31);\n    int _10440 = base + (_10435 >> 2);\n    vec4 _10451 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10440 & 1023, _10440 >> 10), 0);\n    int _10454 = _10435 & 3;\n    float _10458;\n    if (_10454 == 0)\n    {\n        _10458 = _10451.x;\n    }\n    else\n    {\n        float _10466;\n        if (_10454 == 1)\n        {\n            _10466 = _10451.y;\n        }\n        else\n        {\n            float _10474;\n            if (_10454 == 2)\n            {\n                _10474 = _10451.z;\n            }\n            else\n            {\n                _10474 = _10451.w;\n            }\n            _10466 = _10474;\n        }\n        _10458 = _10466;\n    }\n    return float(y < (_10458 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10504 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10509 = _10504.xz - vec2(0.5);\n    vec2 _10512 = floor(_10509);\n    vec2 _10516 = _10509 - _10512;\n    int _10520 = int(_10512.x);\n    int _10524 = int(_10512.y);\n    int _10528 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10536 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10520;\n    int param_1 = _10524;\n    float _10544 = _10504.y;\n    float param_2 = _10544;\n    int param_3 = _10528;\n    ivec2 param_4 = _10536;\n    int _10552 = _10520 + 1;\n    int param_5 = _10552;\n    int param_6 = _10524;\n    float param_7 = _10544;\n    int param_8 = _10528;\n    ivec2 param_9 = _10536;\n    int _10566 = _10524 + 1;\n    int param_10 = _10520;\n    int param_11 = _10566;\n    float param_12 = _10544;\n    int param_13 = _10528;\n    ivec2 param_14 = _10536;\n    int param_15 = _10552;\n    int param_16 = _10566;\n    float param_17 = _10544;\n    int param_18 = _10528;\n    ivec2 param_19 = _10536;\n    float _10596 = _10516.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10596), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10596), _10516.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10186 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10196 = _10186 + vec3(dot(_10186, _10186.yzx + vec3(33.3300018310546875)));\n    return fract((_10196.x + _10196.y) * _10196.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10210 = floor(p);\n    vec2 _10213 = fract(p);\n    vec2 _10221 = (_10213 * _10213) * (vec2(3.0) - (_10213 * 2.0));\n    vec2 _10226 = mod(_10210, vec2(period));\n    vec2 _10233 = mod(_10210 + vec2(1.0), vec2(period));\n    vec2 param = _10226;\n    vec2 param_1 = vec2(_10233.x, _10226.y);\n    float _10245 = _10221.x;\n    vec2 param_2 = vec2(_10226.x, _10233.y);\n    vec2 param_3 = _10233;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10245), mix(fa_hash21(param_2), fa_hash21(param_3), _10245), _10221.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10288 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10288 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10296 = xz * 3.0;\n    vec2 _10302 = mod(floor(_10296), vec2(3840.0));\n    vec2 param = _10302 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10320 = fract(_10296) - vec2(0.5);\n    vec2 param_1 = _10302 + vec2(3.0);\n    vec2 param_2 = _10302 + vec2(29.0);\n    vec2 _10338 = _10320 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10302 + vec2(17.0);\n    float _10350 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10353 = length(_10338);\n    float _10358 = _10353 - (_10350 * 0.3499999940395355224609375);\n    return (_10338 / vec2(max(_10353, 9.9999997473787516355514526367188e-05))) * ((sin(_10358 * 70.0) * (((1.0 - _10350) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10358)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10320.x), abs(_10320.y))))) * _10288);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10612 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10612;\n    float _10616 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10616;\n    float _10620 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10620;\n    if (((_10612 <= 0.0) && (_10616 <= 0.0)) && (_10620 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10638 = 1.0 - fa_shelter(param);\n    float _10640 = wet;\n    float _10641 = _10640 * _10638;\n    wet = _10641;\n    float _10643 = snow;\n    float _10644 = _10643 * _10638;\n    snow = _10644;\n    float _10646 = pud;\n    float _10647 = _10646 * _10638;\n    pud = _10647;\n    if (((_10641 <= 0.0) && (_10644 <= 0.0)) && (_10647 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10662 = s.normal;\n    float _10666 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10662).y);\n    float _10669 = s.metallic;\n    float _10671 = 1.0 - clamp(_10669, 0.0, 1.0);\n    float _10675 = 1.0 - _10666;\n    float _10676 = wet * _10675;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10676) * _10671));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10676);\n    float _10699 = (0.300000011920928955078125 * _10676) * _10671;\n    if (_10699 > s.clearcoat)\n    {\n        s.clearcoat = _10699;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10712;\n    if (pud > 0.0)\n    {\n        _10712 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10712 = 0.0;\n    }\n    if (_10712 > 0.0)\n    {\n        vec2 _10730 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10730 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10730 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10763 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10712) * _10675;\n        if (_10763 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10763));\n            float _10778 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10778 > 0.0)\n            {\n                vec2 param_5 = _10730;\n                float param_6 = _10778;\n                float param_7 = fa_footprint;\n                vec2 _10790 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10790.x, 0.0, _10790.y) * _10763);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10763));\n            s.metallic *= (1.0 - _10763);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10763);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10763);\n            s.clearcoat = max(s.clearcoat, _10763);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10666 * 0.949999988079071044921875));\n    s.metallic *= _10675;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10666);\n    s.clearcoat *= _10675;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6449 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6457 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6460 = int(_6449);\n    int _6463 = int(_6457);\n    float _6473 = _6457 - float(_6463);\n    int _6528 = (_6460 * 9) + _6463;\n    int _6548 = ((_6460 + 1) * 9) + _6463;\n    return mix(mix(_6524[_6528], _6524[_6528 + 1], _6473), mix(_6524[_6548], _6524[_6548 + 1], _6473), _6449 - float(_6460));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12981 = false;\n    float _12982 = 1.0;\n    float _12983 = 1.0;\n    float _12984 = 1.0;\n    float _12985 = 0.0;\n    float _12986 = 0.0;\n    float _12987 = 0.0;\n    float _12988 = 0.0;\n    float _12990 = 1.0;\n    bool _12991 = false;\n    vec3 _12992 = vec3(0.0);\n    float _12993 = 1.0;\n    float _12994 = 1.0;\n    float _12995 = 1.0;\n    float _12996 = 0.0;\n    float _12997 = 0.0;\n    vec3 _12998 = vec3(1.0, 0.0, 0.0);\n    vec3 _12999 = vec3(0.0, 0.0, 1.0);\n    float _13000 = 1.0;\n    float _13001 = 1.0;\n    bool _13002 = false;\n    float _13003 = 0.0;\n    vec3 _13004 = vec3(1.0, 0.0, 0.0);\n    float _13005 = 0.0;\n    float _13006 = 0.0;\n    vec3 _13007 = vec3(1.0);\n    float _13008 = 0.0;\n    float _6607 = clamp(s.specular, 0.0, 1.0);\n    float _6611 = clamp(s.ior, 1.0, 3.0);\n    bool _6616 = (_6607 != 1.0) || (_6611 != 1.5);\n    bool _6624;\n    if (!_6616)\n    {\n        _6624 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6624 = _6616;\n    }\n    if (_6624)\n    {\n        float _6632 = (_6611 - 1.0) / (_6611 + 1.0);\n        f0 = mix(min(vec3(_6632 * _6632) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6607, s.albedo, vec3(metallic));\n        _12982 = mix(_6607, 1.0, metallic);\n        _12981 = true;\n    }\n    float _6659 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6659 > 0.0)\n    {\n        float _6667 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12985 = _6659;\n        _12986 = _6667;\n        float _6674 = _6667 * _6667;\n        _12987 = _6674;\n        _12988 = _6674 * _6674;\n        float _6686 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12990 = _6686;\n        _12983 = 1.0 - (_6659 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6686, 0.0, 1.0), 5.0))));\n        _12981 = true;\n    }\n    vec3 _6705 = max(s.sheen_color, vec3(0.0));\n    float _6714 = max(_6705.x, max(_6705.y, _6705.z));\n    if (_6714 > 0.0)\n    {\n        float _6722 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12991 = true;\n        _12992 = _6705;\n        _12993 = _6722;\n        _12994 = _6722 * _6722;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6722;\n        float _6739 = fa_sheen_albedo(param, param_1);\n        _12996 = _6739;\n        _12995 = 1.0 - min(_6714 * _6739, 1.0);\n        _12981 = true;\n    }\n    _12984 = _12983 * _12995;\n    float _6758 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6758 != 0.0)\n    {\n        vec3 _6773 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6773;\n        if (dot(_6773, _6773) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6785 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6785.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6785.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6785.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6789 = t;\n        vec3 _6790 = normalize(_6789);\n        t = _6790;\n        vec3 _6815 = normalize((_6790 * cos(s.anisotropy_rotation)) + ((cross(n, _6790) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12998 = _6815;\n        _12999 = cross(n, _6815);\n        float _6825 = roughness * roughness;\n        float _6831 = mix(_6825, 1.0, _6758 * _6758);\n        bool _6833 = _6758 > 0.0;\n        _13000 = _6833 ? _6831 : _6825;\n        _13001 = _6833 ? _6825 : _6831;\n        _12997 = _6758;\n        _12981 = true;\n    }\n    float _6850 = clamp(s.hair, 0.0, 1.0);\n    if (_6850 > 0.0)\n    {\n        vec3 _6865 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6865;\n        if (dot(_6865, _6865) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6876 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6876.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6876.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6876.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6880 = t_1;\n        vec3 _6881 = normalize(_6880);\n        t_1 = _6881;\n        vec3 _6890 = cross(n, _6881) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13004 = normalize((t_1 * s.hair_flow.x) + (_6890 * s.hair_flow.y));\n        }\n        else\n        {\n            _13004 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6890 * sin(s.anisotropy_rotation)));\n        }\n        _13002 = true;\n        _13003 = _6850;\n        _13005 = clamp(s.hair_shift, -1.0, 1.0);\n        _13006 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13007 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13008 = clamp(s.hair_wrap, 0.0, 1.0) * _6850;\n        _12981 = true;\n    }\n    return FaLayers(_12981, _12982, _12983, _12984, _12985, _12986, _12987, _12988, i.world_normal, _12990, _12991, _12992, _12993, _12994, _12995, _12996, _12997, _12998, _12999, _13000, _13001, _13002, _13003, _13004, _13005, _13006, _13007, _13008);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5609 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5609;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6261 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6266 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6261 > 0.0005000000237487256526947021484375)\n    {\n        if (_6266)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6261;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6261;\n        }\n    }\n    bool _6316 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6316)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6347 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6347)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6266 || _6316) || _6347)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5629 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5632 = _5629.x;\n    float _5634 = _5629.z;\n    vec2 e = vec2(_5632, _5634);\n    if (_5629.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5634)) * ((_5632 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5632)) * ((_5634 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10878 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10883 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10888 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10893 = fa_light_texel(param_3);\n    bool _10896 = _10893.z < 0.5;\n    bool _10904;\n    if (!_10896)\n    {\n        _10904 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10904 = _10896;\n    }\n    if (_10904)\n    {\n        return vec3(0.0);\n    }\n    float _10911 = max(_10878.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10914 = _10883.xyz;\n    vec3 _10918 = _10878.xyz;\n    vec3 _10922 = (fa_world_pos - _10918) / vec3(_10911);\n    vec3 _10931 = min(_10922 + vec3(0.5), (_10914 - vec3(0.5)) - _10922);\n    float _10940 = min(_10931.x, min(_10931.y, _10931.z));\n    if (!(_10940 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10955 = _10914 - vec3(1.0);\n    vec3 _10956 = clamp(_10922, vec3(0.0), _10955);\n    vec3 _10964 = min(floor(_10956), max(_10914 - vec3(2.0), vec3(0.0)));\n    vec3 _10968 = _10956 - _10964;\n    vec3 _10979 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10911));\n    int _10984 = int(_10888.y + 0.5);\n    float _10989 = 0.3257350027561187744140625 * n.y;\n    float _10993 = 0.3257350027561187744140625 * n.z;\n    float _10997 = 0.3257350027561187744140625 * n.x;\n    float _11004 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11011 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11020 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11027 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11040 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11047 = 8 + int(_10893.w);\n    float _11074;\n    float _11087;\n    float _11101;\n    for (int k = 0; k < _11047; k++)\n    {\n        float _11060 = float(k & 1);\n        float _11064 = float((k >> 1) & 1);\n        float _11068 = float((k >> 2) & 1);\n        if (_11060 > 0.5)\n        {\n            _11074 = _10968.x;\n        }\n        else\n        {\n            _11074 = 1.0 - _10968.x;\n        }\n        if (_11064 > 0.5)\n        {\n            _11087 = _10968.y;\n        }\n        else\n        {\n            _11087 = 1.0 - _10968.y;\n        }\n        if (_11068 > 0.5)\n        {\n            _11101 = _10968.z;\n        }\n        else\n        {\n            _11101 = 1.0 - _10968.z;\n        }\n        float _11111 = (_11074 * _11087) * _11101;\n        if (!(_11111 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11124 = min(_10964 + vec3(_11060, _11064, _11068), _10955);\n        int _11144 = int(((_10888.x + _11124.x) + (_10883.x * (_11124.y + (_10883.y * _11124.z)))) + 0.5);\n        vec2 _11158 = vec2(float(_11144 % _10984) * 10.0, 1024.0 + (float(_11144 / _10984) * 11.0));\n        vec2 param_4 = _11158 + vec2(9.5, 10.5);\n        vec4 _11166 = fa_gi_fetch(param_4);\n        bool _11169 = _11166.y < 0.5;\n        bool _11178;\n        if (!_11169)\n        {\n            _11178 = _11166.x > _10893.y;\n        }\n        else\n        {\n            _11178 = _11169;\n        }\n        if (_11178)\n        {\n            continue;\n        }\n        vec3 _11190 = _10979 - (_10918 + (_11124 * _10911));\n        float _11193 = length(_11190);\n        vec3 _11199 = _11190 / vec3(max(_11193, 9.9999997473787516355514526367188e-05));\n        float _11209 = max(9.9999997473787516355514526367188e-05, (dot(-_11199, n) + 1.0) * 0.5);\n        float w = _11111 * (_11209 * _11209);\n        vec3 param_5 = _11199;\n        vec2 param_6 = (_11158 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11228 = fa_gi_fetch(param_6);\n        float _11235 = _11193 / max(_10888.z, 9.9999997473787516355514526367188e-05);\n        float _11238 = _11228.x;\n        if (_11235 > _11238)\n        {\n            float _11251 = max(_11228.y - (_11238 * _11238), 0.0);\n            float _11256 = _11235 - _11238;\n            float _11265 = _11251 / max(_11251 + (_11256 * _11256), 9.9999999600419720025001879548654e-13);\n            w *= ((_11265 * _11265) * _11265);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11158 + vec2(0.5, 10.5);\n        vec2 param_8 = _11158 + vec2(1.5, 10.5);\n        vec2 param_9 = _11158 + vec2(2.5, 10.5);\n        vec2 param_10 = _11158 + vec2(3.5, 10.5);\n        vec2 param_11 = _11158 + vec2(4.5, 10.5);\n        vec2 param_12 = _11158 + vec2(5.5, 10.5);\n        vec2 param_13 = _11158 + vec2(6.5, 10.5);\n        vec2 param_14 = _11158 + vec2(7.5, 10.5);\n        vec2 param_15 = _11158 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10989)) + (fa_gi_fetch(param_9).xyz * _10993)) + (fa_gi_fetch(param_10).xyz * _10997)) + (fa_gi_fetch(param_11).xyz * _11004)) + (fa_gi_fetch(param_12).xyz * _11011)) + (fa_gi_fetch(param_13).xyz * _11020)) + (fa_gi_fetch(param_14).xyz * _11027)) + (fa_gi_fetch(param_15).xyz * _11040)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10940 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11389;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11389 = _10893.x;\n    }\n    else\n    {\n        _11389 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10888.w * _11389);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11410 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11418;\n    if (_11410)\n    {\n        _11418 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11418 = _11410;\n    }\n    vec4 _11419;\n    if (_11418)\n    {\n        _11419 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11419 = fa_mesh_fs_params[0];\n    }\n    vec3 _11431 = normalize(_11419.xyz - fa_world_pos);\n    int _11436 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11441 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11441) && (k < 8); k++)\n    {\n        int param = _11436 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11431;\n        vec3 _11466 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11471 = param_3 * left;\n        acc += (_11466 * _11471);\n        left -= _11471;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11500 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11500;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11542 = vec4(fa_world_pos, 1.0);\n        vec2 _11561 = vec2(dot(fa_mesh_fs_params[26], _11542), dot(fa_mesh_fs_params[27], _11542)) / vec2(max(dot(fa_mesh_fs_params[28], _11542), 9.9999997473787516355514526367188e-05));\n        float _11570;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11570 = (_11561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11570 = 0.5 - (_11561.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11561.x * 0.5) + 0.5, _11570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8437;\n    if (fa_lm.z > 0.5)\n    {\n        _8437 = 0.0;\n    }\n    else\n    {\n        _8437 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8447 = _8437 < 1.0;\n    bool _8453;\n    if (_8447)\n    {\n        int param = li;\n        _8453 = fa_light_baked(param);\n    }\n    else\n    {\n        _8453 = _8447;\n    }\n    return _8453 ? _8437 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8708 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8714;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8714 = normalize(_8708);\n    }\n    else\n    {\n        _8714 = normalize(_8708 - world_pos);\n    }\n    vec3 _8729;\n    if (dot(gn, _8714) < 0.0)\n    {\n        _8729 = -gn;\n    }\n    else\n    {\n        _8729 = gn;\n    }\n    return _8729;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1035 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1048 = (c - (ru * hx)) - p;\n        vec3 _1054 = ru * (2.0 * hx);\n        float _1060 = max(dot(_1054, _1054), 9.9999999392252902907785028219223e-09);\n        float _1064 = dot(_1048, _1054);\n        float t = clamp((-_1064) / _1060, 0.0, 1.0);\n        if (_1035)\n        {\n            float _1079 = dot(r, _1054);\n            float _1085 = _1060 - (_1079 * _1079);\n            if (abs(_1085) > (9.9999997473787516355514526367188e-06 * _1060))\n            {\n                t = clamp(((dot(r, _1048) * _1079) - _1064) / _1085, 0.0, 1.0);\n            }\n        }\n        return (p + _1048) + (_1054 * t);\n    }\n    vec3 q = p;\n    float _1117 = dot(r, axis);\n    bool _1125;\n    if (_1035)\n    {\n        _1125 = abs(_1117) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1125 = _1035;\n    }\n    if (_1125)\n    {\n        float _1135 = dot(c - p, axis) / _1117;\n        if (_1135 > 0.0)\n        {\n            q = p + (r * _1135);\n        }\n    }\n    vec3 _1148 = q - c;\n    vec2 xy = vec2(dot(_1148, ru), dot(_1148, uu));\n    if (shape > 0.5)\n    {\n        float _1163 = length(xy);\n        if (_1163 > hx)\n        {\n            xy *= (hx / _1163);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _722 = abs(d);\n    float _724 = _722.x;\n    float _726 = _722.y;\n    bool _727 = _724 >= _726;\n    bool _735;\n    if (_727)\n    {\n        _735 = _724 >= _722.z;\n    }\n    else\n    {\n        _735 = _727;\n    }\n    int _736;\n    if (_735)\n    {\n        _736 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _750;\n        if (_726 >= _722.z)\n        {\n            _750 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _750 = (d.z > 0.0) ? 4 : 5;\n        }\n        _736 = _750;\n    }\n    return _736;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _955 = dot(d, right);\n    float _959 = dot(d, up);\n    float _970;\n    if (((_955 * _955) + (_959 * _959)) > 1.0000000133514319600180897396058e-10)\n    {\n        _970 = atan(_959, _955) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _970 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_970 - floor(_970)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1201 = fa_light_base(param);\n    bool _1205 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1201;\n    vec4 _1209 = fa_light_texel(param_1);\n    int param_2 = _1201 + 1;\n    vec4 _1214 = fa_light_texel(param_2);\n    float _1217 = _1214.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1229 = _1205 && (_1217 > 2.5);\n    fa_light_is_area = _1229;\n    bool _1231 = _1217 < 0.5;\n    vec3 l;\n    if (_1231)\n    {\n        l = normalize(_1209.xyz);\n        if (_1205)\n        {\n            int param_3 = _1201 + 6;\n            vec4 _1245 = fa_light_texel(param_3);\n            if (_1245.z > 0.5)\n            {\n                int param_4 = _1201 + 4;\n                vec4 _1255 = fa_light_texel(param_4);\n                int param_5 = _1201 + 5;\n                vec4 _1260 = fa_light_texel(param_5);\n                vec2 param_6 = _1245.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1255.xyz) * _1255.w, (-dot(world_pos, _1260.xyz)) * _1260.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1290 = _1209.xyz;\n        vec3 _1292 = _1290 - world_pos;\n        vec3 to_light = _1292;\n        float _1295 = length(_1292);\n        float reach = _1295;\n        bool front = true;\n        if (_1229)\n        {\n            int param_8 = _1201 + 7;\n            reach = max(_1295 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1201 + 4;\n            vec4 _1319 = fa_light_texel(param_9);\n            int param_10 = _1201 + 5;\n            vec4 _1324 = fa_light_texel(param_10);\n            int param_11 = _1201 + 6;\n            vec4 _1329 = fa_light_texel(param_11);\n            float _1330 = _1329.w;\n            int param_12 = _1201 + 2;\n            vec3 _1337 = normalize(fa_light_texel(param_12).xyz);\n            bool _1339 = _1330 > 1.5;\n            bool _1347;\n            if (!_1339)\n            {\n                _1347 = dot(_1337, to_light) < 0.0;\n            }\n            else\n            {\n                _1347 = _1339;\n            }\n            front = _1347;\n            vec3 r = vec3(0.0);\n            bool _1354 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1365;\n            if (_1354)\n            {\n                _1365 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1365 = _1354;\n            }\n            vec4 _1366;\n            if (_1365)\n            {\n                _1366 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1366 = fa_mesh_fs_params[0];\n            }\n            vec3 _1379 = _1366.xyz - world_pos;\n            bool _1383 = dot(n, n) > 0.5;\n            bool _1391;\n            if (_1383)\n            {\n                _1391 = dot(_1379, _1379) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1391 = _1383;\n            }\n            if (_1391)\n            {\n                r = reflect(-normalize(_1379), normalize(n));\n            }\n            vec3 param_13 = _1290;\n            vec3 param_14 = _1337;\n            vec3 param_15 = _1319.xyz;\n            vec3 param_16 = _1324.xyz;\n            float param_17 = _1319.w;\n            float param_18 = _1324.w;\n            float param_19 = _1330;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1427 = length(to_light);\n        dist = _1427;\n        l = to_light / vec3(max(_1427, 9.9999997473787516355514526367188e-05));\n        float _1441 = reach / max(_1209.w, 0.001000000047497451305389404296875);\n        float _1447 = clamp(1.0 - (_1441 * _1441), 0.0, 1.0);\n        float _1449;\n        if (front)\n        {\n            _1449 = _1447 * _1447;\n        }\n        else\n        {\n            _1449 = 0.0;\n        }\n        atten = _1449;\n        bool _1460 = _1217 < 2.5;\n        if ((_1217 > 1.5) && _1460)\n        {\n            int param_22 = _1201 + 2;\n            vec4 _1468 = fa_light_texel(param_22);\n            float _1478 = _1468.w;\n            int param_23 = _1201 + 3;\n            vec4 _1483 = fa_light_texel(param_23);\n            float _1484 = _1483.x;\n            float cos_inner = _1484;\n            if (_1484 > 1.5)\n            {\n                cos_inner = mix(_1478, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1478, cos_inner, dot(-l, normalize(_1468.xyz)));\n        }\n        if (_1205 && (_1217 < 1.5))\n        {\n            int param_24 = _1201 + 6;\n            vec4 _1508 = fa_light_texel(param_24);\n            if (_1508.z > 0.5)\n            {\n                vec3 _1516 = -to_light;\n                int param_25 = _1201 + 4;\n                int param_26 = _1201 + 5;\n                vec3 _1530 = fa_light_texel(param_25).xyz;\n                vec3 _1534 = fa_light_texel(param_26).xyz;\n                vec3 _1543 = vec3(dot(_1516, _1530), dot(_1516, _1534), dot(_1516, cross(_1530, _1534)));\n                vec3 param_27 = _1543;\n                int _1547 = fa_cube_face(param_27);\n                int param_28 = _1547;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1574 = vec2(dot(_1543, cross(param_29, param_30)), dot(_1543, param_30)) / vec2(max(dot(_1543, param_29), 9.9999997473787516355514526367188e-05));\n                int _1578 = _1547 / 3;\n                vec2 param_31 = _1508.xy + (vec2(float(_1547 - (_1578 * 3)), float(_1578)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1574.x), 0.5 - (0.5 * _1574.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1201 + 7;\n            vec4 _1608 = fa_light_texel(param_33);\n            if (_1608.z > 0.5)\n            {\n                int param_34 = _1201 + 2;\n                int param_35 = _1201 + 4;\n                int param_36 = _1201 + 5;\n                vec2 param_37 = _1608.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1205 && _1460)\n            {\n                int param_42 = _1201 + 6;\n                vec4 _1655 = fa_light_texel(param_42);\n                int param_43 = _1201 + 7;\n                vec4 _1660 = fa_light_texel(param_43);\n                bool _1663 = _1655.z > 0.5;\n                bool _1670;\n                if (!_1663)\n                {\n                    _1670 = _1660.z > 0.5;\n                }\n                else\n                {\n                    _1670 = _1663;\n                }\n                if (_1670)\n                {\n                    int param_44 = _1201 + 2;\n                    vec4 _1677 = fa_light_texel(param_44);\n                    vec3 _1681 = normalize(_1677.xyz);\n                    int param_45 = _1201 + 4;\n                    vec4 _1686 = fa_light_texel(param_45);\n                    int param_46 = _1201 + 5;\n                    vec4 _1691 = fa_light_texel(param_46);\n                    if (_1663)\n                    {\n                        vec3 _1699 = -to_light;\n                        float _1706 = _1677.w;\n                        float _1722 = 0.5 / max(dot(_1699, _1681) * (sqrt(max(1.0 - (_1706 * _1706), 0.0)) / max(_1706, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1655.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1699, _1686.xyz) * _1722), 0.5 - (dot(_1699, _1691.xyz) * _1722));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1660.z > 0.5)\n                    {\n                        vec2 param_49 = _1660.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1681;\n                        vec3 param_52 = _1686.xyz;\n                        vec3 param_53 = _1691.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12969 = _1214.xyz * atten;\n    if (_1205)\n    {\n        _12969 *= fa_light_tint;\n    }\n    int _1791;\n    if (_1231)\n    {\n        _1791 = 0;\n    }\n    else\n    {\n        _1791 = ((_1217 > 1.5) && (_1217 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12969, atten, 1.0, dist, _1791);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2535;\n    if (i == 0)\n    {\n        _2535 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2553;\n        if (i == 1)\n        {\n            _2553 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2561;\n            if (i == 2)\n            {\n                _2561 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2561 = fa_shadows[24].w;\n            }\n            _2553 = _2561;\n        }\n        _2535 = _2553;\n    }\n    return _2535;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3004 = fa_vsm_texel(param);\n    int _3007 = entry & 3;\n    float _3010;\n    if (_3007 == 0)\n    {\n        _3010 = _3004.x;\n    }\n    else\n    {\n        float _3018;\n        if (_3007 == 1)\n        {\n            _3018 = _3004.y;\n        }\n        else\n        {\n            float _3026;\n            if (_3007 == 2)\n            {\n                _3026 = _3004.z;\n            }\n            else\n            {\n                _3026 = _3004.w;\n            }\n            _3018 = _3026;\n        }\n        _3010 = _3018;\n    }\n    return _3010;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3053 = 0.125 * exp2(float(level));\n    float _3059 = exp2(float(got - level));\n    float _3082 = _3053 * _3059;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3053)) + vec2(0.5))) / vec2(_3059)) * _3082), _3082, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3101 = 0.125 * exp2(float(level));\n    vec2 _3110 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3101));\n    float _3112 = _3110.x;\n    bool _3113 = _3112 < 0.0;\n    bool _3120;\n    if (!_3113)\n    {\n        _3120 = _3110.y < 0.0;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    bool _3127;\n    if (!_3120)\n    {\n        _3127 = _3112 >= 64.0;\n    }\n    else\n    {\n        _3127 = _3120;\n    }\n    bool _3134;\n    if (!_3127)\n    {\n        _3134 = _3110.y >= 64.0;\n    }\n    else\n    {\n        _3134 = _3127;\n    }\n    if (_3134)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3150 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3110)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3150.y * 64) + _3150.x;\n    float _3162 = fa_vsm_entry(param, param_1);\n    if (_3162 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3174 = (int(_3162 + 0.5) >> 14) & 15;\n    if (_3174 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3174;\n        vec2 param_4 = _3110;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3162);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3110 * _3101), _3101, _3162);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3211 = int(found.w + 0.5);\n    int _3219 = (_3211 & 16383) - 1;\n    int _3225 = int(fa_shadows[44].w + 0.5);\n    float _3229 = found.z * 0.0078125;\n    float _3234;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3234 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3234 = found.z * 0.01171875;\n    }\n    float _3247 = _3234 * b.z;\n    int _3273 = _3219 / _3225;\n    vec2 _3284 = vec2(float(_3219 - (_3273 * _3225)), float(_3273)) * 136.0;\n    uv = ((_3284 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3247)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3284 + vec2(0.5)) / fa_shadows[46].xy, (_3284 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3318 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3323;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3323 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3323 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3247)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3323 * (1.0 + (0.5 * b.w))) / _3318), _3229, _3318, ((_3229 * min(b.w, 3.0)) * 0.5) / _3318);\n    fa_vsm_fresh = float(_3211 >> 18);\n    return (_3211 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2851 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2856 = clamp(dot(n, l), 0.0, 1.0);\n    float _2862 = sqrt(1.0 - (_2856 * _2856));\n    float _2870 = min(_2862 / max(_2856, 0.20000000298023223876953125), 4.0);\n    float _2875;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2875 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2875 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2900 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2875 * _2862)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2900.xy;\n    z = vec4(0.0);\n    float _2908 = _2900.x;\n    bool _2911 = _2908 < rect.x;\n    bool _2920;\n    if (!_2911)\n    {\n        _2920 = _2908 > rect.z;\n    }\n    else\n    {\n        _2920 = _2911;\n    }\n    bool _2929;\n    if (!_2920)\n    {\n        _2929 = _2900.y < rect.y;\n    }\n    else\n    {\n        _2929 = _2920;\n    }\n    bool _2938;\n    if (!_2929)\n    {\n        _2938 = _2900.y > rect.w;\n    }\n    else\n    {\n        _2938 = _2929;\n    }\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2900.z > 1.0;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    if (_2945)\n    {\n        return false;\n    }\n    float _2954;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2954 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2954 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2900.z - ((_2954 * (1.0 + (0.5 * _2870))) / _2851), fa_shadows[ci * 1 + 20].x, _2851, ((fa_shadows[ci * 1 + 20].x * min(_2870, 3.0)) * 0.5) / _2851);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2594 = fa_shadow_depth(param, param_1);\n    float _2598;\n    if (conv.x < 0.5)\n    {\n        _2598 = _2594;\n    }\n    else\n    {\n        _2598 = (conv.y * conv.z) / (conv.z - (_2594 * (conv.z - conv.y)));\n    }\n    return _2598;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2496;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2496 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2496 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2496, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2644 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2650 = vec2(cos(_2644), sin(_2644));\n    vec2 dir = _2650;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2659;\n        if (k < 0.0)\n        {\n            _2659 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2659 = k;\n        }\n        float _2682 = clamp((_2659 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2700 = sqrt((float(i) + 0.5) * 0.0625) * _2682;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2700));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2714 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2714 < (zr - (_2700 * plane)))\n            {\n                sum += _2714;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2742 = sum / cnt;\n        float _2752;\n        if (k < 0.0)\n        {\n            _2752 = (-k) / max(_2742, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2752 = k;\n        }\n        fa_shadow_want = ((max(zr - _2742, 0.0) * unit) * _2752) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2650;\n    }\n    float lit = 0.0;\n    int _2786 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2786; i_1++)\n    {\n        float _2805 = sqrt((float(i_1) + 0.5) / float(_2786)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2805));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2805 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2786);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4307 = int(fa_shadows[25].x + 0.5);\n    if (_4307 < 1)\n    {\n        return 1.0;\n    }\n    bool _4316 = fa_shadows[29].y > 0.5;\n    float _4326 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4329;\n    if (_4316)\n    {\n        _4329 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4307 - 1;\n        _4329 = fa_shadow_split_at(param);\n    }\n    if (_4326 > _4329)\n    {\n        return 1.0;\n    }\n    int _4351 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4316)\n    {\n        int _4368 = int(fa_shadows[45].w + 0.5);\n        float _4383 = log2(max(((fa_shadows[45].x * _4326) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4388 = clamp(int(floor(_4383)), 0, _4368);\n        own = _4388;\n        if (((fa_shadows[25].y > 0.0) && (_4383 > 0.0)) && (_4388 < _4368))\n        {\n            t = clamp((fract(_4383) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4413 = (_4351 == 2) && (own < _4368);\n        wide = _4413;\n        int _4415;\n        if (_4413)\n        {\n            _4415 = min((own + 2), _4368);\n        }\n        else\n        {\n            _4415 = own;\n        }\n        m = _4415;\n        end = _4368 + 1;\n        tries = _4368 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4431 = _4307 > 1;\n        bool _4438;\n        if (_4431)\n        {\n            _4438 = _4326 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4438 = _4431;\n        }\n        if (_4438)\n        {\n            m = 1;\n        }\n        bool _4442 = _4307 > 2;\n        bool _4449;\n        if (_4442)\n        {\n            _4449 = _4326 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4449 = _4442;\n        }\n        if (_4449)\n        {\n            m = 2;\n        }\n        bool _4453 = _4307 > 3;\n        bool _4460;\n        if (_4453)\n        {\n            _4460 = _4326 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4460 = _4453;\n        }\n        if (_4460)\n        {\n            m = 3;\n        }\n        int _4464 = min(_4307, 4);\n        end = _4464;\n        tries = _4464;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4316)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4500 = clamp(dot(n, l), 0.0, 1.0);\n        float _4506 = sqrt(1.0 - (_4500 * _4500));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4506, min(_4506 / max(_4500, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4599;\n    int _4670;\n    float _4698;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4316)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4553 = fa_vsm_page_at(param_1, param_2);\n            float _4555 = _4553.w;\n            bool _4556 = _4555 >= 0.0;\n            has = _4556;\n            none = (_4555 > (-1.5)) && (!_4556);\n            if (_4556)\n            {\n                vec4 param_3 = _4553;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4576 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4576;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4592 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4592;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4599 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4599 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4351;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4599;\n            float _4641 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4641;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4670 = end;\n            }\n            else\n            {\n                _4670 = m + 1;\n            }\n            m = _4670;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4316)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4698 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4698 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4717 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4698, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4326 - (fa_shadow_split_at(param_29) - _4717)) / _4717, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4316)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4316)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4766 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4326 - (fa_shadows[24].x - _4766)) / _4766, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4787;\n        if ((found + 1) < _4307)\n        {\n            _4787 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4787 = 1.0;\n        }\n        s = mix(s, _4787, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4959 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4965;\n    if (_4959)\n    {\n        _4965 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4965 = _4959;\n    }\n    if (_4965)\n    {\n        float _4979 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4987 = vec4(fa_world_pos, 1.0);\n        float _4993 = dot(fa_mesh_fs_params[28], _4987);\n        if (_4993 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5012 = vec2(dot(fa_mesh_fs_params[26], _4987), dot(fa_mesh_fs_params[27], _4987)) / vec2(_4993);\n            float _5017 = (_5012.x * 0.5) + 0.5;\n            float _5021;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5021 = (_5012.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5021 = 0.5 - (_5012.y * 0.5);\n            }\n            bool _5037 = _5017 >= 0.0;\n            bool _5043;\n            if (_5037)\n            {\n                _5043 = _5017 < 1.0;\n            }\n            else\n            {\n                _5043 = _5037;\n            }\n            bool _5049;\n            if (_5043)\n            {\n                _5049 = _5021 >= 0.0;\n            }\n            else\n            {\n                _5049 = _5043;\n            }\n            bool _5055;\n            if (_5049)\n            {\n                _5055 = _5021 < 1.0;\n            }\n            else\n            {\n                _5055 = _5049;\n            }\n            if (_5055)\n            {\n                vec4 _5080 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5017, _5021) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5083 = _5080.w > 0.5;\n                bool _5099;\n                if (_5083)\n                {\n                    _5099 = abs(_4979 - _5080.x) <= (((0.00200000009499490261077880859375 * _4979) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5099 = _5083;\n                }\n                if (_5099)\n                {\n                    rt_hit = true;\n                    rt_vis = _5080.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5106 = !rt_hit;\n    bool _5113;\n    if (!_5106)\n    {\n        _5113 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5113 = _5106;\n    }\n    if (_5113)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5122 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5122;\n    }\n    if (rt_hit)\n    {\n        float _5129;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5129 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5129 = rt_vis;\n        }\n        return _5129;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5152 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5155 = _5152.w > 0.5;\n    bool _5165;\n    if (_5155)\n    {\n        _5165 = abs(d - _5152.x) <= tol;\n    }\n    else\n    {\n        _5165 = _5155;\n    }\n    if (_5165)\n    {\n        best = min(best, mod(floor(_5152.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3382 = int(face.y + 0.5);\n    int _3393 = 32 >> _3382;\n    int _3396 = 32 >> ((want < _3382) ? _3382 : want);\n    int n = _3396;\n    vec2 _3408 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3420 = ivec2(clamp(floor(_3408 * float(_3396)), vec2(0.0), vec2(float(_3396 - 1))));\n    ivec2 page = _3420;\n    int _3438 = (((((_3393 * _3393) - (_3396 * _3396)) * 4) / 3) + (_3420.y * _3396)) + _3420.x;\n    int param = int(face.x + 0.5) + (_3438 >> 2);\n    vec4 _3448 = fa_light_texel(param);\n    int _3451 = _3438 & 3;\n    float _3455;\n    if (_3451 == 0)\n    {\n        _3455 = _3448.x;\n    }\n    else\n    {\n        float _3463;\n        if (_3451 == 1)\n        {\n            _3463 = _3448.y;\n        }\n        else\n        {\n            float _3471;\n            if (_3451 == 2)\n            {\n                _3471 = _3448.z;\n            }\n            else\n            {\n                _3471 = _3448.w;\n            }\n            _3463 = _3471;\n        }\n        _3455 = _3463;\n    }\n    if (_3455 < 0.5)\n    {\n        return -1;\n    }\n    int _3490 = int(_3455 + 0.5);\n    int _3494 = (_3490 >> 14) & 15;\n    int _3496 = 32 >> _3494;\n    n = _3496;\n    float _3499 = float(_3496);\n    page = ivec2(clamp(floor(_3408 * _3499), vec2(0.0), vec2(float(_3496 - 1))));\n    int _3511 = (_3490 & 16383) - 1;\n    int _3516 = int(fa_shadows[44].w + 0.5);\n    float _3527 = ((2.0 * face.z) * q.z) / (_3499 * 128.0);\n    float _3532;\n    if (biases.y > 0.0)\n    {\n        _3532 = biases.y;\n    }\n    else\n    {\n        _3532 = 1.5 * _3527;\n    }\n    vec3 _3546 = q + (dq * _3532);\n    float _3554 = _3546.z;\n    int _3574 = _3511 / _3516;\n    vec2 _3584 = vec2(float(_3511 - (_3574 * _3516)), float(_3574)) * 136.0;\n    uv = ((_3584 + vec2(4.0)) + clamp(((((_3546.xy / vec2((2.0 * face.z) * max(_3554, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3584 + vec2(0.5)) / fa_shadows[46].xy, (_3584 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3614;\n    if (biases.x > 0.0)\n    {\n        _3614 = biases.x;\n    }\n    else\n    {\n        _3614 = 1.5 * _3527;\n    }\n    z = vec4(_3554 - (_3614 * (1.0 + (0.5 * biases.z))), _3527, (_3527 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3490 >> 18);\n    return _3494;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3648 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3655;\n    if (!_3648)\n    {\n        _3655 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3655 = _3648;\n    }\n    if (_3655)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3668 = fa_light_texel(param);\n    float _3669 = _3668.x;\n    if (_3669 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3678 = int(_3669 + 0.5);\n    int param_1 = _3678;\n    vec4 _3682 = fa_light_texel(param_1);\n    int param_2 = _3678 + 1;\n    vec4 _3687 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3690 = _3682.y;\n    if (_3690 > 0.0)\n    {\n        float _3707 = 1.0 - smoothstep(0.75 * _3690, _3690, length(world - fa_shadows[27].xyz));\n        fade = _3707;\n        if (_3707 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3715 = _3682.x;\n    bool _3716 = _3715 > 2.5;\n    int face = 0;\n    bool _3720 = _3715 > 3.5;\n    bool _3732;\n    if (!_3720)\n    {\n        bool _3725 = !_3716;\n        bool _3731;\n        if (_3725)\n        {\n            _3731 = _3715 > 1.5;\n        }\n        else\n        {\n            _3731 = _3725;\n        }\n        _3732 = _3731;\n    }\n    else\n    {\n        _3732 = _3720;\n    }\n    if (_3732)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3746 = clamp(dot(n, l), 0.0, 1.0);\n    float _3752 = sqrt(1.0 - (_3746 * _3746));\n    int _3757 = int(_3682.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3716)\n    {\n        int param_4 = _3678 + 2;\n        vec4 _3776 = fa_light_texel(param_4);\n        int param_5 = (_3678 + 3) + face;\n        vec4 _3783 = fa_light_texel(param_5);\n        if (_3783.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3794 = world - lpos;\n        vec3 axis;\n        if (_3720)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3794;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3752;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3678 + 4;\n            vec3 _3824 = fa_light_texel(param_12).xyz;\n            int param_13 = _3678 + 5;\n            vec3 _3830 = fa_light_texel(param_13).xyz;\n            int param_14 = _3678 + 6;\n            vec3 _3836 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3794, _3824), dot(_3794, _3830), dot(_3794, _3836));\n            vec3 _3856 = vec3(dot(n, _3824), dot(n, _3830), dot(n, _3836));\n            axis = _3856;\n            dq = _3856 * _3752;\n        }\n        planes = _3776.xy;\n        bool _3866 = q.z < _3776.x;\n        bool _3875;\n        if (!_3866)\n        {\n            _3875 = q.z > planes.y;\n        }\n        else\n        {\n            _3875 = _3866;\n        }\n        bool _3888;\n        if (!_3875)\n        {\n            _3888 = abs(q.x) > (_3776.w * q.z);\n        }\n        else\n        {\n            _3888 = _3875;\n        }\n        bool _3901;\n        if (!_3888)\n        {\n            _3901 = abs(q.y) > (_3776.w * q.z);\n        }\n        else\n        {\n            _3901 = _3888;\n        }\n        if (_3901)\n        {\n            return 1.0;\n        }\n        float _3908 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3687.xy, min(sqrt(1.0 - (_3908 * _3908)) / max(abs(dot(n, _3794)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3783.xy, _3776.w, 0.0);\n        int _3981 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3776.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3687.z)), int(_3783.z + 0.5), 5);\n        own = _3981;\n        bool _3986 = (_3757 == 2) && (_3981 < 5);\n        wide = _3986;\n        tries = _3986 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3995 = (_3678 + 2) + (face * 6);\n        int param_15 = _3995;\n        int param_16 = _3995 + 1;\n        int param_17 = _3995 + 3;\n        vec4 _4009 = fa_light_texel(param_17);\n        int param_18 = _3995 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3995 + 5;\n        vec4 _4018 = fa_light_texel(param_19);\n        float _4030 = _4018.x * max(dot(_4009, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4047 = clamp(dot(n, _4009.xyz), -1.0, 1.0);\n        float _4066 = min(sqrt(1.0 - (_4047 * _4047)) / max(abs(dot(n, world - lpos)) / max(dot(_4009, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4069 = _3687.y;\n        float _4071;\n        if (_4069 > 0.0)\n        {\n            _4071 = _4069;\n        }\n        else\n        {\n            _4071 = 1.5 * _4030;\n        }\n        vec4 _4091 = vec4(world + (n * (_4071 * _3752)), 1.0);\n        float _4095 = dot(_4009, _4091);\n        if (_4095 < _4018.y)\n        {\n            return 1.0;\n        }\n        vec2 _4112 = vec2(dot(fa_light_texel(param_15), _4091), dot(fa_light_texel(param_16), _4091)) / vec2(_4095);\n        uv = _4112;\n        bool _4117 = _4112.x < rect.x;\n        bool _4126;\n        if (!_4117)\n        {\n            _4126 = uv.x > rect.z;\n        }\n        else\n        {\n            _4126 = _4117;\n        }\n        bool _4135;\n        if (!_4126)\n        {\n            _4135 = uv.y < rect.y;\n        }\n        else\n        {\n            _4135 = _4126;\n        }\n        bool _4144;\n        if (!_4135)\n        {\n            _4144 = uv.y > rect.w;\n        }\n        else\n        {\n            _4144 = _4135;\n        }\n        if (_4144)\n        {\n            return 1.0;\n        }\n        float _4150 = _3687.x;\n        float _4152;\n        if (_4150 > 0.0)\n        {\n            _4152 = _4150;\n        }\n        else\n        {\n            _4152 = 1.5 * _4030;\n        }\n        z = vec4(_4095 - (_4152 * (1.0 + (0.5 * _4066))), _4030, (_4030 * min(_4066, 3.0)) * 0.5, 0.0);\n        planes = _4018.yz;\n    }\n    float s = -1.0;\n    int _4192;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4224;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3716)\n        {\n            if (wide)\n            {\n                _4192 = min((own + 2), 5);\n            }\n            else\n            {\n                _4192 = own;\n            }\n            int param_20 = _4192;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4213 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4213;\n            if (_4213 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4224 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4224 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3757;\n        float param_37 = _3682.w;\n        float param_38 = _4224;\n        float _4267 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4267 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4267;\n        if (_3716)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4287;\n    if (s < 0.0)\n    {\n        _4287 = 1.0;\n    }\n    else\n    {\n        _4287 = mix(1.0, s, fade);\n    }\n    return _4287;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5185 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5191;\n    if (_5185)\n    {\n        _5191 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5191 = _5185;\n    }\n    bool _5197;\n    if (_5191)\n    {\n        _5197 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5197 = _5191;\n    }\n    if (_5197)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5209 = fa_light_texel(param);\n        float _5210 = _5209.z;\n        if (_5210 > 0.5)\n        {\n            traced = true;\n            float _5223 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5229 = ((0.00200000009499490261077880859375 * _5223) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5235 = vec4(world, 1.0);\n            float _5240 = dot(fa_mesh_fs_params[28], _5235);\n            if (_5240 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5257 = vec2(dot(fa_mesh_fs_params[26], _5235), dot(fa_mesh_fs_params[27], _5235)) / vec2(_5240);\n                float _5262 = (_5257.x * 0.5) + 0.5;\n                float _5266;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5266 = (_5257.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5266 = 0.5 - (_5257.y * 0.5);\n                }\n                bool _5282 = _5262 >= 0.0;\n                bool _5288;\n                if (_5282)\n                {\n                    _5288 = _5262 < 1.0;\n                }\n                else\n                {\n                    _5288 = _5282;\n                }\n                bool _5294;\n                if (_5288)\n                {\n                    _5294 = _5266 >= 0.0;\n                }\n                else\n                {\n                    _5294 = _5288;\n                }\n                bool _5300;\n                if (_5294)\n                {\n                    _5300 = _5266 < 1.0;\n                }\n                else\n                {\n                    _5300 = _5294;\n                }\n                if (_5300)\n                {\n                    ivec2 _5307 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5318 = clamp(ivec2(vec2(_5262, _5266) * fa_mesh_fs_params[24].zw), ivec2(0), _5307 - ivec2(1));\n                    float _5322;\n                    if (_5210 < 1.5)\n                    {\n                        _5322 = 1.0;\n                    }\n                    else\n                    {\n                        _5322 = (_5210 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5337 = texelFetch(fa_screen_tex_fa_shadow_smp, _5318, 0);\n                    bool _5340 = _5337.w > 0.5;\n                    bool _5350;\n                    if (_5340)\n                    {\n                        _5350 = abs(_5223 - _5337.x) <= _5229;\n                    }\n                    else\n                    {\n                        _5350 = _5340;\n                    }\n                    if (_5350)\n                    {\n                        best = mod(floor(_5337.z / _5322), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5318 + ivec2(-1);\n                        ivec2 param_2 = _5307;\n                        float param_3 = _5223;\n                        float param_4 = _5229;\n                        float param_5 = _5322;\n                        float param_6 = best;\n                        float _5375 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5375;\n                        ivec2 param_7 = _5318 + ivec2(0, -1);\n                        ivec2 param_8 = _5307;\n                        float param_9 = _5223;\n                        float param_10 = _5229;\n                        float param_11 = _5322;\n                        float param_12 = _5375;\n                        float _5390 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5390;\n                        ivec2 param_13 = _5318 + ivec2(1, -1);\n                        ivec2 param_14 = _5307;\n                        float param_15 = _5223;\n                        float param_16 = _5229;\n                        float param_17 = _5322;\n                        float param_18 = _5390;\n                        float _5405 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5405;\n                        ivec2 param_19 = _5318 + ivec2(-1, 0);\n                        ivec2 param_20 = _5307;\n                        float param_21 = _5223;\n                        float param_22 = _5229;\n                        float param_23 = _5322;\n                        float param_24 = _5405;\n                        float _5420 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5420;\n                        ivec2 param_25 = _5318 + ivec2(1, 0);\n                        ivec2 param_26 = _5307;\n                        float param_27 = _5223;\n                        float param_28 = _5229;\n                        float param_29 = _5322;\n                        float param_30 = _5420;\n                        float _5435 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5435;\n                        ivec2 param_31 = _5318 + ivec2(-1, 1);\n                        ivec2 param_32 = _5307;\n                        float param_33 = _5223;\n                        float param_34 = _5229;\n                        float param_35 = _5322;\n                        float param_36 = _5435;\n                        float _5450 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5450;\n                        ivec2 param_37 = _5318 + ivec2(0, 1);\n                        ivec2 param_38 = _5307;\n                        float param_39 = _5223;\n                        float param_40 = _5229;\n                        float param_41 = _5322;\n                        float param_42 = _5450;\n                        float _5465 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5465;\n                        ivec2 param_43 = _5318 + ivec2(1);\n                        ivec2 param_44 = _5307;\n                        float param_45 = _5223;\n                        float param_46 = _5229;\n                        float param_47 = _5322;\n                        float param_48 = _5465;\n                        float _5480 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5480;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5483 = !traced;\n    bool _5490;\n    if (!_5483)\n    {\n        _5490 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5490 = _5483;\n    }\n    if (_5490)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5503 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5503;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7635 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7642;\n    if (!_7635)\n    {\n        _7642 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7642 = _7635;\n    }\n    if (_7642)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7655 = fa_light_texel(param);\n    float _7656 = _7655.y;\n    float len = _7656;\n    if (_7656 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7666 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7674;\n    if (_7666)\n    {\n        _7674 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7674 = _7666;\n    }\n    vec4 _7675;\n    if (_7674)\n    {\n        _7675 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7675 = fa_mesh_fs_params[0];\n    }\n    float _7686 = length(world - _7675.xyz);\n    float _7695 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7686);\n    if (_7695 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7701 = len;\n    float _7704 = min(_7701, 0.89999997615814208984375 * dist);\n    len = _7704;\n    float _7709 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7686);\n    float _7714 = _7709 + (0.5 * _7704);\n    vec3 _7720 = world + (gn * _7709);\n    float _7722 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7783;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7737 = (float(k) + _7722) * 0.083333335816860198974609375;\n        vec3 _7745 = _7720 + (l * (_7737 * len));\n        vec4 _7751 = vec4(_7745, 1.0);\n        float _7756 = dot(fa_mesh_fs_params[28], _7751);\n        if (_7756 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7774 = vec2(dot(fa_mesh_fs_params[26], _7751), dot(fa_mesh_fs_params[27], _7751)) / vec2(_7756);\n        float _7778 = _7774.x * 0.5;\n        float _7779 = _7778 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7783 = (_7774.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7783 = 0.5 - (_7774.y * 0.5);\n        }\n        bool _7799 = _7779 < 0.0;\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7779 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        bool _7813;\n        if (!_7806)\n        {\n            _7813 = _7783 < 0.0;\n        }\n        else\n        {\n            _7813 = _7806;\n        }\n        bool _7820;\n        if (!_7813)\n        {\n            _7820 = _7783 >= 1.0;\n        }\n        else\n        {\n            _7820 = _7813;\n        }\n        if (_7820)\n        {\n            break;\n        }\n        vec4 _7844 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7779, _7783) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7844.w < 0.5)\n        {\n            continue;\n        }\n        float _7862 = (dot(fa_mesh_fs_params[29].xyz, _7745) + fa_mesh_fs_params[29].w) - _7844.x;\n        if ((_7862 > _7709) && (_7862 < _7714))\n        {\n            occ = max(occ, (1.0 - (_7737 * _7737)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7779, 0.5 - _7778), min(_7783, 1.0 - _7783))));\n        }\n    }\n    return 1.0 - (occ * _7695);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8520 = fa_baked_keep(param);\n    if (_8520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8546 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13052 = _8546.color;\n    float _13053 = _8546.attenuation;\n    float _13054 = _8546.shadow;\n    bool _8550 = shadow_always || fa_light_is_area;\n    bool _8557;\n    if (!_8550)\n    {\n        _8557 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8557 = _8550;\n    }\n    bool _8566;\n    if (!_8557)\n    {\n        _8566 = dot(seen, _8546.direction) > 0.0;\n    }\n    else\n    {\n        _8566 = _8557;\n    }\n    bool _8575;\n    if (!_8566)\n    {\n        _8575 = dot(coat, _8546.direction) > 0.0;\n    }\n    else\n    {\n        _8575 = _8566;\n    }\n    bool _8582;\n    if (_8575)\n    {\n        _8582 = _8546.type == 0;\n    }\n    else\n    {\n        _8582 = _8575;\n    }\n    if (_8582 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8546.direction;\n        float _8593 = fa_shadow_factor(param_5, param_6);\n        _13054 = _8593;\n        _13052 *= _8593;\n    }\n    else\n    {\n        bool _8608;\n        if (_8575)\n        {\n            _8608 = _8546.type != 0;\n        }\n        else\n        {\n            _8608 = _8575;\n        }\n        bool _8614;\n        if (_8608)\n        {\n            _8614 = _13053 > 0.0;\n        }\n        else\n        {\n            _8614 = _8608;\n        }\n        if (_8614)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8546.direction;\n            float _8633 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13054 = _8633;\n            _13052 *= _8633;\n        }\n    }\n    bool _8647;\n    if (_8575)\n    {\n        _8647 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8647 = _8575;\n    }\n    bool _8653;\n    if (_8647)\n    {\n        _8653 = _13053 > 0.0;\n    }\n    else\n    {\n        _8653 = _8647;\n    }\n    if (_8653)\n    {\n        float _8660;\n        if (_8546.type == 0)\n        {\n            _8660 = 1000000000.0;\n        }\n        else\n        {\n            _8660 = _8546._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8546.direction;\n        float param_18 = _8660;\n        float _8678 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13054 *= _8678;\n        _13052 *= _8678;\n    }\n    float _8691 = _13053;\n    float _8692 = _8691 * _8520;\n    _13053 = _8692;\n    vec3 _8696 = _13052;\n    vec3 _8697 = _8696 * _8520;\n    _13052 = _8697;\n    return LightSample(_8546.direction, _8697, _8692, _13054, _8546._distance, _8546.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8768 = v - (n * dot(v, n));\n    vec3 t = _8768;\n    float _8772 = dot(_8768, _8768);\n    float l2 = _8772;\n    if (_8772 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8782;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8782 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8782 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8782;\n        l2 = dot(_8782, _8782);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9169;\n    if ((j == 0) || (j == 7))\n    {\n        _9169 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9179;\n        if ((j == 3) || (j == 4))\n        {\n            _9179 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9179 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9169 = _9179;\n    }\n    float _9200;\n    if ((j == 1) || (j == 2))\n    {\n        _9200 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9209;\n        if ((j == 5) || (j == 6))\n        {\n            _9209 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9209 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9200 = _9209;\n    }\n    return (pc + (ex * _9169)) + (ey * _9200);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8817 = dot(a, a);\n    float _8821 = dot(b, b);\n    if ((_8817 < 1.0000000195414813782625560981111e-24) || (_8821 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8835 = a * inversesqrt(_8817);\n    vec3 _8840 = b * inversesqrt(_8821);\n    float _8844 = dot(_8835, _8840);\n    float _8847 = abs(_8844);\n    float g = (((((((((((0.0416471660137176513671875 * _8847) - 0.1924748718738555908203125) * _8847) + 0.4179156124591827392578125) * _8847) - 0.616057217121124267578125) * _8847) + 0.777722418308258056640625) * _8847) - 0.999542415142059326171875) * _8847) + 1.570791721343994140625;\n    if (_8844 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8844 * _8844), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8835, _8840) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8904 = a.z > 0.0;\n    bool _8908 = b.z > 0.0;\n    if (_8904 && _8908)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8904 != _8908)\n        {\n            vec3 _8943 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8943.z = 0.0;\n            if (_8904)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8943;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8943;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8943;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8943;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8992 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9018 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9044 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9070 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8992;\n    vec3 param_1 = _9018;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9018;\n    vec3 param_7 = _9044;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9044;\n    vec3 param_13 = _9070;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9070;\n    vec3 param_19 = _8992;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9238 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9256;\n    for (int k = 0; k < (2 * _9238); k++)\n    {\n        bool _9253 = k >= _9238;\n        if (_9253)\n        {\n            _9256 = k - _9238;\n        }\n        else\n        {\n            _9256 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9238 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9302 = 2 * _9256;\n            int param_4 = _9302 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9302 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9302 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9339 = bvec4(_9253);\n        vec4 param_16 = vec4(_9339.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9339.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9339.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9339.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9350 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9253)\n        {\n            vec2 _13376 = sum;\n            _13376.y = _13376.y + _9350;\n            sum = _13376;\n        }\n        else\n        {\n            vec2 _13379 = sum;\n            _13379.x = _13379.x + _9350;\n            sum = _13379;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9374 = fa_light_base(param);\n    int param_1 = _9374;\n    int param_2 = _9374 + 1;\n    int param_3 = _9374 + 2;\n    int param_4 = _9374 + 4;\n    vec4 _9396 = fa_light_texel(param_4);\n    int param_5 = _9374 + 5;\n    vec4 _9401 = fa_light_texel(param_5);\n    int param_6 = _9374 + 6;\n    vec4 _9406 = fa_light_texel(param_6);\n    float _9407 = _9406.w;\n    vec3 _9412 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9414 = _9407 < 1.5;\n    bool _9421;\n    if (_9414)\n    {\n        _9421 = dot(normalize(fa_light_texel(param_3).xyz), _9412) >= 0.0;\n    }\n    else\n    {\n        _9421 = _9414;\n    }\n    if (_9421)\n    {\n        return vec3(0.0);\n    }\n    bool _9430 = (_9407 > 0.5) && _9414;\n    float _9434 = _9430 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9437 = _9396.xyz;\n    float _9439 = _9396.w;\n    vec3 _9445 = _9401.xyz;\n    float _9447 = _9401.w;\n    vec3 up = _9445 * (_9447 * _9434);\n    float _9453;\n    if (_9430)\n    {\n        _9453 = (3.1415927410125732421875 * _9439) * _9439;\n    }\n    else\n    {\n        _9453 = (4.0 * _9439) * _9447;\n    }\n    if (_9407 > 1.5)\n    {\n        vec3 _9479 = cross(_9437, -_9412);\n        vec3 perp = _9479;\n        float _9483 = dot(_9479, _9479);\n        vec3 _9486;\n        if (_9483 > 1.0000000133514319600180897396058e-10)\n        {\n            _9486 = perp * inversesqrt(_9483);\n        }\n        else\n        {\n            _9486 = _9445;\n        }\n        perp = _9486;\n        up = _9486 * _9447;\n    }\n    float _9507 = max(_9453, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9517 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9517;\n    vec3 param_10 = n;\n    vec3 param_11 = _9412;\n    vec3 param_12 = _9517;\n    vec3 param_13 = n;\n    vec3 param_14 = _9437 * (_9439 * _9434);\n    vec3 param_15 = _9517;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9548 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9548;\n    vec2 param_21 = _9548 + vec2(64.0, 0.0);\n    vec4 _9558 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9407;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9570 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9570.x) + (((f0 * _9558.x) + ((vec3(f90) - f0) * _9558.y)) * _9570.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9412, _9412)) + _9507) / _9507) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7246 = 1.0 / alpha;\n    return ((2.0 + _7246) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7246)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7281 = max(dot(L.nc, l), 0.0);\n    float _7287 = max(dot(L.nc, h), 0.0);\n    float _7296 = ((_7287 * _7287) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7296) * _7296)) * (0.5 / max(mix((2.0 * _7281) * L.coat_ndv, _7281 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7281)) * _7281;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9607;\n    if (L.sheen_on)\n    {\n        _9607 = L.sheen_scale;\n    }\n    else\n    {\n        _9607 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9607);\n    vec3 _9620 = normalize(l + v);\n    int param = li;\n    vec3 _9631 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9640 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9620), 0.0);\n        float param_3 = _9640;\n        float param_4 = ndv;\n        result += ((L.sheen * _9631) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9640)) * _9640) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9620;\n        float param_8 = max(dot(v, _9620), 0.0);\n        result += (_9631 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7149 = tdh / at;\n    float _7153 = bdh / ab;\n    float _7165 = ((_7149 * _7149) + (_7153 * _7153)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7165) * _7165);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7349 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7353 = max(_7349 * 0.25, 1.0);\n    float _7375 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7379 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7375) * pow(sqrt(max(1.0 - (_7375 * _7375), 0.0)), _7349)) * (_7349 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7379) * pow(sqrt(max(1.0 - (_7379 * _7379), 0.0)), _7353)) * (_7353 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7426 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7439 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7505 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7505) * _7505);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7439 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7426);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7439;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7439 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7426, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7426));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6413 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6416 = _6413.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6416 * _6416, exp2((-9.27999973297119140625) * ndv)) * _6416) + _6413.y)) + _6413.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5848 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5855 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5862 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5868 = dot(bx.xyz, d);\n    float _5872 = dot(by.xyz, d);\n    float _5876 = dot(bz.xyz, d);\n    float _5882;\n    if (_5868 > 9.9999999747524270787835121154785e-07)\n    {\n        _5882 = (1.0 - _5848) / _5868;\n    }\n    else\n    {\n        float _5896;\n        if (_5868 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5896 = ((-1.0) - _5848) / _5868;\n        }\n        else\n        {\n            _5896 = 1000000015047466219876688855040.0;\n        }\n        _5882 = _5896;\n    }\n    float tx = _5882;\n    float _5913;\n    if (_5872 > 9.9999999747524270787835121154785e-07)\n    {\n        _5913 = (1.0 - _5855) / _5872;\n    }\n    else\n    {\n        float _5926;\n        if (_5872 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5926 = ((-1.0) - _5855) / _5872;\n        }\n        else\n        {\n            _5926 = 1000000015047466219876688855040.0;\n        }\n        _5913 = _5926;\n    }\n    float ty = _5913;\n    float _5942;\n    if (_5876 > 9.9999999747524270787835121154785e-07)\n    {\n        _5942 = (1.0 - _5862) / _5876;\n    }\n    else\n    {\n        float _5955;\n        if (_5876 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5955 = ((-1.0) - _5862) / _5876;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0;\n        }\n        _5942 = _5955;\n    }\n    float _5967 = tx;\n    float _5970 = (_5967 > 0.0) ? _5967 : 1000000015047466219876688855040.0;\n    tx = _5970;\n    float _5971 = ty;\n    float _5974 = (_5971 > 0.0) ? _5971 : 1000000015047466219876688855040.0;\n    ty = _5974;\n    float _5984 = min(_5970, min(_5974, (_5942 > 0.0) ? _5942 : 1000000015047466219876688855040.0));\n    if (_5984 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6000 = (fa_world_pos + (d * _5984)) - posw.xyz;\n    vec3 _6005;\n    if (dot(_6000, _6000) > 1.0000000133514319600180897396058e-10)\n    {\n        _6005 = normalize(_6000);\n    }\n    else\n    {\n        _6005 = d;\n    }\n    return _6005;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5681;\n    if (lv == 0)\n    {\n        _5681 = 0.0;\n    }\n    else\n    {\n        _5681 = res + 2.0;\n    }\n    float _5691;\n    if (lv == 0)\n    {\n        _5691 = 0.0;\n    }\n    else\n    {\n        _5691 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5681, _5691)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5737;\n    if (res > 64.5)\n    {\n        _5737 = 5.0;\n    }\n    else\n    {\n        _5737 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5752 = clamp(rough, 0.0, 1.0) * (_5737 - 1.0);\n    int _5759 = int(min(floor(_5752), _5737 - 2.0));\n    float _5764 = _5752 - float(_5759);\n    vec3 param = d;\n    vec2 _5768 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5759;\n    vec2 param_4 = _5768;\n    vec3 _5778 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5764 < 0.00200000009499490261077880859375)\n    {\n        return _5778;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5759 + 1;\n    vec2 param_8 = _5768;\n    return mix(_5778, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5764));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6031 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6035 = _6031 > 0.0005000000237487256526947021484375;\n    bool _6041;\n    if (_6035)\n    {\n        _6041 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6041 = _6035;\n    }\n    if (_6041)\n    {\n        float _6047 = rough * rough;\n        float _6076 = 0.60000002384185791015625 * _6047;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6047)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6076, 0.0500000007450580596923828125 + _6076, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6047 * 0.60000002384185791015625)) * _6031;\n    }\n    vec4 _6140;\n    vec4 _6161;\n    vec4 _6175;\n    vec4 _6189;\n    vec4 _6203;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6031;\n        bool _6130;\n        if (_6035)\n        {\n            _6130 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6130 = _6035;\n        }\n        bool run = _6130;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6140 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6140 = fa_mesh_fs_params[47];\n            }\n            origin = _6140.xy;\n            res = _6140.z;\n            wgt = _6140.w;\n            run = _6140.w > 0.0;\n            if (t == 1)\n            {\n                _6161 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6161 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6175 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6175 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6189 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6189 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6203 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6203 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6161;\n                vec4 param_2 = _6175;\n                vec4 param_3 = _6189;\n                vec4 param_4 = _6203;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6969 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6969, _6969) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6969), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6997;\n            if (L.aniso >= 0.0)\n            {\n                _6997 = L.b;\n            }\n            else\n            {\n                _6997 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6997, v), _6997), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7028 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7028.x) + (vec3(L.f90) * _7028.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7098 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7098.x) + _7098.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7965 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7969 = fa_xm_origin(param_1);\n    vec2 _7975 = (uv * _7965) - vec2(0.5);\n    vec2 _7978 = fract(_7975);\n    vec2 _7981 = floor(_7975);\n    vec2 param_2 = _7965;\n    vec2 param_3 = _7969;\n    vec2 param_4 = _7981;\n    vec2 param_5 = _7965;\n    vec2 param_6 = _7969;\n    vec2 param_7 = _7981 + vec2(1.0, 0.0);\n    vec2 param_8 = _7965;\n    vec2 param_9 = _7969;\n    vec2 param_10 = _7981 + vec2(0.0, 1.0);\n    vec2 param_11 = _7965;\n    vec2 param_12 = _7969;\n    vec2 param_13 = _7981 + vec2(1.0);\n    vec3 _8023 = vec3(_7978.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8023), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8023), vec3(_7978.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8042 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8046 = clamp(lod, 0.0, _8042);\n    int _8050 = int(floor(_8046));\n    int param = _8050;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8060 = float(_8050);\n    float _8061 = _8046 - _8060;\n    bool _8063 = _8061 > 0.001000000047497451305389404296875;\n    bool _8070;\n    if (_8063)\n    {\n        _8070 = _8060 < _8042;\n    }\n    else\n    {\n        _8070 = _8063;\n    }\n    if (_8070)\n    {\n        int param_2 = _8050 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8061));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8096 = fa_env_brdf(param, param_1);\n    vec3 _8120 = ((vec3(1.0) - clamp((f0 * _8096.x) + (vec3(f90) * _8096.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8120;\n    float _8126 = max(s.thickness, 0.0);\n    bool _8131 = _8126 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8131)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8126);\n    }\n    bool _8156 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8162;\n    if (_8156)\n    {\n        _8162 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8162 = _8156;\n    }\n    bool _8169;\n    if (!_8162)\n    {\n        _8169 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8169 = _8162;\n    }\n    if (_8169)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8184 = vec4(fa_world_pos, 1.0);\n    float _8189 = dot(fa_mesh_fs_params[28], _8184);\n    vec2 uv0 = vec2(0.5);\n    if (_8189 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8207 = vec2(dot(fa_mesh_fs_params[26], _8184), dot(fa_mesh_fs_params[27], _8184)) / vec2(_8189);\n        float _8215;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8215 = (_8207.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8215 = 0.5 - (_8207.y * 0.5);\n        }\n        uv0 = vec2((_8207.x * 0.5) + 0.5, _8215);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8236 = fa_xm_size(param_2);\n        vec2 _8244 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8236);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8244), 0).w > 0.5)\n        {\n            int _8264 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8287 = abs(dx) > _8264;\n                    bool _8295;\n                    if (!_8287)\n                    {\n                        _8295 = abs(dy) > _8264;\n                    }\n                    else\n                    {\n                        _8295 = _8287;\n                    }\n                    if (_8295)\n                    {\n                        continue;\n                    }\n                    vec4 _8316 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8244 + vec2(float(dx), float(dy)), vec2(0.0), _8236 - vec2(1.0))), 0);\n                    if (_8316.w > 0.5)\n                    {\n                        acc += _8316.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8120 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8131)\n    {\n        vec4 _8364 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8126), 1.0);\n        float _8369 = dot(fa_mesh_fs_params[28], _8364);\n        uv = vec2(0.5);\n        if (_8369 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8386 = vec2(dot(fa_mesh_fs_params[26], _8364), dot(fa_mesh_fs_params[27], _8364)) / vec2(_8369);\n            float _8394;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8394 = (_8386.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8394 = 0.5 - (_8386.y * 0.5);\n            }\n            uv = vec2((_8386.x * 0.5) + 0.5, _8394);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4831 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4834;\n            if (_4831 == 0)\n            {\n                _4834 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4842;\n                if (_4831 == 1)\n                {\n                    _4842 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4850;\n                    if (_4831 == 2)\n                    {\n                        _4850 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4858;\n                        if (_4831 == 3)\n                        {\n                            _4858 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4868 = bvec3(_4831 == 4);\n                            _4858 = vec3(_4868.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4868.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4868.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4850 = _4858;\n                    }\n                    _4842 = _4850;\n                }\n                _4834 = _4842;\n            }\n            paint = mix(_4834, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4890 = int(fa_shadows[25].x + 0.5);\n    float _4900 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4903 = _4890 > 0;\n    bool _4912;\n    if (_4903)\n    {\n        int param = _4890 - 1;\n        _4912 = _4900 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4912 = _4903;\n    }\n    if (_4912)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4916 = _4890 > 1;\n        bool _4923;\n        if (_4916)\n        {\n            _4923 = _4900 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4923 = _4916;\n        }\n        if (_4923)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4927 = _4890 > 2;\n        bool _4934;\n        if (_4927)\n        {\n            _4934 = _4900 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4934 = _4927;\n        }\n        if (_4934)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4938 = _4890 > 3;\n        bool _4945;\n        if (_4938)\n        {\n            _4945 = _4900 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4945 = _4938;\n        }\n        if (_4945)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9763 = ivec2(frag) & ivec2(3);\n    int _9766 = _9763.x;\n    int _9769 = _9763.y;\n    int _9770 = _9769 & 1;\n    int _9783 = _9769 >> 1;\n    return (float((4 * ((2 * ((_9766 & 1) ^ _9770)) + _9770)) + ((2 * ((_9766 >> 1) ^ _9783)) + _9783)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9806 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9806)\n    {\n        vec3 param = c;\n        vec3 _9811 = fa_linear_to_srgb(param);\n        c = _9811;\n    }\n    float _9816 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9821;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9831;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9831 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9831 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9831, 0.0);\n        _9821 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9821 = 0.5;\n    }\n    c = floor((c * _9816) + vec3(_9821)) / vec3(_9816);\n    if (_9806)\n    {\n        vec3 param_2 = c;\n        vec3 _9861 = fa_srgb_to_linear(param_2);\n        c = _9861;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12573 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12573 = -_12573;\n    }\n    vec2 param = fa_uv;\n    vec2 _11676 = fa_retro_uv(param);\n    bool _11683 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11691;\n    if (_11683)\n    {\n        _11691 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11691 = _11683;\n    }\n    vec4 _11692;\n    if (_11691)\n    {\n        _11692 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11692 = fa_mesh_fs_params[0];\n    }\n    vec3 _11704 = normalize(_11692.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12573, fa_world_tangent, _11676, fa_vertex_color, _11704, gl_FrontFacing);\n    Surface _11712 = fa_standard_surface(param_2);\n    vec3 _12604 = _11712.albedo;\n    float _12605 = _11712.alpha;\n    vec3 _12606 = _11712.normal;\n    float _12607 = _11712.metallic;\n    float _12608 = _11712.roughness;\n    float _12609 = _11712.occlusion;\n    vec3 _12610 = _11712.emission;\n    float _12611 = _11712.clearcoat;\n    float _12612 = _11712.clearcoat_roughness;\n    vec3 _12613 = _11712.sheen_color;\n    float _12614 = _11712.sheen_roughness;\n    float _12615 = _11712.anisotropy;\n    float _12616 = _11712.anisotropy_rotation;\n    float _12617 = _11712.specular;\n    float _12618 = _11712.ior;\n    vec3 _12619 = _11712.specular_color;\n    float _12620 = _11712.transmission;\n    float _12621 = _11712.thickness;\n    vec3 _12622 = _11712.attenuation_color;\n    float _12623 = _11712.attenuation_distance;\n    float _12624 = _11712.hair;\n    float _12625 = _11712.hair_shift;\n    float _12626 = _11712.hair_secondary_shift;\n    vec3 _12627 = _11712.hair_secondary_color;\n    float _12628 = _11712.hair_wrap;\n    vec2 _12629 = _11712.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12573, fa_world_tangent, _11676, fa_vertex_color, _11704, gl_FrontFacing);\n    Surface param_4 = _11712;\n    surface(param_3, param_4);\n    _12604 = param_4.albedo;\n    _12605 = param_4.alpha;\n    _12606 = param_4.normal;\n    _12607 = param_4.metallic;\n    _12608 = param_4.roughness;\n    _12609 = param_4.occlusion;\n    _12610 = param_4.emission;\n    _12611 = param_4.clearcoat;\n    _12612 = param_4.clearcoat_roughness;\n    _12613 = param_4.sheen_color;\n    _12614 = param_4.sheen_roughness;\n    _12615 = param_4.anisotropy;\n    _12616 = param_4.anisotropy_rotation;\n    _12617 = param_4.specular;\n    _12618 = param_4.ior;\n    _12619 = param_4.specular_color;\n    _12620 = param_4.transmission;\n    _12621 = param_4.thickness;\n    _12622 = param_4.attenuation_color;\n    _12623 = param_4.attenuation_distance;\n    _12624 = param_4.hair;\n    _12625 = param_4.hair_shift;\n    _12626 = param_4.hair_secondary_shift;\n    _12627 = param_4.hair_secondary_color;\n    _12628 = param_4.hair_wrap;\n    _12629 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12573;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12604 = param_7;\n    _12606 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12604, _12605, _12606, _12607, _12608, _12609, _12610, _12611, _12612, _12613, _12614, _12615, _12616, _12617, _12618, _12619, _12620, _12621, _12622, _12623, _12624, _12625, _12626, _12627, _12628, _12629);\n        vec3 param_10 = _12573;\n        fa_apply_weather(param_9, param_10);\n        _12604 = param_9.albedo;\n        _12605 = param_9.alpha;\n        _12606 = param_9.normal;\n        _12607 = param_9.metallic;\n        _12608 = param_9.roughness;\n        _12609 = param_9.occlusion;\n        _12610 = param_9.emission;\n        _12611 = param_9.clearcoat;\n        _12612 = param_9.clearcoat_roughness;\n        _12613 = param_9.sheen_color;\n        _12614 = param_9.sheen_roughness;\n        _12615 = param_9.anisotropy;\n        _12616 = param_9.anisotropy_rotation;\n        _12617 = param_9.specular;\n        _12618 = param_9.ior;\n        _12619 = param_9.specular_color;\n        _12620 = param_9.transmission;\n        _12621 = param_9.thickness;\n        _12622 = param_9.attenuation_color;\n        _12623 = param_9.attenuation_distance;\n        _12624 = param_9.hair;\n        _12625 = param_9.hair_shift;\n        _12626 = param_9.hair_secondary_shift;\n        _12627 = param_9.hair_secondary_color;\n        _12628 = param_9.hair_wrap;\n        _12629 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12604;\n    }\n    else\n    {\n        vec3 _11764 = normalize(_12606);\n        float _11771 = clamp(_12607, 0.0, 1.0);\n        float _11775 = clamp(_12608, 0.0500000007450580596923828125, 1.0);\n        float _11779 = _11775 * _11775;\n        float _11783 = _11779 * _11779;\n        float _11788 = max(dot(_11764, _11704), 9.9999997473787516355514526367188e-05);\n        float _11794 = 1.0 - _11771;\n        float _11795 = clamp(_12620, 0.0, 1.0) * _11794;\n        vec3 _11804 = (_12604 * _11794) * (1.0 - _11795);\n        vec3 _11811 = mix(vec3(0.039999999105930328369140625), _12604, vec3(_11771));\n        vec3 f0 = _11811;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _12573, fa_world_tangent, _11676, fa_vertex_color, _11704, gl_FrontFacing);\n        Surface param_12 = Surface(_12604, _12605, _12606, _12607, _12608, _12609, _12610, _12611, _12612, _12613, _12614, _12615, _12616, _12617, _12618, _12619, _12620, _12621, _12622, _12623, _12624, _12625, _12626, _12627, _12628, _12629);\n        vec3 param_13 = _11764;\n        vec3 param_14 = _11704;\n        float param_15 = _11771;\n        float param_16 = _11775;\n        vec3 param_17 = _11811;\n        FaLayers _11827 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11764;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11804) * _12609;\n        if (_11827.on)\n        {\n            lit *= _11827.base_scale;\n        }\n        int _11849 = fa_cl_ndir + fa_cl_local;\n        vec3 _11902;\n        float _11973;\n        for (int ln = 0; ln < _11849; ln++)\n        {\n            int param_19 = ln;\n            int _11862 = fa_cl_light(param_19);\n            int param_20 = _11862;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _12573;\n            bool _11875 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11882;\n            if (_11875)\n            {\n                int param_21 = _11862;\n                _11882 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11882 = _11875;\n            }\n            if (_11882)\n            {\n                int param_22 = _11862;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _12573;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _11901;\n            if (_11827.on)\n            {\n                _11901 = _11827.coat > 0.0;\n            }\n            else\n            {\n                _11901 = _11827.on;\n            }\n            if (_11901)\n            {\n                _11902 = _11827.nc;\n            }\n            else\n            {\n                _11902 = _11764;\n            }\n            bool _11922;\n            if (!_11875)\n            {\n                _11922 = _11827.on && _11827.hair_on;\n            }\n            else\n            {\n                _11922 = _11875;\n            }\n            int param_25 = _11862;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _11764;\n            vec3 param_29 = _11902;\n            bool param_30 = _11922;\n            LightSample _11937 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _11944 = dot(_11764, _11937.direction);\n            float _11945 = max(_11944, 0.0);\n            float _11951 = _11937.attenuation * _11937.shadow;\n            vec3 _11956 = normalize(_11937.direction + _11704);\n            float _11961 = max(dot(_11764, _11956), 0.0);\n            float _11966 = max(dot(_11704, _11956), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11827.on)\n                {\n                    _11973 = _11827.f90;\n                }\n                else\n                {\n                    _11973 = 1.0;\n                }\n                int param_31 = _11862;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _11764;\n                vec3 param_34 = _11704;\n                vec3 param_35 = _11804;\n                vec3 param_36 = f0;\n                float param_37 = _11973;\n                float param_38 = _11775;\n                float param_39 = _11788;\n                float param_40 = _11951;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_11827.on)\n                {\n                    FaLayers param_41 = _11827;\n                    vec3 param_42 = area;\n                    int param_43 = _11862;\n                    vec3 param_44 = _11764;\n                    vec3 param_45 = _11704;\n                    vec3 param_46 = _11937.direction;\n                    float param_47 = _11788;\n                    float param_48 = _11951;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11827.on)\n                {\n                    FaLayers param_49 = _11827;\n                    vec3 param_50 = _11804;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _11764;\n                    vec3 param_53 = _11704;\n                    vec3 param_54 = _11937.direction;\n                    vec3 param_55 = _11956;\n                    float param_56 = _11945;\n                    float param_57 = _11788;\n                    float param_58 = _11961;\n                    float param_59 = _11966;\n                    float param_60 = _11779;\n                    float param_61 = _11783;\n                    int param_62 = _11862;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _11951));\n                }\n                else\n                {\n                    float _12075 = ((_11961 * _11961) * (_11783 - 1.0)) + 1.0;\n                    int param_63 = _11862;\n                    lit += (((_11804 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11966, 5.0))) * (((_11783 / ((3.1415927410125732421875 * _12075) * _12075)) * (0.5 / max(mix((2.0 * _11945) * _11788, _11945 + _11788, _11779), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11945))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_11945 * _11951));\n                }\n            }\n            if (_11875 && (!fa_light_is_area))\n            {\n                float _12143 = clamp(-_11944, 0.0, 1.0);\n                if (_12143 > 0.0)\n                {\n                    int param_64 = _11862;\n                    lit += (((_11804 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_11951 * _12143) * pow(clamp(dot(_11704, -_11937.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _11827;\n        vec3 param_66 = _11764;\n        vec3 param_67 = _11704;\n        vec3 param_68 = f0;\n        float param_69 = _11775;\n        float param_70 = _12609;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_11795 > 0.0)\n        {\n            float _12204;\n            if (_11827.on)\n            {\n                _12204 = _11827.f90;\n            }\n            else\n            {\n                _12204 = 1.0;\n            }\n            float _12212;\n            if (_11827.on)\n            {\n                _12212 = _11827.base_scale;\n            }\n            else\n            {\n                _12212 = 1.0;\n            }\n            Surface param_71 = Surface(_12604, _12605, _12606, _12607, _12608, _12609, _12610, _12611, _12612, _12613, _12614, _12615, _12616, _12617, _12618, _12619, _12620, _12621, _12622, _12623, _12624, _12625, _12626, _12627, _12628, _12629);\n            vec3 param_72 = _11764;\n            vec3 param_73 = _11704;\n            float param_74 = _11775;\n            vec3 param_75 = f0;\n            float param_76 = _12204;\n            float param_77 = _12212;\n            float param_78 = _11795;\n            float param_79 = fa_tr_blend;\n            vec3 _12236 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _12236;\n        }\n        result = lit;\n    }\n    vec3 _12243 = result;\n    vec3 _12244 = _12243 + _12610;\n    result = _12244;\n    vec3 param_80 = _12244;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _12253 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12260;\n    if (!_12253)\n    {\n        _12260 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12260 = _12253;\n    }\n    if (_12260)\n    {\n        bool _12276;\n        if (_11683)\n        {\n            _12276 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12276 = _11683;\n        }\n        vec4 _12277;\n        if (_12276)\n        {\n            _12277 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12277 = fa_mesh_fs_params[0];\n        }\n        vec3 _12287 = fa_world_pos - _12277.xyz;\n        float _12293 = dot(_12287, fa_mesh_fs_params[9].xyz);\n        bool _12297 = fa_mesh_fs_params[9].w > 0.5;\n        float _12298;\n        if (_12297)\n        {\n            _12298 = _12293;\n        }\n        else\n        {\n            _12298 = length(_12287);\n        }\n        float _12310 = _12298 - fa_mesh_fs_params[8].x;\n        if (_12310 > 0.0)\n        {\n            float _12319 = fa_mesh_fs_params[7].w * _12310;\n            float tau = _12319 * _12319;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12335;\n                if (_12297)\n                {\n                    _12335 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12293);\n                }\n                else\n                {\n                    bool _12355;\n                    if (_11683)\n                    {\n                        _12355 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12355 = _11683;\n                    }\n                    vec4 _12356;\n                    if (_12355)\n                    {\n                        _12356 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12356 = fa_mesh_fs_params[0];\n                    }\n                    _12335 = _12356.y;\n                }\n                float _12375 = mix(_12335, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12298, 0.0, 1.0));\n                float _12379 = fa_world_pos.y - _12375;\n                float _12384 = _12375 - fa_mesh_fs_params[8].z;\n                float _12389 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12392 = _12384 <= 0.0;\n                bool _12393 = !_12392;\n                bool _12399;\n                if (_12393)\n                {\n                    _12399 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12399 = _12392;\n                }\n                float _12400;\n                if (_12399)\n                {\n                    _12400 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12400 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12384, 80.0));\n                }\n                bool _12427;\n                if (_12393)\n                {\n                    _12427 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12427 = _12392;\n                }\n                float _12428;\n                if (_12427)\n                {\n                    _12428 = fa_mesh_fs_params[8].y * _12384;\n                }\n                else\n                {\n                    _12428 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12384, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12453 = _12389 <= 0.0;\n                bool _12460;\n                if (!_12453)\n                {\n                    _12460 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12460 = _12453;\n                }\n                float _12461;\n                if (_12460)\n                {\n                    _12461 = fa_mesh_fs_params[8].y * _12389;\n                }\n                else\n                {\n                    _12461 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12389, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12488;\n                if (abs(_12379) < 0.001000000047497451305389404296875)\n                {\n                    _12488 = _12400;\n                }\n                else\n                {\n                    _12488 = (_12461 - _12428) / _12379;\n                }\n                tau += (_12310 * max(_12488, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12298 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12541 = 1.0 - fa_tr_blend;\n        result /= vec3(_12541);\n        _12605 *= _12541;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _12558 = fa_retro_depth(param_82);\n        result = _12558;\n    }\n    fa_frag_color = vec4(result, _12605);\n}\n\n",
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
            "inst_name": "_170",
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
            "inst_name": "_848",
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
            "inst_name": "_2547",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _354 = int(fa_skin[0].y);\n    return (_354 == (-2)) ? fa_anim_header : _354;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _364 = fa_morph_header();\n    if (_364 < 0)\n    {\n        return;\n    }\n    int param = _364;\n    vec4 _373 = fa_pal_texel(param);\n    int _379 = min(int(_373.x), 64);\n    int _383 = int(_373.y);\n    int _388 = max(int(_373.z), 1);\n    int _392 = int(_373.w);\n    int _395 = _392 & 1;\n    int _396 = 1 + _395;\n    int _400 = _396 + ((_392 >> 1) & 1);\n    if (gl_VertexID >= _383)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _440;\n    for (int i = 0; i < _379; i++)\n    {\n        int param_1 = (_364 + 1) + (i >> 1);\n        vec4 _435 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _440 = _435.xy;\n        }\n        else\n        {\n            _440 = _435.zw;\n        }\n        int _458 = ((int(_440.x) * _383) + gl_VertexID) * _400;\n        int param_2 = _458;\n        int param_3 = _388;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _440.y);\n        if (shading)\n        {\n            if (_395 != 0)\n            {\n                int param_4 = _458 + 1;\n                int param_5 = _388;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _440.y);\n            }\n            if ((_392 & 2) != 0)\n            {\n                int param_6 = _458 + _396;\n                int param_7 = _388;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _440.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _517 = tangent;\n    vec3 _519 = _517.xyz + dt;\n    tangent.x = _519.x;\n    tangent.y = _519.y;\n    tangent.z = _519.z;\n    bool _533;\n    if (shading)\n    {\n        _533 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _533 = shading;\n    }\n    if (_533)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_392 & 2) != 0)\n        {\n            vec4 _549 = tangent;\n            vec4 _551 = tangent;\n            vec4 _556 = tangent;\n            vec3 _558 = _556.xyz * inversesqrt(max(dot(_549.xyz, _551.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _558.x;\n            tangent.y = _558.y;\n            tangent.z = _558.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _236 = cross(model[1].xyz, model[2].xyz);\n    float _240 = (dot(model[0].xyz, _236) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_236 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _240, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _240), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _590 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _750 = _590.uv;\n    VertexData param_6 = _590;\n    vertex(param_6);\n    _750 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _621 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _621;\n    vec4 param_7 = _621;\n    vec4 _624 = fa_retro_snap(param_7);\n    clip = _624;\n    vec2 param_8 = _750;\n    vec4 param_9 = _624;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_200",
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
            "inst_name": "_351",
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
            "inst_name": "_848",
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
            "inst_name": "_2547",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _328 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _328) & 65535u);\n    return float((weights[i >> 1] >> _328) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _375 = int(fa_skin[1].x);\n    if (_375 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _392 = uintBitsToFloat(weights[i]);\n            int _405 = base + ((int(joints[i]) + ((_392 < 0.0) ? 256 : 0)) * 3);\n            float _408 = abs(_392);\n            int param = _405;\n            r0 += (fa_pal_texel(param) * _408);\n            int param_1 = _405 + 1;\n            r1 += (fa_pal_texel(param_1) * _408);\n            int param_2 = _405 + 2;\n            r2 += (fa_pal_texel(param_2) * _408);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _375)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _459 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_459 == 0.0)\n            {\n                break;\n            }\n            int _470 = base + (param_6 * 3);\n            total += _459;\n            int param_7 = _470;\n            r0 += (fa_pal_texel(param_7) * _459);\n            int param_8 = _470 + 1;\n            r1 += (fa_pal_texel(param_8) * _459);\n            int param_9 = _470 + 2;\n            r2 += (fa_pal_texel(param_9) * _459);\n        }\n        if ((_375 < 8) && (total > 0.0))\n        {\n            vec4 _508 = vec4(total);\n            r0 /= _508;\n            r1 /= _508;\n            r2 /= _508;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _582 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _582.uv;\n    VertexData param_6 = _582;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _613 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _613;\n    vec4 param_7 = _613;\n    vec4 _616 = fa_retro_snap(param_7);\n    clip = _616;\n    vec2 param_8 = _737;\n    vec4 param_9 = _616;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _698 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _698;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_189",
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
            "inst_name": "_362",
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
            "inst_name": "_848",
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
            "inst_name": "_2547",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _613 = int(fa_skin[0].y);\n    return (_613 == (-2)) ? fa_anim_header : _613;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _623 = fa_morph_header();\n    if (_623 < 0)\n    {\n        return;\n    }\n    int param = _623;\n    vec4 _632 = fa_pal_texel(param);\n    int _638 = min(int(_632.x), 64);\n    int _642 = int(_632.y);\n    int _647 = max(int(_632.z), 1);\n    int _651 = int(_632.w);\n    int _654 = _651 & 1;\n    int _655 = 1 + _654;\n    int _659 = _655 + ((_651 >> 1) & 1);\n    if (gl_VertexID >= _642)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _699;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (_623 + 1) + (i >> 1);\n        vec4 _694 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _699 = _694.xy;\n        }\n        else\n        {\n            _699 = _694.zw;\n        }\n        int _717 = ((int(_699.x) * _642) + gl_VertexID) * _659;\n        int param_2 = _717;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _699.y);\n        if (shading)\n        {\n            if (_654 != 0)\n            {\n                int param_4 = _717 + 1;\n                int param_5 = _647;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _699.y);\n            }\n            if ((_651 & 2) != 0)\n            {\n                int param_6 = _717 + _655;\n                int param_7 = _647;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _699.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _776 = tangent;\n    vec3 _778 = _776.xyz + dt;\n    tangent.x = _778.x;\n    tangent.y = _778.y;\n    tangent.z = _778.z;\n    bool _792;\n    if (shading)\n    {\n        _792 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _792 = shading;\n    }\n    if (_792)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_651 & 2) != 0)\n        {\n            vec4 _808 = tangent;\n            vec4 _810 = tangent;\n            vec4 _815 = tangent;\n            vec3 _817 = _815.xyz * inversesqrt(max(dot(_808.xyz, _810.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _817.x;\n            tangent.y = _817.y;\n            tangent.z = _817.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _849 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1019 = _849.uv;\n    VertexData param_6 = _849;\n    vertex(param_6);\n    _1019 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _880 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _880;\n    vec4 param_7 = _880;\n    vec4 _883 = fa_retro_snap(param_7);\n    clip = _883;\n    vec2 param_8 = _1019;\n    vec4 param_9 = _883;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _985 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _985;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_215",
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
            "inst_name": "_388",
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
            "inst_name": "_848",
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
            "inst_name": "_2547",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _635 = _379.uv;\n    VertexData param_6 = _379;\n    vertex(param_6);\n    _635 = param_6.uv;\n    mat4 _387 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _394 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _413 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _394;\n    vec4 clip = _413;\n    vec4 param_7 = _413;\n    vec4 _419 = fa_retro_snap(param_7);\n    clip = _419;\n    vec2 param_8 = _635;\n    vec4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_387 * _394).z;\n    fa_pre_r0 = vec3(_387[0].x, _387[1].x, _387[2].x);\n    fa_pre_r1 = vec3(_387[0].y, _387[1].y, _387[2].y);\n    fa_pre_r2 = vec3(_387[0].z, _387[1].z, _387[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_364)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _394).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    vec4 _274 = (_973 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _916 = i.world_normal;\n    vec2 _939 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = fa_mesh_fs_params[20].x;\n    float _922 = fa_mesh_fs_params[20].y;\n    float _925 = fa_mesh_fs_params[20].z;\n    float _924 = fa_mesh_fs_params[21].w;\n    float _927 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _916, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _921, _922, fa_mesh_fs_params[21].xyz, _924, _925, fa_mesh_fs_params[20].w, _927, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _939);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _787 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_193",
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
            "inst_name": "_360",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _381 = int(fa_skin[0].y);\n    return (_381 == (-2)) ? fa_anim_header : _381;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = fa_morph_header();\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n    bool _560;\n    if (shading)\n    {\n        _560 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _560 = shading;\n    }\n    if (_560)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_419 & 2) != 0)\n        {\n            vec4 _576 = tangent;\n            vec4 _578 = tangent;\n            vec4 _583 = tangent;\n            vec3 _585 = _583.xyz * inversesqrt(max(dot(_576.xyz, _578.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _585.x;\n            tangent.y = _585.y;\n            tangent.z = _585.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _612 = fa_pal_texel(param);\n    int _617 = min(int(_612.x), 64);\n    int _621 = int(_612.y);\n    int _626 = max(int(_612.z), 1);\n    int _630 = int(_612.w);\n    int _638 = (1 + (_630 & 1)) + ((_630 >> 1) & 1);\n    if (gl_VertexID >= _621)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _669;\n    for (int i = 0; i < _617; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _664 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _669 = _664.xy;\n        }\n        else\n        {\n            _669 = _664.zw;\n        }\n        int param_2 = ((int(_669.x) * _621) + gl_VertexID) * _638;\n        int param_3 = _626;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _669.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _705 = int(fa_skin[0].z);\n    int hp = _705;\n    if (_705 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _818;\n    if (has_prev)\n    {\n        _818 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _818 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1111 = _833.uv;\n    VertexData param_6 = _833;\n    vertex(param_6);\n    _1111 = param_6.uv;\n    mat4 _841 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _848 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _867 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _848;\n    vec4 clip = _867;\n    vec4 param_7 = _867;\n    vec4 _873 = fa_retro_snap(param_7);\n    clip = _873;\n    vec2 param_8 = _1111;\n    vec4 param_9 = _873;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_841 * _848).z;\n    fa_pre_r0 = vec3(_841[0].x, _841[1].x, _841[2].x);\n    fa_pre_r1 = vec3(_841[0].y, _841[1].y, _841[2].y);\n    fa_pre_r2 = vec3(_841[0].z, _841[1].z, _841[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_818)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _848).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_228",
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
            "inst_name": "_378",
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
            "inst_name": "_814",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _404 = int(fa_skin[1].x);\n    if (_404 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _421 = uintBitsToFloat(weights[i]);\n            int _434 = base + ((int(joints[i]) + ((_421 < 0.0) ? 256 : 0)) * 3);\n            float _437 = abs(_421);\n            int param = _434;\n            r0 += (fa_pal_texel(param) * _437);\n            int param_1 = _434 + 1;\n            r1 += (fa_pal_texel(param_1) * _437);\n            int param_2 = _434 + 2;\n            r2 += (fa_pal_texel(param_2) * _437);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _404)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _488 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_488 == 0.0)\n            {\n                break;\n            }\n            int _499 = base + (param_6 * 3);\n            total += _488;\n            int param_7 = _499;\n            r0 += (fa_pal_texel(param_7) * _488);\n            int param_8 = _499 + 1;\n            r1 += (fa_pal_texel(param_8) * _488);\n            int param_9 = _499 + 2;\n            r2 += (fa_pal_texel(param_9) * _488);\n        }\n        if ((_404 < 8) && (total > 0.0))\n        {\n            vec4 _537 = vec4(total);\n            r0 /= _537;\n            r1 /= _537;\n            r2 /= _537;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _622 = int(fa_skin[1].x);\n    if (_622 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _639 = uintBitsToFloat(weights[i]);\n            int _651 = base + ((int(joints[i]) + ((_639 < 0.0) ? 256 : 0)) * 3);\n            float _654 = abs(_639);\n            int param = _651;\n            r0 += (fa_prev_pal_texel(param) * _654);\n            int param_1 = _651 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _654);\n            int param_2 = _651 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _654);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _622)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _705 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_705 == 0.0)\n            {\n                break;\n            }\n            int _716 = base + (param_6 * 3);\n            total += _705;\n            int param_7 = _716;\n            r0 += (fa_prev_pal_texel(param_7) * _705);\n            int param_8 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _705);\n            int param_9 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _705);\n        }\n        if ((_622 < 8) && (total > 0.0))\n        {\n            vec4 _754 = vec4(total);\n            r0 /= _754;\n            r1 /= _754;\n            r2 /= _754;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _876;\n    if (has_prev)\n    {\n        _876 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _876 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _891 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1173 = _891.uv;\n    VertexData param_6 = _891;\n    vertex(param_6);\n    _1173 = param_6.uv;\n    mat4 _899 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _906 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _925 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _906;\n    vec4 clip = _925;\n    vec4 param_7 = _925;\n    vec4 _931 = fa_retro_snap(param_7);\n    clip = _931;\n    vec2 param_8 = _1173;\n    vec4 param_9 = _931;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_899 * _906).z;\n    fa_pre_r0 = vec3(_899[0].x, _899[1].x, _899[2].x);\n    fa_pre_r1 = vec3(_899[0].y, _899[1].y, _899[2].y);\n    fa_pre_r2 = vec3(_899[0].z, _899[1].z, _899[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_876)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _906).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_220",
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
            "inst_name": "_392",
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
            "inst_name": "_872",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _864 = int(fa_skin[0].y);\n    return (_864 == (-2)) ? fa_anim_header : _864;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _874 = fa_morph_header();\n    if (_874 < 0)\n    {\n        return;\n    }\n    int param = _874;\n    vec4 _883 = fa_pal_texel(param);\n    int _889 = min(int(_883.x), 64);\n    int _893 = int(_883.y);\n    int _898 = max(int(_883.z), 1);\n    int _902 = int(_883.w);\n    int _905 = _902 & 1;\n    int _906 = 1 + _905;\n    int _910 = _906 + ((_902 >> 1) & 1);\n    if (gl_VertexID >= _893)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _950;\n    for (int i = 0; i < _889; i++)\n    {\n        int param_1 = (_874 + 1) + (i >> 1);\n        vec4 _945 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _950 = _945.xy;\n        }\n        else\n        {\n            _950 = _945.zw;\n        }\n        int _968 = ((int(_950.x) * _893) + gl_VertexID) * _910;\n        int param_2 = _968;\n        int param_3 = _898;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _950.y);\n        if (shading)\n        {\n            if (_905 != 0)\n            {\n                int param_4 = _968 + 1;\n                int param_5 = _898;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _950.y);\n            }\n            if ((_902 & 2) != 0)\n            {\n                int param_6 = _968 + _906;\n                int param_7 = _898;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _950.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1027 = tangent;\n    vec3 _1029 = _1027.xyz + dt;\n    tangent.x = _1029.x;\n    tangent.y = _1029.y;\n    tangent.z = _1029.z;\n    bool _1043;\n    if (shading)\n    {\n        _1043 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1043 = shading;\n    }\n    if (_1043)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_902 & 2) != 0)\n        {\n            vec4 _1059 = tangent;\n            vec4 _1061 = tangent;\n            vec4 _1066 = tangent;\n            vec3 _1068 = _1066.xyz * inversesqrt(max(dot(_1059.xyz, _1061.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1068.x;\n            tangent.y = _1068.y;\n            tangent.z = _1068.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _435 = int(fa_skin[1].x);\n    if (_435 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _452 = uintBitsToFloat(weights[i]);\n            int _465 = base + ((int(joints[i]) + ((_452 < 0.0) ? 256 : 0)) * 3);\n            float _468 = abs(_452);\n            int param = _465;\n            r0 += (fa_pal_texel(param) * _468);\n            int param_1 = _465 + 1;\n            r1 += (fa_pal_texel(param_1) * _468);\n            int param_2 = _465 + 2;\n            r2 += (fa_pal_texel(param_2) * _468);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _435)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _519 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_519 == 0.0)\n            {\n                break;\n            }\n            int _530 = base + (param_6 * 3);\n            total += _519;\n            int param_7 = _530;\n            r0 += (fa_pal_texel(param_7) * _519);\n            int param_8 = _530 + 1;\n            r1 += (fa_pal_texel(param_8) * _519);\n            int param_9 = _530 + 2;\n            r2 += (fa_pal_texel(param_9) * _519);\n        }\n        if ((_435 < 8) && (total > 0.0))\n        {\n            vec4 _568 = vec4(total);\n            r0 /= _568;\n            r1 /= _568;\n            r2 /= _568;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _287 = cross(model[1].xyz, model[2].xyz);\n    float _291 = (dot(model[0].xyz, _287) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_287 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _291, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _291), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _653 = int(fa_skin[1].x);\n    if (_653 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _670 = uintBitsToFloat(weights[i]);\n            int _682 = base + ((int(joints[i]) + ((_670 < 0.0) ? 256 : 0)) * 3);\n            float _685 = abs(_670);\n            int param = _682;\n            r0 += (fa_prev_pal_texel(param) * _685);\n            int param_1 = _682 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _685);\n            int param_2 = _682 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _685);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _653)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _736 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_736 == 0.0)\n            {\n                break;\n            }\n            int _747 = base + (param_6 * 3);\n            total += _736;\n            int param_7 = _747;\n            r0 += (fa_prev_pal_texel(param_7) * _736);\n            int param_8 = _747 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _736);\n            int param_9 = _747 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _736);\n        }\n        if ((_653 < 8) && (total > 0.0))\n        {\n            vec4 _785 = vec4(total);\n            r0 /= _785;\n            r1 /= _785;\n            r2 /= _785;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1095 = fa_pal_texel(param);\n    int _1100 = min(int(_1095.x), 64);\n    int _1104 = int(_1095.y);\n    int _1109 = max(int(_1095.z), 1);\n    int _1113 = int(_1095.w);\n    int _1121 = (1 + (_1113 & 1)) + ((_1113 >> 1) & 1);\n    if (gl_VertexID >= _1104)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1152;\n    for (int i = 0; i < _1100; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1147 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1152 = _1147.xy;\n        }\n        else\n        {\n            _1152 = _1147.zw;\n        }\n        int param_2 = ((int(_1152.x) * _1104) + gl_VertexID) * _1121;\n        int param_3 = _1109;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1152.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1188 = int(fa_skin[0].z);\n    int hp = _1188;\n    if (_1188 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1490 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1490) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1296;\n    if (has_prev)\n    {\n        _1296 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1296 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1311 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1610 = _1311.uv;\n    VertexData param_6 = _1311;\n    vertex(param_6);\n    _1610 = param_6.uv;\n    mat4 _1319 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1326 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1345 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1326;\n    vec4 clip = _1345;\n    vec4 param_7 = _1345;\n    vec4 _1351 = fa_retro_snap(param_7);\n    clip = _1351;\n    vec2 param_8 = _1610;\n    vec4 param_9 = _1351;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1319 * _1326).z;\n    fa_pre_r0 = vec3(_1319[0].x, _1319[1].x, _1319[2].x);\n    fa_pre_r1 = vec3(_1319[0].y, _1319[1].y, _1319[2].y);\n    fa_pre_r2 = vec3(_1319[0].z, _1319[1].z, _1319[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1296)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1326).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1572 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1572;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_251",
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
            "inst_name": "_423",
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
            "inst_name": "_1292",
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
            "inst_name": "_199",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _277 = int(fa_skin[0].y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _287 = fa_morph_header();\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    vec4 _296 = fa_pal_texel(param);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (gl_VertexID >= _306)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        vec4 _358 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + gl_VertexID) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _440 = tangent;\n    vec3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_315 & 2) != 0)\n        {\n            vec4 _472 = tangent;\n            vec4 _474 = tangent;\n            vec4 _479 = tangent;\n            vec3 _481 = _479.xyz * inversesqrt(max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_109",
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
            "inst_name": "_118",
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
            "inst_name": "_274",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _298 = int(fa_skin[1].x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = uintBitsToFloat(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0))\n        {\n            vec4 _431 = vec4(total);\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _559 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _559;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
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
            "inst_name": "_107",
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
            "inst_name": "_285",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _324 = int(fa_skin[1].x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = uintBitsToFloat(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            vec4 _457 = vec4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _536 = int(fa_skin[0].y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _546 = fa_morph_header();\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    vec4 _555 = fa_pal_texel(param);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (gl_VertexID >= _565)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        vec4 _617 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + gl_VertexID) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _699 = tangent;\n    vec3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_574 & 2) != 0)\n        {\n            vec4 _731 = tangent;\n            vec4 _733 = tangent;\n            vec4 _738 = tangent;\n            vec3 _740 = _738.xyz * inversesqrt(max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _826 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _826;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_125",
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
            "inst_name": "_133",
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
            "inst_name": "_311",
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
