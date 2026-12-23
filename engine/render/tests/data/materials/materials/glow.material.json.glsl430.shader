{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "2296aa5d66b287d845de1a76cda01973759855897a2d3fd9f243df1a0b72dc1f",
  "slang": "glsl430",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4986[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[64];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8169;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8169 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8169 = uv;\n    }\n    return _8169;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1652 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1659;\n    if (!_1652)\n    {\n        _1659 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    bool _1667;\n    if (!_1659)\n    {\n        _1667 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1667 = _1659;\n    }\n    bool _1674;\n    if (!_1667)\n    {\n        _1674 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1674 = _1667;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    if (_1681)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1691 = vec4(world_pos, 1.0);\n    float _1697 = dot(fa_mesh_fs_params[16], _1691);\n    if (!(_1697 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1719 = vec2(dot(fa_mesh_fs_params[14], _1691), dot(fa_mesh_fs_params[15], _1691)) / vec2(_1697);\n    int _1723 = int(fa_mesh_fs_params[18].x);\n    int _1727 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1727) + clamp(int(floor(((_1719.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1727 - 1)) * _1723)) + clamp(int(floor(((_1719.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1723 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1803 = fa_cluster_texel(param);\n    return ivec2(int(_1803.x), int(_1803.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6915 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6918 = fwidth(_6915);\n    bool _6921 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6928;\n    if (!_6921)\n    {\n        _6928 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6928 = _6921;\n    }\n    if (_6928)\n    {\n        fa_rt_slope = min(1.5 * _6918, 0.100000001490116119384765625 * _6915);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6944 = fa_cluster_lookup(param);\n    fa_cl_slot = _6944.x;\n    fa_cl_local = _6944.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8153 = fa_linear_to_srgb(param);\n        c = _8153;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8161 = fa_srgb_to_linear(param_1);\n            c = _8161;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _597;\n    if (i.front_facing)\n    {\n        _597 = i.world_normal;\n    }\n    else\n    {\n        _597 = -i.world_normal;\n    }\n    vec3 _621 = normalize(i.world_tangent.xyz - (_597 * dot(_597, i.world_tangent.xyz)));\n    vec3 _648 = normalize(((_621 * m.x) + ((cross(_597, _621) * i.world_tangent.w) * m.y)) + (_597 * m.z));\n    vec3 _651;\n    if (i.front_facing)\n    {\n        _651 = _648;\n    }\n    else\n    {\n        _651 = -_648;\n    }\n    return _651;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8301 = fa_tex_fix(param_2, param_3);\n    vec4 _11643 = base_t;\n    _11643.x = _8301.x;\n    _11643.y = _8301.y;\n    _11643.z = _8301.z;\n    base_t = _11643;\n    vec4 _8315 = (_11643 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11370 = i.world_normal;\n    vec2 _11393 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8350 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8350 * 2.0) - vec3(1.0);\n        bool _8357 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8364;\n        if (_8357)\n        {\n            _8364 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8364 = _8357;\n        }\n        if (_8364)\n        {\n            _11393 = m.xy;\n        }\n        else\n        {\n            vec3 _8373 = m;\n            vec2 _8375 = _8373.xy * fa_mesh_fs_params[6].x;\n            vec3 _11651 = _8373;\n            _11651.x = _8375.x;\n            _11651.y = _8375.y;\n            m = _11651;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11651;\n            _11370 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8405 = fa_tex_fix(param_12, param_13);\n    vec4 _11654 = mrt;\n    _11654.x = _8405.x;\n    _11654.y = _8405.y;\n    _11654.z = _8405.z;\n    mrt = _11654;\n    vec4 _8435 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8435.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8478 = fa_tex_fix(param_20, param_21);\n    float _11375 = fa_mesh_fs_params[20].x;\n    float _11376 = fa_mesh_fs_params[20].y;\n    float _11379 = fa_mesh_fs_params[20].z;\n    float _11378 = fa_mesh_fs_params[21].w;\n    float _11381 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11375 *= _8446.y;\n            _11376 *= _8446.z;\n            _11378 *= _8435.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11379 *= mrt.x;\n            _11381 *= mrt.w;\n        }\n    }\n    return Surface(_8315.xyz, _8315.w, _11370, clamp(fa_mesh_fs_params[5].x * _8405.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8405.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8478), _11375, _11376, fa_mesh_fs_params[21].xyz, _11378, _11379, fa_mesh_fs_params[20].w, _11381, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11393);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1883 = rect.zw - rect.xy;\n    vec2 _1887 = _1883 * atlas;\n    vec2 _1891 = ddx * _1887;\n    vec2 _1895 = ddy * _1887;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1883), clamp(0.5 * log2(max(max(dot(_1891, _1891), dot(_1895, _1895)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1928 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    if (_1935)\n    {\n        return;\n    }\n    vec3 _1941 = dFdx(world_pos);\n    vec3 _1944 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1948 = fa_cluster_texel(param);\n    int _1952 = int(_1948.w);\n    if (_1952 < 1)\n    {\n        return;\n    }\n    int _1962 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1962;\n    vec4 _1966 = fa_light_texel(param_1);\n    vec2 _1969 = _1966.yz;\n    int _1973 = int(_1966.w);\n    int param_2 = _1962 + 1;\n    vec4 _1978 = fa_light_texel(param_2);\n    float _1979 = _1978.x;\n    int _1985 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1989 = int(_1948.z);\n    vec3 _2254;\n    for (int k = 0; k < _1952; k++)\n    {\n        int _2002 = _1989 + k;\n        int param_3 = _1973 + (_2002 >> 2);\n        int _2019 = (_1962 + 2) + (int(fa_light_texel(param_3)[_2002 & 3]) * 7);\n        int param_4 = _2019 + 6;\n        vec4 _2024 = fa_light_texel(param_4);\n        if (((int(_2024.w + 0.5) >> _1985) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2019;\n        vec4 _2039 = fa_light_texel(param_5);\n        int param_6 = _2019 + 1;\n        vec4 _2044 = fa_light_texel(param_6);\n        int param_7 = _2019 + 2;\n        vec4 _2049 = fa_light_texel(param_7);\n        vec3 _2052 = _2039.xyz;\n        float _2057 = dot(_2052, world_pos) + _2039.w;\n        vec3 _2059 = _2044.xyz;\n        float _2064 = dot(_2059, world_pos) + _2044.w;\n        vec3 _2066 = _2049.xyz;\n        float _2071 = dot(_2066, world_pos) + _2049.w;\n        bool _2076 = abs(_2057) > 0.5;\n        bool _2084;\n        if (!_2076)\n        {\n            _2084 = abs(_2064) > 0.5;\n        }\n        else\n        {\n            _2084 = _2076;\n        }\n        bool _2092;\n        if (!_2084)\n        {\n            _2092 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2092 = _2084;\n        }\n        if (_2092)\n        {\n            continue;\n        }\n        float _2107 = clamp(dot(geo_normal, normalize(_2066)) * _2024.z, 0.0, 1.0);\n        if (_2107 <= 0.0)\n        {\n            continue;\n        }\n        float _2127 = (clamp((0.5 - abs(_2071)) * 10.0, 0.0, 1.0) * _2107) * _2024.x;\n        vec2 _2135 = vec2(_2057 + 0.5, 0.5 - _2064);\n        vec2 _2145 = vec2(dot(_2052, _1941), dot(_2059, _1941));\n        vec2 _2155 = vec2(dot(_2052, _1944), dot(_2059, _1944));\n        int param_8 = _2019 + 5;\n        vec4 _2160 = fa_light_texel(param_8);\n        int param_9 = _2019 + 3;\n        vec4 _2165 = fa_light_texel(param_9);\n        int param_10 = _2019 + 4;\n        vec4 _2170 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2160.xyz;\n        bool _2180 = _2165.z > _2165.x;\n        if (_2180)\n        {\n            vec4 param_11 = _2165;\n            vec2 param_12 = _2135;\n            vec2 param_13 = _1969;\n            vec2 param_14 = _2145;\n            vec2 param_15 = _2155;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1979 > 0.5) && (_1979 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2206 = fa_dc_to_linear(param_16);\n                vec4 _11470 = tx;\n                _11470.x = _2206.x;\n                _11470.y = _2206.y;\n                _11470.z = _2206.z;\n                tx = _11470;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2127 * tex_a) * _2160.w, 0.0, 1.0)));\n        if (_2170.z > _2170.x)\n        {\n            vec4 param_17 = _2170;\n            vec2 param_18 = _2135;\n            vec2 param_19 = _1969;\n            vec2 param_20 = _2145;\n            vec2 param_21 = _2155;\n            vec4 _2250 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1979 > 1.5)\n            {\n                vec3 param_22 = _2250.xyz;\n                vec3 _2260 = fa_dc_to_srgb(param_22);\n                _2254 = _2260;\n            }\n            else\n            {\n                _2254 = _2250.xyz;\n            }\n            vec3 _2269 = (_2254 * 2.0) - vec3(1.0);\n            vec2 _2274 = _2269.xy * _2024.y;\n            vec3 _2296 = (normalize(_2052) * _2274.x) + (normalize(_2059) * _2274.y);\n            vec3 _2299 = normalize(normal);\n            normal = normalize(mix(_2299, normalize((_2299 * max(_2269.z, 0.0500000007450580596923828125)) + (_2296 - (_2299 * dot(_2299, _2296)))), vec3(clamp(_2127 * (_2180 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8807 = ix < org.x;\n    bool _8816;\n    if (!_8807)\n    {\n        _8816 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8816 = _8807;\n    }\n    bool _8824;\n    if (!_8816)\n    {\n        _8824 = iz < org.y;\n    }\n    else\n    {\n        _8824 = _8816;\n    }\n    bool _8833;\n    if (!_8824)\n    {\n        _8833 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8833 = _8824;\n    }\n    if (_8833)\n    {\n        return 0.0;\n    }\n    int _8843 = ((ix & 31) * 32) + (iz & 31);\n    int _8848 = base + (_8843 >> 2);\n    vec4 _8859 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8848 & 1023, _8848 >> 10), 0);\n    int _8862 = _8843 & 3;\n    float _8866;\n    if (_8862 == 0)\n    {\n        _8866 = _8859.x;\n    }\n    else\n    {\n        float _8874;\n        if (_8862 == 1)\n        {\n            _8874 = _8859.y;\n        }\n        else\n        {\n            float _8882;\n            if (_8862 == 2)\n            {\n                _8882 = _8859.z;\n            }\n            else\n            {\n                _8882 = _8859.w;\n            }\n            _8874 = _8882;\n        }\n        _8866 = _8874;\n    }\n    return float(y < (_8866 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8912 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8917 = _8912.xz - vec2(0.5);\n    vec2 _8920 = floor(_8917);\n    vec2 _8924 = _8917 - _8920;\n    int _8928 = int(_8920.x);\n    int _8932 = int(_8920.y);\n    int _8936 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8944 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8928;\n    int param_1 = _8932;\n    float _8952 = _8912.y;\n    float param_2 = _8952;\n    int param_3 = _8936;\n    ivec2 param_4 = _8944;\n    int _8960 = _8928 + 1;\n    int param_5 = _8960;\n    int param_6 = _8932;\n    float param_7 = _8952;\n    int param_8 = _8936;\n    ivec2 param_9 = _8944;\n    int _8974 = _8932 + 1;\n    int param_10 = _8928;\n    int param_11 = _8974;\n    float param_12 = _8952;\n    int param_13 = _8936;\n    ivec2 param_14 = _8944;\n    int param_15 = _8960;\n    int param_16 = _8974;\n    float param_17 = _8952;\n    int param_18 = _8936;\n    ivec2 param_19 = _8944;\n    float _9004 = _8924.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9004), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9004), _8924.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8594 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8604 = _8594 + vec3(dot(_8594, _8594.yzx + vec3(33.3300018310546875)));\n    return fract((_8604.x + _8604.y) * _8604.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8618 = floor(p);\n    vec2 _8621 = fract(p);\n    vec2 _8629 = (_8621 * _8621) * (vec2(3.0) - (_8621 * 2.0));\n    vec2 _8634 = mod(_8618, vec2(period));\n    vec2 _8641 = mod(_8618 + vec2(1.0), vec2(period));\n    vec2 param = _8634;\n    vec2 param_1 = vec2(_8641.x, _8634.y);\n    float _8653 = _8629.x;\n    vec2 param_2 = vec2(_8634.x, _8641.y);\n    vec2 param_3 = _8641;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8653), mix(fa_hash21(param_2), fa_hash21(param_3), _8653), _8629.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8696 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8696 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8704 = xz * 3.0;\n    vec2 _8710 = mod(floor(_8704), vec2(3840.0));\n    vec2 param = _8710 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8728 = fract(_8704) - vec2(0.5);\n    vec2 param_1 = _8710 + vec2(3.0);\n    vec2 param_2 = _8710 + vec2(29.0);\n    vec2 _8746 = _8728 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8710 + vec2(17.0);\n    float _8758 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8761 = length(_8746);\n    float _8766 = _8761 - (_8758 * 0.3499999940395355224609375);\n    return (_8746 / vec2(max(_8761, 9.9999997473787516355514526367188e-05))) * ((sin(_8766 * 70.0) * (((1.0 - _8758) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8766)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8728.x), abs(_8728.y))))) * _8696);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9020 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9020;\n    float _9024 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9024;\n    float _9028 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9028;\n    if (((_9020 <= 0.0) && (_9024 <= 0.0)) && (_9028 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9046 = 1.0 - fa_shelter(param);\n    float _9048 = wet;\n    float _9049 = _9048 * _9046;\n    wet = _9049;\n    float _9051 = snow;\n    float _9052 = _9051 * _9046;\n    snow = _9052;\n    float _9054 = pud;\n    float _9055 = _9054 * _9046;\n    pud = _9055;\n    if (((_9049 <= 0.0) && (_9052 <= 0.0)) && (_9055 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9070 = s.normal;\n    float _9074 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9070).y);\n    float _9077 = s.metallic;\n    float _9079 = 1.0 - clamp(_9077, 0.0, 1.0);\n    float _9083 = 1.0 - _9074;\n    float _9084 = wet * _9083;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9084) * _9079));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9084);\n    float _9107 = (0.300000011920928955078125 * _9084) * _9079;\n    if (_9107 > s.clearcoat)\n    {\n        s.clearcoat = _9107;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9120;\n    if (pud > 0.0)\n    {\n        _9120 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9120 = 0.0;\n    }\n    if (_9120 > 0.0)\n    {\n        vec2 _9138 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9138 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9138 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9171 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9120) * _9083;\n        if (_9171 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9171));\n            float _9186 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9186 > 0.0)\n            {\n                vec2 param_5 = _9138;\n                float param_6 = _9186;\n                float param_7 = fa_footprint;\n                vec2 _9198 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9198.x, 0.0, _9198.y) * _9171);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9171));\n            s.metallic *= (1.0 - _9171);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9171);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9171);\n            s.clearcoat = max(s.clearcoat, _9171);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9074 * 0.949999988079071044921875));\n    s.metallic *= _9083;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9074);\n    s.clearcoat *= _9083;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4911 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4919 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4922 = int(_4911);\n    int _4925 = int(_4919);\n    float _4935 = _4919 - float(_4925);\n    int _4990 = (_4922 * 9) + _4925;\n    int _5010 = ((_4922 + 1) * 9) + _4925;\n    return mix(mix(_4986[_4990], _4986[_4990 + 1], _4935), mix(_4986[_5010], _4986[_5010 + 1], _4935), _4911 - float(_4922));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11279 = false;\n    float _11280 = 1.0;\n    float _11281 = 1.0;\n    float _11282 = 1.0;\n    float _11283 = 0.0;\n    float _11284 = 0.0;\n    float _11285 = 0.0;\n    float _11286 = 0.0;\n    float _11288 = 1.0;\n    bool _11289 = false;\n    vec3 _11290 = vec3(0.0);\n    float _11291 = 1.0;\n    float _11292 = 1.0;\n    float _11293 = 1.0;\n    float _11294 = 0.0;\n    float _11295 = 0.0;\n    vec3 _11296 = vec3(1.0, 0.0, 0.0);\n    vec3 _11297 = vec3(0.0, 0.0, 1.0);\n    float _11298 = 1.0;\n    float _11299 = 1.0;\n    bool _11300 = false;\n    float _11301 = 0.0;\n    vec3 _11302 = vec3(1.0, 0.0, 0.0);\n    float _11303 = 0.0;\n    float _11304 = 0.0;\n    vec3 _11305 = vec3(1.0);\n    float _11306 = 0.0;\n    float _5070 = clamp(s.specular, 0.0, 1.0);\n    float _5074 = clamp(s.ior, 1.0, 3.0);\n    bool _5079 = (_5070 != 1.0) || (_5074 != 1.5);\n    bool _5088;\n    if (!_5079)\n    {\n        _5088 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5088 = _5079;\n    }\n    if (_5088)\n    {\n        float _5096 = (_5074 - 1.0) / (_5074 + 1.0);\n        f0 = mix(min(vec3(_5096 * _5096) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5070, s.albedo, vec3(metallic));\n        _11280 = mix(_5070, 1.0, metallic);\n        _11279 = true;\n    }\n    float _5123 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5123 > 0.0)\n    {\n        float _5131 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11283 = _5123;\n        _11284 = _5131;\n        float _5138 = _5131 * _5131;\n        _11285 = _5138;\n        _11286 = _5138 * _5138;\n        float _5150 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11288 = _5150;\n        _11281 = 1.0 - (_5123 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5150, 0.0, 1.0), 5.0))));\n        _11279 = true;\n    }\n    vec3 _5169 = max(s.sheen_color, vec3(0.0));\n    float _5178 = max(_5169.x, max(_5169.y, _5169.z));\n    if (_5178 > 0.0)\n    {\n        float _5186 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11289 = true;\n        _11290 = _5169;\n        _11291 = _5186;\n        _11292 = _5186 * _5186;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5186;\n        float _5203 = fa_sheen_albedo(param, param_1);\n        _11294 = _5203;\n        _11293 = 1.0 - min(_5178 * _5203, 1.0);\n        _11279 = true;\n    }\n    _11282 = _11281 * _11293;\n    float _5222 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5222 != 0.0)\n    {\n        vec3 _5237 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5237;\n        if (dot(_5237, _5237) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5249 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5249.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5249.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5249.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5253 = t;\n        vec3 _5254 = normalize(_5253);\n        t = _5254;\n        vec3 _5279 = normalize((_5254 * cos(s.anisotropy_rotation)) + ((cross(n, _5254) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11296 = _5279;\n        _11297 = cross(n, _5279);\n        float _5289 = roughness * roughness;\n        float _5295 = mix(_5289, 1.0, _5222 * _5222);\n        bool _5297 = _5222 > 0.0;\n        _11298 = _5297 ? _5295 : _5289;\n        _11299 = _5297 ? _5289 : _5295;\n        _11295 = _5222;\n        _11279 = true;\n    }\n    float _5314 = clamp(s.hair, 0.0, 1.0);\n    if (_5314 > 0.0)\n    {\n        vec3 _5329 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5329;\n        if (dot(_5329, _5329) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5340 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5340.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5340.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5340.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5344 = t_1;\n        vec3 _5345 = normalize(_5344);\n        t_1 = _5345;\n        vec3 _5354 = cross(n, _5345) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11302 = normalize((t_1 * s.hair_flow.x) + (_5354 * s.hair_flow.y));\n        }\n        else\n        {\n            _11302 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5354 * sin(s.anisotropy_rotation)));\n        }\n        _11300 = true;\n        _11301 = _5314;\n        _11303 = clamp(s.hair_shift, -1.0, 1.0);\n        _11304 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11305 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11306 = clamp(s.hair_wrap, 0.0, 1.0) * _5314;\n        _11279 = true;\n    }\n    return FaLayers(_11279, _11280, _11281, _11282, _11283, _11284, _11285, _11286, i.world_normal, _11288, _11289, _11290, _11291, _11292, _11293, _11294, _11295, _11296, _11297, _11298, _11299, _11300, _11301, _11302, _11303, _11304, _11305, _11306);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4066 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4066;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4722 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4727 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4722 > 0.0005000000237487256526947021484375)\n    {\n        if (_4727)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4722;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4722;\n        }\n    }\n    bool _4778 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4778)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4809 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4809)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4727 || _4778) || _4809)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4086 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4089 = _4086.x;\n    float _4091 = _4086.z;\n    vec2 e = vec2(_4089, _4091);\n    if (_4086.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4091)) * ((_4089 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4089)) * ((_4091 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9287 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9292 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9297 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9302 = fa_light_texel(param_3);\n    bool _9305 = _9302.z < 0.5;\n    bool _9313;\n    if (!_9305)\n    {\n        _9313 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9313 = _9305;\n    }\n    if (_9313)\n    {\n        return vec3(0.0);\n    }\n    float _9320 = max(_9287.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9323 = _9292.xyz;\n    vec3 _9327 = _9287.xyz;\n    vec3 _9331 = (fa_world_pos - _9327) / vec3(_9320);\n    vec3 _9340 = min(_9331 + vec3(0.5), (_9323 - vec3(0.5)) - _9331);\n    float _9349 = min(_9340.x, min(_9340.y, _9340.z));\n    if (!(_9349 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9364 = _9323 - vec3(1.0);\n    vec3 _9365 = clamp(_9331, vec3(0.0), _9364);\n    vec3 _9373 = min(floor(_9365), max(_9323 - vec3(2.0), vec3(0.0)));\n    vec3 _9377 = _9365 - _9373;\n    vec3 _9388 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9320));\n    int _9393 = int(_9297.y + 0.5);\n    float _9398 = 0.3257350027561187744140625 * n.y;\n    float _9402 = 0.3257350027561187744140625 * n.z;\n    float _9406 = 0.3257350027561187744140625 * n.x;\n    float _9413 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9420 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9429 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9436 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9449 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9456 = 8 + int(_9302.w);\n    float _9483;\n    float _9496;\n    float _9510;\n    for (int k = 0; k < _9456; k++)\n    {\n        float _9469 = float(k & 1);\n        float _9473 = float((k >> 1) & 1);\n        float _9477 = float((k >> 2) & 1);\n        if (_9469 > 0.5)\n        {\n            _9483 = _9377.x;\n        }\n        else\n        {\n            _9483 = 1.0 - _9377.x;\n        }\n        if (_9473 > 0.5)\n        {\n            _9496 = _9377.y;\n        }\n        else\n        {\n            _9496 = 1.0 - _9377.y;\n        }\n        if (_9477 > 0.5)\n        {\n            _9510 = _9377.z;\n        }\n        else\n        {\n            _9510 = 1.0 - _9377.z;\n        }\n        float _9520 = (_9483 * _9496) * _9510;\n        if (!(_9520 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9533 = min(_9373 + vec3(_9469, _9473, _9477), _9364);\n        int _9553 = int(((_9297.x + _9533.x) + (_9292.x * (_9533.y + (_9292.y * _9533.z)))) + 0.5);\n        vec2 _9568 = vec2(float(_9553 % _9393) * 10.0, 1024.0 + (float(_9553 / _9393) * 11.0));\n        vec2 param_4 = _9568 + vec2(9.5, 10.5);\n        vec4 _9576 = fa_gi_fetch(param_4);\n        bool _9579 = _9576.y < 0.5;\n        bool _9588;\n        if (!_9579)\n        {\n            _9588 = _9576.x > _9302.y;\n        }\n        else\n        {\n            _9588 = _9579;\n        }\n        if (_9588)\n        {\n            continue;\n        }\n        vec3 _9600 = _9388 - (_9327 + (_9533 * _9320));\n        float _9603 = length(_9600);\n        vec3 _9609 = _9600 / vec3(max(_9603, 9.9999997473787516355514526367188e-05));\n        float _9619 = max(9.9999997473787516355514526367188e-05, (dot(-_9609, n) + 1.0) * 0.5);\n        float w = _9520 * (_9619 * _9619);\n        vec3 param_5 = _9609;\n        vec2 param_6 = (_9568 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9638 = fa_gi_fetch(param_6);\n        float _9645 = _9603 / max(_9297.z, 9.9999997473787516355514526367188e-05);\n        float _9648 = _9638.x;\n        if (_9645 > _9648)\n        {\n            float _9661 = max(_9638.y - (_9648 * _9648), 0.0);\n            float _9666 = _9645 - _9648;\n            float _9675 = _9661 / max(_9661 + (_9666 * _9666), 9.9999999600419720025001879548654e-13);\n            w *= ((_9675 * _9675) * _9675);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9568 + vec2(0.5, 10.5);\n        vec2 param_8 = _9568 + vec2(1.5, 10.5);\n        vec2 param_9 = _9568 + vec2(2.5, 10.5);\n        vec2 param_10 = _9568 + vec2(3.5, 10.5);\n        vec2 param_11 = _9568 + vec2(4.5, 10.5);\n        vec2 param_12 = _9568 + vec2(5.5, 10.5);\n        vec2 param_13 = _9568 + vec2(6.5, 10.5);\n        vec2 param_14 = _9568 + vec2(7.5, 10.5);\n        vec2 param_15 = _9568 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9398)) + (fa_gi_fetch(param_9).xyz * _9402)) + (fa_gi_fetch(param_10).xyz * _9406)) + (fa_gi_fetch(param_11).xyz * _9413)) + (fa_gi_fetch(param_12).xyz * _9420)) + (fa_gi_fetch(param_13).xyz * _9429)) + (fa_gi_fetch(param_14).xyz * _9436)) + (fa_gi_fetch(param_15).xyz * _9449)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9349 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9799;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9799 = _9302.x;\n    }\n    else\n    {\n        _9799 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9297.w * _9799);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9823 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9828 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9833 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9833) && (k < 8); k++)\n    {\n        int param = _9828 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9823;\n        vec3 _9858 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9863 = param_3 * left;\n        acc += (_9858 * _9863);\n        left -= _9863;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9892 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9892;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9934 = vec4(fa_world_pos, 1.0);\n        vec2 _9953 = vec2(dot(fa_mesh_fs_params[26], _9934), dot(fa_mesh_fs_params[27], _9934)) / vec2(max(dot(fa_mesh_fs_params[28], _9934), 9.9999997473787516355514526367188e-05));\n        float _9962;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9962 = (_9953.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9962 = 0.5 - (_9953.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9953.x * 0.5) + 0.5, _9962) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6885;\n    if (fa_lm.z > 0.5)\n    {\n        _6885 = 0.0;\n    }\n    else\n    {\n        _6885 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6896 = _6885 < 1.0;\n    bool _6902;\n    if (_6896)\n    {\n        int param = li;\n        _6902 = fa_light_baked(param);\n    }\n    else\n    {\n        _6902 = _6896;\n    }\n    return _6902 ? _6885 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7117 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7123;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7123 = normalize(_7117);\n    }\n    else\n    {\n        _7123 = normalize(_7117 - world_pos);\n    }\n    vec3 _7138;\n    if (dot(gn, _7123) < 0.0)\n    {\n        _7138 = -gn;\n    }\n    else\n    {\n        _7138 = gn;\n    }\n    return _7138;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _901 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _914 = (c - (ru * hx)) - p;\n        vec3 _920 = ru * (2.0 * hx);\n        float _926 = max(dot(_920, _920), 9.9999999392252902907785028219223e-09);\n        float _930 = dot(_914, _920);\n        float t = clamp((-_930) / _926, 0.0, 1.0);\n        if (_901)\n        {\n            float _945 = dot(r, _920);\n            float _951 = _926 - (_945 * _945);\n            if (abs(_951) > (9.9999997473787516355514526367188e-06 * _926))\n            {\n                t = clamp(((dot(r, _914) * _945) - _930) / _951, 0.0, 1.0);\n            }\n        }\n        return (p + _914) + (_920 * t);\n    }\n    vec3 q = p;\n    float _983 = dot(r, axis);\n    bool _991;\n    if (_901)\n    {\n        _991 = abs(_983) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _991 = _901;\n    }\n    if (_991)\n    {\n        float _1001 = dot(c - p, axis) / _983;\n        if (_1001 > 0.0)\n        {\n            q = p + (r * _1001);\n        }\n    }\n    vec3 _1014 = q - c;\n    vec2 xy = vec2(dot(_1014, ru), dot(_1014, uu));\n    if (shape > 0.5)\n    {\n        float _1029 = length(xy);\n        if (_1029 > hx)\n        {\n            xy *= (hx / _1029);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _663 = abs(d);\n    float _665 = _663.x;\n    float _667 = _663.y;\n    bool _668 = _665 >= _667;\n    bool _676;\n    if (_668)\n    {\n        _676 = _665 >= _663.z;\n    }\n    else\n    {\n        _676 = _668;\n    }\n    int _677;\n    if (_676)\n    {\n        _677 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _691;\n        if (_667 >= _663.z)\n        {\n            _691 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _691 = (d.z > 0.0) ? 4 : 5;\n        }\n        _677 = _691;\n    }\n    return _677;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _821 = dot(d, right);\n    float _825 = dot(d, up);\n    float _836;\n    if (((_821 * _821) + (_825 * _825)) > 1.0000000133514319600180897396058e-10)\n    {\n        _836 = atan(_825, _821) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_836 - floor(_836)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1067 = fa_light_base(param);\n    bool _1071 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1067;\n    vec4 _1075 = fa_light_texel(param_1);\n    int param_2 = _1067 + 1;\n    vec4 _1080 = fa_light_texel(param_2);\n    float _1083 = _1080.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1095 = _1071 && (_1083 > 2.5);\n    fa_light_is_area = _1095;\n    bool _1097 = _1083 < 0.5;\n    vec3 l;\n    if (_1097)\n    {\n        l = normalize(_1075.xyz);\n        if (_1071)\n        {\n            int param_3 = _1067 + 6;\n            vec4 _1111 = fa_light_texel(param_3);\n            if (_1111.z > 0.5)\n            {\n                int param_4 = _1067 + 4;\n                vec4 _1121 = fa_light_texel(param_4);\n                int param_5 = _1067 + 5;\n                vec4 _1126 = fa_light_texel(param_5);\n                vec2 param_6 = _1111.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1121.xyz) * _1121.w, (-dot(world_pos, _1126.xyz)) * _1126.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1156 = _1075.xyz;\n        vec3 _1158 = _1156 - world_pos;\n        vec3 to_light = _1158;\n        float _1161 = length(_1158);\n        float reach = _1161;\n        bool front = true;\n        if (_1095)\n        {\n            int param_8 = _1067 + 7;\n            reach = max(_1161 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1067 + 4;\n            vec4 _1185 = fa_light_texel(param_9);\n            int param_10 = _1067 + 5;\n            vec4 _1190 = fa_light_texel(param_10);\n            int param_11 = _1067 + 6;\n            vec4 _1195 = fa_light_texel(param_11);\n            float _1196 = _1195.w;\n            int param_12 = _1067 + 2;\n            vec3 _1203 = normalize(fa_light_texel(param_12).xyz);\n            bool _1205 = _1196 > 1.5;\n            bool _1213;\n            if (!_1205)\n            {\n                _1213 = dot(_1203, to_light) < 0.0;\n            }\n            else\n            {\n                _1213 = _1205;\n            }\n            front = _1213;\n            vec3 r = vec3(0.0);\n            vec3 _1222 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1226 = dot(n, n) > 0.5;\n            bool _1234;\n            if (_1226)\n            {\n                _1234 = dot(_1222, _1222) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            if (_1234)\n            {\n                r = reflect(-normalize(_1222), normalize(n));\n            }\n            vec3 param_13 = _1156;\n            vec3 param_14 = _1203;\n            vec3 param_15 = _1185.xyz;\n            vec3 param_16 = _1190.xyz;\n            float param_17 = _1185.w;\n            float param_18 = _1190.w;\n            float param_19 = _1196;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1270 = length(to_light);\n        dist = _1270;\n        l = to_light / vec3(max(_1270, 9.9999997473787516355514526367188e-05));\n        float _1284 = reach / max(_1075.w, 0.001000000047497451305389404296875);\n        float _1290 = clamp(1.0 - (_1284 * _1284), 0.0, 1.0);\n        float _1292;\n        if (front)\n        {\n            _1292 = _1290 * _1290;\n        }\n        else\n        {\n            _1292 = 0.0;\n        }\n        atten = _1292;\n        bool _1303 = _1083 < 2.5;\n        if ((_1083 > 1.5) && _1303)\n        {\n            int param_22 = _1067 + 2;\n            vec4 _1311 = fa_light_texel(param_22);\n            float _1321 = _1311.w;\n            int param_23 = _1067 + 3;\n            vec4 _1326 = fa_light_texel(param_23);\n            float _1327 = _1326.x;\n            float cos_inner = _1327;\n            if (_1327 > 1.5)\n            {\n                cos_inner = mix(_1321, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1321, cos_inner, dot(-l, normalize(_1311.xyz)));\n        }\n        if (_1071 && (_1083 < 1.5))\n        {\n            int param_24 = _1067 + 6;\n            vec4 _1351 = fa_light_texel(param_24);\n            if (_1351.z > 0.5)\n            {\n                vec3 _1359 = -to_light;\n                int param_25 = _1067 + 4;\n                int param_26 = _1067 + 5;\n                vec3 _1373 = fa_light_texel(param_25).xyz;\n                vec3 _1377 = fa_light_texel(param_26).xyz;\n                vec3 _1386 = vec3(dot(_1359, _1373), dot(_1359, _1377), dot(_1359, cross(_1373, _1377)));\n                vec3 param_27 = _1386;\n                int _1390 = fa_cube_face(param_27);\n                int param_28 = _1390;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1417 = vec2(dot(_1386, cross(param_29, param_30)), dot(_1386, param_30)) / vec2(max(dot(_1386, param_29), 9.9999997473787516355514526367188e-05));\n                int _1421 = _1390 / 3;\n                vec2 param_31 = _1351.xy + (vec2(float(_1390 - (_1421 * 3)), float(_1421)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1417.x), 0.5 - (0.5 * _1417.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1067 + 7;\n            vec4 _1451 = fa_light_texel(param_33);\n            if (_1451.z > 0.5)\n            {\n                int param_34 = _1067 + 2;\n                int param_35 = _1067 + 4;\n                int param_36 = _1067 + 5;\n                vec2 param_37 = _1451.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1071 && _1303)\n            {\n                int param_42 = _1067 + 6;\n                vec4 _1498 = fa_light_texel(param_42);\n                int param_43 = _1067 + 7;\n                vec4 _1503 = fa_light_texel(param_43);\n                bool _1506 = _1498.z > 0.5;\n                bool _1513;\n                if (!_1506)\n                {\n                    _1513 = _1503.z > 0.5;\n                }\n                else\n                {\n                    _1513 = _1506;\n                }\n                if (_1513)\n                {\n                    int param_44 = _1067 + 2;\n                    vec4 _1520 = fa_light_texel(param_44);\n                    vec3 _1524 = normalize(_1520.xyz);\n                    int param_45 = _1067 + 4;\n                    vec4 _1529 = fa_light_texel(param_45);\n                    int param_46 = _1067 + 5;\n                    vec4 _1534 = fa_light_texel(param_46);\n                    if (_1506)\n                    {\n                        vec3 _1542 = -to_light;\n                        float _1549 = _1520.w;\n                        float _1565 = 0.5 / max(dot(_1542, _1524) * (sqrt(max(1.0 - (_1549 * _1549), 0.0)) / max(_1549, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1498.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1542, _1529.xyz) * _1565), 0.5 - (dot(_1542, _1534.xyz) * _1565));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1503.z > 0.5)\n                    {\n                        vec2 param_49 = _1503.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1524;\n                        vec3 param_52 = _1529.xyz;\n                        vec3 param_53 = _1534.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11267 = _1080.xyz * atten;\n    if (_1071)\n    {\n        _11267 *= fa_light_tint;\n    }\n    int _1634;\n    if (_1097)\n    {\n        _1634 = 0;\n    }\n    else\n    {\n        _1634 = ((_1083 > 1.5) && (_1083 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11267, atten, 1.0, dist, _1634);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2366;\n    if (i == 0)\n    {\n        _2366 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2382;\n        if (i == 1)\n        {\n            _2382 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2390;\n            if (i == 2)\n            {\n                _2390 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2390 = fa_shadows[24].w;\n            }\n            _2382 = _2390;\n        }\n        _2366 = _2382;\n    }\n    return _2366;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2423 = fa_shadow_depth(param, param_1);\n    float _2427;\n    if (conv.x < 0.5)\n    {\n        _2427 = _2423;\n    }\n    else\n    {\n        _2427 = (conv.y * conv.z) / (conv.z - (_2423 * (conv.z - conv.y)));\n    }\n    return _2427;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2473 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2479 = vec2(cos(_2473), sin(_2473));\n    vec2 dir = _2479;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2488;\n        if (k < 0.0)\n        {\n            _2488 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2488 = k;\n        }\n        float _2507 = clamp((_2488 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2526 = sqrt((float(i) + 0.5) * 0.0625) * _2507;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2526));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2540 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2540 < (zr - (_2526 * plane)))\n            {\n                sum += _2540;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2568 = sum / cnt;\n        float _2578;\n        if (k < 0.0)\n        {\n            _2578 = (-k) / max(_2568, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2578 = k;\n        }\n        radius = clamp(((max(zr - _2568, 0.0) * unit) * _2578) / texel_m, 1.5, 16.0);\n        dir = _2479;\n    }\n    float lit = 0.0;\n    int _2604 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2604; i_1++)\n    {\n        float _2623 = sqrt((float(i_1) + 0.5) / float(_2604)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2623));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2623 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2604);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2669 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2674 = clamp(dot(n, l), 0.0, 1.0);\n    float _2680 = sqrt(1.0 - (_2674 * _2674));\n    float _2688 = min(_2680 / max(_2674, 0.20000000298023223876953125), 4.0);\n    float _2693;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2693 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2693 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2718 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2693 * _2680)), 1.0);\n    float _2725 = _2718.x;\n    bool _2728 = _2725 < fa_shadows[ci * 1 + 16].x;\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2725 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2746;\n    if (!_2737)\n    {\n        _2746 = _2718.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2746 = _2737;\n    }\n    bool _2755;\n    if (!_2746)\n    {\n        _2755 = _2718.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2755 = _2746;\n    }\n    bool _2762;\n    if (!_2755)\n    {\n        _2762 = _2718.z > 1.0;\n    }\n    else\n    {\n        _2762 = _2755;\n    }\n    if (_2762)\n    {\n        return -1.0;\n    }\n    float _2770;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2770 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2770 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2718.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2718.z - ((_2770 * (1.0 + (0.5 * _2688))) / _2669);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2669;\n    float param_5 = _2669 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2688, 3.0)) * 0.5) / _2669;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3148 = int(fa_shadows[25].x + 0.5);\n    if (_3148 < 1)\n    {\n        return 1.0;\n    }\n    float _3163 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3148 - 1;\n    if (_3163 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3175 = _3148 > 1;\n    bool _3182;\n    if (_3175)\n    {\n        _3182 = _3163 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        ci = 1;\n    }\n    bool _3186 = _3148 > 2;\n    bool _3193;\n    if (_3186)\n    {\n        _3193 = _3163 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3193 = _3186;\n    }\n    if (_3193)\n    {\n        ci = 2;\n    }\n    bool _3197 = _3148 > 3;\n    bool _3204;\n    if (_3197)\n    {\n        _3204 = _3163 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    if (_3204)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3215 = min(_3148, 4);\n    float _3256;\n    for (int c = ci; c < _3215; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3235 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3235;\n            break;\n        }\n        if (_3235 < 0.0)\n        {\n            continue;\n        }\n        s = _3235;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3256 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3256 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3275 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3256, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3163 - (fa_shadow_split_at(param_7) - _3275)) / _3275, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3307;\n        if ((ci + 1) < _3148)\n        {\n            _3307 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3307 = 1.0;\n        }\n        s = mix(s, _3307, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3415 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3421;\n    if (_3415)\n    {\n        _3421 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3421 = _3415;\n    }\n    if (_3421)\n    {\n        float _3435 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3443 = vec4(fa_world_pos, 1.0);\n        float _3449 = dot(fa_mesh_fs_params[28], _3443);\n        if (_3449 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3468 = vec2(dot(fa_mesh_fs_params[26], _3443), dot(fa_mesh_fs_params[27], _3443)) / vec2(_3449);\n            float _3473 = (_3468.x * 0.5) + 0.5;\n            float _3477;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3477 = (_3468.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3477 = 0.5 - (_3468.y * 0.5);\n            }\n            bool _3493 = _3473 >= 0.0;\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3473 < 1.0;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3477 >= 0.0;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            bool _3511;\n            if (_3505)\n            {\n                _3511 = _3477 < 1.0;\n            }\n            else\n            {\n                _3511 = _3505;\n            }\n            if (_3511)\n            {\n                vec4 _3536 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3473, _3477) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3539 = _3536.w > 0.5;\n                bool _3555;\n                if (_3539)\n                {\n                    _3555 = abs(_3435 - _3536.x) <= (((0.00200000009499490261077880859375 * _3435) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3555 = _3539;\n                }\n                if (_3555)\n                {\n                    rt_hit = true;\n                    rt_vis = _3536.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3562 = !rt_hit;\n    bool _3569;\n    if (!_3562)\n    {\n        _3569 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3569 = _3562;\n    }\n    if (_3569)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3585;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3585 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3585 = rt_vis;\n        }\n        return _3585;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3608 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3611 = _3608.w > 0.5;\n    bool _3621;\n    if (_3611)\n    {\n        _3621 = abs(d - _3608.x) <= tol;\n    }\n    else\n    {\n        _3621 = _3611;\n    }\n    if (_3621)\n    {\n        best = min(best, mod(floor(_3608.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2828 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2835;\n    if (!_2828)\n    {\n        _2835 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2835 = _2828;\n    }\n    if (_2835)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2848 = fa_light_texel(param);\n    float _2849 = _2848.x;\n    if (_2849 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2858 = int(_2849 + 0.5);\n    int param_1 = _2858;\n    vec4 _2862 = fa_light_texel(param_1);\n    int param_2 = _2858 + 1;\n    vec4 _2867 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2870 = _2862.y;\n    if (_2870 > 0.0)\n    {\n        float _2887 = 1.0 - smoothstep(0.75 * _2870, _2870, length(world - fa_shadows[27].xyz));\n        fade = _2887;\n        if (_2887 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2862.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2911 = (_2858 + 2) + (face * 6);\n    int param_4 = _2911;\n    int param_5 = _2911 + 1;\n    int param_6 = _2911 + 3;\n    vec4 _2925 = fa_light_texel(param_6);\n    int param_7 = _2911 + 4;\n    vec4 _2930 = fa_light_texel(param_7);\n    int param_8 = _2911 + 5;\n    vec4 _2935 = fa_light_texel(param_8);\n    float _2947 = _2935.x * max(dot(_2925, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2952 = clamp(dot(n, l), 0.0, 1.0);\n    float _2975 = clamp(dot(n, _2925.xyz), -1.0, 1.0);\n    float _2994 = min(sqrt(1.0 - (_2975 * _2975)) / max(abs(dot(n, world - lpos)) / max(dot(_2925, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2997 = _2867.y;\n    float _2999;\n    if (_2997 > 0.0)\n    {\n        _2999 = _2997;\n    }\n    else\n    {\n        _2999 = 1.5 * _2947;\n    }\n    vec4 _3019 = vec4(world + (n * (_2999 * sqrt(1.0 - (_2952 * _2952)))), 1.0);\n    float _3023 = dot(_2925, _3019);\n    float _3026 = _2935.y;\n    if (_3023 < _3026)\n    {\n        return 1.0;\n    }\n    vec2 _3041 = vec2(dot(fa_light_texel(param_4), _3019), dot(fa_light_texel(param_5), _3019)) / vec2(_3023);\n    float _3043 = _3041.x;\n    bool _3046 = _3043 < _2930.x;\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3043 > _2930.z;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    bool _3064;\n    if (!_3055)\n    {\n        _3064 = _3041.y < _2930.y;\n    }\n    else\n    {\n        _3064 = _3055;\n    }\n    bool _3073;\n    if (!_3064)\n    {\n        _3073 = _3041.y > _2930.w;\n    }\n    else\n    {\n        _3073 = _3064;\n    }\n    if (_3073)\n    {\n        return 1.0;\n    }\n    float _3079 = _2867.x;\n    float _3081;\n    if (_3079 > 0.0)\n    {\n        _3081 = _3079;\n    }\n    else\n    {\n        _3081 = 1.5 * _2947;\n    }\n    vec2 param_9 = _3041;\n    vec4 param_10 = _2930;\n    float param_11 = _3023 - (_3081 * (1.0 + (0.5 * _2994)));\n    float param_12 = _2947;\n    float param_13 = 1.0;\n    float param_14 = _2935.z * 0.25;\n    float param_15 = (_2947 * min(_2994, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3026, _2935.z);\n    int param_17 = int(_2862.z + 0.5);\n    float param_18 = _2862.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3641 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    bool _3653;\n    if (_3647)\n    {\n        _3653 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3653 = _3647;\n    }\n    if (_3653)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3665 = fa_light_texel(param);\n        float _3666 = _3665.z;\n        if (_3666 > 0.5)\n        {\n            traced = true;\n            float _3679 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3685 = ((0.00200000009499490261077880859375 * _3679) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3691 = vec4(world, 1.0);\n            float _3696 = dot(fa_mesh_fs_params[28], _3691);\n            if (_3696 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3713 = vec2(dot(fa_mesh_fs_params[26], _3691), dot(fa_mesh_fs_params[27], _3691)) / vec2(_3696);\n                float _3718 = (_3713.x * 0.5) + 0.5;\n                float _3722;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3722 = (_3713.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3722 = 0.5 - (_3713.y * 0.5);\n                }\n                bool _3738 = _3718 >= 0.0;\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3718 < 1.0;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3722 >= 0.0;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                bool _3756;\n                if (_3750)\n                {\n                    _3756 = _3722 < 1.0;\n                }\n                else\n                {\n                    _3756 = _3750;\n                }\n                if (_3756)\n                {\n                    ivec2 _3763 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3774 = clamp(ivec2(vec2(_3718, _3722) * fa_mesh_fs_params[24].zw), ivec2(0), _3763 - ivec2(1));\n                    float _3778;\n                    if (_3666 < 1.5)\n                    {\n                        _3778 = 1.0;\n                    }\n                    else\n                    {\n                        _3778 = (_3666 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3793 = texelFetch(fa_screen_tex_fa_shadow_smp, _3774, 0);\n                    bool _3796 = _3793.w > 0.5;\n                    bool _3806;\n                    if (_3796)\n                    {\n                        _3806 = abs(_3679 - _3793.x) <= _3685;\n                    }\n                    else\n                    {\n                        _3806 = _3796;\n                    }\n                    if (_3806)\n                    {\n                        best = mod(floor(_3793.z / _3778), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3774 + ivec2(-1);\n                        ivec2 param_2 = _3763;\n                        float param_3 = _3679;\n                        float param_4 = _3685;\n                        float param_5 = _3778;\n                        float param_6 = best;\n                        float _3832 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3832;\n                        ivec2 param_7 = _3774 + ivec2(0, -1);\n                        ivec2 param_8 = _3763;\n                        float param_9 = _3679;\n                        float param_10 = _3685;\n                        float param_11 = _3778;\n                        float param_12 = _3832;\n                        float _3847 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3847;\n                        ivec2 param_13 = _3774 + ivec2(1, -1);\n                        ivec2 param_14 = _3763;\n                        float param_15 = _3679;\n                        float param_16 = _3685;\n                        float param_17 = _3778;\n                        float param_18 = _3847;\n                        float _3862 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3862;\n                        ivec2 param_19 = _3774 + ivec2(-1, 0);\n                        ivec2 param_20 = _3763;\n                        float param_21 = _3679;\n                        float param_22 = _3685;\n                        float param_23 = _3778;\n                        float param_24 = _3862;\n                        float _3877 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3877;\n                        ivec2 param_25 = _3774 + ivec2(1, 0);\n                        ivec2 param_26 = _3763;\n                        float param_27 = _3679;\n                        float param_28 = _3685;\n                        float param_29 = _3778;\n                        float param_30 = _3877;\n                        float _3892 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3892;\n                        ivec2 param_31 = _3774 + ivec2(-1, 1);\n                        ivec2 param_32 = _3763;\n                        float param_33 = _3679;\n                        float param_34 = _3685;\n                        float param_35 = _3778;\n                        float param_36 = _3892;\n                        float _3907 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3907;\n                        ivec2 param_37 = _3774 + ivec2(0, 1);\n                        ivec2 param_38 = _3763;\n                        float param_39 = _3679;\n                        float param_40 = _3685;\n                        float param_41 = _3778;\n                        float param_42 = _3907;\n                        float _3922 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3922;\n                        ivec2 param_43 = _3774 + ivec2(1);\n                        ivec2 param_44 = _3763;\n                        float param_45 = _3679;\n                        float param_46 = _3685;\n                        float param_47 = _3778;\n                        float param_48 = _3922;\n                        float _3937 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3937;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3940 = !traced;\n    bool _3947;\n    if (!_3940)\n    {\n        _3947 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3947 = _3940;\n    }\n    if (_3947)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6099 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6106;\n    if (!_6099)\n    {\n        _6106 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6106 = _6099;\n    }\n    if (_6106)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6119 = fa_light_texel(param);\n    float _6120 = _6119.y;\n    float len = _6120;\n    if (_6120 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6132 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6141 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6132);\n    if (_6141 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6147 = len;\n    float _6150 = min(_6147, 0.89999997615814208984375 * dist);\n    len = _6150;\n    float _6155 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6132);\n    float _6160 = _6155 + (0.5 * _6150);\n    vec3 _6166 = world + (gn * _6155);\n    float _6168 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6229;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6183 = (float(k) + _6168) * 0.083333335816860198974609375;\n        vec3 _6191 = _6166 + (l * (_6183 * len));\n        vec4 _6197 = vec4(_6191, 1.0);\n        float _6202 = dot(fa_mesh_fs_params[28], _6197);\n        if (_6202 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6220 = vec2(dot(fa_mesh_fs_params[26], _6197), dot(fa_mesh_fs_params[27], _6197)) / vec2(_6202);\n        float _6224 = _6220.x * 0.5;\n        float _6225 = _6224 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6229 = (_6220.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6229 = 0.5 - (_6220.y * 0.5);\n        }\n        bool _6245 = _6225 < 0.0;\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6225 >= 1.0;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        bool _6259;\n        if (!_6252)\n        {\n            _6259 = _6229 < 0.0;\n        }\n        else\n        {\n            _6259 = _6252;\n        }\n        bool _6266;\n        if (!_6259)\n        {\n            _6266 = _6229 >= 1.0;\n        }\n        else\n        {\n            _6266 = _6259;\n        }\n        if (_6266)\n        {\n            break;\n        }\n        vec4 _6290 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6225, _6229) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6290.w < 0.5)\n        {\n            continue;\n        }\n        float _6308 = (dot(fa_mesh_fs_params[29].xyz, _6191) + fa_mesh_fs_params[29].w) - _6290.x;\n        if ((_6308 > _6155) && (_6308 < _6160))\n        {\n            occ = max(occ, (1.0 - (_6183 * _6183)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6225, 0.5 - _6224), min(_6229, 1.0 - _6229))));\n        }\n    }\n    return 1.0 - (occ * _6141);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6970 = fa_baked_keep(param);\n    if (_6970 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6996 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11350 = _6996.color;\n    float _11351 = _6996.attenuation;\n    float _11352 = _6996.shadow;\n    bool _6999 = _6996.type == 0;\n    if (_6999 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6996.direction;\n        float _7010 = fa_shadow_factor(param_5, param_6);\n        _11352 = _7010;\n        _11350 *= _7010;\n    }\n    else\n    {\n        bool _7021 = _6996.type != 0;\n        bool _7027;\n        if (_7021)\n        {\n            _7027 = _11351 > 0.0;\n        }\n        else\n        {\n            _7027 = _7021;\n        }\n        if (_7027)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6996.direction;\n            float _7046 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11352 = _7046;\n            _11350 *= _7046;\n        }\n    }\n    bool _7056 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7062;\n    if (_7056)\n    {\n        _7062 = _11351 > 0.0;\n    }\n    else\n    {\n        _7062 = _7056;\n    }\n    if (_7062)\n    {\n        float _7069;\n        if (_6999)\n        {\n            _7069 = 1000000000.0;\n        }\n        else\n        {\n            _7069 = _6996._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6996.direction;\n        float param_18 = _7069;\n        float _7087 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11352 *= _7087;\n        _11350 *= _7087;\n    }\n    float _7100 = _11351;\n    float _7101 = _7100 * _6970;\n    _11351 = _7101;\n    vec3 _7105 = _11350;\n    vec3 _7106 = _7105 * _6970;\n    _11350 = _7106;\n    return LightSample(_6996.direction, _7106, _7101, _11352, _6996._distance, _6996.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7177 = v - (n * dot(v, n));\n    vec3 t = _7177;\n    float _7181 = dot(_7177, _7177);\n    float l2 = _7181;\n    if (_7181 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7191;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7191 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7191 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7191;\n        l2 = dot(_7191, _7191);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7578;\n    if ((j == 0) || (j == 7))\n    {\n        _7578 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7588;\n        if ((j == 3) || (j == 4))\n        {\n            _7588 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7588 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7578 = _7588;\n    }\n    float _7609;\n    if ((j == 1) || (j == 2))\n    {\n        _7609 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7618;\n        if ((j == 5) || (j == 6))\n        {\n            _7618 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7618 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7609 = _7618;\n    }\n    return (pc + (ex * _7578)) + (ey * _7609);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7226 = dot(a, a);\n    float _7230 = dot(b, b);\n    if ((_7226 < 1.0000000195414813782625560981111e-24) || (_7230 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7244 = a * inversesqrt(_7226);\n    vec3 _7249 = b * inversesqrt(_7230);\n    float _7253 = dot(_7244, _7249);\n    float _7256 = abs(_7253);\n    float g = (((((((((((0.0416471660137176513671875 * _7256) - 0.1924748718738555908203125) * _7256) + 0.4179156124591827392578125) * _7256) - 0.616057217121124267578125) * _7256) + 0.777722418308258056640625) * _7256) - 0.999542415142059326171875) * _7256) + 1.570791721343994140625;\n    if (_7253 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7253 * _7253), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7244, _7249) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7313 = a.z > 0.0;\n    bool _7317 = b.z > 0.0;\n    if (_7313 && _7317)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7313 != _7317)\n        {\n            vec3 _7352 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7352.z = 0.0;\n            if (_7313)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7352;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7352;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7352;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7352;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7401 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7427 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7453 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7479 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7401;\n    vec3 param_1 = _7427;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7427;\n    vec3 param_7 = _7453;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7453;\n    vec3 param_13 = _7479;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7479;\n    vec3 param_19 = _7401;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7647 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7665;\n    for (int k = 0; k < (2 * _7647); k++)\n    {\n        bool _7662 = k >= _7647;\n        if (_7662)\n        {\n            _7665 = k - _7647;\n        }\n        else\n        {\n            _7665 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7647 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7711 = 2 * _7665;\n            int param_4 = _7711 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7711 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7711 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7748 = bvec4(_7662);\n        vec4 param_16 = vec4(_7748.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7748.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7748.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7748.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7759 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7662)\n        {\n            vec2 _11620 = sum;\n            _11620.y = _11620.y + _7759;\n            sum = _11620;\n        }\n        else\n        {\n            vec2 _11623 = sum;\n            _11623.x = _11623.x + _7759;\n            sum = _11623;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7783 = fa_light_base(param);\n    int param_1 = _7783;\n    int param_2 = _7783 + 1;\n    int param_3 = _7783 + 2;\n    int param_4 = _7783 + 4;\n    vec4 _7805 = fa_light_texel(param_4);\n    int param_5 = _7783 + 5;\n    vec4 _7810 = fa_light_texel(param_5);\n    int param_6 = _7783 + 6;\n    vec4 _7815 = fa_light_texel(param_6);\n    float _7816 = _7815.w;\n    vec3 _7821 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7823 = _7816 < 1.5;\n    bool _7830;\n    if (_7823)\n    {\n        _7830 = dot(normalize(fa_light_texel(param_3).xyz), _7821) >= 0.0;\n    }\n    else\n    {\n        _7830 = _7823;\n    }\n    if (_7830)\n    {\n        return vec3(0.0);\n    }\n    bool _7839 = (_7816 > 0.5) && _7823;\n    float _7843 = _7839 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7846 = _7805.xyz;\n    float _7848 = _7805.w;\n    vec3 _7854 = _7810.xyz;\n    float _7856 = _7810.w;\n    vec3 up = _7854 * (_7856 * _7843);\n    float _7862;\n    if (_7839)\n    {\n        _7862 = (3.1415927410125732421875 * _7848) * _7848;\n    }\n    else\n    {\n        _7862 = (4.0 * _7848) * _7856;\n    }\n    if (_7816 > 1.5)\n    {\n        vec3 _7888 = cross(_7846, -_7821);\n        vec3 perp = _7888;\n        float _7892 = dot(_7888, _7888);\n        vec3 _7895;\n        if (_7892 > 1.0000000133514319600180897396058e-10)\n        {\n            _7895 = perp * inversesqrt(_7892);\n        }\n        else\n        {\n            _7895 = _7854;\n        }\n        perp = _7895;\n        up = _7895 * _7856;\n    }\n    float _7916 = max(_7862, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7926 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7926;\n    vec3 param_10 = n;\n    vec3 param_11 = _7821;\n    vec3 param_12 = _7926;\n    vec3 param_13 = n;\n    vec3 param_14 = _7846 * (_7848 * _7843);\n    vec3 param_15 = _7926;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7957 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7957;\n    vec2 param_21 = _7957 + vec2(64.0, 0.0);\n    vec4 _7967 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7816;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7979 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7979.x) + (((f0 * _7967.x) + ((vec3(f90) - f0) * _7967.y)) * _7979.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7821, _7821)) + _7916) / _7916) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5710 = 1.0 / alpha;\n    return ((2.0 + _5710) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5710)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5745 = max(dot(L.nc, l), 0.0);\n    float _5751 = max(dot(L.nc, h), 0.0);\n    float _5760 = ((_5751 * _5751) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5760) * _5760)) * (0.5 / max(mix((2.0 * _5745) * L.coat_ndv, _5745 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5745)) * _5745;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8016;\n    if (L.sheen_on)\n    {\n        _8016 = L.sheen_scale;\n    }\n    else\n    {\n        _8016 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8016);\n    vec3 _8029 = normalize(l + v);\n    int param = li;\n    vec3 _8040 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8049 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8029), 0.0);\n        float param_3 = _8049;\n        float param_4 = ndv;\n        result += ((L.sheen * _8040) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8049)) * _8049) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8029;\n        float param_8 = max(dot(v, _8029), 0.0);\n        result += (_8040 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5613 = tdh / at;\n    float _5617 = bdh / ab;\n    float _5629 = ((_5613 * _5613) + (_5617 * _5617)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5629) * _5629);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5813 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5817 = max(_5813 * 0.25, 1.0);\n    float _5839 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5843 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5839) * pow(sqrt(max(1.0 - (_5839 * _5839), 0.0)), _5813)) * (_5813 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5843) * pow(sqrt(max(1.0 - (_5843 * _5843), 0.0)), _5817)) * (_5817 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5890 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5903 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5969 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5969) * _5969);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5903 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5890);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5903;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5903 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5890, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5890));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4875 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4878 = _4875.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4878 * _4878, exp2((-9.27999973297119140625) * ndv)) * _4878) + _4875.y)) + _4875.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4306 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4313 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4320 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4326 = dot(bx.xyz, d);\n    float _4330 = dot(by.xyz, d);\n    float _4334 = dot(bz.xyz, d);\n    float _4340;\n    if (_4326 > 9.9999999747524270787835121154785e-07)\n    {\n        _4340 = (1.0 - _4306) / _4326;\n    }\n    else\n    {\n        float _4354;\n        if (_4326 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4354 = ((-1.0) - _4306) / _4326;\n        }\n        else\n        {\n            _4354 = 1000000015047466219876688855040.0;\n        }\n        _4340 = _4354;\n    }\n    float tx = _4340;\n    float _4371;\n    if (_4330 > 9.9999999747524270787835121154785e-07)\n    {\n        _4371 = (1.0 - _4313) / _4330;\n    }\n    else\n    {\n        float _4384;\n        if (_4330 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4384 = ((-1.0) - _4313) / _4330;\n        }\n        else\n        {\n            _4384 = 1000000015047466219876688855040.0;\n        }\n        _4371 = _4384;\n    }\n    float ty = _4371;\n    float _4400;\n    if (_4334 > 9.9999999747524270787835121154785e-07)\n    {\n        _4400 = (1.0 - _4320) / _4334;\n    }\n    else\n    {\n        float _4413;\n        if (_4334 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4413 = ((-1.0) - _4320) / _4334;\n        }\n        else\n        {\n            _4413 = 1000000015047466219876688855040.0;\n        }\n        _4400 = _4413;\n    }\n    float _4425 = tx;\n    float _4428 = (_4425 > 0.0) ? _4425 : 1000000015047466219876688855040.0;\n    tx = _4428;\n    float _4429 = ty;\n    float _4432 = (_4429 > 0.0) ? _4429 : 1000000015047466219876688855040.0;\n    ty = _4432;\n    float _4442 = min(_4428, min(_4432, (_4400 > 0.0) ? _4400 : 1000000015047466219876688855040.0));\n    if (_4442 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4458 = (fa_world_pos + (d * _4442)) - posw.xyz;\n    vec3 _4463;\n    if (dot(_4458, _4458) > 1.0000000133514319600180897396058e-10)\n    {\n        _4463 = normalize(_4458);\n    }\n    else\n    {\n        _4463 = d;\n    }\n    return _4463;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4138;\n    if (lv == 0)\n    {\n        _4138 = 0.0;\n    }\n    else\n    {\n        _4138 = res + 2.0;\n    }\n    float _4148;\n    if (lv == 0)\n    {\n        _4148 = 0.0;\n    }\n    else\n    {\n        _4148 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4138, _4148)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4194;\n    if (res > 64.5)\n    {\n        _4194 = 5.0;\n    }\n    else\n    {\n        _4194 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4209 = clamp(rough, 0.0, 1.0) * (_4194 - 1.0);\n    int _4216 = int(min(floor(_4209), _4194 - 2.0));\n    float _4221 = _4209 - float(_4216);\n    vec3 param = d;\n    vec2 _4225 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4216;\n    vec2 param_4 = _4225;\n    vec3 _4235 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4221 < 0.00200000009499490261077880859375)\n    {\n        return _4235;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4216 + 1;\n    vec2 param_8 = _4225;\n    return mix(_4235, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4221));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4489 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4493 = _4489 > 0.0005000000237487256526947021484375;\n    bool _4500;\n    if (_4493)\n    {\n        _4500 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4500 = _4493;\n    }\n    if (_4500)\n    {\n        float _4506 = rough * rough;\n        float _4537 = 0.60000002384185791015625 * _4506;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4506)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4537, 0.0500000007450580596923828125 + _4537, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4506 * 0.60000002384185791015625)) * _4489;\n    }\n    vec4 _4601;\n    vec4 _4622;\n    vec4 _4636;\n    vec4 _4650;\n    vec4 _4664;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4489;\n        bool _4591;\n        if (_4493)\n        {\n            _4591 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4591 = _4493;\n        }\n        bool run = _4591;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4601 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4601 = fa_mesh_fs_params[47];\n            }\n            origin = _4601.xy;\n            res = _4601.z;\n            wgt = _4601.w;\n            run = _4601.w > 0.0;\n            if (t == 1)\n            {\n                _4622 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4622 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4636 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4636 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4650 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4650 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4664 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4664 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4622;\n                vec4 param_2 = _4636;\n                vec4 param_3 = _4650;\n                vec4 param_4 = _4664;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5433 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5433, _5433) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5433), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5461;\n            if (L.aniso >= 0.0)\n            {\n                _5461 = L.b;\n            }\n            else\n            {\n                _5461 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5461, v), _5461), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5492 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5492.x) + (vec3(L.f90) * _5492.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5562 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5562.x) + _5562.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6412 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6416 = fa_xm_origin(param_1);\n    vec2 _6422 = (uv * _6412) - vec2(0.5);\n    vec2 _6425 = fract(_6422);\n    vec2 _6428 = floor(_6422);\n    vec2 param_2 = _6412;\n    vec2 param_3 = _6416;\n    vec2 param_4 = _6428;\n    vec2 param_5 = _6412;\n    vec2 param_6 = _6416;\n    vec2 param_7 = _6428 + vec2(1.0, 0.0);\n    vec2 param_8 = _6412;\n    vec2 param_9 = _6416;\n    vec2 param_10 = _6428 + vec2(0.0, 1.0);\n    vec2 param_11 = _6412;\n    vec2 param_12 = _6416;\n    vec2 param_13 = _6428 + vec2(1.0);\n    vec3 _6470 = vec3(_6425.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6470), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6470), vec3(_6425.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6489 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6493 = clamp(lod, 0.0, _6489);\n    int _6497 = int(floor(_6493));\n    int param = _6497;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6507 = float(_6497);\n    float _6508 = _6493 - _6507;\n    bool _6510 = _6508 > 0.001000000047497451305389404296875;\n    bool _6517;\n    if (_6510)\n    {\n        _6517 = _6507 < _6489;\n    }\n    else\n    {\n        _6517 = _6510;\n    }\n    if (_6517)\n    {\n        int param_2 = _6497 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6508));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6543 = fa_env_brdf(param, param_1);\n    vec3 _6567 = ((vec3(1.0) - clamp((f0 * _6543.x) + (vec3(f90) * _6543.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6567;\n    float _6573 = max(s.thickness, 0.0);\n    bool _6578 = _6573 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6578)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6573);\n    }\n    bool _6603 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6609;\n    if (_6603)\n    {\n        _6609 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6609 = _6603;\n    }\n    bool _6616;\n    if (!_6609)\n    {\n        _6616 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6616 = _6609;\n    }\n    if (_6616)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6631 = vec4(fa_world_pos, 1.0);\n    float _6636 = dot(fa_mesh_fs_params[28], _6631);\n    vec2 uv0 = vec2(0.5);\n    if (_6636 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6654 = vec2(dot(fa_mesh_fs_params[26], _6631), dot(fa_mesh_fs_params[27], _6631)) / vec2(_6636);\n        float _6662;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6662 = (_6654.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6662 = 0.5 - (_6654.y * 0.5);\n        }\n        uv0 = vec2((_6654.x * 0.5) + 0.5, _6662);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6683 = fa_xm_size(param_2);\n        vec2 _6691 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6683);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6691), 0).w > 0.5)\n        {\n            int _6711 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6734 = abs(dx) > _6711;\n                    bool _6742;\n                    if (!_6734)\n                    {\n                        _6742 = abs(dy) > _6711;\n                    }\n                    else\n                    {\n                        _6742 = _6734;\n                    }\n                    if (_6742)\n                    {\n                        continue;\n                    }\n                    vec4 _6763 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6691 + vec2(float(dx), float(dy)), vec2(0.0), _6683 - vec2(1.0))), 0);\n                    if (_6763.w > 0.5)\n                    {\n                        acc += _6763.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6567 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6578)\n    {\n        vec4 _6811 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6573), 1.0);\n        float _6816 = dot(fa_mesh_fs_params[28], _6811);\n        uv = vec2(0.5);\n        if (_6816 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6833 = vec2(dot(fa_mesh_fs_params[26], _6811), dot(fa_mesh_fs_params[27], _6811)) / vec2(_6816);\n            float _6841;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6841 = (_6833.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6841 = 0.5 - (_6833.y * 0.5);\n            }\n            uv = vec2((_6833.x * 0.5) + 0.5, _6841);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3335 = int(fa_shadows[25].x + 0.5);\n    float _3345 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3350 = _3335 > 0;\n    bool _3359;\n    if (_3350)\n    {\n        int param = _3335 - 1;\n        _3359 = _3345 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3359 = _3350;\n    }\n    if (_3359)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3365 = _3335 > 1;\n        bool _3372;\n        if (_3365)\n        {\n            _3372 = _3345 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3372 = _3365;\n        }\n        if (_3372)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3378 = _3335 > 2;\n        bool _3385;\n        if (_3378)\n        {\n            _3385 = _3345 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3385 = _3378;\n        }\n        if (_3385)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3391 = _3335 > 3;\n        bool _3398;\n        if (_3391)\n        {\n            _3398 = _3345 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3398 = _3391;\n        }\n        if (_3398)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8185 = ivec2(frag) & ivec2(3);\n    int _8188 = _8185.x;\n    int _8191 = _8185.y;\n    int _8192 = _8191 & 1;\n    int _8205 = _8191 >> 1;\n    return (float((4 * ((2 * ((_8188 & 1) ^ _8192)) + _8192)) + ((2 * ((_8188 >> 1) ^ _8205)) + _8205)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8228 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8228)\n    {\n        vec3 param = c;\n        vec3 _8233 = fa_linear_to_srgb(param);\n        c = _8233;\n    }\n    float _8238 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8243;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8243 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8243 = 0.5;\n    }\n    c = floor((c * _8238) + vec3(_8243)) / vec3(_8238);\n    if (_8228)\n    {\n        vec3 param_2 = c;\n        vec3 _8269 = fa_srgb_to_linear(param_2);\n        c = _8269;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10871 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10871 = -_10871;\n    }\n    vec2 param = fa_uv;\n    vec2 _10068 = fa_retro_uv(param);\n    vec3 _10078 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10871, fa_world_tangent, _10068, fa_vertex_color, _10078, gl_FrontFacing);\n    Surface _10086 = fa_standard_surface(param_2);\n    vec3 _10902 = _10086.albedo;\n    float _10903 = _10086.alpha;\n    vec3 _10904 = _10086.normal;\n    float _10905 = _10086.metallic;\n    float _10906 = _10086.roughness;\n    float _10907 = _10086.occlusion;\n    vec3 _10908 = _10086.emission;\n    float _10909 = _10086.clearcoat;\n    float _10910 = _10086.clearcoat_roughness;\n    vec3 _10911 = _10086.sheen_color;\n    float _10912 = _10086.sheen_roughness;\n    float _10913 = _10086.anisotropy;\n    float _10914 = _10086.anisotropy_rotation;\n    float _10915 = _10086.specular;\n    float _10916 = _10086.ior;\n    vec3 _10917 = _10086.specular_color;\n    float _10918 = _10086.transmission;\n    float _10919 = _10086.thickness;\n    vec3 _10920 = _10086.attenuation_color;\n    float _10921 = _10086.attenuation_distance;\n    float _10922 = _10086.hair;\n    float _10923 = _10086.hair_shift;\n    float _10924 = _10086.hair_secondary_shift;\n    vec3 _10925 = _10086.hair_secondary_color;\n    float _10926 = _10086.hair_wrap;\n    vec2 _10927 = _10086.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10871, fa_world_tangent, _10068, fa_vertex_color, _10078, gl_FrontFacing);\n    Surface param_4 = _10086;\n    surface(param_3, param_4);\n    _10902 = param_4.albedo;\n    _10903 = param_4.alpha;\n    _10904 = param_4.normal;\n    _10905 = param_4.metallic;\n    _10906 = param_4.roughness;\n    _10907 = param_4.occlusion;\n    _10908 = param_4.emission;\n    _10909 = param_4.clearcoat;\n    _10910 = param_4.clearcoat_roughness;\n    _10911 = param_4.sheen_color;\n    _10912 = param_4.sheen_roughness;\n    _10913 = param_4.anisotropy;\n    _10914 = param_4.anisotropy_rotation;\n    _10915 = param_4.specular;\n    _10916 = param_4.ior;\n    _10917 = param_4.specular_color;\n    _10918 = param_4.transmission;\n    _10919 = param_4.thickness;\n    _10920 = param_4.attenuation_color;\n    _10921 = param_4.attenuation_distance;\n    _10922 = param_4.hair;\n    _10923 = param_4.hair_shift;\n    _10924 = param_4.hair_secondary_shift;\n    _10925 = param_4.hair_secondary_color;\n    _10926 = param_4.hair_wrap;\n    _10927 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10871;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10902 = param_7;\n    _10904 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10902, _10903, _10904, _10905, _10906, _10907, _10908, _10909, _10910, _10911, _10912, _10913, _10914, _10915, _10916, _10917, _10918, _10919, _10920, _10921, _10922, _10923, _10924, _10925, _10926, _10927);\n        vec3 param_10 = _10871;\n        fa_apply_weather(param_9, param_10);\n        _10902 = param_9.albedo;\n        _10903 = param_9.alpha;\n        _10904 = param_9.normal;\n        _10905 = param_9.metallic;\n        _10906 = param_9.roughness;\n        _10907 = param_9.occlusion;\n        _10908 = param_9.emission;\n        _10909 = param_9.clearcoat;\n        _10910 = param_9.clearcoat_roughness;\n        _10911 = param_9.sheen_color;\n        _10912 = param_9.sheen_roughness;\n        _10913 = param_9.anisotropy;\n        _10914 = param_9.anisotropy_rotation;\n        _10915 = param_9.specular;\n        _10916 = param_9.ior;\n        _10917 = param_9.specular_color;\n        _10918 = param_9.transmission;\n        _10919 = param_9.thickness;\n        _10920 = param_9.attenuation_color;\n        _10921 = param_9.attenuation_distance;\n        _10922 = param_9.hair;\n        _10923 = param_9.hair_shift;\n        _10924 = param_9.hair_secondary_shift;\n        _10925 = param_9.hair_secondary_color;\n        _10926 = param_9.hair_wrap;\n        _10927 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10902;\n    }\n    else\n    {\n        vec3 _10138 = normalize(_10904);\n        float _10145 = clamp(_10905, 0.0, 1.0);\n        float _10149 = clamp(_10906, 0.0500000007450580596923828125, 1.0);\n        float _10153 = _10149 * _10149;\n        float _10157 = _10153 * _10153;\n        float _10162 = max(dot(_10138, _10078), 9.9999997473787516355514526367188e-05);\n        float _10168 = 1.0 - _10145;\n        float _10169 = clamp(_10918, 0.0, 1.0) * _10168;\n        vec3 _10178 = (_10902 * _10168) * (1.0 - _10169);\n        vec3 _10185 = mix(vec3(0.039999999105930328369140625), _10902, vec3(_10145));\n        vec3 f0 = _10185;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10871, fa_world_tangent, _10068, fa_vertex_color, _10078, gl_FrontFacing);\n        Surface param_12 = Surface(_10902, _10903, _10904, _10905, _10906, _10907, _10908, _10909, _10910, _10911, _10912, _10913, _10914, _10915, _10916, _10917, _10918, _10919, _10920, _10921, _10922, _10923, _10924, _10925, _10926, _10927);\n        vec3 param_13 = _10138;\n        vec3 param_14 = _10078;\n        float param_15 = _10145;\n        float param_16 = _10149;\n        vec3 param_17 = _10185;\n        FaLayers _10201 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10138;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10178) * _10907;\n        if (_10201.on)\n        {\n            lit *= _10201.base_scale;\n        }\n        int _10223 = fa_cl_ndir + fa_cl_local;\n        float _10311;\n        for (int ln = 0; ln < _10223; ln++)\n        {\n            int param_19 = ln;\n            int _10236 = fa_cl_light(param_19);\n            int param_20 = _10236;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _10871;\n            bool _10249 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10256;\n            if (_10249)\n            {\n                int param_21 = _10236;\n                _10256 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _10256 = _10249;\n            }\n            if (_10256)\n            {\n                int param_22 = _10236;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _10871;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10236;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _10275 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10282 = dot(_10138, _10275.direction);\n            float _10283 = max(_10282, 0.0);\n            float _10289 = _10275.attenuation * _10275.shadow;\n            vec3 _10294 = normalize(_10275.direction + _10078);\n            float _10299 = max(dot(_10138, _10294), 0.0);\n            float _10304 = max(dot(_10078, _10294), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10201.on)\n                {\n                    _10311 = _10201.f90;\n                }\n                else\n                {\n                    _10311 = 1.0;\n                }\n                int param_28 = _10236;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10138;\n                vec3 param_31 = _10078;\n                vec3 param_32 = _10178;\n                vec3 param_33 = f0;\n                float param_34 = _10311;\n                float param_35 = _10149;\n                float param_36 = _10162;\n                float param_37 = _10289;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10201.on)\n                {\n                    FaLayers param_38 = _10201;\n                    vec3 param_39 = area;\n                    int param_40 = _10236;\n                    vec3 param_41 = _10138;\n                    vec3 param_42 = _10078;\n                    vec3 param_43 = _10275.direction;\n                    float param_44 = _10162;\n                    float param_45 = _10289;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10201.on)\n                {\n                    FaLayers param_46 = _10201;\n                    vec3 param_47 = _10178;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10138;\n                    vec3 param_50 = _10078;\n                    vec3 param_51 = _10275.direction;\n                    vec3 param_52 = _10294;\n                    float param_53 = _10283;\n                    float param_54 = _10162;\n                    float param_55 = _10299;\n                    float param_56 = _10304;\n                    float param_57 = _10153;\n                    float param_58 = _10157;\n                    int param_59 = _10236;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10289));\n                }\n                else\n                {\n                    float _10413 = ((_10299 * _10299) * (_10157 - 1.0)) + 1.0;\n                    int param_60 = _10236;\n                    lit += (((_10178 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10304, 5.0))) * (((_10157 / ((3.1415927410125732421875 * _10413) * _10413)) * (0.5 / max(mix((2.0 * _10283) * _10162, _10283 + _10162, _10153), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10283))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10283 * _10289));\n                }\n            }\n            if (_10249 && (!fa_light_is_area))\n            {\n                float _10481 = clamp(-_10282, 0.0, 1.0);\n                if (_10481 > 0.0)\n                {\n                    int param_61 = _10236;\n                    lit += (((_10178 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10289 * _10481) * pow(clamp(dot(_10078, -_10275.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10201;\n        vec3 param_63 = _10138;\n        vec3 param_64 = _10078;\n        vec3 param_65 = f0;\n        float param_66 = _10149;\n        float param_67 = _10907;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10169 > 0.0)\n        {\n            float _10542;\n            if (_10201.on)\n            {\n                _10542 = _10201.f90;\n            }\n            else\n            {\n                _10542 = 1.0;\n            }\n            float _10550;\n            if (_10201.on)\n            {\n                _10550 = _10201.base_scale;\n            }\n            else\n            {\n                _10550 = 1.0;\n            }\n            Surface param_68 = Surface(_10902, _10903, _10904, _10905, _10906, _10907, _10908, _10909, _10910, _10911, _10912, _10913, _10914, _10915, _10916, _10917, _10918, _10919, _10920, _10921, _10922, _10923, _10924, _10925, _10926, _10927);\n            vec3 param_69 = _10138;\n            vec3 param_70 = _10078;\n            float param_71 = _10149;\n            vec3 param_72 = f0;\n            float param_73 = _10542;\n            float param_74 = _10550;\n            float param_75 = _10169;\n            float param_76 = fa_tr_blend;\n            vec3 _10574 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10574;\n        }\n        result = lit;\n    }\n    vec3 _10581 = result;\n    vec3 _10582 = _10581 + _10908;\n    result = _10582;\n    vec3 param_77 = _10582;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10591 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10598;\n    if (!_10591)\n    {\n        _10598 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10598 = _10591;\n    }\n    if (_10598)\n    {\n        vec3 _10607 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10613 = dot(_10607, fa_mesh_fs_params[9].xyz);\n        bool _10617 = fa_mesh_fs_params[9].w > 0.5;\n        float _10618;\n        if (_10617)\n        {\n            _10618 = _10613;\n        }\n        else\n        {\n            _10618 = length(_10607);\n        }\n        float _10630 = _10618 - fa_mesh_fs_params[8].x;\n        if (_10630 > 0.0)\n        {\n            float _10639 = fa_mesh_fs_params[7].w * _10630;\n            float tau = _10639 * _10639;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10655;\n                if (_10617)\n                {\n                    _10655 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10613);\n                }\n                else\n                {\n                    _10655 = fa_mesh_fs_params[0].y;\n                }\n                float _10676 = mix(_10655, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10618, 0.0, 1.0));\n                float _10680 = fa_world_pos.y - _10676;\n                float _10685 = _10676 - fa_mesh_fs_params[8].z;\n                float _10690 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10693 = _10685 <= 0.0;\n                bool _10694 = !_10693;\n                bool _10700;\n                if (_10694)\n                {\n                    _10700 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10700 = _10693;\n                }\n                float _10701;\n                if (_10700)\n                {\n                    _10701 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10701 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10685, 80.0));\n                }\n                bool _10728;\n                if (_10694)\n                {\n                    _10728 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10728 = _10693;\n                }\n                float _10729;\n                if (_10728)\n                {\n                    _10729 = fa_mesh_fs_params[8].y * _10685;\n                }\n                else\n                {\n                    _10729 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10685, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10754 = _10690 <= 0.0;\n                bool _10761;\n                if (!_10754)\n                {\n                    _10761 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10761 = _10754;\n                }\n                float _10762;\n                if (_10761)\n                {\n                    _10762 = fa_mesh_fs_params[8].y * _10690;\n                }\n                else\n                {\n                    _10762 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10690, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10789;\n                if (abs(_10680) < 0.001000000047497451305389404296875)\n                {\n                    _10789 = _10701;\n                }\n                else\n                {\n                    _10789 = (_10762 - _10729) / _10680;\n                }\n                tau += (_10630 * max(_10789, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10618 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10842 = 1.0 - fa_tr_blend;\n        result /= vec3(_10842);\n        _10903 *= _10842;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _10859 = fa_retro_depth(param_79);\n        result = _10859;\n    }\n    fa_frag_color = vec4(result, _10903);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
            "inst_name": "_2376",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8106",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
            "inst_name": "_2376",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8106",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
            "inst_name": "_2376",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8106",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1005, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
            "inst_name": "_2376",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8106",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[64];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _220;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _273 = fa_tex_fix(param_2, param_3);\n    vec4 _963 = base_t;\n    _963.x = _273.x;\n    _963.y = _273.y;\n    _963.z = _273.z;\n    base_t = _963;\n    vec4 _288 = (_963 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _906 = i.world_normal;\n    vec2 _929 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _326 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_326 * 2.0) - vec3(1.0);\n        bool _334 = fa_mesh_fs_params[57].w > 0.5;\n        bool _341;\n        if (_334)\n        {\n            _341 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _929 = m.xy;\n        }\n        else\n        {\n            vec3 _350 = m;\n            vec2 _352 = _350.xy * fa_mesh_fs_params[6].x;\n            vec3 _971 = _350;\n            _971.x = _352.x;\n            _971.y = _352.y;\n            m = _971;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _971;\n            _906 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _383 = fa_tex_fix(param_12, param_13);\n    vec4 _974 = mrt;\n    _974.x = _383.x;\n    _974.y = _383.y;\n    _974.z = _383.z;\n    mrt = _974;\n    vec4 _415 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _459 = fa_tex_fix(param_20, param_21);\n    float _911 = fa_mesh_fs_params[20].x;\n    float _912 = fa_mesh_fs_params[20].y;\n    float _915 = fa_mesh_fs_params[20].z;\n    float _914 = fa_mesh_fs_params[21].w;\n    float _917 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _911 *= _427.y;\n            _912 *= _427.z;\n            _914 *= _415.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _915 *= mrt.x;\n            _917 *= mrt.w;\n        }\n    }\n    return Surface(_288.xyz, _288.w, _906, clamp(fa_mesh_fs_params[5].x * _383.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _383.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_427.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _459), _911, _912, fa_mesh_fs_params[21].xyz, _914, _915, fa_mesh_fs_params[20].w, _917, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _929);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _777 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _777 = -_777;\n    }\n    vec2 param = fa_uv;\n    vec2 _629 = fa_retro_uv(param);\n    vec3 _639 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _777, fa_world_tangent, _629, fa_vertex_color, _639, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _777, fa_world_tangent, _629, fa_vertex_color, _639, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _654 = normalize(param_3.normal);\n    vec3 _669 = normalize(vec3(dot(fa_pre_r0, _654), dot(fa_pre_r1, _654), dot(fa_pre_r2, _654)));\n    float _681 = _669.z;\n    vec2 e = _669.xy / vec2((abs(_669.x) + abs(_669.y)) + abs(_681));\n    if (_681 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _724 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _731;\n    if (_724)\n    {\n        _731 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _731 = _724;\n    }\n    if (_731)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_75",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1091 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1091 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_112",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[16];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1590 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1590 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_136",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 16,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 64,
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
