{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6476[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[67];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7801;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7801 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7801 = uv;\n    }\n    return _7801;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1674 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1689;\n    if (!_1681)\n    {\n        _1689 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1689 = _1681;\n    }\n    bool _1696;\n    if (!_1689)\n    {\n        _1696 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1696 = _1689;\n    }\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    if (_1703)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1713 = vec4(world_pos, 1.0);\n    float _1719 = dot(fa_mesh_fs_params[16], _1713);\n    if (!(_1719 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1741 = vec2(dot(fa_mesh_fs_params[14], _1713), dot(fa_mesh_fs_params[15], _1713)) / vec2(_1719);\n    int _1745 = int(fa_mesh_fs_params[18].x);\n    int _1749 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1749) + clamp(int(floor(((_1741.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1749 - 1)) * _1745)) + clamp(int(floor(((_1741.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1745 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1825 = fa_cluster_texel(param);\n    return ivec2(int(_1825.x), int(_1825.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7497 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7500 = fwidth(_7497);\n    bool _7503 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7510;\n    if (!_7503)\n    {\n        _7510 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7510 = _7503;\n    }\n    if (_7510)\n    {\n        fa_rt_slope = min(1.5 * _7500, 0.100000001490116119384765625 * _7497);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7525 = fa_cluster_lookup(param);\n    fa_cl_slot = _7525.x;\n    fa_cl_local = _7525.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7785 = fa_linear_to_srgb(param);\n        c = _7785;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7793 = fa_srgb_to_linear(param_1);\n            c = _7793;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _546;\n    if (i.front_facing)\n    {\n        _546 = i.world_normal;\n    }\n    else\n    {\n        _546 = -i.world_normal;\n    }\n    vec3 _570 = normalize(i.world_tangent.xyz - (_546 * dot(_546, i.world_tangent.xyz)));\n    vec3 _597 = normalize(((_570 * m.x) + ((cross(_546, _570) * i.world_tangent.w) * m.y)) + (_546 * m.z));\n    vec3 _600;\n    if (i.front_facing)\n    {\n        _600 = _597;\n    }\n    else\n    {\n        _600 = -_597;\n    }\n    return _600;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7947 = fa_tex_fix(param_2, param_3);\n    vec4 _12267 = base_t;\n    _12267.x = _7947.x;\n    _12267.y = _7947.y;\n    _12267.z = _7947.z;\n    base_t = _12267;\n    vec4 _7961 = (_12267 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11969 = i.world_normal;\n    vec2 _11992 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7996 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7996 * 2.0) - vec3(1.0);\n        bool _8003 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8010;\n        if (_8003)\n        {\n            _8010 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8010 = _8003;\n        }\n        if (_8010)\n        {\n            _11992 = m.xy;\n        }\n        else\n        {\n            vec3 _8019 = m;\n            vec2 _8021 = _8019.xy * fa_mesh_fs_params[6].x;\n            vec3 _12275 = _8019;\n            _12275.x = _8021.x;\n            _12275.y = _8021.y;\n            m = _12275;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12275;\n            _11969 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8051 = fa_tex_fix(param_12, param_13);\n    vec4 _12278 = mrt;\n    _12278.x = _8051.x;\n    _12278.y = _8051.y;\n    _12278.z = _8051.z;\n    mrt = _12278;\n    vec4 _8081 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8081.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8092 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8124 = fa_tex_fix(param_20, param_21);\n    float _11974 = fa_mesh_fs_params[20].x;\n    float _11975 = fa_mesh_fs_params[20].y;\n    float _11978 = fa_mesh_fs_params[20].z;\n    float _11977 = fa_mesh_fs_params[21].w;\n    float _11980 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11974 *= _8092.y;\n            _11975 *= _8092.z;\n            _11977 *= _8081.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11978 *= mrt.x;\n            _11980 *= mrt.w;\n        }\n    }\n    return Surface(_7961.xyz, _7961.w, _11969, clamp(fa_mesh_fs_params[5].x * _8051.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8051.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8092.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8124), _11974, _11975, fa_mesh_fs_params[21].xyz, _11977, _11978, fa_mesh_fs_params[20].w, _11980, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _11992);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1905 = rect.zw - rect.xy;\n    vec2 _1909 = _1905 * atlas;\n    vec2 _1913 = ddx * _1909;\n    vec2 _1917 = ddy * _1909;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1905), clamp(0.5 * log2(max(max(dot(_1913, _1913), dot(_1917, _1917)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1950 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return;\n    }\n    vec3 _1963 = dFdx(world_pos);\n    vec3 _1966 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1970 = fa_cluster_texel(param);\n    int _1974 = int(_1970.w);\n    if (_1974 < 1)\n    {\n        return;\n    }\n    int _1984 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1984;\n    vec4 _1988 = fa_light_texel(param_1);\n    vec2 _1991 = _1988.yz;\n    int _1995 = int(_1988.w);\n    int param_2 = _1984 + 1;\n    vec4 _2000 = fa_light_texel(param_2);\n    float _2001 = _2000.x;\n    int _2007 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2011 = int(_1970.z);\n    vec3 _2276;\n    for (int k = 0; k < _1974; k++)\n    {\n        int _2024 = _2011 + k;\n        int param_3 = _1995 + (_2024 >> 2);\n        int _2041 = (_1984 + 2) + (int(fa_light_texel(param_3)[_2024 & 3]) * 7);\n        int param_4 = _2041 + 6;\n        vec4 _2046 = fa_light_texel(param_4);\n        if (((int(_2046.w + 0.5) >> _2007) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2041;\n        vec4 _2061 = fa_light_texel(param_5);\n        int param_6 = _2041 + 1;\n        vec4 _2066 = fa_light_texel(param_6);\n        int param_7 = _2041 + 2;\n        vec4 _2071 = fa_light_texel(param_7);\n        vec3 _2074 = _2061.xyz;\n        float _2079 = dot(_2074, world_pos) + _2061.w;\n        vec3 _2081 = _2066.xyz;\n        float _2086 = dot(_2081, world_pos) + _2066.w;\n        vec3 _2088 = _2071.xyz;\n        float _2093 = dot(_2088, world_pos) + _2071.w;\n        bool _2098 = abs(_2079) > 0.5;\n        bool _2106;\n        if (!_2098)\n        {\n            _2106 = abs(_2086) > 0.5;\n        }\n        else\n        {\n            _2106 = _2098;\n        }\n        bool _2114;\n        if (!_2106)\n        {\n            _2114 = abs(_2093) > 0.5;\n        }\n        else\n        {\n            _2114 = _2106;\n        }\n        if (_2114)\n        {\n            continue;\n        }\n        float _2129 = clamp(dot(geo_normal, normalize(_2088)) * _2046.z, 0.0, 1.0);\n        if (_2129 <= 0.0)\n        {\n            continue;\n        }\n        float _2149 = (clamp((0.5 - abs(_2093)) * 10.0, 0.0, 1.0) * _2129) * _2046.x;\n        vec2 _2157 = vec2(_2079 + 0.5, 0.5 - _2086);\n        vec2 _2167 = vec2(dot(_2074, _1963), dot(_2081, _1963));\n        vec2 _2177 = vec2(dot(_2074, _1966), dot(_2081, _1966));\n        int param_8 = _2041 + 5;\n        vec4 _2182 = fa_light_texel(param_8);\n        int param_9 = _2041 + 3;\n        vec4 _2187 = fa_light_texel(param_9);\n        int param_10 = _2041 + 4;\n        vec4 _2192 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2182.xyz;\n        bool _2202 = _2187.z > _2187.x;\n        if (_2202)\n        {\n            vec4 param_11 = _2187;\n            vec2 param_12 = _2157;\n            vec2 param_13 = _1991;\n            vec2 param_14 = _2167;\n            vec2 param_15 = _2177;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2001 > 0.5) && (_2001 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2228 = fa_dc_to_linear(param_16);\n                vec4 _12070 = tx;\n                _12070.x = _2228.x;\n                _12070.y = _2228.y;\n                _12070.z = _2228.z;\n                tx = _12070;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2149 * tex_a) * _2182.w, 0.0, 1.0)));\n        if (_2192.z > _2192.x)\n        {\n            vec4 param_17 = _2192;\n            vec2 param_18 = _2157;\n            vec2 param_19 = _1991;\n            vec2 param_20 = _2167;\n            vec2 param_21 = _2177;\n            vec4 _2272 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2001 > 1.5)\n            {\n                vec3 param_22 = _2272.xyz;\n                vec3 _2282 = fa_dc_to_srgb(param_22);\n                _2276 = _2282;\n            }\n            else\n            {\n                _2276 = _2272.xyz;\n            }\n            vec3 _2291 = (_2276 * 2.0) - vec3(1.0);\n            vec2 _2296 = _2291.xy * _2046.y;\n            vec3 _2318 = (normalize(_2074) * _2296.x) + (normalize(_2081) * _2296.y);\n            vec3 _2321 = normalize(normal);\n            normal = normalize(mix(_2321, normalize((_2321 * max(_2291.z, 0.0500000007450580596923828125)) + (_2318 - (_2321 * dot(_2321, _2318)))), vec3(clamp(_2149 * (_2202 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8455 = ix < org.x;\n    bool _8464;\n    if (!_8455)\n    {\n        _8464 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8464 = _8455;\n    }\n    bool _8472;\n    if (!_8464)\n    {\n        _8472 = iz < org.y;\n    }\n    else\n    {\n        _8472 = _8464;\n    }\n    bool _8481;\n    if (!_8472)\n    {\n        _8481 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8481 = _8472;\n    }\n    if (_8481)\n    {\n        return 0.0;\n    }\n    int _8491 = ((ix & 31) * 32) + (iz & 31);\n    int _8496 = base + (_8491 >> 2);\n    vec4 _8507 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8496 & 1023, _8496 >> 10), 0);\n    int _8510 = _8491 & 3;\n    float _8514;\n    if (_8510 == 0)\n    {\n        _8514 = _8507.x;\n    }\n    else\n    {\n        float _8522;\n        if (_8510 == 1)\n        {\n            _8522 = _8507.y;\n        }\n        else\n        {\n            float _8530;\n            if (_8510 == 2)\n            {\n                _8530 = _8507.z;\n            }\n            else\n            {\n                _8530 = _8507.w;\n            }\n            _8522 = _8530;\n        }\n        _8514 = _8522;\n    }\n    return float(y < (_8514 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[63].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8560 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8565 = _8560.xz - vec2(0.5);\n    vec2 _8568 = floor(_8565);\n    vec2 _8572 = _8565 - _8568;\n    int _8576 = int(_8568.x);\n    int _8580 = int(_8568.y);\n    int _8584 = int(fa_mesh_fs_params[63].x);\n    ivec2 _8592 = ivec2(int(fa_mesh_fs_params[63].y), int(fa_mesh_fs_params[63].z));\n    int param = _8576;\n    int param_1 = _8580;\n    float _8600 = _8560.y;\n    float param_2 = _8600;\n    int param_3 = _8584;\n    ivec2 param_4 = _8592;\n    int _8608 = _8576 + 1;\n    int param_5 = _8608;\n    int param_6 = _8580;\n    float param_7 = _8600;\n    int param_8 = _8584;\n    ivec2 param_9 = _8592;\n    int _8622 = _8580 + 1;\n    int param_10 = _8576;\n    int param_11 = _8622;\n    float param_12 = _8600;\n    int param_13 = _8584;\n    ivec2 param_14 = _8592;\n    int param_15 = _8608;\n    int param_16 = _8622;\n    float param_17 = _8600;\n    int param_18 = _8584;\n    ivec2 param_19 = _8592;\n    float _8652 = _8572.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8652), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8652), _8572.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[64].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8242 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8252 = _8242 + vec3(dot(_8242, _8242.yzx + vec3(33.3300018310546875)));\n    return fract((_8252.x + _8252.y) * _8252.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8266 = floor(p);\n    vec2 _8269 = fract(p);\n    vec2 _8277 = (_8269 * _8269) * (vec2(3.0) - (_8269 * 2.0));\n    vec2 _8282 = mod(_8266, vec2(period));\n    vec2 _8289 = mod(_8266 + vec2(1.0), vec2(period));\n    vec2 param = _8282;\n    vec2 param_1 = vec2(_8289.x, _8282.y);\n    float _8301 = _8277.x;\n    vec2 param_2 = vec2(_8282.x, _8289.y);\n    vec2 param_3 = _8289;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8301), mix(fa_hash21(param_2), fa_hash21(param_3), _8301), _8277.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8344 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8344 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8352 = xz * 3.0;\n    vec2 _8358 = mod(floor(_8352), vec2(3840.0));\n    vec2 param = _8358 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8376 = fract(_8352) - vec2(0.5);\n    vec2 param_1 = _8358 + vec2(3.0);\n    vec2 param_2 = _8358 + vec2(29.0);\n    vec2 _8394 = _8376 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8358 + vec2(17.0);\n    float _8406 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8409 = length(_8394);\n    float _8414 = _8409 - (_8406 * 0.3499999940395355224609375);\n    return (_8394 / vec2(max(_8409, 9.9999997473787516355514526367188e-05))) * ((sin(_8414 * 70.0) * (((1.0 - _8406) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8414)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8376.x), abs(_8376.y))))) * _8344);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8668 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8668;\n    float _8672 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8672;\n    float _8676 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8676;\n    if (((_8668 <= 0.0) && (_8672 <= 0.0)) && (_8676 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8694 = 1.0 - fa_shelter(param);\n    float _8696 = wet;\n    float _8697 = _8696 * _8694;\n    wet = _8697;\n    float _8699 = snow;\n    float _8700 = _8699 * _8694;\n    snow = _8700;\n    float _8702 = pud;\n    float _8703 = _8702 * _8694;\n    pud = _8703;\n    if (((_8697 <= 0.0) && (_8700 <= 0.0)) && (_8703 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8718 = s.normal;\n    float _8722 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8718).y);\n    float _8725 = s.metallic;\n    float _8727 = 1.0 - clamp(_8725, 0.0, 1.0);\n    float _8731 = 1.0 - _8722;\n    float _8732 = wet * _8731;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8732) * _8727));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8732);\n    float _8755 = (0.300000011920928955078125 * _8732) * _8727;\n    if (_8755 > s.clearcoat)\n    {\n        s.clearcoat = _8755;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8768;\n    if (pud > 0.0)\n    {\n        _8768 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8768 = 0.0;\n    }\n    if (_8768 > 0.0)\n    {\n        vec2 _8786 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8786 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8786 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8820 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8768) * _8731;\n        if (_8820 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8820));\n            float _8835 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8835 > 0.0)\n            {\n                vec2 param_5 = _8786;\n                float param_6 = _8835;\n                float param_7 = fa_footprint;\n                vec2 _8847 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8847.x, 0.0, _8847.y) * _8820);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8820));\n            s.metallic *= (1.0 - _8820);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8820);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8820);\n            s.clearcoat = max(s.clearcoat, _8820);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8722 * 0.949999988079071044921875));\n    s.metallic *= _8731;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8722);\n    s.clearcoat *= _8731;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9551 = float(3 << rootLevel);\n    float span = _9551;\n    vec3 _9557 = floor(rel / vec3(_9551));\n    bool _9560 = any(lessThan(_9557, vec3(0.0)));\n    bool _9568;\n    if (!_9560)\n    {\n        _9568 = any(greaterThanEqual(_9557, dims));\n    }\n    else\n    {\n        _9568 = _9560;\n    }\n    if (_9568)\n    {\n        return 0;\n    }\n    int _9588 = int((_9557.x + (dims.x * (_9557.y + (dims.y * _9557.z)))) + 0.5);\n    int param = base + (_9588 / 4);\n    int code = int(fa_light_texel(param)[_9588 & 3]);\n    vec3 org = _9557 * span;\n    int _9606 = rootLevel + 2;\n    for (int k = 0; (k < _9606) && (code > 0); k++)\n    {\n        float _9619 = span;\n        float _9620 = _9619 * 0.5;\n        span = _9620;\n        vec3 _9622 = org;\n        vec3 _9627 = step(_9622 + vec3(_9620), rel);\n        org = _9622 + (_9627 * _9620);\n        int _9645 = int(((_9627.x + (2.0 * _9627.y)) + (4.0 * _9627.z)) + 0.5);\n        int param_1 = (base + code) + (_9645 / 4);\n        code = int(fa_light_texel(param_1)[_9645 & 3]);\n    }\n    int _9662;\n    if (code < 0)\n    {\n        _9662 = -code;\n    }\n    else\n    {\n        _9662 = 0;\n    }\n    return _9662;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5581 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5584 = _5581.x;\n    float _5586 = _5581.z;\n    vec2 e = vec2(_5584, _5586);\n    if (_5581.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5586)) * ((_5584 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5584)) * ((_5586 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9677 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9685 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9693 = fa_light_texel(param_2);\n    float _9697 = max(_9677.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9705 = (fa_world_pos - _9677.xyz) / vec3(_9697);\n    int _9712 = region + int(_9693.x + 0.5);\n    int param_3 = _9712;\n    vec3 param_4 = _9705;\n    vec3 param_5 = _9685.xyz;\n    int param_6 = int(_9685.w + 0.5);\n    int _9726 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9726 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9740 = _9705 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9744 = _9712 + _9726;\n    int param_7 = _9744;\n    vec4 _9746 = fa_light_texel(param_7);\n    bool _9750 = _9746.x < 0.0;\n    int _9753;\n    if (_9750)\n    {\n        _9753 = min(int(_9746.y + 0.5), 8);\n    }\n    else\n    {\n        _9753 = 1;\n    }\n    float _9767 = 0.3257350027561187744140625 * n.y;\n    float _9771 = 0.3257350027561187744140625 * n.z;\n    float _9775 = 0.3257350027561187744140625 * n.x;\n    float _9782 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9789 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9798 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9805 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9818 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9828 = 8 + int(_9693.w);\n    int _9840;\n    float _9996;\n    float _10009;\n    float _10023;\n    for (int i = 0; i < _9753; i++)\n    {\n        if (_9750)\n        {\n            int param_8 = (_9744 + 1) + (i / 4);\n            _9840 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9840 = _9726;\n        }\n        vec4 brick = _9746;\n        if (_9750)\n        {\n            int param_9 = _9712 + _9840;\n            brick = fa_light_texel(param_9);\n        }\n        int _9873 = int(brick.x + 0.5);\n        int _9876 = _9873 & 15;\n        float _9880 = float(1 << _9876);\n        bool _9883 = !_9750;\n        bool _9889;\n        if (_9883)\n        {\n            _9889 = (_9873 & 16) != 0;\n        }\n        else\n        {\n            _9889 = _9883;\n        }\n        bool _9893 = (_9873 & 32) != 0;\n        vec3 spot = _9705;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9750)\n        {\n            vec3 _9902 = spot;\n            vec3 _9911 = clamp(_9902, brick.yzw, brick.yzw + vec3(3.0 * _9880));\n            float _9918 = 1.0 - (length(_9902 - _9911) / _9880);\n            within = _9918;\n            spot = _9911;\n            if (!(_9918 > 0.0))\n            {\n                continue;\n            }\n            float _9928 = 1.0 - within;\n            pull = within / max(_9928 * _9928, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9697 * _9880;\n            info.x = float(_9876);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9955 = (spot - brick.yzw) / vec3(_9880);\n        vec3 _9958 = floor(_9955);\n        vec3 _9959 = clamp(_9958, vec3(0.0), vec3(2.0));\n        vec3 _9964 = clamp(_9955 - _9959, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9828; k++)\n        {\n            float _9982 = float(k & 1);\n            float _9986 = float((k >> 1) & 1);\n            float _9990 = float((k >> 2) & 1);\n            if (_9982 > 0.5)\n            {\n                _9996 = _9964.x;\n            }\n            else\n            {\n                _9996 = 1.0 - _9964.x;\n            }\n            if (_9986 > 0.5)\n            {\n                _10009 = _9964.y;\n            }\n            else\n            {\n                _10009 = 1.0 - _9964.y;\n            }\n            if (_9990 > 0.5)\n            {\n                _10023 = _9964.z;\n            }\n            else\n            {\n                _10023 = 1.0 - _9964.z;\n            }\n            float w = (_9996 * _10009) * _10023;\n            vec3 _10037 = _9959 + vec3(_9982, _9986, _9990);\n            int _10050 = int(((_10037.x + (4.0 * _10037.y)) + (16.0 * _10037.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9712 + _9840) + 1) + (_10050 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10070 = int(blocks[_10050 & 3]);\n            if (_10070 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10070 < 0))\n            {\n                continue;\n            }\n            vec2 _10097 = vec2(float(_10070 % 102) * 10.0, 1024.0 + (float(_10070 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9893)\n            {\n                vec2 param_11 = _10097 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10120 = ((_9740 - (brick.yzw + (_10037 * _9880))) * _9697) - moved;\n            float _10123 = length(_10120);\n            if (_10123 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10132 = _10120 / vec3(_10123);\n                float _10139 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10132, n)) * 0.5);\n                w *= (_10139 * _10139);\n                if (!_9889)\n                {\n                    vec3 param_12 = _10132;\n                    vec2 param_13 = (_10097 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10160 = fa_gi_fetch(param_13);\n                    float _10167 = min(_10123 / _9693.y, 1.0);\n                    float _10170 = _10160.x;\n                    if (_10167 > _10170)\n                    {\n                        float _10183 = max(_10160.y - (_10170 * _10170), 0.0);\n                        float _10188 = _10167 - _10170;\n                        float _10197 = _10183 / max(_10183 + (_10188 * _10188), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10197 * _10197) * _10197);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10097 + vec2(0.5, 10.5);\n            vec4 _10217 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10097 + vec2(1.5, 10.5);\n            vec4 _10222 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10097 + vec2(2.5, 10.5);\n            vec4 _10227 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10097 + vec2(3.5, 10.5);\n            vec4 _10232 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10097 + vec2(4.5, 10.5);\n            vec4 _10237 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10097 + vec2(5.5, 10.5);\n            vec4 _10242 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10097 + vec2(6.5, 10.5);\n            here += ((((((((((_10217.xyz * 0.2820948064327239990234375) + (vec3(_10217.w, _10222.xy) * _9767)) + (vec3(_10222.zw, _10227.x) * _9771)) + (_10227.yzw * _9775)) + (_10232.xyz * _9782)) + (vec3(_10232.w, _10237.xy) * _9789)) + (vec3(_10237.zw, _10242.x) * _9798)) + (_10242.yzw * _9805)) + (fa_gi_fetch(param_20).xyz * _9818)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10333 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10333 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10333 / total));\n        weights += _10333;\n        if (_9883 || (_10333 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9958, vec3(1.0)), 2.0);\n        }\n        if (_9750 && (_10333 > strongest))\n        {\n            strongest = _10333;\n            spacing = _9697 * _9880;\n            info.x = float(_9876);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9693.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10407 = !moving;\n    bool _10414;\n    if (_10407)\n    {\n        _10414 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10414 = _10407;\n    }\n    if (_10414)\n    {\n        return;\n    }\n    vec4 _10419 = slot;\n    float _10421 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10419;\n    spacing = _10421;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10430 = left * layer.w;\n    bool _10433 = !(left > 0.001000000047497451305389404296875);\n    bool _10440;\n    if (!_10433)\n    {\n        _10440 = !(_10430 > 0.0);\n    }\n    else\n    {\n        _10440 = _10433;\n    }\n    if (_10440)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10430);\n    left -= _10430;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10458 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10463 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10463) && (i < 8); i++)\n    {\n        int param = _10458;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10505 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10505;\n        if (!(_10505.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10463 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5561 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5561;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6213 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6218 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6213 > 0.0005000000237487256526947021484375)\n    {\n        if (_6218)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6213;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6213;\n        }\n    }\n    bool _6268 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6268)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6299 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6299)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6218 || _6268) || _6299)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8936 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8941 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8946 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8951 = fa_light_texel(param_3);\n    bool _8954 = _8951.z < 0.5;\n    bool _8962;\n    if (!_8954)\n    {\n        _8962 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8962 = _8954;\n    }\n    if (_8962)\n    {\n        return vec3(0.0);\n    }\n    float _8969 = max(_8936.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8972 = _8941.xyz;\n    vec3 _8976 = _8936.xyz;\n    vec3 _8980 = (fa_world_pos - _8976) / vec3(_8969);\n    vec3 _8989 = min(_8980 + vec3(0.5), (_8972 - vec3(0.5)) - _8980);\n    float _8998 = min(_8989.x, min(_8989.y, _8989.z));\n    if (!(_8998 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9013 = _8972 - vec3(1.0);\n    vec3 _9014 = clamp(_8980, vec3(0.0), _9013);\n    vec3 _9022 = min(floor(_9014), max(_8972 - vec3(2.0), vec3(0.0)));\n    vec3 _9026 = _9014 - _9022;\n    vec3 _9037 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8969));\n    int _9042 = int(_8946.y + 0.5);\n    float _9047 = 0.3257350027561187744140625 * n.y;\n    float _9051 = 0.3257350027561187744140625 * n.z;\n    float _9055 = 0.3257350027561187744140625 * n.x;\n    float _9062 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9069 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9078 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9085 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9098 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9105 = 8 + int(_8951.w);\n    float _9132;\n    float _9145;\n    float _9159;\n    for (int k = 0; k < _9105; k++)\n    {\n        float _9118 = float(k & 1);\n        float _9122 = float((k >> 1) & 1);\n        float _9126 = float((k >> 2) & 1);\n        if (_9118 > 0.5)\n        {\n            _9132 = _9026.x;\n        }\n        else\n        {\n            _9132 = 1.0 - _9026.x;\n        }\n        if (_9122 > 0.5)\n        {\n            _9145 = _9026.y;\n        }\n        else\n        {\n            _9145 = 1.0 - _9026.y;\n        }\n        if (_9126 > 0.5)\n        {\n            _9159 = _9026.z;\n        }\n        else\n        {\n            _9159 = 1.0 - _9026.z;\n        }\n        float _9169 = (_9132 * _9145) * _9159;\n        if (!(_9169 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9182 = min(_9022 + vec3(_9118, _9122, _9126), _9013);\n        int _9202 = int(((_8946.x + _9182.x) + (_8941.x * (_9182.y + (_8941.y * _9182.z)))) + 0.5);\n        vec2 _9216 = vec2(float(_9202 % _9042) * 10.0, 1024.0 + (float(_9202 / _9042) * 11.0));\n        vec2 param_4 = _9216 + vec2(9.5, 10.5);\n        vec4 _9224 = fa_gi_fetch(param_4);\n        bool _9227 = _9224.y < 0.5;\n        bool _9236;\n        if (!_9227)\n        {\n            _9236 = _9224.x > _8951.y;\n        }\n        else\n        {\n            _9236 = _9227;\n        }\n        if (_9236)\n        {\n            continue;\n        }\n        vec3 _9248 = _9037 - (_8976 + (_9182 * _8969));\n        float _9251 = length(_9248);\n        vec3 _9257 = _9248 / vec3(max(_9251, 9.9999997473787516355514526367188e-05));\n        float _9267 = max(9.9999997473787516355514526367188e-05, (dot(-_9257, n) + 1.0) * 0.5);\n        float w = _9169 * (_9267 * _9267);\n        vec3 param_5 = _9257;\n        vec2 param_6 = (_9216 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9286 = fa_gi_fetch(param_6);\n        float _9293 = _9251 / max(_8946.z, 9.9999997473787516355514526367188e-05);\n        float _9296 = _9286.x;\n        if (_9293 > _9296)\n        {\n            float _9309 = max(_9286.y - (_9296 * _9296), 0.0);\n            float _9314 = _9293 - _9296;\n            float _9323 = _9309 / max(_9309 + (_9314 * _9314), 9.9999999600419720025001879548654e-13);\n            w *= ((_9323 * _9323) * _9323);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9216 + vec2(0.5, 10.5);\n        vec2 param_8 = _9216 + vec2(1.5, 10.5);\n        vec2 param_9 = _9216 + vec2(2.5, 10.5);\n        vec2 param_10 = _9216 + vec2(3.5, 10.5);\n        vec2 param_11 = _9216 + vec2(4.5, 10.5);\n        vec2 param_12 = _9216 + vec2(5.5, 10.5);\n        vec2 param_13 = _9216 + vec2(6.5, 10.5);\n        vec2 param_14 = _9216 + vec2(7.5, 10.5);\n        vec2 param_15 = _9216 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9047)) + (fa_gi_fetch(param_9).xyz * _9051)) + (fa_gi_fetch(param_10).xyz * _9055)) + (fa_gi_fetch(param_11).xyz * _9062)) + (fa_gi_fetch(param_12).xyz * _9069)) + (fa_gi_fetch(param_13).xyz * _9078)) + (fa_gi_fetch(param_14).xyz * _9085)) + (fa_gi_fetch(param_15).xyz * _9098)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8998 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9448;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9448 = _8951.x;\n    }\n    else\n    {\n        _9448 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8946.w * _9448);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9468 = fa_mesh_fs_params[66].x > 0.0;\n    bool _9476;\n    if (_9468)\n    {\n        _9476 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _9476 = _9468;\n    }\n    vec4 _9477;\n    if (_9476)\n    {\n        _9477 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _9477 = fa_mesh_fs_params[0];\n    }\n    vec3 _9489 = normalize(_9477.xyz - fa_world_pos);\n    int _9494 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9499 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9499) && (k < 8); k++)\n    {\n        int param = _9494 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9489;\n        vec3 _9524 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9529 = param_3 * left;\n        acc += (_9524 * _9529);\n        left -= _9529;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10805 = 1.0 - fa_pv_cover;\n    float left = _10805;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10805 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10820 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10820;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10861 = vec4(fa_world_pos, 1.0);\n        vec2 _10880 = vec2(dot(fa_mesh_fs_params[26], _10861), dot(fa_mesh_fs_params[27], _10861)) / vec2(max(dot(fa_mesh_fs_params[28], _10861), 9.9999997473787516355514526367188e-05));\n        float _10889;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10889 = (_10880.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10889 = 0.5 - (_10880.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10880.x * 0.5) + 0.5, _10889) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6401 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6409 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6412 = int(_6401);\n    int _6415 = int(_6409);\n    float _6425 = _6409 - float(_6415);\n    int _6480 = (_6412 * 9) + _6415;\n    int _6500 = ((_6412 + 1) * 9) + _6415;\n    return mix(mix(_6476[_6480], _6476[_6480 + 1], _6425), mix(_6476[_6500], _6476[_6500 + 1], _6425), _6401 - float(_6412));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11793 = false;\n    float _11794 = 1.0;\n    float _11795 = 1.0;\n    float _11796 = 1.0;\n    float _11797 = 0.0;\n    float _11798 = 0.0;\n    float _11799 = 0.0;\n    float _11800 = 0.0;\n    float _11802 = 1.0;\n    bool _11803 = false;\n    vec3 _11804 = vec3(0.0);\n    float _11805 = 1.0;\n    float _11806 = 1.0;\n    float _11807 = 1.0;\n    float _11808 = 0.0;\n    float _11809 = 0.0;\n    vec3 _11810 = vec3(1.0, 0.0, 0.0);\n    vec3 _11811 = vec3(0.0, 0.0, 1.0);\n    float _11812 = 1.0;\n    float _11813 = 1.0;\n    bool _11814 = false;\n    float _11815 = 0.0;\n    vec3 _11816 = vec3(1.0, 0.0, 0.0);\n    float _11817 = 0.0;\n    float _11818 = 0.0;\n    vec3 _11819 = vec3(1.0);\n    float _11820 = 0.0;\n    float _6559 = clamp(s.specular, 0.0, 1.0);\n    float _6563 = clamp(s.ior, 1.0, 3.0);\n    bool _6568 = (_6559 != 1.0) || (_6563 != 1.5);\n    bool _6576;\n    if (!_6568)\n    {\n        _6576 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6576 = _6568;\n    }\n    if (_6576)\n    {\n        float _6584 = (_6563 - 1.0) / (_6563 + 1.0);\n        f0 = mix(min(vec3(_6584 * _6584) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6559, s.albedo, vec3(metallic));\n        _11794 = mix(_6559, 1.0, metallic);\n        _11793 = true;\n    }\n    float _6611 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6611 > 0.0)\n    {\n        float _6619 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11797 = _6611;\n        _11798 = _6619;\n        float _6626 = _6619 * _6619;\n        _11799 = _6626;\n        _11800 = _6626 * _6626;\n        float _6638 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11802 = _6638;\n        _11795 = 1.0 - (_6611 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6638, 0.0, 1.0), 5.0))));\n        _11793 = true;\n    }\n    vec3 _6657 = max(s.sheen_color, vec3(0.0));\n    float _6666 = max(_6657.x, max(_6657.y, _6657.z));\n    if (_6666 > 0.0)\n    {\n        float _6674 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11803 = true;\n        _11804 = _6657;\n        _11805 = _6674;\n        _11806 = _6674 * _6674;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6674;\n        float _6691 = fa_sheen_albedo(param, param_1);\n        _11808 = _6691;\n        _11807 = 1.0 - min(_6666 * _6691, 1.0);\n        _11793 = true;\n    }\n    _11796 = _11795 * _11807;\n    float _6710 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6710 != 0.0)\n    {\n        vec3 _6725 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6725;\n        if (dot(_6725, _6725) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6737 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6737.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6737.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6737.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6741 = t;\n        vec3 _6742 = normalize(_6741);\n        t = _6742;\n        vec3 _6767 = normalize((_6742 * cos(s.anisotropy_rotation)) + ((cross(n, _6742) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11810 = _6767;\n        _11811 = cross(n, _6767);\n        float _6777 = roughness * roughness;\n        float _6783 = mix(_6777, 1.0, _6710 * _6710);\n        bool _6785 = _6710 > 0.0;\n        _11812 = _6785 ? _6783 : _6777;\n        _11813 = _6785 ? _6777 : _6783;\n        _11809 = _6710;\n        _11793 = true;\n    }\n    float _6802 = clamp(s.hair, 0.0, 1.0);\n    if (_6802 > 0.0)\n    {\n        vec3 _6817 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6817;\n        if (dot(_6817, _6817) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6828 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6828.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6828.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6828.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6832 = t_1;\n        vec3 _6833 = normalize(_6832);\n        t_1 = _6833;\n        vec3 _6842 = cross(n, _6833) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11816 = normalize((t_1 * s.hair_flow.x) + (_6842 * s.hair_flow.y));\n        }\n        else\n        {\n            _11816 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6842 * sin(s.anisotropy_rotation)));\n        }\n        _11814 = true;\n        _11815 = _6802;\n        _11817 = clamp(s.hair_shift, -1.0, 1.0);\n        _11818 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11819 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11820 = clamp(s.hair_wrap, 0.0, 1.0) * _6802;\n        _11793 = true;\n    }\n    return FaLayers(_11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, i.world_normal, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6365 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6368 = _6365.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6368 * _6368, exp2((-9.27999973297119140625) * ndv)) * _6368) + _6365.y)) + _6365.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5800 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5807 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5814 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5820 = dot(bx.xyz, d);\n    float _5824 = dot(by.xyz, d);\n    float _5828 = dot(bz.xyz, d);\n    float _5834;\n    if (_5820 > 9.9999999747524270787835121154785e-07)\n    {\n        _5834 = (1.0 - _5800) / _5820;\n    }\n    else\n    {\n        float _5848;\n        if (_5820 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5848 = ((-1.0) - _5800) / _5820;\n        }\n        else\n        {\n            _5848 = 1000000015047466219876688855040.0;\n        }\n        _5834 = _5848;\n    }\n    float tx = _5834;\n    float _5865;\n    if (_5824 > 9.9999999747524270787835121154785e-07)\n    {\n        _5865 = (1.0 - _5807) / _5824;\n    }\n    else\n    {\n        float _5878;\n        if (_5824 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5878 = ((-1.0) - _5807) / _5824;\n        }\n        else\n        {\n            _5878 = 1000000015047466219876688855040.0;\n        }\n        _5865 = _5878;\n    }\n    float ty = _5865;\n    float _5894;\n    if (_5828 > 9.9999999747524270787835121154785e-07)\n    {\n        _5894 = (1.0 - _5814) / _5828;\n    }\n    else\n    {\n        float _5907;\n        if (_5828 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5907 = ((-1.0) - _5814) / _5828;\n        }\n        else\n        {\n            _5907 = 1000000015047466219876688855040.0;\n        }\n        _5894 = _5907;\n    }\n    float _5919 = tx;\n    float _5922 = (_5919 > 0.0) ? _5919 : 1000000015047466219876688855040.0;\n    tx = _5922;\n    float _5923 = ty;\n    float _5926 = (_5923 > 0.0) ? _5923 : 1000000015047466219876688855040.0;\n    ty = _5926;\n    float _5936 = min(_5922, min(_5926, (_5894 > 0.0) ? _5894 : 1000000015047466219876688855040.0));\n    if (_5936 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5952 = (fa_world_pos + (d * _5936)) - posw.xyz;\n    vec3 _5957;\n    if (dot(_5952, _5952) > 1.0000000133514319600180897396058e-10)\n    {\n        _5957 = normalize(_5952);\n    }\n    else\n    {\n        _5957 = d;\n    }\n    return _5957;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5633;\n    if (lv == 0)\n    {\n        _5633 = 0.0;\n    }\n    else\n    {\n        _5633 = res + 2.0;\n    }\n    float _5643;\n    if (lv == 0)\n    {\n        _5643 = 0.0;\n    }\n    else\n    {\n        _5643 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5633, _5643)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5689;\n    if (res > 64.5)\n    {\n        _5689 = 5.0;\n    }\n    else\n    {\n        _5689 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5704 = clamp(rough, 0.0, 1.0) * (_5689 - 1.0);\n    int _5711 = int(min(floor(_5704), _5689 - 2.0));\n    float _5716 = _5704 - float(_5711);\n    vec3 param = d;\n    vec2 _5720 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5711;\n    vec2 param_4 = _5720;\n    vec3 _5730 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5716 < 0.00200000009499490261077880859375)\n    {\n        return _5730;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5711 + 1;\n    vec2 param_8 = _5720;\n    return mix(_5730, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5716));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5983 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5987 = _5983 > 0.0005000000237487256526947021484375;\n    bool _5993;\n    if (_5987)\n    {\n        _5993 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5993 = _5987;\n    }\n    if (_5993)\n    {\n        float _5999 = rough * rough;\n        float _6028 = 0.60000002384185791015625 * _5999;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5999)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6028, 0.0500000007450580596923828125 + _6028, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5999 * 0.60000002384185791015625)) * _5983;\n    }\n    vec4 _6092;\n    vec4 _6113;\n    vec4 _6127;\n    vec4 _6141;\n    vec4 _6155;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5983;\n        bool _6082;\n        if (_5987)\n        {\n            _6082 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6082 = _5987;\n        }\n        bool run = _6082;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6092 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6092 = fa_mesh_fs_params[47];\n            }\n            origin = _6092.xy;\n            res = _6092.z;\n            wgt = _6092.w;\n            run = _6092.w > 0.0;\n            if (t == 1)\n            {\n                _6113 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6113 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6127 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6127 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6141 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6141 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6155 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6155 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6113;\n                vec4 param_2 = _6127;\n                vec4 param_3 = _6141;\n                vec4 param_4 = _6155;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6921 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6921, _6921) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6921), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6949;\n            if (L.aniso >= 0.0)\n            {\n                _6949 = L.b;\n            }\n            else\n            {\n                _6949 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6949, v), _6949), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6980 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6980.x) + (vec3(L.f90) * _6980.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7050 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7050.x) + _7050.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7101 = clamp(s.metallic, 0.0, 1.0);\n    float _7105 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7116 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7116;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7101;\n    float param_5 = _7105;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7101));\n    FaLayers _7133 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7133;\n    vec3 param_8 = _7116;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7105;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7427;\n    if (fa_lm.z > 0.5)\n    {\n        _7427 = 0.0;\n    }\n    else\n    {\n        _7427 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7443 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7427 >= 1.0) && (!_7443))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7458 = fa_light_texel(param_1);\n    bool _7473;\n    if (_7443)\n    {\n        _7473 = (int(_7458.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7473 = _7443;\n    }\n    if (_7473)\n    {\n        return 0.0;\n    }\n    bool _7478 = _7427 < 1.0;\n    bool _7484;\n    if (_7478)\n    {\n        _7484 = _7458.w > 0.5;\n    }\n    else\n    {\n        _7484 = _7478;\n    }\n    return _7484 ? _7427 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _904 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _917 = (c - (ru * hx)) - p;\n        vec3 _923 = ru * (2.0 * hx);\n        float _929 = max(dot(_923, _923), 9.9999999392252902907785028219223e-09);\n        float _933 = dot(_917, _923);\n        float t = clamp((-_933) / _929, 0.0, 1.0);\n        if (_904)\n        {\n            float _948 = dot(r, _923);\n            float _954 = _929 - (_948 * _948);\n            if (abs(_954) > (9.9999997473787516355514526367188e-06 * _929))\n            {\n                t = clamp(((dot(r, _917) * _948) - _933) / _954, 0.0, 1.0);\n            }\n        }\n        return (p + _917) + (_923 * t);\n    }\n    vec3 q = p;\n    float _986 = dot(r, axis);\n    bool _994;\n    if (_904)\n    {\n        _994 = abs(_986) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _994 = _904;\n    }\n    if (_994)\n    {\n        float _1004 = dot(c - p, axis) / _986;\n        if (_1004 > 0.0)\n        {\n            q = p + (r * _1004);\n        }\n    }\n    vec3 _1017 = q - c;\n    vec2 xy = vec2(dot(_1017, ru), dot(_1017, uu));\n    if (shape > 0.5)\n    {\n        float _1032 = length(xy);\n        if (_1032 > hx)\n        {\n            xy *= (hx / _1032);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _823 = dot(d, right);\n    float _827 = dot(d, up);\n    float _838;\n    if (((_823 * _823) + (_827 * _827)) > 1.0000000133514319600180897396058e-10)\n    {\n        _838 = atan(_827, _823) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _838 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_838 - floor(_838)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _612 = abs(d);\n    float _614 = _612.x;\n    float _616 = _612.y;\n    bool _617 = _614 >= _616;\n    bool _625;\n    if (_617)\n    {\n        _625 = _614 >= _612.z;\n    }\n    else\n    {\n        _625 = _617;\n    }\n    int _626;\n    if (_625)\n    {\n        _626 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _639;\n        if (_616 >= _612.z)\n        {\n            _639 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _639 = (d.z > 0.0) ? 4 : 5;\n        }\n        _626 = _639;\n    }\n    return _626;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1070 = fa_light_base(param);\n    bool _1074 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1070;\n    vec4 _1078 = fa_light_texel(param_1);\n    int param_2 = _1070 + 1;\n    vec4 _1083 = fa_light_texel(param_2);\n    float _1086 = _1083.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1096 = _1074 && (_1086 > 2.5);\n    fa_light_is_area = _1096;\n    bool _1098 = _1086 < 0.5;\n    vec3 l;\n    if (_1098)\n    {\n        l = normalize(_1078.xyz);\n        if (_1074)\n        {\n            int param_3 = _1070 + 6;\n            vec4 _1112 = fa_light_texel(param_3);\n            if (_1112.z > 0.5)\n            {\n                int param_4 = _1070 + 4;\n                vec4 _1122 = fa_light_texel(param_4);\n                int param_5 = _1070 + 5;\n                vec4 _1127 = fa_light_texel(param_5);\n                vec2 param_6 = _1112.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1157 = _1078.xyz;\n        vec3 _1159 = _1157 - world_pos;\n        vec3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1070 + 7;\n            reach = max(_1162 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1070 + 4;\n            vec4 _1186 = fa_light_texel(param_9);\n            int param_10 = _1070 + 5;\n            vec4 _1191 = fa_light_texel(param_10);\n            int param_11 = _1070 + 6;\n            vec4 _1196 = fa_light_texel(param_11);\n            float _1197 = _1196.w;\n            int param_12 = _1070 + 2;\n            vec3 _1204 = normalize(fa_light_texel(param_12).xyz);\n            bool _1206 = _1197 > 1.5;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            vec3 r = vec3(0.0);\n            bool _1220 = fa_mesh_fs_params[66].x > 0.0;\n            bool _1231;\n            if (_1220)\n            {\n                _1231 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n            }\n            else\n            {\n                _1231 = _1220;\n            }\n            vec4 _1232;\n            if (_1231)\n            {\n                _1232 = fa_mesh_fs_params[65];\n            }\n            else\n            {\n                _1232 = fa_mesh_fs_params[0];\n            }\n            vec3 _1245 = _1232.xyz - world_pos;\n            bool _1249 = dot(n, n) > 0.5;\n            bool _1257;\n            if (_1249)\n            {\n                _1257 = dot(_1245, _1245) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1257 = _1249;\n            }\n            if (_1257)\n            {\n                r = reflect(-normalize(_1245), normalize(n));\n            }\n            vec3 param_13 = _1157;\n            vec3 param_14 = _1204;\n            vec3 param_15 = _1186.xyz;\n            vec3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1293 = length(to_light);\n        dist = _1293;\n        l = to_light / vec3(max(_1293, 9.9999997473787516355514526367188e-05));\n        float _1307 = reach / max(_1078.w, 0.001000000047497451305389404296875);\n        float _1313 = clamp(1.0 - (_1307 * _1307), 0.0, 1.0);\n        float _1315;\n        if (front)\n        {\n            _1315 = _1313 * _1313;\n        }\n        else\n        {\n            _1315 = 0.0;\n        }\n        atten = _1315;\n        bool _1326 = _1086 < 2.5;\n        if ((_1086 > 1.5) && _1326)\n        {\n            int param_22 = _1070 + 2;\n            vec4 _1334 = fa_light_texel(param_22);\n            float _1344 = _1334.w;\n            int param_23 = _1070 + 3;\n            vec4 _1349 = fa_light_texel(param_23);\n            float _1350 = _1349.x;\n            float cos_inner = _1350;\n            if (_1350 > 1.5)\n            {\n                cos_inner = mix(_1344, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1344, cos_inner, dot(-l, normalize(_1334.xyz)));\n        }\n        if (_1074 && (_1086 < 1.5))\n        {\n            int param_24 = _1070 + 6;\n            vec4 _1374 = fa_light_texel(param_24);\n            if (_1374.z > 0.5)\n            {\n                vec3 _1382 = -to_light;\n                int param_25 = _1070 + 4;\n                int param_26 = _1070 + 5;\n                vec3 _1396 = fa_light_texel(param_25).xyz;\n                vec3 _1400 = fa_light_texel(param_26).xyz;\n                vec3 _1409 = vec3(dot(_1382, _1396), dot(_1382, _1400), dot(_1382, cross(_1396, _1400)));\n                vec3 param_27 = _1409;\n                int _1413 = fa_cube_face(param_27);\n                int param_28 = _1413;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1440 = vec2(dot(_1409, cross(param_29, param_30)), dot(_1409, param_30)) / vec2(max(dot(_1409, param_29), 9.9999997473787516355514526367188e-05));\n                int _1444 = _1413 / 3;\n                vec2 param_31 = _1374.xy + (vec2(float(_1413 - (_1444 * 3)), float(_1444)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1440.x), 0.5 - (0.5 * _1440.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1070 + 7;\n            vec4 _1474 = fa_light_texel(param_33);\n            if (_1474.z > 0.5)\n            {\n                int param_34 = _1070 + 2;\n                int param_35 = _1070 + 4;\n                int param_36 = _1070 + 5;\n                vec2 param_37 = _1474.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1074 && _1326)\n            {\n                int param_42 = _1070 + 6;\n                vec4 _1521 = fa_light_texel(param_42);\n                int param_43 = _1070 + 7;\n                vec4 _1526 = fa_light_texel(param_43);\n                bool _1529 = _1521.z > 0.5;\n                bool _1536;\n                if (!_1529)\n                {\n                    _1536 = _1526.z > 0.5;\n                }\n                else\n                {\n                    _1536 = _1529;\n                }\n                if (_1536)\n                {\n                    int param_44 = _1070 + 2;\n                    vec4 _1543 = fa_light_texel(param_44);\n                    vec3 _1547 = normalize(_1543.xyz);\n                    int param_45 = _1070 + 4;\n                    vec4 _1552 = fa_light_texel(param_45);\n                    int param_46 = _1070 + 5;\n                    vec4 _1557 = fa_light_texel(param_46);\n                    if (_1529)\n                    {\n                        vec3 _1565 = -to_light;\n                        float _1572 = _1543.w;\n                        float _1588 = 0.5 / max(dot(_1565, _1547) * (sqrt(max(1.0 - (_1572 * _1572), 0.0)) / max(_1572, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1521.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1565, _1552.xyz) * _1588), 0.5 - (dot(_1565, _1557.xyz) * _1588));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1526.z > 0.5)\n                    {\n                        vec2 param_49 = _1526.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1547;\n                        vec3 param_52 = _1552.xyz;\n                        vec3 param_53 = _1557.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11781 = _1083.xyz * atten;\n    if (_1074)\n    {\n        _11781 *= fa_light_tint;\n    }\n    int _1656;\n    if (_1098)\n    {\n        _1656 = 0;\n    }\n    else\n    {\n        _1656 = ((_1086 > 1.5) && (_1086 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11781, atten, 1.0, dist, _1656);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5051 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5058 = texelFetch(fa_screen_tex_fa_shadow_smp, _5051, 0);\n    bool _5061 = _5058.w > 0.5;\n    bool _5071;\n    if (_5061)\n    {\n        _5071 = abs(d - _5058.x) <= tol;\n    }\n    else\n    {\n        _5071 = _5061;\n    }\n    if (_5071)\n    {\n        best = min(best, mod(floor(_5058.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5051;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3247 = int(face.y + 0.5);\n    int _3258 = 32 >> _3247;\n    int _3261 = 32 >> ((want < _3247) ? _3247 : want);\n    int n = _3261;\n    vec2 _3273 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3285 = ivec2(clamp(floor(_3273 * float(_3261)), vec2(0.0), vec2(float(_3261 - 1))));\n    ivec2 page = _3285;\n    int _3303 = (((((_3258 * _3258) - (_3261 * _3261)) * 4) / 3) + (_3285.y * _3261)) + _3285.x;\n    int param = int(face.x + 0.5) + (_3303 >> 2);\n    vec4 _3313 = fa_light_texel(param);\n    int _3316 = _3303 & 3;\n    float _3320;\n    if (_3316 == 0)\n    {\n        _3320 = _3313.x;\n    }\n    else\n    {\n        float _3328;\n        if (_3316 == 1)\n        {\n            _3328 = _3313.y;\n        }\n        else\n        {\n            float _3336;\n            if (_3316 == 2)\n            {\n                _3336 = _3313.z;\n            }\n            else\n            {\n                _3336 = _3313.w;\n            }\n            _3328 = _3336;\n        }\n        _3320 = _3328;\n    }\n    if (_3320 < 0.5)\n    {\n        return -1;\n    }\n    int _3355 = int(_3320 + 0.5);\n    int _3359 = (_3355 >> 14) & 15;\n    int _3361 = 32 >> _3359;\n    n = _3361;\n    float _3364 = float(_3361);\n    page = ivec2(clamp(floor(_3273 * _3364), vec2(0.0), vec2(float(_3361 - 1))));\n    int _3376 = (_3355 & 16383) - 1;\n    int _3381 = int(fa_shadows[44].w + 0.5);\n    float _3392 = ((2.0 * face.z) * q.z) / (_3364 * 128.0);\n    float _3397;\n    if (biases.y > 0.0)\n    {\n        _3397 = biases.y;\n    }\n    else\n    {\n        _3397 = 1.5 * _3392;\n    }\n    vec3 _3411 = q + (dq * _3397);\n    float _3419 = _3411.z;\n    int _3439 = _3376 / _3381;\n    vec2 _3449 = vec2(float(_3376 - (_3439 * _3381)), float(_3439)) * 136.0;\n    uv = ((_3449 + vec2(4.0)) + clamp(((((_3411.xy / vec2((2.0 * face.z) * max(_3419, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3449 + vec2(0.5)) / fa_shadows[46].xy, (_3449 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3479;\n    if (biases.x > 0.0)\n    {\n        _3479 = biases.x;\n    }\n    else\n    {\n        _3479 = 1.5 * _3392;\n    }\n    z = vec4(_3419 - (_3479 * (1.0 + (0.5 * biases.z))), _3392, (_3392 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3355 >> 18);\n    return _3359;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1);\n    float _2463;\n    if (conv.x < 0.5)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2361;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n    {\n        _2361 = fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _2361 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2361, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2509 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2515 = vec2(cos(_2509), sin(_2509));\n    vec2 dir = _2515;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0)\n        {\n            _2524 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2547 = clamp((_2524 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2565 = sqrt((float(i) + 0.5) * 0.0625) * _2547;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2565));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2579 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2579 < (zr - (_2565 * plane)))\n            {\n                sum += _2579;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2607 = sum / cnt;\n        float _2617;\n        if (k < 0.0)\n        {\n            _2617 = (-k) / max(_2607, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2617 = k;\n        }\n        fa_shadow_want = ((max(zr - _2607, 0.0) * unit) * _2617) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2515;\n    }\n    float lit = 0.0;\n    int _2651 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2651; i_1++)\n    {\n        float _2670 = sqrt((float(i_1) + 0.5) / float(_2651)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2670));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2670 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2651);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3513 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3520;\n    if (!_3513)\n    {\n        _3520 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3520 = _3513;\n    }\n    if (_3520)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3533 = fa_light_texel(param);\n    float _3534 = _3533.x;\n    if (_3534 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3543 = int(_3534 + 0.5);\n    int param_1 = _3543;\n    vec4 _3547 = fa_light_texel(param_1);\n    int param_2 = _3543 + 1;\n    vec4 _3552 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3555 = _3547.y;\n    if (_3555 > 0.0)\n    {\n        float _3572 = 1.0 - smoothstep(0.75 * _3555, _3555, length(world - fa_shadows[27].xyz));\n        fade = _3572;\n        if (_3572 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3580 = _3547.x;\n    bool _3581 = _3580 > 2.5;\n    int face = 0;\n    bool _3585 = _3580 > 3.5;\n    bool _3597;\n    if (!_3585)\n    {\n        bool _3590 = !_3581;\n        bool _3596;\n        if (_3590)\n        {\n            _3596 = _3580 > 1.5;\n        }\n        else\n        {\n            _3596 = _3590;\n        }\n        _3597 = _3596;\n    }\n    else\n    {\n        _3597 = _3585;\n    }\n    if (_3597)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3611 = clamp(dot(n, l), 0.0, 1.0);\n    float _3617 = sqrt(1.0 - (_3611 * _3611));\n    int _3622 = int(_3547.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3581)\n    {\n        int param_4 = _3543 + 2;\n        vec4 _3641 = fa_light_texel(param_4);\n        int param_5 = (_3543 + 3) + face;\n        vec4 _3648 = fa_light_texel(param_5);\n        if (_3648.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3659 = world - lpos;\n        vec3 axis;\n        if (_3585)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3659;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3617;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3543 + 4;\n            vec3 _3689 = fa_light_texel(param_12).xyz;\n            int param_13 = _3543 + 5;\n            vec3 _3695 = fa_light_texel(param_13).xyz;\n            int param_14 = _3543 + 6;\n            vec3 _3701 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3659, _3689), dot(_3659, _3695), dot(_3659, _3701));\n            vec3 _3721 = vec3(dot(n, _3689), dot(n, _3695), dot(n, _3701));\n            axis = _3721;\n            dq = _3721 * _3617;\n        }\n        planes = _3641.xy;\n        bool _3731 = q.z < _3641.x;\n        bool _3740;\n        if (!_3731)\n        {\n            _3740 = q.z > planes.y;\n        }\n        else\n        {\n            _3740 = _3731;\n        }\n        bool _3753;\n        if (!_3740)\n        {\n            _3753 = abs(q.x) > (_3641.w * q.z);\n        }\n        else\n        {\n            _3753 = _3740;\n        }\n        bool _3766;\n        if (!_3753)\n        {\n            _3766 = abs(q.y) > (_3641.w * q.z);\n        }\n        else\n        {\n            _3766 = _3753;\n        }\n        if (_3766)\n        {\n            return 1.0;\n        }\n        float _3773 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3552.xy, min(sqrt(1.0 - (_3773 * _3773)) / max(abs(dot(n, _3659)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3648.xy, _3641.w, 0.0);\n        int _3846 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3641.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3552.z)), int(_3648.z + 0.5), 5);\n        own = _3846;\n        bool _3851 = (_3622 == 2) && (_3846 < 5);\n        wide = _3851;\n        tries = _3851 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3860 = (_3543 + 2) + (face * 6);\n        int param_15 = _3860;\n        int param_16 = _3860 + 1;\n        int param_17 = _3860 + 3;\n        vec4 _3874 = fa_light_texel(param_17);\n        int param_18 = _3860 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3860 + 5;\n        vec4 _3883 = fa_light_texel(param_19);\n        float _3895 = _3883.x * max(dot(_3874, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3912 = clamp(dot(n, _3874.xyz), -1.0, 1.0);\n        float _3931 = min(sqrt(1.0 - (_3912 * _3912)) / max(abs(dot(n, world - lpos)) / max(dot(_3874, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3934 = _3552.y;\n        float _3936;\n        if (_3934 > 0.0)\n        {\n            _3936 = _3934;\n        }\n        else\n        {\n            _3936 = 1.5 * _3895;\n        }\n        vec4 _3956 = vec4(world + (n * (_3936 * _3617)), 1.0);\n        float _3960 = dot(_3874, _3956);\n        if (_3960 < _3883.y)\n        {\n            return 1.0;\n        }\n        vec2 _3977 = vec2(dot(fa_light_texel(param_15), _3956), dot(fa_light_texel(param_16), _3956)) / vec2(_3960);\n        uv = _3977;\n        bool _3982 = _3977.x < rect.x;\n        bool _3991;\n        if (!_3982)\n        {\n            _3991 = uv.x > rect.z;\n        }\n        else\n        {\n            _3991 = _3982;\n        }\n        bool _4000;\n        if (!_3991)\n        {\n            _4000 = uv.y < rect.y;\n        }\n        else\n        {\n            _4000 = _3991;\n        }\n        bool _4009;\n        if (!_4000)\n        {\n            _4009 = uv.y > rect.w;\n        }\n        else\n        {\n            _4009 = _4000;\n        }\n        if (_4009)\n        {\n            return 1.0;\n        }\n        float _4015 = _3552.x;\n        float _4017;\n        if (_4015 > 0.0)\n        {\n            _4017 = _4015;\n        }\n        else\n        {\n            _4017 = 1.5 * _3895;\n        }\n        z = vec4(_3960 - (_4017 * (1.0 + (0.5 * _3931))), _3895, (_3895 * min(_3931, 3.0)) * 0.5, 0.0);\n        planes = _3883.yz;\n    }\n    float s = -1.0;\n    int _4057;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4089;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3581)\n        {\n            if (wide)\n            {\n                _4057 = min((own + 2), 5);\n            }\n            else\n            {\n                _4057 = own;\n            }\n            int param_20 = _4057;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4078 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4078;\n            if (_4078 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4089 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4089 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3622;\n        float param_37 = _3547.w;\n        float param_38 = _4089;\n        float _4132 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4132 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4132;\n        if (_3581)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4152;\n    if (s < 0.0)\n    {\n        _4152 = 1.0;\n    }\n    else\n    {\n        _4152 = mix(1.0, s, fade);\n    }\n    return _4152;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5091 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5097;\n    if (_5091)\n    {\n        _5097 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5097 = _5091;\n    }\n    bool _5103;\n    if (_5097)\n    {\n        _5103 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5103 = _5097;\n    }\n    if (_5103)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5115 = fa_light_texel(param);\n        float _5116 = _5115.z;\n        if (_5116 > 0.5)\n        {\n            traced = true;\n            float _5129 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5134 = fa_rt_slope;\n            float _5135 = ((0.00200000009499490261077880859375 * _5129) + 0.00999999977648258209228515625) + _5134;\n            vec4 _5141 = vec4(world, 1.0);\n            float _5146 = dot(fa_mesh_fs_params[28], _5141);\n            if (_5146 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5163 = vec2(dot(fa_mesh_fs_params[26], _5141), dot(fa_mesh_fs_params[27], _5141)) / vec2(_5146);\n                float _5168 = (_5163.x * 0.5) + 0.5;\n                float _5172;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5172 = (_5163.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5172 = 0.5 - (_5163.y * 0.5);\n                }\n                bool _5188 = _5168 >= 0.0;\n                bool _5194;\n                if (_5188)\n                {\n                    _5194 = _5168 < 1.0;\n                }\n                else\n                {\n                    _5194 = _5188;\n                }\n                bool _5200;\n                if (_5194)\n                {\n                    _5200 = _5172 >= 0.0;\n                }\n                else\n                {\n                    _5200 = _5194;\n                }\n                bool _5206;\n                if (_5200)\n                {\n                    _5206 = _5172 < 1.0;\n                }\n                else\n                {\n                    _5206 = _5200;\n                }\n                if (_5206)\n                {\n                    ivec2 _5213 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5224 = clamp(ivec2(vec2(_5168, _5172) * fa_mesh_fs_params[24].zw), ivec2(0), _5213 - ivec2(1));\n                    bool _5227 = _5116 < 1.5;\n                    float _5228;\n                    if (_5227)\n                    {\n                        _5228 = 1.0;\n                    }\n                    else\n                    {\n                        _5228 = (_5116 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5242 = texelFetch(fa_screen_tex_fa_shadow_smp, _5224, 0);\n                    bool _5245 = _5242.w > 0.5;\n                    bool _5255;\n                    if (_5245)\n                    {\n                        _5255 = abs(_5129 - _5242.x) <= _5135;\n                    }\n                    else\n                    {\n                        _5255 = _5245;\n                    }\n                    if (_5255)\n                    {\n                        best = mod(floor(_5242.z / _5228), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5224;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5224 + ivec2(-1);\n                        ivec2 param_2 = _5213;\n                        float param_3 = _5129;\n                        float param_4 = _5135;\n                        float param_5 = _5228;\n                        float param_6 = best;\n                        float _5280 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5280;\n                        ivec2 param_7 = _5224 + ivec2(0, -1);\n                        ivec2 param_8 = _5213;\n                        float param_9 = _5129;\n                        float param_10 = _5135;\n                        float param_11 = _5228;\n                        float param_12 = _5280;\n                        float _5295 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5295;\n                        ivec2 param_13 = _5224 + ivec2(1, -1);\n                        ivec2 param_14 = _5213;\n                        float param_15 = _5129;\n                        float param_16 = _5135;\n                        float param_17 = _5228;\n                        float param_18 = _5295;\n                        float _5310 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5310;\n                        ivec2 param_19 = _5224 + ivec2(-1, 0);\n                        ivec2 param_20 = _5213;\n                        float param_21 = _5129;\n                        float param_22 = _5135;\n                        float param_23 = _5228;\n                        float param_24 = _5310;\n                        float _5325 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5325;\n                        ivec2 param_25 = _5224 + ivec2(1, 0);\n                        ivec2 param_26 = _5213;\n                        float param_27 = _5129;\n                        float param_28 = _5135;\n                        float param_29 = _5228;\n                        float param_30 = _5325;\n                        float _5340 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5340;\n                        ivec2 param_31 = _5224 + ivec2(-1, 1);\n                        ivec2 param_32 = _5213;\n                        float param_33 = _5129;\n                        float param_34 = _5135;\n                        float param_35 = _5228;\n                        float param_36 = _5340;\n                        float _5355 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5355;\n                        ivec2 param_37 = _5224 + ivec2(0, 1);\n                        ivec2 param_38 = _5213;\n                        float param_39 = _5129;\n                        float param_40 = _5135;\n                        float param_41 = _5228;\n                        float param_42 = _5355;\n                        float _5370 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5370;\n                        ivec2 param_43 = _5224 + ivec2(1);\n                        ivec2 param_44 = _5213;\n                        float param_45 = _5129;\n                        float param_46 = _5135;\n                        float param_47 = _5228;\n                        float param_48 = _5370;\n                        float _5385 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5385;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5404 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5213.x, 0), 0);\n                        float _5408;\n                        if (_5227)\n                        {\n                            _5408 = _5404.y;\n                        }\n                        else\n                        {\n                            float _5416;\n                            if (_5116 < 2.5)\n                            {\n                                _5416 = _5404.z;\n                            }\n                            else\n                            {\n                                _5416 = _5404.w;\n                            }\n                            _5408 = _5416;\n                        }\n                        if (_5408 < 16777214.0)\n                        {\n                            float param_49 = _5408;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5435 = !traced;\n    bool _5442;\n    if (!_5435)\n    {\n        _5442 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5442 = _5435;\n    }\n    if (_5442)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5455 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5455;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2400;\n    if (i == 0)\n    {\n        _2400 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2426 = fa_shadows[24].w;\n            }\n            _2418 = _2426;\n        }\n        _2400 = _2418;\n    }\n    return _2400;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2716 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2721 = clamp(dot(n, l), 0.0, 1.0);\n    float _2727 = sqrt(1.0 - (_2721 * _2721));\n    float _2735 = min(_2727 / max(_2721, 0.20000000298023223876953125), 4.0);\n    float _2740;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2740 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2740 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2765 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2740 * _2727)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2765.xy;\n    z = vec4(0.0);\n    float _2773 = _2765.x;\n    bool _2776 = _2773 < rect.x;\n    bool _2785;\n    if (!_2776)\n    {\n        _2785 = _2773 > rect.z;\n    }\n    else\n    {\n        _2785 = _2776;\n    }\n    bool _2794;\n    if (!_2785)\n    {\n        _2794 = _2765.y < rect.y;\n    }\n    else\n    {\n        _2794 = _2785;\n    }\n    bool _2803;\n    if (!_2794)\n    {\n        _2803 = _2765.y > rect.w;\n    }\n    else\n    {\n        _2803 = _2794;\n    }\n    bool _2810;\n    if (!_2803)\n    {\n        _2810 = _2765.z > 1.0;\n    }\n    else\n    {\n        _2810 = _2803;\n    }\n    if (_2810)\n    {\n        return false;\n    }\n    float _2819;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2819 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2819 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2765.z - ((_2819 * (1.0 + (0.5 * _2735))) / _2716), fa_shadows[ci * 1 + 20].x, _2716, ((fa_shadows[ci * 1 + 20].x * min(_2735, 3.0)) * 0.5) / _2716);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2869 = fa_vsm_texel(param);\n    int _2872 = entry & 3;\n    float _2875;\n    if (_2872 == 0)\n    {\n        _2875 = _2869.x;\n    }\n    else\n    {\n        float _2883;\n        if (_2872 == 1)\n        {\n            _2883 = _2869.y;\n        }\n        else\n        {\n            float _2891;\n            if (_2872 == 2)\n            {\n                _2891 = _2869.z;\n            }\n            else\n            {\n                _2891 = _2869.w;\n            }\n            _2883 = _2891;\n        }\n        _2875 = _2883;\n    }\n    return _2875;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2918 = 0.125 * exp2(float(level));\n    float _2924 = exp2(float(got - level));\n    float _2947 = _2918 * _2924;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2918)) + vec2(0.5))) / vec2(_2924)) * _2947), _2947, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2966 = 0.125 * exp2(float(level));\n    vec2 _2975 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2966));\n    float _2977 = _2975.x;\n    bool _2978 = _2977 < 0.0;\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2975.y < 0.0;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    bool _2992;\n    if (!_2985)\n    {\n        _2992 = _2977 >= 64.0;\n    }\n    else\n    {\n        _2992 = _2985;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2975.y >= 64.0;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    if (_2999)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3015 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2975)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3015.y * 64) + _3015.x;\n    float _3027 = fa_vsm_entry(param, param_1);\n    if (_3027 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3039 = (int(_3027 + 0.5) >> 14) & 15;\n    if (_3039 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3039;\n        vec2 param_4 = _2975;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3027);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2975 * _2966), _2966, _3027);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3076 = int(found.w + 0.5);\n    int _3084 = (_3076 & 16383) - 1;\n    int _3090 = int(fa_shadows[44].w + 0.5);\n    float _3094 = found.z * 0.0078125;\n    float _3099;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3099 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3099 = found.z * 0.01171875;\n    }\n    float _3112 = _3099 * b.z;\n    int _3138 = _3084 / _3090;\n    vec2 _3149 = vec2(float(_3084 - (_3138 * _3090)), float(_3138)) * 136.0;\n    uv = ((_3149 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3112)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3149 + vec2(0.5)) / fa_shadows[46].xy, (_3149 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3183 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3188;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3188 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3188 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3112)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3188 * (1.0 + (0.5 * b.w))) / _3183), _3094, _3183, ((_3094 * min(b.w, 3.0)) * 0.5) / _3183);\n    fa_vsm_fresh = float(_3076 >> 18);\n    return (_3076 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4172 = int(fa_shadows[25].x + 0.5);\n    if (_4172 < 1)\n    {\n        return 1.0;\n    }\n    bool _4181 = fa_shadows[29].y > 0.5;\n    float _4191 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4194;\n    if (_4181)\n    {\n        _4194 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4172 - 1;\n        _4194 = fa_shadow_split_at(param);\n    }\n    if (_4191 > _4194)\n    {\n        return 1.0;\n    }\n    int _4216 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4181)\n    {\n        int _4233 = int(fa_shadows[45].w + 0.5);\n        float _4248 = log2(max(((fa_shadows[45].x * _4191) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4253 = clamp(int(floor(_4248)), 0, _4233);\n        own = _4253;\n        if (((fa_shadows[25].y > 0.0) && (_4248 > 0.0)) && (_4253 < _4233))\n        {\n            t = clamp((fract(_4248) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4278 = (_4216 == 2) && (own < _4233);\n        wide = _4278;\n        int _4280;\n        if (_4278)\n        {\n            _4280 = min((own + 2), _4233);\n        }\n        else\n        {\n            _4280 = own;\n        }\n        m = _4280;\n        end = _4233 + 1;\n        tries = _4233 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4296 = _4172 > 1;\n        bool _4303;\n        if (_4296)\n        {\n            _4303 = _4191 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4303 = _4296;\n        }\n        if (_4303)\n        {\n            m = 1;\n        }\n        bool _4307 = _4172 > 2;\n        bool _4314;\n        if (_4307)\n        {\n            _4314 = _4191 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4314 = _4307;\n        }\n        if (_4314)\n        {\n            m = 2;\n        }\n        bool _4318 = _4172 > 3;\n        bool _4325;\n        if (_4318)\n        {\n            _4325 = _4191 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4325 = _4318;\n        }\n        if (_4325)\n        {\n            m = 3;\n        }\n        int _4329 = min(_4172, 4);\n        end = _4329;\n        tries = _4329;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4181)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4365 = clamp(dot(n, l), 0.0, 1.0);\n        float _4371 = sqrt(1.0 - (_4365 * _4365));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4371, min(_4371 / max(_4365, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4464;\n    int _4535;\n    float _4563;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4181)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4418 = fa_vsm_page_at(param_1, param_2);\n            float _4420 = _4418.w;\n            bool _4421 = _4420 >= 0.0;\n            has = _4421;\n            none = (_4420 > (-1.5)) && (!_4421);\n            if (_4421)\n            {\n                vec4 param_3 = _4418;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4441 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4441;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4457 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4457;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4464 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4464 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4216;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4464;\n            float _4506 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4506;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4535 = end;\n            }\n            else\n            {\n                _4535 = m + 1;\n            }\n            m = _4535;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4181)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4563 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4563 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4582 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4563, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4191 - (fa_shadow_split_at(param_29) - _4582)) / _4582, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4181)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4181)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4631 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4191 - (fa_shadows[24].x - _4631)) / _4631, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4652;\n        if ((found + 1) < _4172)\n        {\n            _4652 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4652 = 1.0;\n        }\n        s = mix(s, _4652, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4842 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4848;\n    if (_4842)\n    {\n        _4848 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4848 = _4842;\n    }\n    if (_4848)\n    {\n        float _4862 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4870 = vec4(fa_world_pos, 1.0);\n        float _4876 = dot(fa_mesh_fs_params[28], _4870);\n        if (_4876 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4895 = vec2(dot(fa_mesh_fs_params[26], _4870), dot(fa_mesh_fs_params[27], _4870)) / vec2(_4876);\n            float _4900 = (_4895.x * 0.5) + 0.5;\n            float _4904;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4904 = (_4895.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4904 = 0.5 - (_4895.y * 0.5);\n            }\n            bool _4920 = _4900 >= 0.0;\n            bool _4926;\n            if (_4920)\n            {\n                _4926 = _4900 < 1.0;\n            }\n            else\n            {\n                _4926 = _4920;\n            }\n            bool _4932;\n            if (_4926)\n            {\n                _4932 = _4904 >= 0.0;\n            }\n            else\n            {\n                _4932 = _4926;\n            }\n            bool _4938;\n            if (_4932)\n            {\n                _4938 = _4904 < 1.0;\n            }\n            else\n            {\n                _4938 = _4932;\n            }\n            if (_4938)\n            {\n                ivec2 _4954 = clamp(ivec2(vec2(_4900, _4904) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4962 = texelFetch(fa_screen_tex_fa_shadow_smp, _4954, 0);\n                bool _4965 = _4962.w > 0.5;\n                bool _4981;\n                if (_4965)\n                {\n                    _4981 = abs(_4862 - _4962.x) <= (((0.00200000009499490261077880859375 * _4862) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4981 = _4965;\n                }\n                if (_4981)\n                {\n                    rt_hit = true;\n                    rt_vis = _4962.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5001 = texelFetch(fa_screen_tex_fa_shadow_smp, _4954 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5002 = _5001.x;\n                        if (_5002 < 16777214.0)\n                        {\n                            float param = _5002;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5015 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5015)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5028 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5028;\n    }\n    if (rt_hit)\n    {\n        float _5033;\n        if (_5015)\n        {\n            _5033 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5033 = rt_vis;\n        }\n        return _5033;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7154 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7161;\n    if (!_7154)\n    {\n        _7161 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7161 = _7154;\n    }\n    if (_7161)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7174 = fa_light_texel(param);\n    float _7175 = _7174.y;\n    float len = _7175;\n    if (_7175 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7185 = fa_mesh_fs_params[66].x > 0.0;\n    bool _7193;\n    if (_7185)\n    {\n        _7193 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _7193 = _7185;\n    }\n    vec4 _7194;\n    if (_7193)\n    {\n        _7194 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _7194 = fa_mesh_fs_params[0];\n    }\n    float _7205 = length(world - _7194.xyz);\n    float _7214 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7205);\n    if (_7214 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7220 = len;\n    float _7223 = min(_7220, 0.89999997615814208984375 * dist);\n    len = _7223;\n    float _7228 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7205);\n    float _7233 = _7228 + (0.5 * _7223);\n    vec3 _7239 = world + (gn * _7228);\n    float _7241 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7302;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7256 = (float(k) + _7241) * 0.083333335816860198974609375;\n        vec3 _7264 = _7239 + (l * (_7256 * len));\n        vec4 _7270 = vec4(_7264, 1.0);\n        float _7275 = dot(fa_mesh_fs_params[28], _7270);\n        if (_7275 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7293 = vec2(dot(fa_mesh_fs_params[26], _7270), dot(fa_mesh_fs_params[27], _7270)) / vec2(_7275);\n        float _7297 = _7293.x * 0.5;\n        float _7298 = _7297 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7302 = (_7293.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7302 = 0.5 - (_7293.y * 0.5);\n        }\n        bool _7318 = _7298 < 0.0;\n        bool _7325;\n        if (!_7318)\n        {\n            _7325 = _7298 >= 1.0;\n        }\n        else\n        {\n            _7325 = _7318;\n        }\n        bool _7332;\n        if (!_7325)\n        {\n            _7332 = _7302 < 0.0;\n        }\n        else\n        {\n            _7332 = _7325;\n        }\n        bool _7339;\n        if (!_7332)\n        {\n            _7339 = _7302 >= 1.0;\n        }\n        else\n        {\n            _7339 = _7332;\n        }\n        if (_7339)\n        {\n            break;\n        }\n        vec4 _7363 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7298, _7302) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7363.w < 0.5)\n        {\n            continue;\n        }\n        float _7381 = (dot(fa_mesh_fs_params[29].xyz, _7264) + fa_mesh_fs_params[29].w) - _7363.x;\n        if ((_7381 > _7228) && (_7381 < _7233))\n        {\n            occ = max(occ, (1.0 - (_7256 * _7256)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7298, 0.5 - _7297), min(_7302, 1.0 - _7302))));\n        }\n    }\n    return 1.0 - (occ * _7214);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7551 = fa_baked_keep(param);\n    if (_7551 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7577 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11949 = _7577.color;\n    float _11950 = _7577.attenuation;\n    float _11951 = _7577.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7581 = shadow_always || fa_light_is_area;\n    bool _7588;\n    if (!_7581)\n    {\n        _7588 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7588 = _7581;\n    }\n    bool _7597;\n    if (!_7588)\n    {\n        _7597 = dot(seen, _7577.direction) > 0.0;\n    }\n    else\n    {\n        _7597 = _7588;\n    }\n    bool _7606;\n    if (!_7597)\n    {\n        _7606 = dot(coat, _7577.direction) > 0.0;\n    }\n    else\n    {\n        _7606 = _7597;\n    }\n    bool _7613;\n    if (_7606)\n    {\n        _7613 = _7577.type == 0;\n    }\n    else\n    {\n        _7613 = _7606;\n    }\n    if (_7613 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7577.direction;\n        float _7624 = fa_shadow_factor(param_5, param_6);\n        _11951 = _7624;\n        _11949 = (_11949 * _7624) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7641;\n        if (_7606)\n        {\n            _7641 = _7577.type != 0;\n        }\n        else\n        {\n            _7641 = _7606;\n        }\n        bool _7647;\n        if (_7641)\n        {\n            _7647 = _11950 > 0.0;\n        }\n        else\n        {\n            _7647 = _7641;\n        }\n        if (_7647)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7577.direction;\n            float _7666 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11951 = _7666;\n            _11949 = (_11949 * _7666) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7685;\n    if (_7606)\n    {\n        _7685 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7685 = _7606;\n    }\n    bool _7691;\n    if (_7685)\n    {\n        _7691 = _11950 > 0.0;\n    }\n    else\n    {\n        _7691 = _7685;\n    }\n    if (_7691)\n    {\n        float _7698;\n        if (_7577.type == 0)\n        {\n            _7698 = 1000000000.0;\n        }\n        else\n        {\n            _7698 = _7577._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7577.direction;\n        float param_18 = _7698;\n        float _7716 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11951 *= _7716;\n        _11949 *= _7716;\n    }\n    float _7729 = _11950;\n    float _7730 = _7729 * _7551;\n    _11950 = _7730;\n    vec3 _7734 = _11949;\n    vec3 _7735 = _7734 * _7551;\n    _11949 = _7735;\n    return LightSample(_7577.direction, _7735, _7730, _11951, _7577._distance, _7577.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4696 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4699;\n            if (_4696 == 0)\n            {\n                _4699 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4707;\n                if (_4696 == 1)\n                {\n                    _4707 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4715;\n                    if (_4696 == 2)\n                    {\n                        _4715 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4723;\n                        if (_4696 == 3)\n                        {\n                            _4723 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4733 = bvec3(_4696 == 4);\n                            _4723 = vec3(_4733.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4733.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4733.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4715 = _4723;\n                    }\n                    _4707 = _4715;\n                }\n                _4699 = _4707;\n            }\n            paint = mix(_4699, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4755 = int(fa_shadows[25].x + 0.5);\n    float _4765 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4768 = _4755 > 0;\n    bool _4777;\n    if (_4768)\n    {\n        int param = _4755 - 1;\n        _4777 = _4765 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4777 = _4768;\n    }\n    if (_4777)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4781 = _4755 > 1;\n        bool _4788;\n        if (_4781)\n        {\n            _4788 = _4765 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4788 = _4781;\n        }\n        if (_4788)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4792 = _4755 > 2;\n        bool _4799;\n        if (_4792)\n        {\n            _4799 = _4765 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4799 = _4792;\n        }\n        if (_4799)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4803 = _4755 > 3;\n        bool _4810;\n        if (_4803)\n        {\n            _4810 = _4765 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4810 = _4803;\n        }\n        if (_4810)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10754 = int(fa_pv_info.x + 0.5);\n    vec3 _10758;\n    if (_10754 == 0)\n    {\n        _10758 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10765;\n        if (_10754 == 1)\n        {\n            _10765 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10775 = bvec3(_10754 == 2);\n            _10765 = vec3(_10775.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10775.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10775.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10758 = _10765;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10758 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7817 = ivec2(frag) & ivec2(3);\n    int _7820 = _7817.x;\n    int _7823 = _7817.y;\n    int _7824 = _7823 & 1;\n    int _7837 = _7823 >> 1;\n    return (float((4 * ((2 * ((_7820 & 1) ^ _7824)) + _7824)) + ((2 * ((_7820 >> 1) ^ _7837)) + _7837)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7860 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7860)\n    {\n        vec3 param = c;\n        vec3 _7865 = fa_linear_to_srgb(param);\n        c = _7865;\n    }\n    float _7870 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7875;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7885;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[66].x)\n        {\n            _7885 = fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _7885 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7885, 0.0);\n        _7875 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7875 = 0.5;\n    }\n    c = floor((c * _7870) + vec3(_7875)) / vec3(_7870);\n    if (_7860)\n    {\n        vec3 param_2 = c;\n        vec3 _7915 = fa_srgb_to_linear(param_2);\n        c = _7915;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11510 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11510 = -_11510;\n    }\n    vec2 param = fa_uv;\n    vec2 _11007 = fa_retro_uv(param);\n    bool _11014 = fa_mesh_fs_params[66].x > 0.0;\n    bool _11022;\n    if (_11014)\n    {\n        _11022 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _11022 = _11014;\n    }\n    vec4 _11023;\n    if (_11022)\n    {\n        _11023 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _11023 = fa_mesh_fs_params[0];\n    }\n    vec3 _11035 = normalize(_11023.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing);\n    Surface _11043 = fa_standard_surface(param_2);\n    vec3 _11549 = _11043.albedo;\n    float _11550 = _11043.alpha;\n    vec3 _11551 = _11043.normal;\n    float _11552 = _11043.metallic;\n    float _11553 = _11043.roughness;\n    float _11554 = _11043.occlusion;\n    vec3 _11555 = _11043.emission;\n    float _11556 = _11043.clearcoat;\n    float _11557 = _11043.clearcoat_roughness;\n    vec3 _11558 = _11043.sheen_color;\n    float _11559 = _11043.sheen_roughness;\n    float _11560 = _11043.anisotropy;\n    float _11561 = _11043.anisotropy_rotation;\n    float _11562 = _11043.specular;\n    float _11563 = _11043.ior;\n    vec3 _11564 = _11043.specular_color;\n    float _11565 = _11043.transmission;\n    float _11566 = _11043.thickness;\n    vec3 _11567 = _11043.attenuation_color;\n    float _11568 = _11043.attenuation_distance;\n    float _11569 = _11043.hair;\n    float _11570 = _11043.hair_shift;\n    float _11571 = _11043.hair_secondary_shift;\n    vec3 _11572 = _11043.hair_secondary_color;\n    float _11573 = _11043.hair_wrap;\n    vec2 _11574 = _11043.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing);\n    Surface param_4 = _11043;\n    surface(param_3, param_4);\n    _11549 = param_4.albedo;\n    _11550 = param_4.alpha;\n    _11551 = param_4.normal;\n    _11552 = param_4.metallic;\n    _11553 = param_4.roughness;\n    _11554 = param_4.occlusion;\n    _11555 = param_4.emission;\n    _11556 = param_4.clearcoat;\n    _11557 = param_4.clearcoat_roughness;\n    _11558 = param_4.sheen_color;\n    _11559 = param_4.sheen_roughness;\n    _11560 = param_4.anisotropy;\n    _11561 = param_4.anisotropy_rotation;\n    _11562 = param_4.specular;\n    _11563 = param_4.ior;\n    _11564 = param_4.specular_color;\n    _11565 = param_4.transmission;\n    _11566 = param_4.thickness;\n    _11567 = param_4.attenuation_color;\n    _11568 = param_4.attenuation_distance;\n    _11569 = param_4.hair;\n    _11570 = param_4.hair_shift;\n    _11571 = param_4.hair_secondary_shift;\n    _11572 = param_4.hair_secondary_color;\n    _11573 = param_4.hair_wrap;\n    _11574 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11510;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11549 = param_7;\n    _11551 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574);\n        vec3 param_10 = _11510;\n        fa_apply_weather(param_9, param_10);\n        _11549 = param_9.albedo;\n        _11550 = param_9.alpha;\n        _11551 = param_9.normal;\n        _11552 = param_9.metallic;\n        _11553 = param_9.roughness;\n        _11554 = param_9.occlusion;\n        _11555 = param_9.emission;\n        _11556 = param_9.clearcoat;\n        _11557 = param_9.clearcoat_roughness;\n        _11558 = param_9.sheen_color;\n        _11559 = param_9.sheen_roughness;\n        _11560 = param_9.anisotropy;\n        _11561 = param_9.anisotropy_rotation;\n        _11562 = param_9.specular;\n        _11563 = param_9.ior;\n        _11564 = param_9.specular_color;\n        _11565 = param_9.transmission;\n        _11566 = param_9.thickness;\n        _11567 = param_9.attenuation_color;\n        _11568 = param_9.attenuation_distance;\n        _11569 = param_9.hair;\n        _11570 = param_9.hair_shift;\n        _11571 = param_9.hair_secondary_shift;\n        _11572 = param_9.hair_secondary_color;\n        _11573 = param_9.hair_wrap;\n        _11574 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11549;\n    }\n    else\n    {\n        vec3 _11094 = _11551;\n        vec3 _11095 = normalize(_11094);\n        bool _11101 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11107;\n        if (_11101)\n        {\n            _11107 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11107 = _11101;\n        }\n        if (_11107)\n        {\n            vec3 param_11 = _11095;\n            vec3 param_12 = _11035;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11551 = _11095;\n        vec3 param_13 = _11095;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing);\n        Surface param_15 = Surface(_11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _11130 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11130; ln++)\n        {\n            int param_17 = ln;\n            int _11143 = fa_cl_light(param_17);\n            int param_18 = _11143;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _11143;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _11510;\n            vec3 param_22 = _11510;\n            vec3 param_23 = _11510;\n            bool param_24 = true;\n            LightSample _11164 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing);\n            Surface param_26 = Surface(_11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574);\n            LightSample param_27 = _11164;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _11179 = result;\n    vec3 _11180 = _11179 + _11555;\n    result = _11180;\n    vec3 param_28 = _11180;\n    vec3 param_29 = fa_world_pos;\n    vec3 _11186 = fa_shadow_debug(param_28, param_29);\n    result = _11186;\n    vec3 param_30 = _11186;\n    result = fa_pv_debug(param_30);\n    bool _11192 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11199;\n    if (!_11192)\n    {\n        _11199 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11199 = _11192;\n    }\n    if (_11199)\n    {\n        bool _11215;\n        if (_11014)\n        {\n            _11215 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n        }\n        else\n        {\n            _11215 = _11014;\n        }\n        vec4 _11216;\n        if (_11215)\n        {\n            _11216 = fa_mesh_fs_params[65];\n        }\n        else\n        {\n            _11216 = fa_mesh_fs_params[0];\n        }\n        vec3 _11226 = fa_world_pos - _11216.xyz;\n        float _11232 = dot(_11226, fa_mesh_fs_params[9].xyz);\n        bool _11236 = fa_mesh_fs_params[9].w > 0.5;\n        float _11237;\n        if (_11236)\n        {\n            _11237 = _11232;\n        }\n        else\n        {\n            _11237 = length(_11226);\n        }\n        float _11249 = _11237 - fa_mesh_fs_params[8].x;\n        if (_11249 > 0.0)\n        {\n            float _11258 = fa_mesh_fs_params[7].w * _11249;\n            float tau = _11258 * _11258;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11274;\n                if (_11236)\n                {\n                    _11274 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11232);\n                }\n                else\n                {\n                    bool _11294;\n                    if (_11014)\n                    {\n                        _11294 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n                    }\n                    else\n                    {\n                        _11294 = _11014;\n                    }\n                    vec4 _11295;\n                    if (_11294)\n                    {\n                        _11295 = fa_mesh_fs_params[65];\n                    }\n                    else\n                    {\n                        _11295 = fa_mesh_fs_params[0];\n                    }\n                    _11274 = _11295.y;\n                }\n                float _11314 = mix(_11274, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11237, 0.0, 1.0));\n                float _11318 = fa_world_pos.y - _11314;\n                float _11323 = _11314 - fa_mesh_fs_params[8].z;\n                float _11328 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11331 = _11323 <= 0.0;\n                bool _11332 = !_11331;\n                bool _11338;\n                if (_11332)\n                {\n                    _11338 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11338 = _11331;\n                }\n                float _11339;\n                if (_11338)\n                {\n                    _11339 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11339 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11323, 80.0));\n                }\n                bool _11366;\n                if (_11332)\n                {\n                    _11366 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11366 = _11331;\n                }\n                float _11367;\n                if (_11366)\n                {\n                    _11367 = fa_mesh_fs_params[8].y * _11323;\n                }\n                else\n                {\n                    _11367 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11323, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11392 = _11328 <= 0.0;\n                bool _11399;\n                if (!_11392)\n                {\n                    _11399 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11399 = _11392;\n                }\n                float _11400;\n                if (_11399)\n                {\n                    _11400 = fa_mesh_fs_params[8].y * _11328;\n                }\n                else\n                {\n                    _11400 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11328, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11427;\n                if (abs(_11318) < 0.001000000047497451305389404296875)\n                {\n                    _11427 = _11339;\n                }\n                else\n                {\n                    _11427 = (_11400 - _11367) / _11318;\n                }\n                tau += (_11249 * max(_11427, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11237 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _11497 = fa_retro_depth(param_31);\n        result = _11497;\n    }\n    fa_frag_color = vec4(result, _11550);\n}\n\n",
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
            "inst_name": "_737",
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
            "inst_name": "_2412",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_737",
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
            "inst_name": "_2412",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_720, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_737",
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
            "inst_name": "_2412",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1002 = _833.world_pos;\n    fa_world_pos = _1002;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1002, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_737",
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
            "inst_name": "_2412",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[67];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    vec4 _278 = (_1024 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _967 = i.world_normal;\n    vec2 _990 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[58].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = fa_mesh_fs_params[20].x;\n    float _973 = fa_mesh_fs_params[20].y;\n    float _976 = fa_mesh_fs_params[20].z;\n    float _975 = fa_mesh_fs_params[21].w;\n    float _978 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _967, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _972, _973, fa_mesh_fs_params[21].xyz, _975, _976, fa_mesh_fs_params[20].w, _978, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _990);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _838 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[66].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[66].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[65];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1088 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1088 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1150 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1150 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1587 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1587 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_203",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 67,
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
