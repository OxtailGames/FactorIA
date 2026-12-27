{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6986[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10269;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10269 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10269 = uv;\n    }\n    return _10269;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1940 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1947;\n    if (!_1940)\n    {\n        _1947 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1947 = _1940;\n    }\n    bool _1955;\n    if (!_1947)\n    {\n        _1955 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1955 = _1947;\n    }\n    bool _1962;\n    if (!_1955)\n    {\n        _1962 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1962 = _1955;\n    }\n    bool _1969;\n    if (!_1962)\n    {\n        _1969 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1969 = _1962;\n    }\n    if (_1969)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1979 = vec4(world_pos, 1.0);\n    float _1985 = dot(fa_mesh_fs_params[16], _1979);\n    if (!(_1985 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2007 = vec2(dot(fa_mesh_fs_params[14], _1979), dot(fa_mesh_fs_params[15], _1979)) / vec2(_1985);\n    int _2011 = int(fa_mesh_fs_params[18].x);\n    int _2015 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2015) + clamp(int(floor(((_2007.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2015 - 1)) * _2011)) + clamp(int(floor(((_2007.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2011 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2091 = fa_cluster_texel(param);\n    return ivec2(int(_2091.x), int(_2091.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8968 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8971 = fwidth(_8968);\n    bool _8974 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8981;\n    if (!_8974)\n    {\n        _8981 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8981 = _8974;\n    }\n    if (_8981)\n    {\n        fa_rt_slope = min(1.5 * _8971, 0.100000001490116119384765625 * _8968);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8996 = fa_cluster_lookup(param);\n    fa_cl_slot = _8996.x;\n    fa_cl_local = _8996.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10253 = fa_linear_to_srgb(param);\n        c = _10253;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10261 = fa_srgb_to_linear(param_1);\n            c = _10261;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _736;\n    if (i.front_facing)\n    {\n        _736 = i.world_normal;\n    }\n    else\n    {\n        _736 = -i.world_normal;\n    }\n    vec3 _760 = normalize(i.world_tangent.xyz - (_736 * dot(_736, i.world_tangent.xyz)));\n    vec3 _787 = normalize(((_760 * m.x) + ((cross(_736, _760) * i.world_tangent.w) * m.y)) + (_736 * m.z));\n    vec3 _790;\n    if (i.front_facing)\n    {\n        _790 = _787;\n    }\n    else\n    {\n        _790 = -_787;\n    }\n    return _790;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _10415 = fa_tex_fix(param_2, param_3);\n    vec4 _15307 = base_t;\n    _15307.x = _10415.x;\n    _15307.y = _10415.y;\n    _15307.z = _10415.z;\n    base_t = _15307;\n    vec4 _10429 = (_15307 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14971 = i.world_normal;\n    vec2 _14994 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10464 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10464 * 2.0) - vec3(1.0);\n        bool _10471 = fa_mesh_fs_params[58].w > 0.5;\n        bool _10478;\n        if (_10471)\n        {\n            _10478 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _10478 = _10471;\n        }\n        if (_10478)\n        {\n            _14994 = m.xy;\n        }\n        else\n        {\n            vec3 _10487 = m;\n            vec2 _10489 = _10487.xy * fa_mesh_fs_params[6].x;\n            vec3 _15315 = _10487;\n            _15315.x = _10489.x;\n            _15315.y = _10489.y;\n            m = _15315;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _15315;\n            _14971 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10519 = fa_tex_fix(param_12, param_13);\n    vec4 _15318 = mrt;\n    _15318.x = _10519.x;\n    _15318.y = _10519.y;\n    _15318.z = _10519.z;\n    mrt = _15318;\n    vec4 _10549 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10549.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10560 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10592 = fa_tex_fix(param_20, param_21);\n    float _14976 = fa_mesh_fs_params[20].x;\n    float _14977 = fa_mesh_fs_params[20].y;\n    float _14980 = fa_mesh_fs_params[20].z;\n    float _14979 = fa_mesh_fs_params[21].w;\n    float _14982 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14976 *= _10560.y;\n            _14977 *= _10560.z;\n            _14979 *= _10549.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14980 *= mrt.x;\n            _14982 *= mrt.w;\n        }\n    }\n    return Surface(_10429.xyz, _10429.w, _14971, clamp(fa_mesh_fs_params[5].x * _10519.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10519.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10560.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10592), _14976, _14977, fa_mesh_fs_params[21].xyz, _14979, _14980, fa_mesh_fs_params[20].w, _14982, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _14994);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2171 = rect.zw - rect.xy;\n    vec2 _2175 = _2171 * atlas;\n    vec2 _2179 = ddx * _2175;\n    vec2 _2183 = ddy * _2175;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2171), clamp(0.5 * log2(max(max(dot(_2179, _2179), dot(_2183, _2183)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2216 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2223;\n    if (!_2216)\n    {\n        _2223 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2223 = _2216;\n    }\n    if (_2223)\n    {\n        return;\n    }\n    vec3 _2229 = dFdx(world_pos);\n    vec3 _2232 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2236 = fa_cluster_texel(param);\n    int _2240 = int(_2236.w);\n    if (_2240 < 1)\n    {\n        return;\n    }\n    int _2250 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2250;\n    vec4 _2254 = fa_light_texel(param_1);\n    vec2 _2257 = _2254.yz;\n    int _2261 = int(_2254.w);\n    int param_2 = _2250 + 1;\n    vec4 _2266 = fa_light_texel(param_2);\n    float _2267 = _2266.x;\n    int _2273 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2277 = int(_2236.z);\n    vec3 _2542;\n    for (int k = 0; k < _2240; k++)\n    {\n        int _2290 = _2277 + k;\n        int param_3 = _2261 + (_2290 >> 2);\n        int _2307 = (_2250 + 2) + (int(fa_light_texel(param_3)[_2290 & 3]) * 7);\n        int param_4 = _2307 + 6;\n        vec4 _2312 = fa_light_texel(param_4);\n        if (((int(_2312.w + 0.5) >> _2273) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2307;\n        vec4 _2327 = fa_light_texel(param_5);\n        int param_6 = _2307 + 1;\n        vec4 _2332 = fa_light_texel(param_6);\n        int param_7 = _2307 + 2;\n        vec4 _2337 = fa_light_texel(param_7);\n        vec3 _2340 = _2327.xyz;\n        float _2345 = dot(_2340, world_pos) + _2327.w;\n        vec3 _2347 = _2332.xyz;\n        float _2352 = dot(_2347, world_pos) + _2332.w;\n        vec3 _2354 = _2337.xyz;\n        float _2359 = dot(_2354, world_pos) + _2337.w;\n        bool _2364 = abs(_2345) > 0.5;\n        bool _2372;\n        if (!_2364)\n        {\n            _2372 = abs(_2352) > 0.5;\n        }\n        else\n        {\n            _2372 = _2364;\n        }\n        bool _2380;\n        if (!_2372)\n        {\n            _2380 = abs(_2359) > 0.5;\n        }\n        else\n        {\n            _2380 = _2372;\n        }\n        if (_2380)\n        {\n            continue;\n        }\n        float _2395 = clamp(dot(geo_normal, normalize(_2354)) * _2312.z, 0.0, 1.0);\n        if (_2395 <= 0.0)\n        {\n            continue;\n        }\n        float _2415 = (clamp((0.5 - abs(_2359)) * 10.0, 0.0, 1.0) * _2395) * _2312.x;\n        vec2 _2423 = vec2(_2345 + 0.5, 0.5 - _2352);\n        vec2 _2433 = vec2(dot(_2340, _2229), dot(_2347, _2229));\n        vec2 _2443 = vec2(dot(_2340, _2232), dot(_2347, _2232));\n        int param_8 = _2307 + 5;\n        vec4 _2448 = fa_light_texel(param_8);\n        int param_9 = _2307 + 3;\n        vec4 _2453 = fa_light_texel(param_9);\n        int param_10 = _2307 + 4;\n        vec4 _2458 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2448.xyz;\n        bool _2468 = _2453.z > _2453.x;\n        if (_2468)\n        {\n            vec4 param_11 = _2453;\n            vec2 param_12 = _2423;\n            vec2 param_13 = _2257;\n            vec2 param_14 = _2433;\n            vec2 param_15 = _2443;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2267 > 0.5) && (_2267 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2494 = fa_dc_to_linear(param_16);\n                vec4 _15072 = tx;\n                _15072.x = _2494.x;\n                _15072.y = _2494.y;\n                _15072.z = _2494.z;\n                tx = _15072;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2415 * tex_a) * _2448.w, 0.0, 1.0)));\n        if (_2458.z > _2458.x)\n        {\n            vec4 param_17 = _2458;\n            vec2 param_18 = _2423;\n            vec2 param_19 = _2257;\n            vec2 param_20 = _2433;\n            vec2 param_21 = _2443;\n            vec4 _2538 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2267 > 1.5)\n            {\n                vec3 param_22 = _2538.xyz;\n                vec3 _2548 = fa_dc_to_srgb(param_22);\n                _2542 = _2548;\n            }\n            else\n            {\n                _2542 = _2538.xyz;\n            }\n            vec3 _2557 = (_2542 * 2.0) - vec3(1.0);\n            vec2 _2562 = _2557.xy * _2312.y;\n            vec3 _2584 = (normalize(_2340) * _2562.x) + (normalize(_2347) * _2562.y);\n            vec3 _2587 = normalize(normal);\n            normal = normalize(mix(_2587, normalize((_2587 * max(_2557.z, 0.0500000007450580596923828125)) + (_2584 - (_2587 * dot(_2587, _2584)))), vec3(clamp(_2415 * (_2468 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10921 = ix < org.x;\n    bool _10930;\n    if (!_10921)\n    {\n        _10930 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10930 = _10921;\n    }\n    bool _10938;\n    if (!_10930)\n    {\n        _10938 = iz < org.y;\n    }\n    else\n    {\n        _10938 = _10930;\n    }\n    bool _10947;\n    if (!_10938)\n    {\n        _10947 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10947 = _10938;\n    }\n    if (_10947)\n    {\n        return 0.0;\n    }\n    int _10957 = ((ix & 31) * 32) + (iz & 31);\n    int _10962 = base + (_10957 >> 2);\n    vec4 _10973 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10962 & 1023, _10962 >> 10), 0);\n    int _10976 = _10957 & 3;\n    float _10980;\n    if (_10976 == 0)\n    {\n        _10980 = _10973.x;\n    }\n    else\n    {\n        float _10988;\n        if (_10976 == 1)\n        {\n            _10988 = _10973.y;\n        }\n        else\n        {\n            float _10996;\n            if (_10976 == 2)\n            {\n                _10996 = _10973.z;\n            }\n            else\n            {\n                _10996 = _10973.w;\n            }\n            _10988 = _10996;\n        }\n        _10980 = _10988;\n    }\n    return float(y < (_10980 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11026 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11031 = _11026.xz - vec2(0.5);\n    vec2 _11034 = floor(_11031);\n    vec2 _11038 = _11031 - _11034;\n    int _11042 = int(_11034.x);\n    int _11046 = int(_11034.y);\n    int _11050 = int(fa_mesh_fs_params[63].x);\n    ivec2 _11058 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _11042;\n    int param_1 = _11046;\n    float _11066 = _11026.y;\n    float param_2 = _11066;\n    int param_3 = _11050;\n    ivec2 param_4 = _11058;\n    int _11074 = _11042 + 1;\n    int param_5 = _11074;\n    int param_6 = _11046;\n    float param_7 = _11066;\n    int param_8 = _11050;\n    ivec2 param_9 = _11058;\n    int _11088 = _11046 + 1;\n    int param_10 = _11042;\n    int param_11 = _11088;\n    float param_12 = _11066;\n    int param_13 = _11050;\n    ivec2 param_14 = _11058;\n    int param_15 = _11074;\n    int param_16 = _11088;\n    float param_17 = _11066;\n    int param_18 = _11050;\n    ivec2 param_19 = _11058;\n    float _11118 = _11038.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11118), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11118), _11038.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10708 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10718 = _10708 + vec3(dot(_10708, _10708.yzx + vec3(33.3300018310546875)));\n    return fract((_10718.x + _10718.y) * _10718.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10732 = floor(p);\n    vec2 _10735 = fract(p);\n    vec2 _10743 = (_10735 * _10735) * (vec2(3.0) - (_10735 * 2.0));\n    vec2 _10748 = mod(_10732, vec2(period));\n    vec2 _10755 = mod(_10732 + vec2(1.0), vec2(period));\n    vec2 param = _10748;\n    vec2 param_1 = vec2(_10755.x, _10748.y);\n    float _10767 = _10743.x;\n    vec2 param_2 = vec2(_10748.x, _10755.y);\n    vec2 param_3 = _10755;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10767), mix(fa_hash21(param_2), fa_hash21(param_3), _10767), _10743.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10810 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10810 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10818 = xz * 3.0;\n    vec2 _10824 = mod(floor(_10818), vec2(3840.0));\n    vec2 param = _10824 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10842 = fract(_10818) - vec2(0.5);\n    vec2 param_1 = _10824 + vec2(3.0);\n    vec2 param_2 = _10824 + vec2(29.0);\n    vec2 _10860 = _10842 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10824 + vec2(17.0);\n    float _10872 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10875 = length(_10860);\n    float _10880 = _10875 - (_10872 * 0.3499999940395355224609375);\n    return (_10860 / vec2(max(_10875, 9.9999997473787516355514526367188e-05))) * ((sin(_10880 * 70.0) * (((1.0 - _10872) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10880)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10842.x), abs(_10842.y))))) * _10810);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11134 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _11134;\n    float _11138 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _11138;\n    float _11142 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _11142;\n    if (((_11134 <= 0.0) && (_11138 <= 0.0)) && (_11142 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11160 = 1.0 - fa_shelter(param);\n    float _11162 = wet;\n    float _11163 = _11162 * _11160;\n    wet = _11163;\n    float _11165 = snow;\n    float _11166 = _11165 * _11160;\n    snow = _11166;\n    float _11168 = pud;\n    float _11169 = _11168 * _11160;\n    pud = _11169;\n    if (((_11163 <= 0.0) && (_11166 <= 0.0)) && (_11169 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11184 = s.normal;\n    float _11188 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11184).y);\n    float _11191 = s.metallic;\n    float _11193 = 1.0 - clamp(_11191, 0.0, 1.0);\n    float _11197 = 1.0 - _11188;\n    float _11198 = wet * _11197;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11198) * _11193));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11198);\n    float _11221 = (0.300000011920928955078125 * _11198) * _11193;\n    if (_11221 > s.clearcoat)\n    {\n        s.clearcoat = _11221;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11234;\n    if (pud > 0.0)\n    {\n        _11234 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11234 = 0.0;\n    }\n    if (_11234 > 0.0)\n    {\n        vec2 _11252 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11252 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11252 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11285 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11234) * _11197;\n        if (_11285 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11285));\n            float _11300 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_11300 > 0.0)\n            {\n                vec2 param_5 = _11252;\n                float param_6 = _11300;\n                float param_7 = fa_footprint;\n                vec2 _11312 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11312.x, 0.0, _11312.y) * _11285);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11285));\n            s.metallic *= (1.0 - _11285);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11285);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11285);\n            s.clearcoat = max(s.clearcoat, _11285);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11188 * 0.949999988079071044921875));\n    s.metallic *= _11197;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11188);\n    s.clearcoat *= _11197;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _818;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _818 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _818 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_818, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _846 = fa_dither_noise();\n        bool _849;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _849 = _846 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _849 = _846 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_849)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12013 = float(3 << rootLevel);\n    float span = _12013;\n    vec3 _12019 = floor(rel / vec3(_12013));\n    bool _12022 = any(lessThan(_12019, vec3(0.0)));\n    bool _12030;\n    if (!_12022)\n    {\n        _12030 = any(greaterThanEqual(_12019, dims));\n    }\n    else\n    {\n        _12030 = _12022;\n    }\n    if (_12030)\n    {\n        return 0;\n    }\n    int _12050 = int((_12019.x + (dims.x * (_12019.y + (dims.y * _12019.z)))) + 0.5);\n    int param = base + (_12050 / 4);\n    int code = int(fa_light_texel(param)[_12050 & 3]);\n    vec3 org = _12019 * span;\n    int _12068 = rootLevel + 2;\n    for (int k = 0; (k < _12068) && (code > 0); k++)\n    {\n        float _12081 = span;\n        float _12082 = _12081 * 0.5;\n        span = _12082;\n        vec3 _12084 = org;\n        vec3 _12089 = step(_12084 + vec3(_12082), rel);\n        org = _12084 + (_12089 * _12082);\n        int _12107 = int(((_12089.x + (2.0 * _12089.y)) + (4.0 * _12089.z)) + 0.5);\n        int param_1 = (base + code) + (_12107 / 4);\n        code = int(fa_light_texel(param_1)[_12107 & 3]);\n    }\n    int _12124;\n    if (code < 0)\n    {\n        _12124 = -code;\n    }\n    else\n    {\n        _12124 = 0;\n    }\n    return _12124;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6092 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6095 = _6092.x;\n    float _6097 = _6092.z;\n    vec2 e = vec2(_6095, _6097);\n    if (_6092.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6097)) * ((_6095 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6095)) * ((_6097 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _12139 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _12147 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _12155 = fa_light_texel(param_2);\n    float _12159 = max(_12139.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12167 = (fa_world_pos - _12139.xyz) / vec3(_12159);\n    int _12174 = region + int(_12155.x + 0.5);\n    int param_3 = _12174;\n    vec3 param_4 = _12167;\n    vec3 param_5 = _12147.xyz;\n    int param_6 = int(_12147.w + 0.5);\n    int _12188 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12188 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _12202 = _12167 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _12206 = _12174 + _12188;\n    int param_7 = _12206;\n    vec4 _12208 = fa_light_texel(param_7);\n    bool _12212 = _12208.x < 0.0;\n    int _12215;\n    if (_12212)\n    {\n        _12215 = min(int(_12208.y + 0.5), 8);\n    }\n    else\n    {\n        _12215 = 1;\n    }\n    float _12229 = 0.3257350027561187744140625 * n.y;\n    float _12233 = 0.3257350027561187744140625 * n.z;\n    float _12237 = 0.3257350027561187744140625 * n.x;\n    float _12244 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12251 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12260 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12267 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12280 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _12290 = 8 + int(_12155.w);\n    int _12302;\n    float _12458;\n    float _12471;\n    float _12485;\n    for (int i = 0; i < _12215; i++)\n    {\n        if (_12212)\n        {\n            int param_8 = (_12206 + 1) + (i / 4);\n            _12302 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12302 = _12188;\n        }\n        vec4 brick = _12208;\n        if (_12212)\n        {\n            int param_9 = _12174 + _12302;\n            brick = fa_light_texel(param_9);\n        }\n        int _12335 = int(brick.x + 0.5);\n        int _12338 = _12335 & 15;\n        float _12342 = float(1 << _12338);\n        bool _12345 = !_12212;\n        bool _12351;\n        if (_12345)\n        {\n            _12351 = (_12335 & 16) != 0;\n        }\n        else\n        {\n            _12351 = _12345;\n        }\n        bool _12355 = (_12335 & 32) != 0;\n        vec3 spot = _12167;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_12212)\n        {\n            vec3 _12364 = spot;\n            vec3 _12373 = clamp(_12364, brick.yzw, brick.yzw + vec3(3.0 * _12342));\n            float _12380 = 1.0 - (length(_12364 - _12373) / _12342);\n            within = _12380;\n            spot = _12373;\n            if (!(_12380 > 0.0))\n            {\n                continue;\n            }\n            float _12390 = 1.0 - within;\n            pull = within / max(_12390 * _12390, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _12159 * _12342;\n            info.x = float(_12338);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _12417 = (spot - brick.yzw) / vec3(_12342);\n        vec3 _12420 = floor(_12417);\n        vec3 _12421 = clamp(_12420, vec3(0.0), vec3(2.0));\n        vec3 _12426 = clamp(_12417 - _12421, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _12290; k++)\n        {\n            float _12444 = float(k & 1);\n            float _12448 = float((k >> 1) & 1);\n            float _12452 = float((k >> 2) & 1);\n            if (_12444 > 0.5)\n            {\n                _12458 = _12426.x;\n            }\n            else\n            {\n                _12458 = 1.0 - _12426.x;\n            }\n            if (_12448 > 0.5)\n            {\n                _12471 = _12426.y;\n            }\n            else\n            {\n                _12471 = 1.0 - _12426.y;\n            }\n            if (_12452 > 0.5)\n            {\n                _12485 = _12426.z;\n            }\n            else\n            {\n                _12485 = 1.0 - _12426.z;\n            }\n            float w = (_12458 * _12471) * _12485;\n            vec3 _12499 = _12421 + vec3(_12444, _12448, _12452);\n            int _12512 = int(((_12499.x + (4.0 * _12499.y)) + (16.0 * _12499.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12174 + _12302) + 1) + (_12512 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12532 = int(blocks[_12512 & 3]);\n            if (_12532 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12532 < 0))\n            {\n                continue;\n            }\n            vec2 _12559 = vec2(float(_12532 % 102) * 10.0, 1024.0 + (float(_12532 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_12355)\n            {\n                vec2 param_11 = _12559 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12582 = ((_12202 - (brick.yzw + (_12499 * _12342))) * _12159) - moved;\n            float _12585 = length(_12582);\n            if (_12585 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12594 = _12582 / vec3(_12585);\n                float _12601 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12594, n)) * 0.5);\n                w *= (_12601 * _12601);\n                if (!_12351)\n                {\n                    vec3 param_12 = _12594;\n                    vec2 param_13 = (_12559 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12622 = fa_gi_fetch(param_13);\n                    float _12629 = min(_12585 / _12155.y, 1.0);\n                    float _12632 = _12622.x;\n                    if (_12629 > _12632)\n                    {\n                        float _12645 = max(_12622.y - (_12632 * _12632), 0.0);\n                        float _12650 = _12629 - _12632;\n                        float _12659 = _12645 / max(_12645 + (_12650 * _12650), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12659 * _12659) * _12659);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12559 + vec2(0.5, 10.5);\n            vec4 _12679 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12559 + vec2(1.5, 10.5);\n            vec4 _12684 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12559 + vec2(2.5, 10.5);\n            vec4 _12689 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12559 + vec2(3.5, 10.5);\n            vec4 _12694 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12559 + vec2(4.5, 10.5);\n            vec4 _12699 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12559 + vec2(5.5, 10.5);\n            vec4 _12704 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12559 + vec2(6.5, 10.5);\n            here += ((((((((((_12679.xyz * 0.2820948064327239990234375) + (vec3(_12679.w, _12684.xy) * _12229)) + (vec3(_12684.zw, _12689.x) * _12233)) + (_12689.yzw * _12237)) + (_12694.xyz * _12244)) + (vec3(_12694.w, _12699.xy) * _12251)) + (vec3(_12699.zw, _12704.x) * _12260)) + (_12704.yzw * _12267)) + (fa_gi_fetch(param_20).xyz * _12280)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12795 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12795 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12795 / total));\n        weights += _12795;\n        if (_12345 || (_12795 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12420, vec3(1.0)), 2.0);\n        }\n        if (_12212 && (_12795 > strongest))\n        {\n            strongest = _12795;\n            spacing = _12159 * _12342;\n            info.x = float(_12338);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _12155.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12869 = !moving;\n    bool _12876;\n    if (_12869)\n    {\n        _12876 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12876 = _12869;\n    }\n    if (_12876)\n    {\n        return;\n    }\n    vec4 _12881 = slot;\n    float _12883 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12881;\n    spacing = _12883;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12892 = left * layer.w;\n    bool _12895 = !(left > 0.001000000047497451305389404296875);\n    bool _12902;\n    if (!_12895)\n    {\n        _12902 = !(_12892 > 0.0);\n    }\n    else\n    {\n        _12902 = _12895;\n    }\n    if (_12902)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12892);\n    left -= _12892;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12920 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _12925 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12925) && (i < 8); i++)\n    {\n        int param = _12920;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12967 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _12967;\n        if (!(_12967.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12925 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6912 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6920 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6923 = int(_6912);\n    int _6926 = int(_6920);\n    float _6936 = _6920 - float(_6926);\n    int _6990 = (_6923 * 9) + _6926;\n    int _7010 = ((_6923 + 1) * 9) + _6926;\n    return mix(mix(_6986[_6990], _6986[_6990 + 1], _6936), mix(_6986[_7010], _6986[_7010 + 1], _6936), _6912 - float(_6923));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14880 = false;\n    float _14881 = 1.0;\n    float _14882 = 1.0;\n    float _14883 = 1.0;\n    float _14884 = 0.0;\n    float _14885 = 0.0;\n    float _14886 = 0.0;\n    float _14887 = 0.0;\n    float _14889 = 1.0;\n    bool _14890 = false;\n    vec3 _14891 = vec3(0.0);\n    float _14892 = 1.0;\n    float _14893 = 1.0;\n    float _14894 = 1.0;\n    float _14895 = 0.0;\n    float _14896 = 0.0;\n    vec3 _14897 = vec3(1.0, 0.0, 0.0);\n    vec3 _14898 = vec3(0.0, 0.0, 1.0);\n    float _14899 = 1.0;\n    float _14900 = 1.0;\n    bool _14901 = false;\n    float _14902 = 0.0;\n    vec3 _14903 = vec3(1.0, 0.0, 0.0);\n    float _14904 = 0.0;\n    float _14905 = 0.0;\n    vec3 _14906 = vec3(1.0);\n    float _14907 = 0.0;\n    float _7069 = clamp(s.specular, 0.0, 1.0);\n    float _7073 = clamp(s.ior, 1.0, 3.0);\n    bool _7078 = (_7069 != 1.0) || (_7073 != 1.5);\n    bool _7086;\n    if (!_7078)\n    {\n        _7086 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7086 = _7078;\n    }\n    if (_7086)\n    {\n        float _7094 = (_7073 - 1.0) / (_7073 + 1.0);\n        f0 = mix(min(vec3(_7094 * _7094) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7069, s.albedo, vec3(metallic));\n        _14881 = mix(_7069, 1.0, metallic);\n        _14880 = true;\n    }\n    float _7121 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7121 > 0.0)\n    {\n        float _7129 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14884 = _7121;\n        _14885 = _7129;\n        float _7136 = _7129 * _7129;\n        _14886 = _7136;\n        _14887 = _7136 * _7136;\n        float _7148 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14889 = _7148;\n        _14882 = 1.0 - (_7121 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7148, 0.0, 1.0), 5.0))));\n        _14880 = true;\n    }\n    vec3 _7167 = max(s.sheen_color, vec3(0.0));\n    float _7176 = max(_7167.x, max(_7167.y, _7167.z));\n    if (_7176 > 0.0)\n    {\n        float _7184 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14890 = true;\n        _14891 = _7167;\n        _14892 = _7184;\n        _14893 = _7184 * _7184;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7184;\n        float _7201 = fa_sheen_albedo(param, param_1);\n        _14895 = _7201;\n        _14894 = 1.0 - min(_7176 * _7201, 1.0);\n        _14880 = true;\n    }\n    _14883 = _14882 * _14894;\n    float _7220 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7220 != 0.0)\n    {\n        vec3 _7235 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7235;\n        if (dot(_7235, _7235) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7247 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7247.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7247.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7247.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7251 = t;\n        vec3 _7252 = normalize(_7251);\n        t = _7252;\n        vec3 _7277 = normalize((_7252 * cos(s.anisotropy_rotation)) + ((cross(n, _7252) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14897 = _7277;\n        _14898 = cross(n, _7277);\n        float _7287 = roughness * roughness;\n        float _7293 = mix(_7287, 1.0, _7220 * _7220);\n        bool _7295 = _7220 > 0.0;\n        _14899 = _7295 ? _7293 : _7287;\n        _14900 = _7295 ? _7287 : _7293;\n        _14896 = _7220;\n        _14880 = true;\n    }\n    float _7312 = clamp(s.hair, 0.0, 1.0);\n    if (_7312 > 0.0)\n    {\n        vec3 _7327 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7327;\n        if (dot(_7327, _7327) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7338 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7338.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7338.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7338.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7342 = t_1;\n        vec3 _7343 = normalize(_7342);\n        t_1 = _7343;\n        vec3 _7352 = cross(n, _7343) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14903 = normalize((t_1 * s.hair_flow.x) + (_7352 * s.hair_flow.y));\n        }\n        else\n        {\n            _14903 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7352 * sin(s.anisotropy_rotation)));\n        }\n        _14901 = true;\n        _14902 = _7312;\n        _14904 = clamp(s.hair_shift, -1.0, 1.0);\n        _14905 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14906 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14907 = clamp(s.hair_wrap, 0.0, 1.0) * _7312;\n        _14880 = true;\n    }\n    return FaLayers(_14880, _14881, _14882, _14883, _14884, _14885, _14886, _14887, i.world_normal, _14889, _14890, _14891, _14892, _14893, _14894, _14895, _14896, _14897, _14898, _14899, _14900, _14901, _14902, _14903, _14904, _14905, _14906, _14907);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6072 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6072;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6724 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6729 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6724 > 0.0005000000237487256526947021484375)\n    {\n        if (_6729)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6724;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6724;\n        }\n    }\n    bool _6779 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6779)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6810 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6810)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6729 || _6779) || _6810)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11400 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11405 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11410 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11415 = fa_light_texel(param_3);\n    bool _11418 = _11415.z < 0.5;\n    bool _11426;\n    if (!_11418)\n    {\n        _11426 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11426 = _11418;\n    }\n    if (_11426)\n    {\n        return vec3(0.0);\n    }\n    float _11433 = max(_11400.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11436 = _11405.xyz;\n    vec3 _11440 = _11400.xyz;\n    vec3 _11444 = (fa_world_pos - _11440) / vec3(_11433);\n    vec3 _11453 = min(_11444 + vec3(0.5), (_11436 - vec3(0.5)) - _11444);\n    float _11462 = min(_11453.x, min(_11453.y, _11453.z));\n    if (!(_11462 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11477 = _11436 - vec3(1.0);\n    vec3 _11478 = clamp(_11444, vec3(0.0), _11477);\n    vec3 _11486 = min(floor(_11478), max(_11436 - vec3(2.0), vec3(0.0)));\n    vec3 _11490 = _11478 - _11486;\n    vec3 _11501 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11433));\n    int _11506 = int(_11410.y + 0.5);\n    float _11511 = 0.3257350027561187744140625 * n.y;\n    float _11515 = 0.3257350027561187744140625 * n.z;\n    float _11519 = 0.3257350027561187744140625 * n.x;\n    float _11526 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11533 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11542 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11549 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11562 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11569 = 8 + int(_11415.w);\n    float _11596;\n    float _11609;\n    float _11623;\n    for (int k = 0; k < _11569; k++)\n    {\n        float _11582 = float(k & 1);\n        float _11586 = float((k >> 1) & 1);\n        float _11590 = float((k >> 2) & 1);\n        if (_11582 > 0.5)\n        {\n            _11596 = _11490.x;\n        }\n        else\n        {\n            _11596 = 1.0 - _11490.x;\n        }\n        if (_11586 > 0.5)\n        {\n            _11609 = _11490.y;\n        }\n        else\n        {\n            _11609 = 1.0 - _11490.y;\n        }\n        if (_11590 > 0.5)\n        {\n            _11623 = _11490.z;\n        }\n        else\n        {\n            _11623 = 1.0 - _11490.z;\n        }\n        float _11633 = (_11596 * _11609) * _11623;\n        if (!(_11633 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11646 = min(_11486 + vec3(_11582, _11586, _11590), _11477);\n        int _11666 = int(((_11410.x + _11646.x) + (_11405.x * (_11646.y + (_11405.y * _11646.z)))) + 0.5);\n        vec2 _11680 = vec2(float(_11666 % _11506) * 10.0, 1024.0 + (float(_11666 / _11506) * 11.0));\n        vec2 param_4 = _11680 + vec2(9.5, 10.5);\n        vec4 _11688 = fa_gi_fetch(param_4);\n        bool _11691 = _11688.y < 0.5;\n        bool _11700;\n        if (!_11691)\n        {\n            _11700 = _11688.x > _11415.y;\n        }\n        else\n        {\n            _11700 = _11691;\n        }\n        if (_11700)\n        {\n            continue;\n        }\n        vec3 _11712 = _11501 - (_11440 + (_11646 * _11433));\n        float _11715 = length(_11712);\n        vec3 _11721 = _11712 / vec3(max(_11715, 9.9999997473787516355514526367188e-05));\n        float _11731 = max(9.9999997473787516355514526367188e-05, (dot(-_11721, n) + 1.0) * 0.5);\n        float w = _11633 * (_11731 * _11731);\n        vec3 param_5 = _11721;\n        vec2 param_6 = (_11680 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11750 = fa_gi_fetch(param_6);\n        float _11757 = _11715 / max(_11410.z, 9.9999997473787516355514526367188e-05);\n        float _11760 = _11750.x;\n        if (_11757 > _11760)\n        {\n            float _11773 = max(_11750.y - (_11760 * _11760), 0.0);\n            float _11778 = _11757 - _11760;\n            float _11787 = _11773 / max(_11773 + (_11778 * _11778), 9.9999999600419720025001879548654e-13);\n            w *= ((_11787 * _11787) * _11787);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11680 + vec2(0.5, 10.5);\n        vec2 param_8 = _11680 + vec2(1.5, 10.5);\n        vec2 param_9 = _11680 + vec2(2.5, 10.5);\n        vec2 param_10 = _11680 + vec2(3.5, 10.5);\n        vec2 param_11 = _11680 + vec2(4.5, 10.5);\n        vec2 param_12 = _11680 + vec2(5.5, 10.5);\n        vec2 param_13 = _11680 + vec2(6.5, 10.5);\n        vec2 param_14 = _11680 + vec2(7.5, 10.5);\n        vec2 param_15 = _11680 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11511)) + (fa_gi_fetch(param_9).xyz * _11515)) + (fa_gi_fetch(param_10).xyz * _11519)) + (fa_gi_fetch(param_11).xyz * _11526)) + (fa_gi_fetch(param_12).xyz * _11533)) + (fa_gi_fetch(param_13).xyz * _11542)) + (fa_gi_fetch(param_14).xyz * _11549)) + (fa_gi_fetch(param_15).xyz * _11562)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11462 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11910;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11910 = _11415.x;\n    }\n    else\n    {\n        _11910 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11410.w * _11910);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11930 = fa_mesh_fs_params[66].x > 0.0;\n    bool _11938;\n    if (_11930)\n    {\n        _11938 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _11938 = _11930;\n    }\n    vec4 _11939;\n    if (_11938)\n    {\n        _11939 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _11939 = fa_mesh_fs_params[0];\n    }\n    vec3 _11951 = normalize(_11939.xyz - fa_world_pos);\n    int _11956 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11961 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11961) && (k < 8); k++)\n    {\n        int param = _11956 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11951;\n        vec3 _11986 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11991 = param_3 * left;\n        acc += (_11986 * _11991);\n        left -= _11991;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _13304 = 1.0 - fa_pv_cover;\n    float left = _13304;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_13304 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _13319 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13319;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _13360 = vec4(fa_world_pos, 1.0);\n        vec2 _13379 = vec2(dot(fa_mesh_fs_params[26], _13360), dot(fa_mesh_fs_params[27], _13360)) / vec2(max(dot(fa_mesh_fs_params[28], _13360), 9.9999997473787516355514526367188e-05));\n        float _13388;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _13388 = (_13379.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _13388 = 0.5 - (_13379.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_13379.x * 0.5) + 0.5, _13388) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8898;\n    if (fa_lm.z > 0.5)\n    {\n        _8898 = 0.0;\n    }\n    else\n    {\n        _8898 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8914 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8898 >= 1.0) && (!_8914))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8929 = fa_light_texel(param_1);\n    bool _8944;\n    if (_8914)\n    {\n        _8944 = (int(_8929.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8944 = _8914;\n    }\n    if (_8944)\n    {\n        return 0.0;\n    }\n    bool _8949 = _8898 < 1.0;\n    bool _8955;\n    if (_8949)\n    {\n        _8955 = _8929.w > 0.5;\n    }\n    else\n    {\n        _8955 = _8949;\n    }\n    return _8955 ? _8898 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9217 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9223;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9223 = normalize(_9217);\n    }\n    else\n    {\n        _9223 = normalize(_9217 - world_pos);\n    }\n    vec3 _9238;\n    if (dot(gn, _9223) < 0.0)\n    {\n        _9238 = -gn;\n    }\n    else\n    {\n        _9238 = gn;\n    }\n    return _9238;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1173 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1186 = (c - (ru * hx)) - p;\n        vec3 _1192 = ru * (2.0 * hx);\n        float _1198 = max(dot(_1192, _1192), 9.9999999392252902907785028219223e-09);\n        float _1202 = dot(_1186, _1192);\n        float t = clamp((-_1202) / _1198, 0.0, 1.0);\n        if (_1173)\n        {\n            float _1217 = dot(r, _1192);\n            float _1223 = _1198 - (_1217 * _1217);\n            if (abs(_1223) > (9.9999997473787516355514526367188e-06 * _1198))\n            {\n                t = clamp(((dot(r, _1186) * _1217) - _1202) / _1223, 0.0, 1.0);\n            }\n        }\n        return (p + _1186) + (_1192 * t);\n    }\n    vec3 q = p;\n    float _1255 = dot(r, axis);\n    bool _1263;\n    if (_1173)\n    {\n        _1263 = abs(_1255) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1263 = _1173;\n    }\n    if (_1263)\n    {\n        float _1273 = dot(c - p, axis) / _1255;\n        if (_1273 > 0.0)\n        {\n            q = p + (r * _1273);\n        }\n    }\n    vec3 _1286 = q - c;\n    vec2 xy = vec2(dot(_1286, ru), dot(_1286, uu));\n    if (shape > 0.5)\n    {\n        float _1301 = length(xy);\n        if (_1301 > hx)\n        {\n            xy *= (hx / _1301);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _866 = abs(d);\n    float _868 = _866.x;\n    float _870 = _866.y;\n    bool _871 = _868 >= _870;\n    bool _879;\n    if (_871)\n    {\n        _879 = _868 >= _866.z;\n    }\n    else\n    {\n        _879 = _871;\n    }\n    int _880;\n    if (_879)\n    {\n        _880 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _893;\n        if (_870 >= _866.z)\n        {\n            _893 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _893 = (d.z > 0.0) ? 4 : 5;\n        }\n        _880 = _893;\n    }\n    return _880;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1092 = dot(d, right);\n    float _1096 = dot(d, up);\n    float _1107;\n    if (((_1092 * _1092) + (_1096 * _1096)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1107 = atan(_1096, _1092) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1107 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1107 - floor(_1107)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1339 = fa_light_base(param);\n    bool _1343 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1339;\n    vec4 _1347 = fa_light_texel(param_1);\n    int param_2 = _1339 + 1;\n    vec4 _1352 = fa_light_texel(param_2);\n    float _1355 = _1352.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1365 = _1343 && (_1355 > 2.5);\n    fa_light_is_area = _1365;\n    bool _1367 = _1355 < 0.5;\n    vec3 l;\n    if (_1367)\n    {\n        l = normalize(_1347.xyz);\n        if (_1343)\n        {\n            int param_3 = _1339 + 6;\n            vec4 _1381 = fa_light_texel(param_3);\n            if (_1381.z > 0.5)\n            {\n                int param_4 = _1339 + 4;\n                vec4 _1391 = fa_light_texel(param_4);\n                int param_5 = _1339 + 5;\n                vec4 _1396 = fa_light_texel(param_5);\n                vec2 param_6 = _1381.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1391.xyz) * _1391.w, (-dot(world_pos, _1396.xyz)) * _1396.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1426 = _1347.xyz;\n        vec3 _1428 = _1426 - world_pos;\n        vec3 to_light = _1428;\n        float _1431 = length(_1428);\n        float reach = _1431;\n        bool front = true;\n        if (_1365)\n        {\n            int param_8 = _1339 + 7;\n            reach = max(_1431 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1339 + 4;\n            vec4 _1455 = fa_light_texel(param_9);\n            int param_10 = _1339 + 5;\n            vec4 _1460 = fa_light_texel(param_10);\n            int param_11 = _1339 + 6;\n            vec4 _1465 = fa_light_texel(param_11);\n            float _1466 = _1465.w;\n            int param_12 = _1339 + 2;\n            vec3 _1473 = normalize(fa_light_texel(param_12).xyz);\n            bool _1475 = _1466 > 1.5;\n            bool _1483;\n            if (!_1475)\n            {\n                _1483 = dot(_1473, to_light) < 0.0;\n            }\n            else\n            {\n                _1483 = _1475;\n            }\n            front = _1483;\n            vec3 r = vec3(0.0);\n            bool _1488 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1496;\n            if (_1488)\n            {\n                _1496 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1496 = _1488;\n            }\n            vec4 _1497;\n            if (_1496)\n            {\n                _1497 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1497 = fa_mesh_fs_params[0];\n            }\n            vec3 _1510 = _1497.xyz - world_pos;\n            bool _1514 = dot(n, n) > 0.5;\n            bool _1522;\n            if (_1514)\n            {\n                _1522 = dot(_1510, _1510) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1522 = _1514;\n            }\n            if (_1522)\n            {\n                r = reflect(-normalize(_1510), normalize(n));\n            }\n            vec3 param_13 = _1426;\n            vec3 param_14 = _1473;\n            vec3 param_15 = _1455.xyz;\n            vec3 param_16 = _1460.xyz;\n            float param_17 = _1455.w;\n            float param_18 = _1460.w;\n            float param_19 = _1466;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1558 = length(to_light);\n        dist = _1558;\n        l = to_light / vec3(max(_1558, 9.9999997473787516355514526367188e-05));\n        float _1572 = reach / max(_1347.w, 0.001000000047497451305389404296875);\n        float _1578 = clamp(1.0 - (_1572 * _1572), 0.0, 1.0);\n        float _1580;\n        if (front)\n        {\n            _1580 = _1578 * _1578;\n        }\n        else\n        {\n            _1580 = 0.0;\n        }\n        atten = _1580;\n        bool _1591 = _1355 < 2.5;\n        if ((_1355 > 1.5) && _1591)\n        {\n            int param_22 = _1339 + 2;\n            vec4 _1599 = fa_light_texel(param_22);\n            float _1609 = _1599.w;\n            int param_23 = _1339 + 3;\n            vec4 _1614 = fa_light_texel(param_23);\n            float _1615 = _1614.x;\n            float cos_inner = _1615;\n            if (_1615 > 1.5)\n            {\n                cos_inner = mix(_1609, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1609, cos_inner, dot(-l, normalize(_1599.xyz)));\n        }\n        if (_1343 && (_1355 < 1.5))\n        {\n            int param_24 = _1339 + 6;\n            vec4 _1639 = fa_light_texel(param_24);\n            if (_1639.z > 0.5)\n            {\n                vec3 _1647 = -to_light;\n                int param_25 = _1339 + 4;\n                int param_26 = _1339 + 5;\n                vec3 _1661 = fa_light_texel(param_25).xyz;\n                vec3 _1665 = fa_light_texel(param_26).xyz;\n                vec3 _1674 = vec3(dot(_1647, _1661), dot(_1647, _1665), dot(_1647, cross(_1661, _1665)));\n                vec3 param_27 = _1674;\n                int _1678 = fa_cube_face(param_27);\n                int param_28 = _1678;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1705 = vec2(dot(_1674, cross(param_29, param_30)), dot(_1674, param_30)) / vec2(max(dot(_1674, param_29), 9.9999997473787516355514526367188e-05));\n                int _1709 = _1678 / 3;\n                vec2 param_31 = _1639.xy + (vec2(float(_1678 - (_1709 * 3)), float(_1709)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1705.x), 0.5 - (0.5 * _1705.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1339 + 7;\n            vec4 _1739 = fa_light_texel(param_33);\n            if (_1739.z > 0.5)\n            {\n                int param_34 = _1339 + 2;\n                int param_35 = _1339 + 4;\n                int param_36 = _1339 + 5;\n                vec2 param_37 = _1739.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1343 && _1591)\n            {\n                int param_42 = _1339 + 6;\n                vec4 _1786 = fa_light_texel(param_42);\n                int param_43 = _1339 + 7;\n                vec4 _1791 = fa_light_texel(param_43);\n                bool _1794 = _1786.z > 0.5;\n                bool _1801;\n                if (!_1794)\n                {\n                    _1801 = _1791.z > 0.5;\n                }\n                else\n                {\n                    _1801 = _1794;\n                }\n                if (_1801)\n                {\n                    int param_44 = _1339 + 2;\n                    vec4 _1808 = fa_light_texel(param_44);\n                    vec3 _1812 = normalize(_1808.xyz);\n                    int param_45 = _1339 + 4;\n                    vec4 _1817 = fa_light_texel(param_45);\n                    int param_46 = _1339 + 5;\n                    vec4 _1822 = fa_light_texel(param_46);\n                    if (_1794)\n                    {\n                        vec3 _1830 = -to_light;\n                        float _1837 = _1808.w;\n                        float _1853 = 0.5 / max(dot(_1830, _1812) * (sqrt(max(1.0 - (_1837 * _1837), 0.0)) / max(_1837, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1786.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1830, _1817.xyz) * _1853), 0.5 - (dot(_1830, _1822.xyz) * _1853));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1791.z > 0.5)\n                    {\n                        vec2 param_49 = _1791.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1812;\n                        vec3 param_52 = _1817.xyz;\n                        vec3 param_53 = _1822.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14868 = _1352.xyz * atten;\n    if (_1343)\n    {\n        _14868 *= fa_light_tint;\n    }\n    int _1922;\n    if (_1367)\n    {\n        _1922 = 0;\n    }\n    else\n    {\n        _1922 = ((_1355 > 1.5) && (_1355 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14868, atten, 1.0, dist, _1922);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2662;\n    if (i == 0)\n    {\n        _2662 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2680;\n        if (i == 1)\n        {\n            _2680 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2688;\n            if (i == 2)\n            {\n                _2688 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2688 = fa_shadows[24].w;\n            }\n            _2680 = _2688;\n        }\n        _2662 = _2680;\n    }\n    return _2662;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3130 = fa_vsm_texel(param);\n    int _3133 = entry & 3;\n    float _3136;\n    if (_3133 == 0)\n    {\n        _3136 = _3130.x;\n    }\n    else\n    {\n        float _3144;\n        if (_3133 == 1)\n        {\n            _3144 = _3130.y;\n        }\n        else\n        {\n            float _3152;\n            if (_3133 == 2)\n            {\n                _3152 = _3130.z;\n            }\n            else\n            {\n                _3152 = _3130.w;\n            }\n            _3144 = _3152;\n        }\n        _3136 = _3144;\n    }\n    return _3136;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3179 = 0.125 * exp2(float(level));\n    float _3185 = exp2(float(got - level));\n    float _3208 = _3179 * _3185;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3179)) + vec2(0.5))) / vec2(_3185)) * _3208), _3208, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3227 = 0.125 * exp2(float(level));\n    vec2 _3236 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3227));\n    float _3238 = _3236.x;\n    bool _3239 = _3238 < 0.0;\n    bool _3246;\n    if (!_3239)\n    {\n        _3246 = _3236.y < 0.0;\n    }\n    else\n    {\n        _3246 = _3239;\n    }\n    bool _3253;\n    if (!_3246)\n    {\n        _3253 = _3238 >= 64.0;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    bool _3260;\n    if (!_3253)\n    {\n        _3260 = _3236.y >= 64.0;\n    }\n    else\n    {\n        _3260 = _3253;\n    }\n    if (_3260)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3276 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3236)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3276.y * 64) + _3276.x;\n    float _3288 = fa_vsm_entry(param, param_1);\n    if (_3288 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3300 = (int(_3288 + 0.5) >> 14) & 15;\n    if (_3300 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3300;\n        vec2 param_4 = _3236;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3288);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3236 * _3227), _3227, _3288);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3337 = int(found.w + 0.5);\n    int _3345 = (_3337 & 16383) - 1;\n    int _3351 = int(fa_shadows[44].w + 0.5);\n    float _3355 = found.z * 0.0078125;\n    float _3360;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3360 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3360 = found.z * 0.01171875;\n    }\n    float _3373 = _3360 * b.z;\n    int _3399 = _3345 / _3351;\n    vec2 _3410 = vec2(float(_3345 - (_3399 * _3351)), float(_3399)) * 136.0;\n    uv = ((_3410 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3373)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3410 + vec2(0.5)) / fa_shadows[46].xy, (_3410 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3444 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3449;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3449 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3449 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3373)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3449 * (1.0 + (0.5 * b.w))) / _3444), _3355, _3444, ((_3355 * min(b.w, 3.0)) * 0.5) / _3444);\n    fa_vsm_fresh = float(_3337 >> 18);\n    return (_3337 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2977 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2982 = clamp(dot(n, l), 0.0, 1.0);\n    float _2988 = sqrt(1.0 - (_2982 * _2982));\n    float _2996 = min(_2988 / max(_2982, 0.20000000298023223876953125), 4.0);\n    float _3001;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3001 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3001 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3026 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3001 * _2988)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3026.xy;\n    z = vec4(0.0);\n    float _3034 = _3026.x;\n    bool _3037 = _3034 < rect.x;\n    bool _3046;\n    if (!_3037)\n    {\n        _3046 = _3034 > rect.z;\n    }\n    else\n    {\n        _3046 = _3037;\n    }\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3026.y < rect.y;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    bool _3064;\n    if (!_3055)\n    {\n        _3064 = _3026.y > rect.w;\n    }\n    else\n    {\n        _3064 = _3055;\n    }\n    bool _3071;\n    if (!_3064)\n    {\n        _3071 = _3026.z > 1.0;\n    }\n    else\n    {\n        _3071 = _3064;\n    }\n    if (_3071)\n    {\n        return false;\n    }\n    float _3080;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3080 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3080 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3026.z - ((_3080 * (1.0 + (0.5 * _2996))) / _2977), fa_shadows[ci * 1 + 20].x, _2977, ((fa_shadows[ci * 1 + 20].x * min(_2996, 3.0)) * 0.5) / _2977);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2721 = fa_shadow_depth(param, param_1);\n    float _2725;\n    if (conv.x < 0.5)\n    {\n        _2725 = _2721;\n    }\n    else\n    {\n        _2725 = (conv.y * conv.z) / (conv.z - (_2721 * (conv.z - conv.y)));\n    }\n    return _2725;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2626;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2626 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2626 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2626, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2771 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2777 = vec2(cos(_2771), sin(_2771));\n    vec2 dir = _2777;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2786;\n        if (k < 0.0)\n        {\n            _2786 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        float _2808 = clamp((_2786 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2826 = sqrt((float(i) + 0.5) * 0.0625) * _2808;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2826));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2840 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2840 < (zr - (_2826 * plane)))\n            {\n                sum += _2840;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2868 = sum / cnt;\n        float _2878;\n        if (k < 0.0)\n        {\n            _2878 = (-k) / max(_2868, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2878 = k;\n        }\n        fa_shadow_want = ((max(zr - _2868, 0.0) * unit) * _2878) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2777;\n    }\n    float lit = 0.0;\n    int _2912 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2912; i_1++)\n    {\n        float _2931 = sqrt((float(i_1) + 0.5) / float(_2912)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2931));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2931 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2912);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4433 = int(fa_shadows[25].x + 0.5);\n    if (_4433 < 1)\n    {\n        return 1.0;\n    }\n    bool _4442 = fa_shadows[29].y > 0.5;\n    float _4452 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4455;\n    if (_4442)\n    {\n        _4455 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4433 - 1;\n        _4455 = fa_shadow_split_at(param);\n    }\n    if (_4452 > _4455)\n    {\n        return 1.0;\n    }\n    int _4477 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4442)\n    {\n        int _4494 = int(fa_shadows[45].w + 0.5);\n        float _4509 = log2(max(((fa_shadows[45].x * _4452) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4514 = clamp(int(floor(_4509)), 0, _4494);\n        own = _4514;\n        if (((fa_shadows[25].y > 0.0) && (_4509 > 0.0)) && (_4514 < _4494))\n        {\n            t = clamp((fract(_4509) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4539 = (_4477 == 2) && (own < _4494);\n        wide = _4539;\n        int _4541;\n        if (_4539)\n        {\n            _4541 = min((own + 2), _4494);\n        }\n        else\n        {\n            _4541 = own;\n        }\n        m = _4541;\n        end = _4494 + 1;\n        tries = _4494 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4557 = _4433 > 1;\n        bool _4564;\n        if (_4557)\n        {\n            _4564 = _4452 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4564 = _4557;\n        }\n        if (_4564)\n        {\n            m = 1;\n        }\n        bool _4568 = _4433 > 2;\n        bool _4575;\n        if (_4568)\n        {\n            _4575 = _4452 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4575 = _4568;\n        }\n        if (_4575)\n        {\n            m = 2;\n        }\n        bool _4579 = _4433 > 3;\n        bool _4586;\n        if (_4579)\n        {\n            _4586 = _4452 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4586 = _4579;\n        }\n        if (_4586)\n        {\n            m = 3;\n        }\n        int _4590 = min(_4433, 4);\n        end = _4590;\n        tries = _4590;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4442)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4626 = clamp(dot(n, l), 0.0, 1.0);\n        float _4632 = sqrt(1.0 - (_4626 * _4626));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4632, min(_4632 / max(_4626, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4725;\n    int _4796;\n    float _4824;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4442)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4679 = fa_vsm_page_at(param_1, param_2);\n            float _4681 = _4679.w;\n            bool _4682 = _4681 >= 0.0;\n            has = _4682;\n            none = (_4681 > (-1.5)) && (!_4682);\n            if (_4682)\n            {\n                vec4 param_3 = _4679;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4702 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4702;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4718 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4718;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4725 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4725 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4477;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4725;\n            float _4767 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4767;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4796 = end;\n            }\n            else\n            {\n                _4796 = m + 1;\n            }\n            m = _4796;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4442)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4824 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4824 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4843 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4824, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4452 - (fa_shadow_split_at(param_29) - _4843)) / _4843, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4442)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4442)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4892 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4452 - (fa_shadows[24].x - _4892)) / _4892, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4913;\n        if ((found + 1) < _4433)\n        {\n            _4913 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4913 = 1.0;\n        }\n        s = mix(s, _4913, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5087 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5093;\n    if (_5087)\n    {\n        _5093 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5093 = _5087;\n    }\n    if (_5093)\n    {\n        float _5107 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5115 = vec4(fa_world_pos, 1.0);\n        float _5121 = dot(fa_mesh_fs_params[28], _5115);\n        if (_5121 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5140 = vec2(dot(fa_mesh_fs_params[26], _5115), dot(fa_mesh_fs_params[27], _5115)) / vec2(_5121);\n            float _5145 = (_5140.x * 0.5) + 0.5;\n            float _5149;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5149 = (_5140.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5149 = 0.5 - (_5140.y * 0.5);\n            }\n            bool _5165 = _5145 >= 0.0;\n            bool _5171;\n            if (_5165)\n            {\n                _5171 = _5145 < 1.0;\n            }\n            else\n            {\n                _5171 = _5165;\n            }\n            bool _5177;\n            if (_5171)\n            {\n                _5177 = _5149 >= 0.0;\n            }\n            else\n            {\n                _5177 = _5171;\n            }\n            bool _5183;\n            if (_5177)\n            {\n                _5183 = _5149 < 1.0;\n            }\n            else\n            {\n                _5183 = _5177;\n            }\n            if (_5183)\n            {\n                vec4 _5207 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5145, _5149) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5210 = _5207.w > 0.5;\n                bool _5226;\n                if (_5210)\n                {\n                    _5226 = abs(_5107 - _5207.x) <= (((0.00200000009499490261077880859375 * _5107) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5226 = _5210;\n                }\n                if (_5226)\n                {\n                    rt_hit = true;\n                    rt_vis = _5207.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5235 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5235)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5248 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5248;\n    }\n    if (rt_hit)\n    {\n        float _5253;\n        if (_5235)\n        {\n            _5253 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5253 = rt_vis;\n        }\n        return _5253;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5271 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5278 = texelFetch(fa_screen_tex_fa_shadow_smp, _5271, 0);\n    bool _5281 = _5278.w > 0.5;\n    bool _5291;\n    if (_5281)\n    {\n        _5291 = abs(d - _5278.x) <= tol;\n    }\n    else\n    {\n        _5291 = _5281;\n    }\n    if (_5291)\n    {\n        best = min(best, mod(floor(_5278.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5271;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3508 = int(face.y + 0.5);\n    int _3519 = 32 >> _3508;\n    int _3522 = 32 >> ((want < _3508) ? _3508 : want);\n    int n = _3522;\n    vec2 _3534 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3546 = ivec2(clamp(floor(_3534 * float(_3522)), vec2(0.0), vec2(float(_3522 - 1))));\n    ivec2 page = _3546;\n    int _3564 = (((((_3519 * _3519) - (_3522 * _3522)) * 4) / 3) + (_3546.y * _3522)) + _3546.x;\n    int param = int(face.x + 0.5) + (_3564 >> 2);\n    vec4 _3574 = fa_light_texel(param);\n    int _3577 = _3564 & 3;\n    float _3581;\n    if (_3577 == 0)\n    {\n        _3581 = _3574.x;\n    }\n    else\n    {\n        float _3589;\n        if (_3577 == 1)\n        {\n            _3589 = _3574.y;\n        }\n        else\n        {\n            float _3597;\n            if (_3577 == 2)\n            {\n                _3597 = _3574.z;\n            }\n            else\n            {\n                _3597 = _3574.w;\n            }\n            _3589 = _3597;\n        }\n        _3581 = _3589;\n    }\n    if (_3581 < 0.5)\n    {\n        return -1;\n    }\n    int _3616 = int(_3581 + 0.5);\n    int _3620 = (_3616 >> 14) & 15;\n    int _3622 = 32 >> _3620;\n    n = _3622;\n    float _3625 = float(_3622);\n    page = ivec2(clamp(floor(_3534 * _3625), vec2(0.0), vec2(float(_3622 - 1))));\n    int _3637 = (_3616 & 16383) - 1;\n    int _3642 = int(fa_shadows[44].w + 0.5);\n    float _3653 = ((2.0 * face.z) * q.z) / (_3625 * 128.0);\n    float _3658;\n    if (biases.y > 0.0)\n    {\n        _3658 = biases.y;\n    }\n    else\n    {\n        _3658 = 1.5 * _3653;\n    }\n    vec3 _3672 = q + (dq * _3658);\n    float _3680 = _3672.z;\n    int _3700 = _3637 / _3642;\n    vec2 _3710 = vec2(float(_3637 - (_3700 * _3642)), float(_3700)) * 136.0;\n    uv = ((_3710 + vec2(4.0)) + clamp(((((_3672.xy / vec2((2.0 * face.z) * max(_3680, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3710 + vec2(0.5)) / fa_shadows[46].xy, (_3710 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3740;\n    if (biases.x > 0.0)\n    {\n        _3740 = biases.x;\n    }\n    else\n    {\n        _3740 = 1.5 * _3653;\n    }\n    z = vec4(_3680 - (_3740 * (1.0 + (0.5 * biases.z))), _3653, (_3653 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3616 >> 18);\n    return _3620;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3774 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3781;\n    if (!_3774)\n    {\n        _3781 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3781 = _3774;\n    }\n    if (_3781)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3794 = fa_light_texel(param);\n    float _3795 = _3794.x;\n    if (_3795 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3804 = int(_3795 + 0.5);\n    int param_1 = _3804;\n    vec4 _3808 = fa_light_texel(param_1);\n    int param_2 = _3804 + 1;\n    vec4 _3813 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3816 = _3808.y;\n    if (_3816 > 0.0)\n    {\n        float _3833 = 1.0 - smoothstep(0.75 * _3816, _3816, length(world - fa_shadows[27].xyz));\n        fade = _3833;\n        if (_3833 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3841 = _3808.x;\n    bool _3842 = _3841 > 2.5;\n    int face = 0;\n    bool _3846 = _3841 > 3.5;\n    bool _3858;\n    if (!_3846)\n    {\n        bool _3851 = !_3842;\n        bool _3857;\n        if (_3851)\n        {\n            _3857 = _3841 > 1.5;\n        }\n        else\n        {\n            _3857 = _3851;\n        }\n        _3858 = _3857;\n    }\n    else\n    {\n        _3858 = _3846;\n    }\n    if (_3858)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3872 = clamp(dot(n, l), 0.0, 1.0);\n    float _3878 = sqrt(1.0 - (_3872 * _3872));\n    int _3883 = int(_3808.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3842)\n    {\n        int param_4 = _3804 + 2;\n        vec4 _3902 = fa_light_texel(param_4);\n        int param_5 = (_3804 + 3) + face;\n        vec4 _3909 = fa_light_texel(param_5);\n        if (_3909.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3920 = world - lpos;\n        vec3 axis;\n        if (_3846)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3920;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3878;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3804 + 4;\n            vec3 _3950 = fa_light_texel(param_12).xyz;\n            int param_13 = _3804 + 5;\n            vec3 _3956 = fa_light_texel(param_13).xyz;\n            int param_14 = _3804 + 6;\n            vec3 _3962 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3920, _3950), dot(_3920, _3956), dot(_3920, _3962));\n            vec3 _3982 = vec3(dot(n, _3950), dot(n, _3956), dot(n, _3962));\n            axis = _3982;\n            dq = _3982 * _3878;\n        }\n        planes = _3902.xy;\n        bool _3992 = q.z < _3902.x;\n        bool _4001;\n        if (!_3992)\n        {\n            _4001 = q.z > planes.y;\n        }\n        else\n        {\n            _4001 = _3992;\n        }\n        bool _4014;\n        if (!_4001)\n        {\n            _4014 = abs(q.x) > (_3902.w * q.z);\n        }\n        else\n        {\n            _4014 = _4001;\n        }\n        bool _4027;\n        if (!_4014)\n        {\n            _4027 = abs(q.y) > (_3902.w * q.z);\n        }\n        else\n        {\n            _4027 = _4014;\n        }\n        if (_4027)\n        {\n            return 1.0;\n        }\n        float _4034 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3813.xy, min(sqrt(1.0 - (_4034 * _4034)) / max(abs(dot(n, _3920)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3909.xy, _3902.w, 0.0);\n        int _4107 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3902.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3813.z)), int(_3909.z + 0.5), 5);\n        own = _4107;\n        bool _4112 = (_3883 == 2) && (_4107 < 5);\n        wide = _4112;\n        tries = _4112 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4121 = (_3804 + 2) + (face * 6);\n        int param_15 = _4121;\n        int param_16 = _4121 + 1;\n        int param_17 = _4121 + 3;\n        vec4 _4135 = fa_light_texel(param_17);\n        int param_18 = _4121 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4121 + 5;\n        vec4 _4144 = fa_light_texel(param_19);\n        float _4156 = _4144.x * max(dot(_4135, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4173 = clamp(dot(n, _4135.xyz), -1.0, 1.0);\n        float _4192 = min(sqrt(1.0 - (_4173 * _4173)) / max(abs(dot(n, world - lpos)) / max(dot(_4135, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4195 = _3813.y;\n        float _4197;\n        if (_4195 > 0.0)\n        {\n            _4197 = _4195;\n        }\n        else\n        {\n            _4197 = 1.5 * _4156;\n        }\n        vec4 _4217 = vec4(world + (n * (_4197 * _3878)), 1.0);\n        float _4221 = dot(_4135, _4217);\n        if (_4221 < _4144.y)\n        {\n            return 1.0;\n        }\n        vec2 _4238 = vec2(dot(fa_light_texel(param_15), _4217), dot(fa_light_texel(param_16), _4217)) / vec2(_4221);\n        uv = _4238;\n        bool _4243 = _4238.x < rect.x;\n        bool _4252;\n        if (!_4243)\n        {\n            _4252 = uv.x > rect.z;\n        }\n        else\n        {\n            _4252 = _4243;\n        }\n        bool _4261;\n        if (!_4252)\n        {\n            _4261 = uv.y < rect.y;\n        }\n        else\n        {\n            _4261 = _4252;\n        }\n        bool _4270;\n        if (!_4261)\n        {\n            _4270 = uv.y > rect.w;\n        }\n        else\n        {\n            _4270 = _4261;\n        }\n        if (_4270)\n        {\n            return 1.0;\n        }\n        float _4276 = _3813.x;\n        float _4278;\n        if (_4276 > 0.0)\n        {\n            _4278 = _4276;\n        }\n        else\n        {\n            _4278 = 1.5 * _4156;\n        }\n        z = vec4(_4221 - (_4278 * (1.0 + (0.5 * _4192))), _4156, (_4156 * min(_4192, 3.0)) * 0.5, 0.0);\n        planes = _4144.yz;\n    }\n    float s = -1.0;\n    int _4318;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4350;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3842)\n        {\n            if (wide)\n            {\n                _4318 = min((own + 2), 5);\n            }\n            else\n            {\n                _4318 = own;\n            }\n            int param_20 = _4318;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4339 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4339;\n            if (_4339 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4350 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4350 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3883;\n        float param_37 = _3808.w;\n        float param_38 = _4350;\n        float _4393 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4393 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4393;\n        if (_3842)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4413;\n    if (s < 0.0)\n    {\n        _4413 = 1.0;\n    }\n    else\n    {\n        _4413 = mix(1.0, s, fade);\n    }\n    return _4413;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5655 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5661;\n    if (_5655)\n    {\n        _5661 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5661 = _5655;\n    }\n    bool _5667;\n    if (_5661)\n    {\n        _5667 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5667 = _5661;\n    }\n    if (_5667)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5679 = fa_light_texel(param);\n        float _5680 = _5679.z;\n        if (_5680 > 0.5)\n        {\n            traced = true;\n            float _5693 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5698 = fa_rt_slope;\n            float _5699 = ((0.00200000009499490261077880859375 * _5693) + 0.00999999977648258209228515625) + _5698;\n            vec4 _5705 = vec4(world, 1.0);\n            float _5710 = dot(fa_mesh_fs_params[28], _5705);\n            if (_5710 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5727 = vec2(dot(fa_mesh_fs_params[26], _5705), dot(fa_mesh_fs_params[27], _5705)) / vec2(_5710);\n                float _5732 = (_5727.x * 0.5) + 0.5;\n                float _5736;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5736 = (_5727.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5736 = 0.5 - (_5727.y * 0.5);\n                }\n                bool _5752 = _5732 >= 0.0;\n                bool _5758;\n                if (_5752)\n                {\n                    _5758 = _5732 < 1.0;\n                }\n                else\n                {\n                    _5758 = _5752;\n                }\n                bool _5764;\n                if (_5758)\n                {\n                    _5764 = _5736 >= 0.0;\n                }\n                else\n                {\n                    _5764 = _5758;\n                }\n                bool _5770;\n                if (_5764)\n                {\n                    _5770 = _5736 < 1.0;\n                }\n                else\n                {\n                    _5770 = _5764;\n                }\n                if (_5770)\n                {\n                    ivec2 _5777 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5788 = clamp(ivec2(vec2(_5732, _5736) * fa_mesh_fs_params[24].zw), ivec2(0), _5777 - ivec2(1));\n                    float _5792;\n                    if (_5680 < 1.5)\n                    {\n                        _5792 = 1.0;\n                    }\n                    else\n                    {\n                        _5792 = (_5680 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5807 = texelFetch(fa_screen_tex_fa_shadow_smp, _5788, 0);\n                    bool _5810 = _5807.w > 0.5;\n                    bool _5820;\n                    if (_5810)\n                    {\n                        _5820 = abs(_5693 - _5807.x) <= _5699;\n                    }\n                    else\n                    {\n                        _5820 = _5810;\n                    }\n                    if (_5820)\n                    {\n                        best = mod(floor(_5807.z / _5792), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5788;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5788 + ivec2(-1);\n                        ivec2 param_2 = _5777;\n                        float param_3 = _5693;\n                        float param_4 = _5699;\n                        float param_5 = _5792;\n                        float param_6 = best;\n                        float _5845 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5845;\n                        ivec2 param_7 = _5788 + ivec2(0, -1);\n                        ivec2 param_8 = _5777;\n                        float param_9 = _5693;\n                        float param_10 = _5699;\n                        float param_11 = _5792;\n                        float param_12 = _5845;\n                        float _5859 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5859;\n                        ivec2 param_13 = _5788 + ivec2(1, -1);\n                        ivec2 param_14 = _5777;\n                        float param_15 = _5693;\n                        float param_16 = _5699;\n                        float param_17 = _5792;\n                        float param_18 = _5859;\n                        float _5873 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5873;\n                        ivec2 param_19 = _5788 + ivec2(-1, 0);\n                        ivec2 param_20 = _5777;\n                        float param_21 = _5693;\n                        float param_22 = _5699;\n                        float param_23 = _5792;\n                        float param_24 = _5873;\n                        float _5887 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5887;\n                        ivec2 param_25 = _5788 + ivec2(1, 0);\n                        ivec2 param_26 = _5777;\n                        float param_27 = _5693;\n                        float param_28 = _5699;\n                        float param_29 = _5792;\n                        float param_30 = _5887;\n                        float _5901 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5901;\n                        ivec2 param_31 = _5788 + ivec2(-1, 1);\n                        ivec2 param_32 = _5777;\n                        float param_33 = _5693;\n                        float param_34 = _5699;\n                        float param_35 = _5792;\n                        float param_36 = _5901;\n                        float _5915 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5915;\n                        ivec2 param_37 = _5788 + ivec2(0, 1);\n                        ivec2 param_38 = _5777;\n                        float param_39 = _5693;\n                        float param_40 = _5699;\n                        float param_41 = _5792;\n                        float param_42 = _5915;\n                        float _5929 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5929;\n                        ivec2 param_43 = _5788 + ivec2(1);\n                        ivec2 param_44 = _5777;\n                        float param_45 = _5693;\n                        float param_46 = _5699;\n                        float param_47 = _5792;\n                        float param_48 = _5929;\n                        float _5943 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5943;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5946 = !traced;\n    bool _5953;\n    if (!_5946)\n    {\n        _5953 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5953 = _5946;\n    }\n    if (_5953)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5966 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5966;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8097 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8104;\n    if (!_8097)\n    {\n        _8104 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8117 = fa_light_texel(param);\n    float _8118 = _8117.y;\n    float len = _8118;\n    if (_8118 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8128 = fa_mesh_fs_params[66].x > 0.0;\n    bool _8136;\n    if (_8128)\n    {\n        _8136 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _8136 = _8128;\n    }\n    vec4 _8137;\n    if (_8136)\n    {\n        _8137 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _8137 = fa_mesh_fs_params[0];\n    }\n    float _8148 = length(world - _8137.xyz);\n    float _8157 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8148);\n    if (_8157 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8163 = len;\n    float _8166 = min(_8163, 0.89999997615814208984375 * dist);\n    len = _8166;\n    float _8171 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8148);\n    float _8176 = _8171 + (0.5 * _8166);\n    vec3 _8182 = world + (gn * _8171);\n    float _8184 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8245;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8199 = (float(k) + _8184) * 0.083333335816860198974609375;\n        vec3 _8207 = _8182 + (l * (_8199 * len));\n        vec4 _8213 = vec4(_8207, 1.0);\n        float _8218 = dot(fa_mesh_fs_params[28], _8213);\n        if (_8218 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8236 = vec2(dot(fa_mesh_fs_params[26], _8213), dot(fa_mesh_fs_params[27], _8213)) / vec2(_8218);\n        float _8240 = _8236.x * 0.5;\n        float _8241 = _8240 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8245 = (_8236.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8245 = 0.5 - (_8236.y * 0.5);\n        }\n        bool _8261 = _8241 < 0.0;\n        bool _8268;\n        if (!_8261)\n        {\n            _8268 = _8241 >= 1.0;\n        }\n        else\n        {\n            _8268 = _8261;\n        }\n        bool _8275;\n        if (!_8268)\n        {\n            _8275 = _8245 < 0.0;\n        }\n        else\n        {\n            _8275 = _8268;\n        }\n        bool _8282;\n        if (!_8275)\n        {\n            _8282 = _8245 >= 1.0;\n        }\n        else\n        {\n            _8282 = _8275;\n        }\n        if (_8282)\n        {\n            break;\n        }\n        vec4 _8306 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8241, _8245) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8306.w < 0.5)\n        {\n            continue;\n        }\n        float _8324 = (dot(fa_mesh_fs_params[29].xyz, _8207) + fa_mesh_fs_params[29].w) - _8306.x;\n        if ((_8324 > _8171) && (_8324 < _8176))\n        {\n            occ = max(occ, (1.0 - (_8199 * _8199)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8241, 0.5 - _8240), min(_8245, 1.0 - _8245))));\n        }\n    }\n    return 1.0 - (occ * _8157);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9022 = fa_baked_keep(param);\n    if (_9022 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9048 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14951 = _9048.color;\n    float _14952 = _9048.attenuation;\n    float _14953 = _9048.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9052 = shadow_always || fa_light_is_area;\n    bool _9059;\n    if (!_9052)\n    {\n        _9059 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9059 = _9052;\n    }\n    bool _9068;\n    if (!_9059)\n    {\n        _9068 = dot(seen, _9048.direction) > 0.0;\n    }\n    else\n    {\n        _9068 = _9059;\n    }\n    bool _9077;\n    if (!_9068)\n    {\n        _9077 = dot(coat, _9048.direction) > 0.0;\n    }\n    else\n    {\n        _9077 = _9068;\n    }\n    bool _9084;\n    if (_9077)\n    {\n        _9084 = _9048.type == 0;\n    }\n    else\n    {\n        _9084 = _9077;\n    }\n    if (_9084 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9048.direction;\n        float _9095 = fa_shadow_factor(param_5, param_6);\n        _14953 = _9095;\n        _14951 = (_14951 * _9095) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9112;\n        if (_9077)\n        {\n            _9112 = _9048.type != 0;\n        }\n        else\n        {\n            _9112 = _9077;\n        }\n        bool _9118;\n        if (_9112)\n        {\n            _9118 = _14952 > 0.0;\n        }\n        else\n        {\n            _9118 = _9112;\n        }\n        if (_9118)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9048.direction;\n            float _9137 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14953 = _9137;\n            _14951 = (_14951 * _9137) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9156;\n    if (_9077)\n    {\n        _9156 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9156 = _9077;\n    }\n    bool _9162;\n    if (_9156)\n    {\n        _9162 = _14952 > 0.0;\n    }\n    else\n    {\n        _9162 = _9156;\n    }\n    if (_9162)\n    {\n        float _9169;\n        if (_9048.type == 0)\n        {\n            _9169 = 1000000000.0;\n        }\n        else\n        {\n            _9169 = _9048._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9048.direction;\n        float param_18 = _9169;\n        float _9187 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14953 *= _9187;\n        _14951 *= _9187;\n    }\n    float _9200 = _14952;\n    float _9201 = _9200 * _9022;\n    _14952 = _9201;\n    vec3 _9205 = _14951;\n    vec3 _9206 = _9205 * _9022;\n    _14951 = _9206;\n    return LightSample(_9048.direction, _9206, _9201, _14953, _9048._distance, _9048.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9277 = v - (n * dot(v, n));\n    vec3 t = _9277;\n    float _9281 = dot(_9277, _9277);\n    float l2 = _9281;\n    if (_9281 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9291;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9291 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9291 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9291;\n        l2 = dot(_9291, _9291);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9678;\n    if ((j == 0) || (j == 7))\n    {\n        _9678 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9688;\n        if ((j == 3) || (j == 4))\n        {\n            _9688 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9688 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9678 = _9688;\n    }\n    float _9709;\n    if ((j == 1) || (j == 2))\n    {\n        _9709 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9718;\n        if ((j == 5) || (j == 6))\n        {\n            _9718 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9718 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9709 = _9718;\n    }\n    return (pc + (ex * _9678)) + (ey * _9709);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9326 = dot(a, a);\n    float _9330 = dot(b, b);\n    if ((_9326 < 1.0000000195414813782625560981111e-24) || (_9330 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9344 = a * inversesqrt(_9326);\n    vec3 _9349 = b * inversesqrt(_9330);\n    float _9353 = dot(_9344, _9349);\n    float _9356 = abs(_9353);\n    float g = (((((((((((0.0416471660137176513671875 * _9356) - 0.1924748718738555908203125) * _9356) + 0.4179156124591827392578125) * _9356) - 0.616057217121124267578125) * _9356) + 0.777722418308258056640625) * _9356) - 0.999542415142059326171875) * _9356) + 1.570791721343994140625;\n    if (_9353 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9353 * _9353), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9344, _9349) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9413 = a.z > 0.0;\n    bool _9417 = b.z > 0.0;\n    if (_9413 && _9417)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9413 != _9417)\n        {\n            vec3 _9452 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9452.z = 0.0;\n            if (_9413)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9452;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9452;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9452;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9452;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9501 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9527 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9553 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9579 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9501;\n    vec3 param_1 = _9527;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9527;\n    vec3 param_7 = _9553;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9553;\n    vec3 param_13 = _9579;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9579;\n    vec3 param_19 = _9501;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9747 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9765;\n    for (int k = 0; k < (2 * _9747); k++)\n    {\n        bool _9762 = k >= _9747;\n        if (_9762)\n        {\n            _9765 = k - _9747;\n        }\n        else\n        {\n            _9765 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9747 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9811 = 2 * _9765;\n            int param_4 = _9811 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9811 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9811 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9848 = bvec4(_9762);\n        vec4 param_16 = vec4(_9848.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9848.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9848.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9848.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9859 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9762)\n        {\n            vec2 _15284 = sum;\n            _15284.y = _15284.y + _9859;\n            sum = _15284;\n        }\n        else\n        {\n            vec2 _15287 = sum;\n            _15287.x = _15287.x + _9859;\n            sum = _15287;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9883 = fa_light_base(param);\n    int param_1 = _9883;\n    int param_2 = _9883 + 1;\n    int param_3 = _9883 + 2;\n    int param_4 = _9883 + 4;\n    vec4 _9905 = fa_light_texel(param_4);\n    int param_5 = _9883 + 5;\n    vec4 _9910 = fa_light_texel(param_5);\n    int param_6 = _9883 + 6;\n    vec4 _9915 = fa_light_texel(param_6);\n    float _9916 = _9915.w;\n    vec3 _9921 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9923 = _9916 < 1.5;\n    bool _9930;\n    if (_9923)\n    {\n        _9930 = dot(normalize(fa_light_texel(param_3).xyz), _9921) >= 0.0;\n    }\n    else\n    {\n        _9930 = _9923;\n    }\n    if (_9930)\n    {\n        return vec3(0.0);\n    }\n    bool _9939 = (_9916 > 0.5) && _9923;\n    float _9943 = _9939 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9946 = _9905.xyz;\n    float _9948 = _9905.w;\n    vec3 _9954 = _9910.xyz;\n    float _9956 = _9910.w;\n    vec3 up = _9954 * (_9956 * _9943);\n    float _9962;\n    if (_9939)\n    {\n        _9962 = (3.1415927410125732421875 * _9948) * _9948;\n    }\n    else\n    {\n        _9962 = (4.0 * _9948) * _9956;\n    }\n    if (_9916 > 1.5)\n    {\n        vec3 _9988 = cross(_9946, -_9921);\n        vec3 perp = _9988;\n        float _9992 = dot(_9988, _9988);\n        vec3 _9995;\n        if (_9992 > 1.0000000133514319600180897396058e-10)\n        {\n            _9995 = perp * inversesqrt(_9992);\n        }\n        else\n        {\n            _9995 = _9954;\n        }\n        perp = _9995;\n        up = _9995 * _9956;\n    }\n    float _10016 = max(_9962, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10026 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10026;\n    vec3 param_10 = n;\n    vec3 param_11 = _9921;\n    vec3 param_12 = _10026;\n    vec3 param_13 = n;\n    vec3 param_14 = _9946 * (_9948 * _9943);\n    vec3 param_15 = _10026;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10057 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10057;\n    vec2 param_21 = _10057 + vec2(64.0, 0.0);\n    vec4 _10067 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9916;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10079 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10079.x) + (((f0 * _10067.x) + ((vec3(f90) - f0) * _10067.y)) * _10079.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9921, _9921)) + _10016) / _10016) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7708 = 1.0 / alpha;\n    return ((2.0 + _7708) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7708)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7743 = max(dot(L.nc, l), 0.0);\n    float _7749 = max(dot(L.nc, h), 0.0);\n    float _7758 = ((_7749 * _7749) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7758) * _7758)) * (0.5 / max(mix((2.0 * _7743) * L.coat_ndv, _7743 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7743)) * _7743;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10116;\n    if (L.sheen_on)\n    {\n        _10116 = L.sheen_scale;\n    }\n    else\n    {\n        _10116 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10116);\n    vec3 _10129 = normalize(l + v);\n    int param = li;\n    vec3 _10140 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10149 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10129), 0.0);\n        float param_3 = _10149;\n        float param_4 = ndv;\n        result += ((L.sheen * _10140) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10149)) * _10149) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10129;\n        float param_8 = max(dot(v, _10129), 0.0);\n        result += (_10140 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7611 = tdh / at;\n    float _7615 = bdh / ab;\n    float _7627 = ((_7611 * _7611) + (_7615 * _7615)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7627) * _7627);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7811 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7815 = max(_7811 * 0.25, 1.0);\n    float _7837 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7841 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7837) * pow(sqrt(max(1.0 - (_7837 * _7837), 0.0)), _7811)) * (_7811 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7841) * pow(sqrt(max(1.0 - (_7841 * _7841), 0.0)), _7815)) * (_7815 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7888 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7901 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7967 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7967) * _7967);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7901 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7888);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7901;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7901 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7888, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7888));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5313 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5320 = texelFetch(fa_screen_tex_fa_shadow_smp, _5313, 0);\n    float _5326 = abs(d - _5320.x);\n    if ((_5320.w > 0.5) && (_5326 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5326;\n        fa_rt_many_px = _5313;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5343 = vec4(world, 1.0);\n    vec2 _5362 = vec2(dot(fa_mesh_fs_params[26], _5343), dot(fa_mesh_fs_params[27], _5343)) / vec2(max(dot(fa_mesh_fs_params[28], _5343), 9.9999997473787516355514526367188e-05));\n    float _5371;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5371 = (_5362.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5371 = 0.5 - (_5362.y * 0.5);\n    }\n    ivec2 _5389 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5400 = clamp(ivec2(vec2((_5362.x * 0.5) + 0.5, _5371) * fa_mesh_fs_params[24].zw), ivec2(0), _5389 - ivec2(1));\n    float _5409 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5400;\n    ivec2 param_1 = _5389;\n    float param_2 = _5409;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5409)))\n    {\n        ivec2 param_3 = _5400 + ivec2(-1, 0);\n        ivec2 param_4 = _5389;\n        float param_5 = _5409;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5400 + ivec2(1, 0);\n        ivec2 param_7 = _5389;\n        float param_8 = _5409;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5400 + ivec2(0, -1);\n        ivec2 param_10 = _5389;\n        float param_11 = _5409;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5400 + ivec2(0, 1);\n        ivec2 param_13 = _5389;\n        float param_14 = _5409;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5400 + ivec2(-1);\n        ivec2 param_16 = _5389;\n        float param_17 = _5409;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5400 + ivec2(1, -1);\n        ivec2 param_19 = _5389;\n        float param_20 = _5409;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5400 + ivec2(-1, 1);\n        ivec2 param_22 = _5389;\n        float param_23 = _5409;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5400 + ivec2(1);\n        ivec2 param_25 = _5389;\n        float param_26 = _5409;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5400 + ivec2(-2, 0);\n        ivec2 param_28 = _5389;\n        float param_29 = _5409;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5400 + ivec2(2, 0);\n        ivec2 param_31 = _5389;\n        float param_32 = _5409;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5400 + ivec2(0, -2);\n        ivec2 param_34 = _5389;\n        float param_35 = _5409;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5400 + ivec2(0, 2);\n        ivec2 param_37 = _5389;\n        float param_38 = _5409;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5400 + ivec2(-2);\n        ivec2 param_40 = _5389;\n        float param_41 = _5409;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5400 + ivec2(2, -2);\n        ivec2 param_43 = _5389;\n        float param_44 = _5409;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5400 + ivec2(-2, 2);\n        ivec2 param_46 = _5389;\n        float param_47 = _5409;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5400 + ivec2(2);\n        ivec2 param_49 = _5389;\n        float param_50 = _5409;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5400 + ivec2(-3, 0);\n        ivec2 param_52 = _5389;\n        float param_53 = _5409;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5400 + ivec2(3, 0);\n        ivec2 param_55 = _5389;\n        float param_56 = _5409;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5400 + ivec2(0, -3);\n        ivec2 param_58 = _5389;\n        float param_59 = _5409;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5400 + ivec2(0, 3);\n        ivec2 param_61 = _5389;\n        float param_62 = _5409;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5623 = _5389.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5623, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5623, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6876 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6879 = _6876.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6879 * _6879, exp2((-9.27999973297119140625) * ndv)) * _6879) + _6876.y)) + _6876.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6311 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6318 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6325 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6331 = dot(bx.xyz, d);\n    float _6335 = dot(by.xyz, d);\n    float _6339 = dot(bz.xyz, d);\n    float _6345;\n    if (_6331 > 9.9999999747524270787835121154785e-07)\n    {\n        _6345 = (1.0 - _6311) / _6331;\n    }\n    else\n    {\n        float _6359;\n        if (_6331 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6359 = ((-1.0) - _6311) / _6331;\n        }\n        else\n        {\n            _6359 = 1000000015047466219876688855040.0;\n        }\n        _6345 = _6359;\n    }\n    float tx = _6345;\n    float _6376;\n    if (_6335 > 9.9999999747524270787835121154785e-07)\n    {\n        _6376 = (1.0 - _6318) / _6335;\n    }\n    else\n    {\n        float _6389;\n        if (_6335 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6389 = ((-1.0) - _6318) / _6335;\n        }\n        else\n        {\n            _6389 = 1000000015047466219876688855040.0;\n        }\n        _6376 = _6389;\n    }\n    float ty = _6376;\n    float _6405;\n    if (_6339 > 9.9999999747524270787835121154785e-07)\n    {\n        _6405 = (1.0 - _6325) / _6339;\n    }\n    else\n    {\n        float _6418;\n        if (_6339 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6418 = ((-1.0) - _6325) / _6339;\n        }\n        else\n        {\n            _6418 = 1000000015047466219876688855040.0;\n        }\n        _6405 = _6418;\n    }\n    float _6430 = tx;\n    float _6433 = (_6430 > 0.0) ? _6430 : 1000000015047466219876688855040.0;\n    tx = _6433;\n    float _6434 = ty;\n    float _6437 = (_6434 > 0.0) ? _6434 : 1000000015047466219876688855040.0;\n    ty = _6437;\n    float _6447 = min(_6433, min(_6437, (_6405 > 0.0) ? _6405 : 1000000015047466219876688855040.0));\n    if (_6447 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6463 = (fa_world_pos + (d * _6447)) - posw.xyz;\n    vec3 _6468;\n    if (dot(_6463, _6463) > 1.0000000133514319600180897396058e-10)\n    {\n        _6468 = normalize(_6463);\n    }\n    else\n    {\n        _6468 = d;\n    }\n    return _6468;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6144;\n    if (lv == 0)\n    {\n        _6144 = 0.0;\n    }\n    else\n    {\n        _6144 = res + 2.0;\n    }\n    float _6154;\n    if (lv == 0)\n    {\n        _6154 = 0.0;\n    }\n    else\n    {\n        _6154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6144, _6154)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6200;\n    if (res > 64.5)\n    {\n        _6200 = 5.0;\n    }\n    else\n    {\n        _6200 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6215 = clamp(rough, 0.0, 1.0) * (_6200 - 1.0);\n    int _6222 = int(min(floor(_6215), _6200 - 2.0));\n    float _6227 = _6215 - float(_6222);\n    vec3 param = d;\n    vec2 _6231 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6222;\n    vec2 param_4 = _6231;\n    vec3 _6241 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6227 < 0.00200000009499490261077880859375)\n    {\n        return _6241;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6222 + 1;\n    vec2 param_8 = _6231;\n    return mix(_6241, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6227));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6494 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6498 = _6494 > 0.0005000000237487256526947021484375;\n    bool _6504;\n    if (_6498)\n    {\n        _6504 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6504 = _6498;\n    }\n    if (_6504)\n    {\n        float _6510 = rough * rough;\n        float _6539 = 0.60000002384185791015625 * _6510;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6510)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6539, 0.0500000007450580596923828125 + _6539, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6510 * 0.60000002384185791015625)) * _6494;\n    }\n    vec4 _6603;\n    vec4 _6624;\n    vec4 _6638;\n    vec4 _6652;\n    vec4 _6666;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6494;\n        bool _6593;\n        if (_6498)\n        {\n            _6593 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6593 = _6498;\n        }\n        bool run = _6593;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6603 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6603 = fa_mesh_fs_params[47];\n            }\n            origin = _6603.xy;\n            res = _6603.z;\n            wgt = _6603.w;\n            run = _6603.w > 0.0;\n            if (t == 1)\n            {\n                _6624 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6624 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6638 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6638 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6652 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6652 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6666 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6666 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6624;\n                vec4 param_2 = _6638;\n                vec4 param_3 = _6652;\n                vec4 param_4 = _6666;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7431 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7431, _7431) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7431), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7459;\n            if (L.aniso >= 0.0)\n            {\n                _7459 = L.b;\n            }\n            else\n            {\n                _7459 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7459, v), _7459), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7490 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7490.x) + (vec3(L.f90) * _7490.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7560 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7560.x) + _7560.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _13201 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_13201 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _13201);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8427 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8431 = fa_xm_origin(param_1);\n    vec2 _8437 = (uv * _8427) - vec2(0.5);\n    vec2 _8440 = fract(_8437);\n    vec2 _8443 = floor(_8437);\n    vec2 param_2 = _8427;\n    vec2 param_3 = _8431;\n    vec2 param_4 = _8443;\n    vec2 param_5 = _8427;\n    vec2 param_6 = _8431;\n    vec2 param_7 = _8443 + vec2(1.0, 0.0);\n    vec2 param_8 = _8427;\n    vec2 param_9 = _8431;\n    vec2 param_10 = _8443 + vec2(0.0, 1.0);\n    vec2 param_11 = _8427;\n    vec2 param_12 = _8431;\n    vec2 param_13 = _8443 + vec2(1.0);\n    vec3 _8485 = vec3(_8440.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8485), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8485), vec3(_8440.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8504 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8508 = clamp(lod, 0.0, _8504);\n    int _8512 = int(floor(_8508));\n    int param = _8512;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8522 = float(_8512);\n    float _8523 = _8508 - _8522;\n    bool _8525 = _8523 > 0.001000000047497451305389404296875;\n    bool _8532;\n    if (_8525)\n    {\n        _8532 = _8522 < _8504;\n    }\n    else\n    {\n        _8532 = _8525;\n    }\n    if (_8532)\n    {\n        int param_2 = _8512 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8523));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8558 = fa_env_brdf(param, param_1);\n    vec3 _8582 = ((vec3(1.0) - clamp((f0 * _8558.x) + (vec3(f90) * _8558.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8582;\n    float _8588 = max(s.thickness, 0.0);\n    bool _8593 = _8588 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8593)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8588);\n    }\n    bool _8618 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8624;\n    if (_8618)\n    {\n        _8624 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8624 = _8618;\n    }\n    bool _8631;\n    if (!_8624)\n    {\n        _8631 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8631 = _8624;\n    }\n    if (_8631)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8646 = vec4(fa_world_pos, 1.0);\n    float _8651 = dot(fa_mesh_fs_params[28], _8646);\n    vec2 uv0 = vec2(0.5);\n    if (_8651 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8669 = vec2(dot(fa_mesh_fs_params[26], _8646), dot(fa_mesh_fs_params[27], _8646)) / vec2(_8651);\n        float _8677;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8677 = (_8669.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8677 = 0.5 - (_8669.y * 0.5);\n        }\n        uv0 = vec2((_8669.x * 0.5) + 0.5, _8677);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8698 = fa_xm_size(param_2);\n        vec2 _8706 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8698);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8706), 0).w > 0.5)\n        {\n            int _8726 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8748 = abs(dx) > _8726;\n                    bool _8756;\n                    if (!_8748)\n                    {\n                        _8756 = abs(dy) > _8726;\n                    }\n                    else\n                    {\n                        _8756 = _8748;\n                    }\n                    if (_8756)\n                    {\n                        continue;\n                    }\n                    vec4 _8777 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8706 + vec2(float(dx), float(dy)), vec2(0.0), _8698 - vec2(1.0))), 0);\n                    if (_8777.w > 0.5)\n                    {\n                        acc += _8777.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8582 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8593)\n    {\n        vec4 _8825 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8588), 1.0);\n        float _8830 = dot(fa_mesh_fs_params[28], _8825);\n        uv = vec2(0.5);\n        if (_8830 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8847 = vec2(dot(fa_mesh_fs_params[26], _8825), dot(fa_mesh_fs_params[27], _8825)) / vec2(_8830);\n            float _8855;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8855 = (_8847.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8855 = 0.5 - (_8847.y * 0.5);\n            }\n            uv = vec2((_8847.x * 0.5) + 0.5, _8855);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4957 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4960;\n            if (_4957 == 0)\n            {\n                _4960 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4968;\n                if (_4957 == 1)\n                {\n                    _4968 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4976;\n                    if (_4957 == 2)\n                    {\n                        _4976 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4984;\n                        if (_4957 == 3)\n                        {\n                            _4984 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4994 = bvec3(_4957 == 4);\n                            _4984 = vec3(_4994.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4994.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4994.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4976 = _4984;\n                    }\n                    _4968 = _4976;\n                }\n                _4960 = _4968;\n            }\n            paint = mix(_4960, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5016 = int(fa_shadows[25].x + 0.5);\n    float _5026 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5029 = _5016 > 0;\n    bool _5038;\n    if (_5029)\n    {\n        int param = _5016 - 1;\n        _5038 = _5026 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5042 = _5016 > 1;\n        bool _5049;\n        if (_5042)\n        {\n            _5049 = _5026 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5049 = _5042;\n        }\n        if (_5049)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5053 = _5016 > 2;\n        bool _5060;\n        if (_5053)\n        {\n            _5060 = _5026 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5060 = _5053;\n        }\n        if (_5060)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5064 = _5016 > 3;\n        bool _5071;\n        if (_5064)\n        {\n            _5071 = _5026 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5071 = _5064;\n        }\n        if (_5071)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _13253 = int(fa_pv_info.x + 0.5);\n    vec3 _13257;\n    if (_13253 == 0)\n    {\n        _13257 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _13264;\n        if (_13253 == 1)\n        {\n            _13264 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _13274 = bvec3(_13253 == 2);\n            _13264 = vec3(_13274.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _13274.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _13274.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _13257 = _13264;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _13257 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10285 = ivec2(frag) & ivec2(3);\n    int _10288 = _10285.x;\n    int _10291 = _10285.y;\n    int _10292 = _10291 & 1;\n    int _10305 = _10291 >> 1;\n    return (float((4 * ((2 * ((_10288 & 1) ^ _10292)) + _10292)) + ((2 * ((_10288 >> 1) ^ _10305)) + _10305)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10328 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10328)\n    {\n        vec3 param = c;\n        vec3 _10333 = fa_linear_to_srgb(param);\n        c = _10333;\n    }\n    float _10338 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10343;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10353;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _10353 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _10353 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10353, 0.0);\n        _10343 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10343 = 0.5;\n    }\n    c = floor((c * _10338) + vec3(_10343)) / vec3(_10338);\n    if (_10328)\n    {\n        vec3 param_2 = c;\n        vec3 _10383 = fa_srgb_to_linear(param_2);\n        c = _10383;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _14472 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14472 = -_14472;\n    }\n    vec2 param = fa_uv;\n    vec2 _13506 = fa_retro_uv(param);\n    bool _13513 = fa_mesh_fs_params[66].x > 0.0;\n    bool _13521;\n    if (_13513)\n    {\n        _13521 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _13521 = _13513;\n    }\n    vec4 _13522;\n    if (_13521)\n    {\n        _13522 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _13522 = fa_mesh_fs_params[0];\n    }\n    vec3 _13534 = normalize(_13522.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _14472, fa_world_tangent, _13506, fa_vertex_color, _13534, gl_FrontFacing);\n    Surface _13542 = fa_standard_surface(param_2);\n    vec3 _14503 = _13542.albedo;\n    float _14504 = _13542.alpha;\n    vec3 _14505 = _13542.normal;\n    float _14506 = _13542.metallic;\n    float _14507 = _13542.roughness;\n    float _14508 = _13542.occlusion;\n    vec3 _14509 = _13542.emission;\n    float _14510 = _13542.clearcoat;\n    float _14511 = _13542.clearcoat_roughness;\n    vec3 _14512 = _13542.sheen_color;\n    float _14513 = _13542.sheen_roughness;\n    float _14514 = _13542.anisotropy;\n    float _14515 = _13542.anisotropy_rotation;\n    float _14516 = _13542.specular;\n    float _14517 = _13542.ior;\n    vec3 _14518 = _13542.specular_color;\n    float _14519 = _13542.transmission;\n    float _14520 = _13542.thickness;\n    vec3 _14521 = _13542.attenuation_color;\n    float _14522 = _13542.attenuation_distance;\n    float _14523 = _13542.hair;\n    float _14524 = _13542.hair_shift;\n    float _14525 = _13542.hair_secondary_shift;\n    vec3 _14526 = _13542.hair_secondary_color;\n    float _14527 = _13542.hair_wrap;\n    vec2 _14528 = _13542.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _14472, fa_world_tangent, _13506, fa_vertex_color, _13534, gl_FrontFacing);\n    Surface param_4 = _13542;\n    surface(param_3, param_4);\n    _14503 = param_4.albedo;\n    _14504 = param_4.alpha;\n    _14505 = param_4.normal;\n    _14506 = param_4.metallic;\n    _14507 = param_4.roughness;\n    _14508 = param_4.occlusion;\n    _14509 = param_4.emission;\n    _14510 = param_4.clearcoat;\n    _14511 = param_4.clearcoat_roughness;\n    _14512 = param_4.sheen_color;\n    _14513 = param_4.sheen_roughness;\n    _14514 = param_4.anisotropy;\n    _14515 = param_4.anisotropy_rotation;\n    _14516 = param_4.specular;\n    _14517 = param_4.ior;\n    _14518 = param_4.specular_color;\n    _14519 = param_4.transmission;\n    _14520 = param_4.thickness;\n    _14521 = param_4.attenuation_color;\n    _14522 = param_4.attenuation_distance;\n    _14523 = param_4.hair;\n    _14524 = param_4.hair_shift;\n    _14525 = param_4.hair_secondary_shift;\n    _14526 = param_4.hair_secondary_color;\n    _14527 = param_4.hair_wrap;\n    _14528 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _14472;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14503 = param_7;\n    _14505 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_14503, _14504, _14505, _14506, _14507, _14508, _14509, _14510, _14511, _14512, _14513, _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528);\n        vec3 param_10 = _14472;\n        fa_apply_weather(param_9, param_10);\n        _14503 = param_9.albedo;\n        _14504 = param_9.alpha;\n        _14505 = param_9.normal;\n        _14506 = param_9.metallic;\n        _14507 = param_9.roughness;\n        _14508 = param_9.occlusion;\n        _14509 = param_9.emission;\n        _14510 = param_9.clearcoat;\n        _14511 = param_9.clearcoat_roughness;\n        _14512 = param_9.sheen_color;\n        _14513 = param_9.sheen_roughness;\n        _14514 = param_9.anisotropy;\n        _14515 = param_9.anisotropy_rotation;\n        _14516 = param_9.specular;\n        _14517 = param_9.ior;\n        _14518 = param_9.specular_color;\n        _14519 = param_9.transmission;\n        _14520 = param_9.thickness;\n        _14521 = param_9.attenuation_color;\n        _14522 = param_9.attenuation_distance;\n        _14523 = param_9.hair;\n        _14524 = param_9.hair_shift;\n        _14525 = param_9.hair_secondary_shift;\n        _14526 = param_9.hair_secondary_color;\n        _14527 = param_9.hair_wrap;\n        _14528 = param_9.hair_flow;\n    }\n    float param_11 = _14504;\n    float _13581 = fa_alpha_clip(param_11);\n    _14504 = _13581;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _14503;\n    }\n    else\n    {\n        vec3 _13600 = normalize(_14505);\n        bool _13606 = fa_mesh_fs_params[54].y > 0.5;\n        bool _13612;\n        if (_13606)\n        {\n            _13612 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13612 = _13606;\n        }\n        if (_13612)\n        {\n            vec3 param_12 = _13600;\n            vec3 param_13 = _13534;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _13623 = clamp(_14506, 0.0, 1.0);\n        float _13627 = clamp(_14507, 0.0500000007450580596923828125, 1.0);\n        float _13631 = _13627 * _13627;\n        float _13635 = _13631 * _13631;\n        float _13640 = max(dot(_13600, _13534), 9.9999997473787516355514526367188e-05);\n        float _13646 = 1.0 - _13623;\n        float _13647 = clamp(_14519, 0.0, 1.0) * _13646;\n        vec3 _13656 = (_14503 * _13646) * (1.0 - _13647);\n        vec3 _13663 = mix(vec3(0.039999999105930328369140625), _14503, vec3(_13623));\n        vec3 f0 = _13663;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _14472, fa_world_tangent, _13506, fa_vertex_color, _13534, gl_FrontFacing);\n        Surface param_15 = Surface(_14503, _14504, _14505, _14506, _14507, _14508, _14509, _14510, _14511, _14512, _14513, _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528);\n        vec3 param_16 = _13600;\n        vec3 param_17 = _13534;\n        float param_18 = _13623;\n        float param_19 = _13627;\n        vec3 param_20 = _13663;\n        FaLayers _13679 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        vec3 param_21 = _13600;\n        vec3 lit = (fa_indirect_diffuse(param_21) * _13656) * _14508;\n        if (_13679.on)\n        {\n            lit *= _13679.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _13777;\n        float _13848;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_22 = ln;\n            int _13720 = fa_cl_light(param_22);\n            int param_23 = _13720;\n            if (fa_baked_keep(param_23) <= 0.0)\n            {\n                continue;\n            }\n            bool _13734 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _13741;\n            if (_13734)\n            {\n                int param_24 = _13720;\n                _13741 = !fa_light_looped(param_24);\n            }\n            else\n            {\n                _13741 = _13734;\n            }\n            if (_13741)\n            {\n                continue;\n            }\n            vec3 sgn = _14472;\n            bool _13750 = fa_mesh_fs_params[59].x > 0.0;\n            bool _13757;\n            if (_13750)\n            {\n                int param_25 = _13720;\n                _13757 = fa_light_type(param_25) < 2.5;\n            }\n            else\n            {\n                _13757 = _13750;\n            }\n            if (_13757)\n            {\n                int param_26 = _13720;\n                vec3 param_27 = fa_world_pos;\n                vec3 param_28 = _14472;\n                sgn = fa_leaf_shadow_normal(param_26, param_27, param_28);\n            }\n            bool _13776;\n            if (_13679.on)\n            {\n                _13776 = _13679.coat > 0.0;\n            }\n            else\n            {\n                _13776 = _13679.on;\n            }\n            if (_13776)\n            {\n                _13777 = _13679.nc;\n            }\n            else\n            {\n                _13777 = _13600;\n            }\n            bool _13797;\n            if (!_13750)\n            {\n                _13797 = _13679.on && _13679.hair_on;\n            }\n            else\n            {\n                _13797 = _13750;\n            }\n            int param_29 = _13720;\n            vec3 param_30 = fa_world_pos;\n            vec3 param_31 = sgn;\n            vec3 param_32 = _13600;\n            vec3 param_33 = _13777;\n            bool param_34 = _13797;\n            LightSample _13812 = fa_light_shadowed(param_29, param_30, param_31, param_32, param_33, param_34);\n            float _13819 = dot(_13600, _13812.direction);\n            float _13820 = max(_13819, 0.0);\n            float _13826 = _13812.attenuation * _13812.shadow;\n            vec3 _13831 = normalize(_13812.direction + _13534);\n            float _13836 = max(dot(_13600, _13831), 0.0);\n            float _13841 = max(dot(_13534, _13831), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13679.on)\n                {\n                    _13848 = _13679.f90;\n                }\n                else\n                {\n                    _13848 = 1.0;\n                }\n                int param_35 = _13720;\n                vec3 param_36 = fa_world_pos;\n                vec3 param_37 = _13600;\n                vec3 param_38 = _13534;\n                vec3 param_39 = _13656;\n                vec3 param_40 = f0;\n                float param_41 = _13848;\n                float param_42 = _13627;\n                float param_43 = _13640;\n                float param_44 = _13826;\n                vec3 area = fa_area_shade(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44);\n                if (_13679.on)\n                {\n                    FaLayers param_45 = _13679;\n                    vec3 param_46 = area;\n                    int param_47 = _13720;\n                    vec3 param_48 = _13600;\n                    vec3 param_49 = _13534;\n                    vec3 param_50 = _13812.direction;\n                    float param_51 = _13640;\n                    float param_52 = _13826;\n                    area = fa_area_layers(param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13679.on)\n                {\n                    FaLayers param_53 = _13679;\n                    vec3 param_54 = _13656;\n                    vec3 param_55 = f0;\n                    vec3 param_56 = _13600;\n                    vec3 param_57 = _13534;\n                    vec3 param_58 = _13812.direction;\n                    vec3 param_59 = _13831;\n                    float param_60 = _13820;\n                    float param_61 = _13640;\n                    float param_62 = _13836;\n                    float param_63 = _13841;\n                    float param_64 = _13631;\n                    float param_65 = _13635;\n                    int param_66 = _13720;\n                    lit += (fa_layers_light(param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65) * ((fa_light_rgb(param_66) * fa_light_tint) * _13826));\n                }\n                else\n                {\n                    float _13952 = ((_13836 * _13836) * (_13635 - 1.0)) + 1.0;\n                    int param_67 = _13720;\n                    lit += (((_13656 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13841, 5.0))) * (((_13635 / ((3.1415927410125732421875 * _13952) * _13952)) * (0.5 / max(mix((2.0 * _13820) * _13640, _13820 + _13640, _13631), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13820))) * (fa_light_rgb(param_67) * fa_light_tint)) * (_13820 * _13826));\n                }\n            }\n            if (_13750 && (!fa_light_is_area))\n            {\n                float _14020 = clamp(-_13819, 0.0, 1.0);\n                if (_14020 > 0.0)\n                {\n                    int param_68 = _13720;\n                    lit += (((_13656 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_68) * fa_light_tint)) * (((_13826 * _14020) * pow(clamp(dot(_13534, -_13812.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_69 = fa_world_pos;\n            vec3 param_70 = _13656;\n            vec3 param_71 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _14072 = fa_rt_many(param_69, param_70, param_71);\n            lit += _14072;\n        }\n        FaLayers param_72 = _13679;\n        vec3 param_73 = _13600;\n        vec3 param_74 = _13534;\n        vec3 param_75 = f0;\n        float param_76 = _13627;\n        float param_77 = _14508;\n        vec3 param_78 = _13600;\n        float param_79 = _13627;\n        lit += (fa_layers_ibl(param_72, param_73, param_74, param_75, param_76, param_77) * fa_pv_reflect(param_78, param_79));\n        if (_13647 > 0.0)\n        {\n            float _14103;\n            if (_13679.on)\n            {\n                _14103 = _13679.f90;\n            }\n            else\n            {\n                _14103 = 1.0;\n            }\n            float _14111;\n            if (_13679.on)\n            {\n                _14111 = _13679.base_scale;\n            }\n            else\n            {\n                _14111 = 1.0;\n            }\n            Surface param_80 = Surface(_14503, _14504, _14505, _14506, _14507, _14508, _14509, _14510, _14511, _14512, _14513, _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528);\n            vec3 param_81 = _13600;\n            vec3 param_82 = _13534;\n            float param_83 = _13627;\n            vec3 param_84 = f0;\n            float param_85 = _14103;\n            float param_86 = _14111;\n            float param_87 = _13647;\n            float param_88 = fa_tr_blend;\n            vec3 _14135 = fa_transmitted(param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88);\n            fa_tr_blend = param_88;\n            lit += _14135;\n        }\n        result = lit;\n    }\n    vec3 _14142 = result;\n    vec3 _14143 = _14142 + _14509;\n    result = _14143;\n    vec3 param_89 = _14143;\n    vec3 param_90 = fa_world_pos;\n    vec3 _14149 = fa_shadow_debug(param_89, param_90);\n    result = _14149;\n    vec3 param_91 = _14149;\n    result = fa_pv_debug(param_91);\n    bool _14155 = fa_mesh_fs_params[7].w > 0.0;\n    bool _14162;\n    if (!_14155)\n    {\n        _14162 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _14162 = _14155;\n    }\n    if (_14162)\n    {\n        bool _14178;\n        if (_13513)\n        {\n            _14178 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _14178 = _13513;\n        }\n        vec4 _14179;\n        if (_14178)\n        {\n            _14179 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _14179 = fa_mesh_fs_params[0];\n        }\n        vec3 _14189 = fa_world_pos - _14179.xyz;\n        float _14195 = dot(_14189, fa_mesh_fs_params[9].xyz);\n        bool _14199 = fa_mesh_fs_params[9].w > 0.5;\n        float _14200;\n        if (_14199)\n        {\n            _14200 = _14195;\n        }\n        else\n        {\n            _14200 = length(_14189);\n        }\n        float _14212 = _14200 - fa_mesh_fs_params[8].x;\n        if (_14212 > 0.0)\n        {\n            float _14221 = fa_mesh_fs_params[7].w * _14212;\n            float tau = _14221 * _14221;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _14237;\n                if (_14199)\n                {\n                    _14237 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _14195);\n                }\n                else\n                {\n                    bool _14257;\n                    if (_13513)\n                    {\n                        _14257 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _14257 = _13513;\n                    }\n                    vec4 _14258;\n                    if (_14257)\n                    {\n                        _14258 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _14258 = fa_mesh_fs_params[0];\n                    }\n                    _14237 = _14258.y;\n                }\n                float _14277 = mix(_14237, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _14200, 0.0, 1.0));\n                float _14281 = fa_world_pos.y - _14277;\n                float _14286 = _14277 - fa_mesh_fs_params[8].z;\n                float _14291 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _14294 = _14286 <= 0.0;\n                bool _14295 = !_14294;\n                bool _14301;\n                if (_14295)\n                {\n                    _14301 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14301 = _14294;\n                }\n                float _14302;\n                if (_14301)\n                {\n                    _14302 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _14302 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _14286, 80.0));\n                }\n                bool _14329;\n                if (_14295)\n                {\n                    _14329 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14329 = _14294;\n                }\n                float _14330;\n                if (_14329)\n                {\n                    _14330 = fa_mesh_fs_params[8].y * _14286;\n                }\n                else\n                {\n                    _14330 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14286, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _14355 = _14291 <= 0.0;\n                bool _14362;\n                if (!_14355)\n                {\n                    _14362 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14362 = _14355;\n                }\n                float _14363;\n                if (_14362)\n                {\n                    _14363 = fa_mesh_fs_params[8].y * _14291;\n                }\n                else\n                {\n                    _14363 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _14291, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _14390;\n                if (abs(_14281) < 0.001000000047497451305389404296875)\n                {\n                    _14390 = _14302;\n                }\n                else\n                {\n                    _14390 = (_14363 - _14330) / _14281;\n                }\n                tau += (_14212 * max(_14390, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_14200 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _14443 = 1.0 - fa_tr_blend;\n        result /= vec3(_14443);\n        _14504 *= _14443;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_92 = result;\n        vec3 _14460 = fa_retro_depth(param_92);\n        result = _14460;\n    }\n    fa_frag_color = vec4(result, _14504);\n}\n\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_812",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2674",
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
            "inst_name": "_10207",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_812",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2674",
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
            "inst_name": "_10207",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_812",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2674",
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
            "inst_name": "_10207",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_812",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
            "inst_name": "_2674",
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
            "inst_name": "_10207",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _290;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _290 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _290 = uv;\n    }\n    return _290;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _273 = fa_linear_to_srgb(param);\n        c = _273;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _282 = fa_srgb_to_linear(param_1);\n            c = _282;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _80;\n    if (i.front_facing)\n    {\n        _80 = i.world_normal;\n    }\n    else\n    {\n        _80 = -i.world_normal;\n    }\n    vec3 _105 = normalize(i.world_tangent.xyz - (_80 * dot(_80, i.world_tangent.xyz)));\n    vec3 _133 = normalize(((_105 * m.x) + ((cross(_80, _105) * i.world_tangent.w) * m.y)) + (_80 * m.z));\n    vec3 _136;\n    if (i.front_facing)\n    {\n        _136 = _133;\n    }\n    else\n    {\n        _136 = -_133;\n    }\n    return _136;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _340 = fa_tex_fix(param_2, param_3);\n    vec4 _1056 = base_t;\n    _1056.x = _340.x;\n    _1056.y = _340.y;\n    _1056.z = _340.z;\n    base_t = _1056;\n    vec4 _356 = (_1056 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _999 = i.world_normal;\n    vec2 _1022 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _394 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_394 * 2.0) - vec3(1.0);\n        bool _402 = fa_mesh_fs_params[58].w > 0.5;\n        bool _409;\n        if (_402)\n        {\n            _409 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _409 = _402;\n        }\n        if (_409)\n        {\n            _1022 = m.xy;\n        }\n        else\n        {\n            vec3 _418 = m;\n            vec2 _420 = _418.xy * fa_mesh_fs_params[6].x;\n            vec3 _1064 = _418;\n            _1064.x = _420.x;\n            _1064.y = _420.y;\n            m = _1064;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1064;\n            _999 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _451 = fa_tex_fix(param_12, param_13);\n    vec4 _1067 = mrt;\n    _1067.x = _451.x;\n    _1067.y = _451.y;\n    _1067.z = _451.z;\n    mrt = _1067;\n    vec4 _483 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _483.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _495 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _527 = fa_tex_fix(param_20, param_21);\n    float _1004 = fa_mesh_fs_params[20].x;\n    float _1005 = fa_mesh_fs_params[20].y;\n    float _1008 = fa_mesh_fs_params[20].z;\n    float _1007 = fa_mesh_fs_params[21].w;\n    float _1010 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1004 *= _495.y;\n            _1005 *= _495.z;\n            _1007 *= _483.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1008 *= mrt.x;\n            _1010 *= mrt.w;\n        }\n    }\n    return Surface(_356.xyz, _356.w, _999, clamp(fa_mesh_fs_params[5].x * _451.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _451.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_495.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _527), _1004, _1005, fa_mesh_fs_params[21].xyz, _1007, _1008, fa_mesh_fs_params[20].w, _1010, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1022);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _165;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _165 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _165 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_165, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _193 = fa_dither_noise();\n        bool _196;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _196 = _193 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _196 = _193 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_196)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _870 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _870 = -_870;\n    }\n    vec2 param = fa_uv;\n    vec2 _697 = fa_retro_uv(param);\n    bool _704 = fa_mesh_fs_params[66].x > 0.0;\n    bool _712;\n    if (_704)\n    {\n        _712 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _712 = _704;\n    }\n    vec4 _713;\n    if (_712)\n    {\n        _713 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _713 = fa_mesh_fs_params[0];\n    }\n    vec3 _726 = normalize(_713.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _870, fa_world_tangent, _697, fa_vertex_color, _726, gl_FrontFacing);\n    Surface _731 = fa_standard_surface(param_1);\n    vec3 _894 = _731.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _870, fa_world_tangent, _697, fa_vertex_color, _726, gl_FrontFacing);\n    Surface param_3 = _731;\n    surface(param_2, param_3);\n    _894 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _741 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _747 = normalize(_894);\n    vec3 _762 = normalize(vec3(dot(fa_pre_r0, _747), dot(fa_pre_r1, _747), dot(fa_pre_r2, _747)));\n    float _774 = _762.z;\n    vec2 e = _762.xy / vec2((abs(_762.x) + abs(_762.y)) + abs(_774));\n    if (_774 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _817 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _824;\n    if (_817)\n    {\n        _824 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _824 = _817;\n    }\n    if (_824)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_214",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_214",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_214",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_214",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_307, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _178 = fa_linear_to_srgb(param);\n        c = _178;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _187 = fa_srgb_to_linear(param_1);\n            c = _187;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _64;\n    if (i.front_facing)\n    {\n        _64 = i.world_normal;\n    }\n    else\n    {\n        _64 = -i.world_normal;\n    }\n    vec3 _89 = normalize(i.world_tangent.xyz - (_64 * dot(_64, i.world_tangent.xyz)));\n    vec3 _117 = normalize(((_89 * m.x) + ((cross(_64, _89) * i.world_tangent.w) * m.y)) + (_64 * m.z));\n    vec3 _120;\n    if (i.front_facing)\n    {\n        _120 = _117;\n    }\n    else\n    {\n        _120 = -_117;\n    }\n    return _120;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _236 = fa_tex_fix(param_2, param_3);\n    vec4 _832 = base_t;\n    _832.x = _236.x;\n    _832.y = _236.y;\n    _832.z = _236.z;\n    base_t = _832;\n    vec4 _252 = (_832 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _781 = i.world_normal;\n    vec2 _804 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _291 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_291 * 2.0) - vec3(1.0);\n        bool _299 = fa_mesh_fs_params[58].w > 0.5;\n        bool _306;\n        if (_299)\n        {\n            _306 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _306 = _299;\n        }\n        if (_306)\n        {\n            _804 = m.xy;\n        }\n        else\n        {\n            vec3 _315 = m;\n            vec2 _317 = _315.xy * fa_mesh_fs_params[6].x;\n            vec3 _840 = _315;\n            _840.x = _317.x;\n            _840.y = _317.y;\n            m = _840;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _840;\n            _781 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _348 = fa_tex_fix(param_12, param_13);\n    vec4 _843 = mrt;\n    _843.x = _348.x;\n    _843.y = _348.y;\n    _843.z = _348.z;\n    mrt = _843;\n    vec4 _380 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _380.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _392 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _424 = fa_tex_fix(param_20, param_21);\n    float _786 = fa_mesh_fs_params[20].x;\n    float _787 = fa_mesh_fs_params[20].y;\n    float _790 = fa_mesh_fs_params[20].z;\n    float _789 = fa_mesh_fs_params[21].w;\n    float _792 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _786 *= _392.y;\n            _787 *= _392.z;\n            _789 *= _380.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _790 *= mrt.x;\n            _792 *= mrt.w;\n        }\n    }\n    return Surface(_252.xyz, _252.w, _781, clamp(fa_mesh_fs_params[5].x * _348.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _348.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_392.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _424), _786, _787, fa_mesh_fs_params[21].xyz, _789, _790, fa_mesh_fs_params[20].w, _792, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _804);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _652 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _652 = -_652;\n    }\n    bool _591 = fa_mesh_fs_params[66].x > 0.0;\n    bool _601;\n    if (_591)\n    {\n        _601 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _601 = _591;\n    }\n    vec4 _602;\n    if (_601)\n    {\n        _602 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _602 = fa_mesh_fs_params[0];\n    }\n    vec3 _615 = normalize(_602.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _652, fa_world_tangent, fa_uv, fa_vertex_color, _615, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _652, fa_world_tangent, fa_uv, fa_vertex_color, _615, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "inst_name": "_162",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_631",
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
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(fa_skin[0].y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    vec4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexID >= _290)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        vec4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexID) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _424 = tangent;\n    vec3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            vec4 _456 = tangent;\n            vec4 _458 = tangent;\n            vec4 _463 = tangent;\n            vec3 _465 = _463.xyz * inversesqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _623 = _580.world_pos;\n    fa_world_pos = _623;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_623, 1.0);\n}\n\n",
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
            "inst_name": "_192",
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
            "inst_name": "_257",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_631",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _282 = int(fa_skin[1].x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = uintBitsToFloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            vec4 _415 = vec4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _543;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _609 = _566.world_pos;\n    fa_world_pos = _609;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_609, 1.0);\n}\n\n",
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
            "inst_name": "_181",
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
            "inst_name": "_268",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_631",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _308 = int(fa_skin[1].x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = uintBitsToFloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            vec4 _441 = vec4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(fa_skin[0].y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    vec4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexID >= _549)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        vec4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexID) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _683 = tangent;\n    vec3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            vec4 _715 = tangent;\n            vec4 _717 = tangent;\n            vec4 _722 = tangent;\n            vec3 _724 = _722.xyz * inversesqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _810 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _810;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _892 = _849.world_pos;\n    fa_world_pos = _892;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_892, 1.0);\n}\n\n",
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
            "inst_name": "_207",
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
            "inst_name": "_294",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_220",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_631",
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
      "fsFrom": "shadow"
    }
  }
}
