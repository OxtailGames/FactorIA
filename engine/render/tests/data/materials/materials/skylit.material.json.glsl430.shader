{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5515[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6752;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _6752 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6752 = uv;\n    }\n    return _6752;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1520 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1527;\n    if (!_1520)\n    {\n        _1527 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1527 = _1520;\n    }\n    bool _1535;\n    if (!_1527)\n    {\n        _1535 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1535 = _1527;\n    }\n    bool _1542;\n    if (!_1535)\n    {\n        _1542 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1542 = _1535;\n    }\n    bool _1549;\n    if (!_1542)\n    {\n        _1549 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1549 = _1542;\n    }\n    if (_1549)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1559 = vec4(world_pos, 1.0);\n    float _1565 = dot(fa_mesh_fs_params[16], _1559);\n    if (!(_1565 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1587 = vec2(dot(fa_mesh_fs_params[14], _1559), dot(fa_mesh_fs_params[15], _1559)) / vec2(_1565);\n    int _1591 = int(fa_mesh_fs_params[18].x);\n    int _1595 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1595) + clamp(int(floor(((_1587.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1595 - 1)) * _1591)) + clamp(int(floor(((_1587.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1591 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1671 = fa_cluster_texel(param);\n    return ivec2(int(_1671.x), int(_1671.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6496 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6499 = fwidth(_6496);\n    bool _6502 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6509;\n    if (!_6502)\n    {\n        _6509 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6509 = _6502;\n    }\n    if (_6509)\n    {\n        fa_rt_slope = min(1.5 * _6499, 0.100000001490116119384765625 * _6496);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6524 = fa_cluster_lookup(param);\n    fa_cl_slot = _6524.x;\n    fa_cl_local = _6524.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6736 = fa_linear_to_srgb(param);\n        c = _6736;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6744 = fa_srgb_to_linear(param_1);\n            c = _6744;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _452;\n    if (i.front_facing)\n    {\n        _452 = i.world_normal;\n    }\n    else\n    {\n        _452 = -i.world_normal;\n    }\n    vec3 _476 = normalize(i.world_tangent.xyz - (_452 * dot(_452, i.world_tangent.xyz)));\n    vec3 _503 = normalize(((_476 * m.x) + ((cross(_452, _476) * i.world_tangent.w) * m.y)) + (_452 * m.z));\n    vec3 _506;\n    if (i.front_facing)\n    {\n        _506 = _503;\n    }\n    else\n    {\n        _506 = -_503;\n    }\n    return _506;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _6898 = fa_tex_fix(param_2, param_3);\n    vec4 _9883 = base_t;\n    _9883.x = _6898.x;\n    _9883.y = _6898.y;\n    _9883.z = _6898.z;\n    base_t = _9883;\n    vec4 _6912 = (_9883 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9625 = i.world_normal;\n    vec2 _9648 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _6948 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_6948 * 2.0) - vec3(1.0);\n        bool _6955 = fa_mesh_fs_params[57].w > 0.5;\n        bool _6962;\n        if (_6955)\n        {\n            _6962 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _6962 = _6955;\n        }\n        if (_6962)\n        {\n            _9648 = m.xy;\n        }\n        else\n        {\n            vec3 _6971 = m;\n            vec2 _6973 = _6971.xy * fa_mesh_fs_params[6].x;\n            vec3 _9891 = _6971;\n            _9891.x = _6973.x;\n            _9891.y = _6973.y;\n            m = _9891;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _9891;\n            _9625 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7003 = fa_tex_fix(param_12, param_13);\n    vec4 _9894 = mrt;\n    _9894.x = _7003.x;\n    _9894.y = _7003.y;\n    _9894.z = _7003.z;\n    mrt = _9894;\n    vec4 _7033 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7033.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7044 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7076 = fa_tex_fix(param_20, param_21);\n    float _9630 = fa_mesh_fs_params[20].x;\n    float _9631 = fa_mesh_fs_params[20].y;\n    float _9634 = fa_mesh_fs_params[20].z;\n    float _9633 = fa_mesh_fs_params[21].w;\n    float _9636 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9630 *= _7044.y;\n            _9631 *= _7044.z;\n            _9633 *= _7033.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9634 *= mrt.x;\n            _9636 *= mrt.w;\n        }\n    }\n    return Surface(_6912.xyz, _6912.w, _9625, clamp(fa_mesh_fs_params[5].x * _7003.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7003.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7044.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7076), _9630, _9631, fa_mesh_fs_params[21].xyz, _9633, _9634, fa_mesh_fs_params[20].w, _9636, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _9648);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1751 = rect.zw - rect.xy;\n    vec2 _1755 = _1751 * atlas;\n    vec2 _1759 = ddx * _1755;\n    vec2 _1763 = ddy * _1755;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1751), clamp(0.5 * log2(max(max(dot(_1759, _1759), dot(_1763, _1763)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1796 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1803;\n    if (!_1796)\n    {\n        _1803 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1803 = _1796;\n    }\n    if (_1803)\n    {\n        return;\n    }\n    vec3 _1809 = dFdx(world_pos);\n    vec3 _1812 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1816 = fa_cluster_texel(param);\n    int _1820 = int(_1816.w);\n    if (_1820 < 1)\n    {\n        return;\n    }\n    int _1830 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1830;\n    vec4 _1834 = fa_light_texel(param_1);\n    vec2 _1837 = _1834.yz;\n    int _1841 = int(_1834.w);\n    int param_2 = _1830 + 1;\n    vec4 _1846 = fa_light_texel(param_2);\n    float _1847 = _1846.x;\n    int _1853 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1857 = int(_1816.z);\n    vec3 _2122;\n    for (int k = 0; k < _1820; k++)\n    {\n        int _1870 = _1857 + k;\n        int param_3 = _1841 + (_1870 >> 2);\n        int _1887 = (_1830 + 2) + (int(fa_light_texel(param_3)[_1870 & 3]) * 7);\n        int param_4 = _1887 + 6;\n        vec4 _1892 = fa_light_texel(param_4);\n        if (((int(_1892.w + 0.5) >> _1853) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1887;\n        vec4 _1907 = fa_light_texel(param_5);\n        int param_6 = _1887 + 1;\n        vec4 _1912 = fa_light_texel(param_6);\n        int param_7 = _1887 + 2;\n        vec4 _1917 = fa_light_texel(param_7);\n        vec3 _1920 = _1907.xyz;\n        float _1925 = dot(_1920, world_pos) + _1907.w;\n        vec3 _1927 = _1912.xyz;\n        float _1932 = dot(_1927, world_pos) + _1912.w;\n        vec3 _1934 = _1917.xyz;\n        float _1939 = dot(_1934, world_pos) + _1917.w;\n        bool _1944 = abs(_1925) > 0.5;\n        bool _1952;\n        if (!_1944)\n        {\n            _1952 = abs(_1932) > 0.5;\n        }\n        else\n        {\n            _1952 = _1944;\n        }\n        bool _1960;\n        if (!_1952)\n        {\n            _1960 = abs(_1939) > 0.5;\n        }\n        else\n        {\n            _1960 = _1952;\n        }\n        if (_1960)\n        {\n            continue;\n        }\n        float _1975 = clamp(dot(geo_normal, normalize(_1934)) * _1892.z, 0.0, 1.0);\n        if (_1975 <= 0.0)\n        {\n            continue;\n        }\n        float _1995 = (clamp((0.5 - abs(_1939)) * 10.0, 0.0, 1.0) * _1975) * _1892.x;\n        vec2 _2003 = vec2(_1925 + 0.5, 0.5 - _1932);\n        vec2 _2013 = vec2(dot(_1920, _1809), dot(_1927, _1809));\n        vec2 _2023 = vec2(dot(_1920, _1812), dot(_1927, _1812));\n        int param_8 = _1887 + 5;\n        vec4 _2028 = fa_light_texel(param_8);\n        int param_9 = _1887 + 3;\n        vec4 _2033 = fa_light_texel(param_9);\n        int param_10 = _1887 + 4;\n        vec4 _2038 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2028.xyz;\n        bool _2048 = _2033.z > _2033.x;\n        if (_2048)\n        {\n            vec4 param_11 = _2033;\n            vec2 param_12 = _2003;\n            vec2 param_13 = _1837;\n            vec2 param_14 = _2013;\n            vec2 param_15 = _2023;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1847 > 0.5) && (_1847 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2074 = fa_dc_to_linear(param_16);\n                vec4 _9726 = tx;\n                _9726.x = _2074.x;\n                _9726.y = _2074.y;\n                _9726.z = _2074.z;\n                tx = _9726;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1995 * tex_a) * _2028.w, 0.0, 1.0)));\n        if (_2038.z > _2038.x)\n        {\n            vec4 param_17 = _2038;\n            vec2 param_18 = _2003;\n            vec2 param_19 = _1837;\n            vec2 param_20 = _2013;\n            vec2 param_21 = _2023;\n            vec4 _2118 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1847 > 1.5)\n            {\n                vec3 param_22 = _2118.xyz;\n                vec3 _2128 = fa_dc_to_srgb(param_22);\n                _2122 = _2128;\n            }\n            else\n            {\n                _2122 = _2118.xyz;\n            }\n            vec3 _2137 = (_2122 * 2.0) - vec3(1.0);\n            vec2 _2142 = _2137.xy * _1892.y;\n            vec3 _2164 = (normalize(_1920) * _2142.x) + (normalize(_1927) * _2142.y);\n            vec3 _2167 = normalize(normal);\n            normal = normalize(mix(_2167, normalize((_2167 * max(_2137.z, 0.0500000007450580596923828125)) + (_2164 - (_2167 * dot(_2167, _2164)))), vec3(clamp(_1995 * (_2048 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7407 = ix < org.x;\n    bool _7416;\n    if (!_7407)\n    {\n        _7416 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7416 = _7407;\n    }\n    bool _7424;\n    if (!_7416)\n    {\n        _7424 = iz < org.y;\n    }\n    else\n    {\n        _7424 = _7416;\n    }\n    bool _7433;\n    if (!_7424)\n    {\n        _7433 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7433 = _7424;\n    }\n    if (_7433)\n    {\n        return 0.0;\n    }\n    int _7443 = ((ix & 31) * 32) + (iz & 31);\n    int _7448 = base + (_7443 >> 2);\n    vec4 _7459 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_7448 & 1023, _7448 >> 10), 0);\n    int _7462 = _7443 & 3;\n    float _7466;\n    if (_7462 == 0)\n    {\n        _7466 = _7459.x;\n    }\n    else\n    {\n        float _7474;\n        if (_7462 == 1)\n        {\n            _7474 = _7459.y;\n        }\n        else\n        {\n            float _7482;\n            if (_7462 == 2)\n            {\n                _7482 = _7459.z;\n            }\n            else\n            {\n                _7482 = _7459.w;\n            }\n            _7474 = _7482;\n        }\n        _7466 = _7474;\n    }\n    return float(y < (_7466 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _7512 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _7517 = _7512.xz - vec2(0.5);\n    vec2 _7520 = floor(_7517);\n    vec2 _7524 = _7517 - _7520;\n    int _7528 = int(_7520.x);\n    int _7532 = int(_7520.y);\n    int _7536 = int(fa_mesh_fs_params[62].x);\n    ivec2 _7544 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _7528;\n    int param_1 = _7532;\n    float _7552 = _7512.y;\n    float param_2 = _7552;\n    int param_3 = _7536;\n    ivec2 param_4 = _7544;\n    int _7560 = _7528 + 1;\n    int param_5 = _7560;\n    int param_6 = _7532;\n    float param_7 = _7552;\n    int param_8 = _7536;\n    ivec2 param_9 = _7544;\n    int _7574 = _7532 + 1;\n    int param_10 = _7528;\n    int param_11 = _7574;\n    float param_12 = _7552;\n    int param_13 = _7536;\n    ivec2 param_14 = _7544;\n    int param_15 = _7560;\n    int param_16 = _7574;\n    float param_17 = _7552;\n    int param_18 = _7536;\n    ivec2 param_19 = _7544;\n    float _7604 = _7524.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7604), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7604), _7524.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7194 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7204 = _7194 + vec3(dot(_7194, _7194.yzx + vec3(33.3300018310546875)));\n    return fract((_7204.x + _7204.y) * _7204.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7218 = floor(p);\n    vec2 _7221 = fract(p);\n    vec2 _7229 = (_7221 * _7221) * (vec2(3.0) - (_7221 * 2.0));\n    vec2 _7234 = mod(_7218, vec2(period));\n    vec2 _7241 = mod(_7218 + vec2(1.0), vec2(period));\n    vec2 param = _7234;\n    vec2 param_1 = vec2(_7241.x, _7234.y);\n    float _7253 = _7229.x;\n    vec2 param_2 = vec2(_7234.x, _7241.y);\n    vec2 param_3 = _7241;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7253), mix(fa_hash21(param_2), fa_hash21(param_3), _7253), _7229.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7296 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7296 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7304 = xz * 3.0;\n    vec2 _7310 = mod(floor(_7304), vec2(3840.0));\n    vec2 param = _7310 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7328 = fract(_7304) - vec2(0.5);\n    vec2 param_1 = _7310 + vec2(3.0);\n    vec2 param_2 = _7310 + vec2(29.0);\n    vec2 _7346 = _7328 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7310 + vec2(17.0);\n    float _7358 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7361 = length(_7346);\n    float _7366 = _7361 - (_7358 * 0.3499999940395355224609375);\n    return (_7346 / vec2(max(_7361, 9.9999997473787516355514526367188e-05))) * ((sin(_7366 * 70.0) * (((1.0 - _7358) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7366)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7328.x), abs(_7328.y))))) * _7296);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _7620 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _7620;\n    float _7624 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _7624;\n    float _7628 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _7628;\n    if (((_7620 <= 0.0) && (_7624 <= 0.0)) && (_7628 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _7646 = 1.0 - fa_shelter(param);\n    float _7648 = wet;\n    float _7649 = _7648 * _7646;\n    wet = _7649;\n    float _7651 = snow;\n    float _7652 = _7651 * _7646;\n    snow = _7652;\n    float _7654 = pud;\n    float _7655 = _7654 * _7646;\n    pud = _7655;\n    if (((_7649 <= 0.0) && (_7652 <= 0.0)) && (_7655 <= 0.0))\n    {\n        return;\n    }\n    vec3 _7670 = s.normal;\n    float _7674 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_7670).y);\n    float _7677 = s.metallic;\n    float _7679 = 1.0 - clamp(_7677, 0.0, 1.0);\n    float _7683 = 1.0 - _7674;\n    float _7684 = wet * _7683;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7684) * _7679));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _7684);\n    float _7707 = (0.300000011920928955078125 * _7684) * _7679;\n    if (_7707 > s.clearcoat)\n    {\n        s.clearcoat = _7707;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7720;\n    if (pud > 0.0)\n    {\n        _7720 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7720 = 0.0;\n    }\n    if (_7720 > 0.0)\n    {\n        vec2 _7738 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _7738 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_7738 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7772 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7720) * _7683;\n        if (_7772 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_7772));\n            float _7787 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_7787 > 0.0)\n            {\n                vec2 param_5 = _7738;\n                float param_6 = _7787;\n                float param_7 = fa_footprint;\n                vec2 _7799 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_7799.x, 0.0, _7799.y) * _7772);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7772));\n            s.metallic *= (1.0 - _7772);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7772);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7772);\n            s.clearcoat = max(s.clearcoat, _7772);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_7674 * 0.949999988079071044921875));\n    s.metallic *= _7683;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7674);\n    s.clearcoat *= _7683;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4598 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4598;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5251 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5256 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5251 > 0.0005000000237487256526947021484375)\n    {\n        if (_5256)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5251;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5251;\n        }\n    }\n    bool _5307 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5307)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5338 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5338)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5256 || _5307) || _5338)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4618 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4621 = _4618.x;\n    float _4623 = _4618.z;\n    vec2 e = vec2(_4621, _4623);\n    if (_4618.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4623)) * ((_4621 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4621)) * ((_4623 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _7888 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _7893 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _7898 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _7903 = fa_light_texel(param_3);\n    bool _7906 = _7903.z < 0.5;\n    bool _7914;\n    if (!_7906)\n    {\n        _7914 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _7914 = _7906;\n    }\n    if (_7914)\n    {\n        return vec3(0.0);\n    }\n    float _7921 = max(_7888.w, 9.9999997473787516355514526367188e-05);\n    vec3 _7924 = _7893.xyz;\n    vec3 _7928 = _7888.xyz;\n    vec3 _7932 = (fa_world_pos - _7928) / vec3(_7921);\n    vec3 _7941 = min(_7932 + vec3(0.5), (_7924 - vec3(0.5)) - _7932);\n    float _7950 = min(_7941.x, min(_7941.y, _7941.z));\n    if (!(_7950 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7965 = _7924 - vec3(1.0);\n    vec3 _7966 = clamp(_7932, vec3(0.0), _7965);\n    vec3 _7974 = min(floor(_7966), max(_7924 - vec3(2.0), vec3(0.0)));\n    vec3 _7978 = _7966 - _7974;\n    vec3 _7989 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7921));\n    int _7994 = int(_7898.y + 0.5);\n    float _7999 = 0.3257350027561187744140625 * n.y;\n    float _8003 = 0.3257350027561187744140625 * n.z;\n    float _8007 = 0.3257350027561187744140625 * n.x;\n    float _8014 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8021 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8030 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8037 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8050 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8057 = 8 + int(_7903.w);\n    float _8084;\n    float _8097;\n    float _8111;\n    for (int k = 0; k < _8057; k++)\n    {\n        float _8070 = float(k & 1);\n        float _8074 = float((k >> 1) & 1);\n        float _8078 = float((k >> 2) & 1);\n        if (_8070 > 0.5)\n        {\n            _8084 = _7978.x;\n        }\n        else\n        {\n            _8084 = 1.0 - _7978.x;\n        }\n        if (_8074 > 0.5)\n        {\n            _8097 = _7978.y;\n        }\n        else\n        {\n            _8097 = 1.0 - _7978.y;\n        }\n        if (_8078 > 0.5)\n        {\n            _8111 = _7978.z;\n        }\n        else\n        {\n            _8111 = 1.0 - _7978.z;\n        }\n        float _8121 = (_8084 * _8097) * _8111;\n        if (!(_8121 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8134 = min(_7974 + vec3(_8070, _8074, _8078), _7965);\n        int _8154 = int(((_7898.x + _8134.x) + (_7893.x * (_8134.y + (_7893.y * _8134.z)))) + 0.5);\n        vec2 _8168 = vec2(float(_8154 % _7994) * 10.0, 1024.0 + (float(_8154 / _7994) * 11.0));\n        vec2 param_4 = _8168 + vec2(9.5, 10.5);\n        vec4 _8176 = fa_gi_fetch(param_4);\n        bool _8179 = _8176.y < 0.5;\n        bool _8188;\n        if (!_8179)\n        {\n            _8188 = _8176.x > _7903.y;\n        }\n        else\n        {\n            _8188 = _8179;\n        }\n        if (_8188)\n        {\n            continue;\n        }\n        vec3 _8200 = _7989 - (_7928 + (_8134 * _7921));\n        float _8203 = length(_8200);\n        vec3 _8209 = _8200 / vec3(max(_8203, 9.9999997473787516355514526367188e-05));\n        float _8219 = max(9.9999997473787516355514526367188e-05, (dot(-_8209, n) + 1.0) * 0.5);\n        float w = _8121 * (_8219 * _8219);\n        vec3 param_5 = _8209;\n        vec2 param_6 = (_8168 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8238 = fa_gi_fetch(param_6);\n        float _8245 = _8203 / max(_7898.z, 9.9999997473787516355514526367188e-05);\n        float _8248 = _8238.x;\n        if (_8245 > _8248)\n        {\n            float _8261 = max(_8238.y - (_8248 * _8248), 0.0);\n            float _8266 = _8245 - _8248;\n            float _8275 = _8261 / max(_8261 + (_8266 * _8266), 9.9999999600419720025001879548654e-13);\n            w *= ((_8275 * _8275) * _8275);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8168 + vec2(0.5, 10.5);\n        vec2 param_8 = _8168 + vec2(1.5, 10.5);\n        vec2 param_9 = _8168 + vec2(2.5, 10.5);\n        vec2 param_10 = _8168 + vec2(3.5, 10.5);\n        vec2 param_11 = _8168 + vec2(4.5, 10.5);\n        vec2 param_12 = _8168 + vec2(5.5, 10.5);\n        vec2 param_13 = _8168 + vec2(6.5, 10.5);\n        vec2 param_14 = _8168 + vec2(7.5, 10.5);\n        vec2 param_15 = _8168 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _7999)) + (fa_gi_fetch(param_9).xyz * _8003)) + (fa_gi_fetch(param_10).xyz * _8007)) + (fa_gi_fetch(param_11).xyz * _8014)) + (fa_gi_fetch(param_12).xyz * _8021)) + (fa_gi_fetch(param_13).xyz * _8030)) + (fa_gi_fetch(param_14).xyz * _8037)) + (fa_gi_fetch(param_15).xyz * _8050)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_7950 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8400;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8400 = _7903.x;\n    }\n    else\n    {\n        _8400 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_7898.w * _8400);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _8421 = fa_mesh_fs_params[65].x > 0.0;\n    bool _8429;\n    if (_8421)\n    {\n        _8429 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _8429 = _8421;\n    }\n    vec4 _8430;\n    if (_8429)\n    {\n        _8430 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _8430 = fa_mesh_fs_params[0];\n    }\n    vec3 _8442 = normalize(_8430.xyz - fa_world_pos);\n    int _8447 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _8452 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8452) && (k < 8); k++)\n    {\n        int param = _8447 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _8442;\n        vec3 _8477 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8482 = param_3 * left;\n        acc += (_8477 * _8482);\n        left -= _8482;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _8511 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8511;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _8553 = vec4(fa_world_pos, 1.0);\n        vec2 _8572 = vec2(dot(fa_mesh_fs_params[26], _8553), dot(fa_mesh_fs_params[27], _8553)) / vec2(max(dot(fa_mesh_fs_params[28], _8553), 9.9999997473787516355514526367188e-05));\n        float _8581;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8581 = (_8572.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8581 = 0.5 - (_8572.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_8572.x * 0.5) + 0.5, _8581) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5440 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5448 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5451 = int(_5440);\n    int _5454 = int(_5448);\n    float _5464 = _5448 - float(_5454);\n    int _5519 = (_5451 * 9) + _5454;\n    int _5539 = ((_5451 + 1) * 9) + _5454;\n    return mix(mix(_5515[_5519], _5515[_5519 + 1], _5464), mix(_5515[_5539], _5515[_5539 + 1], _5464), _5440 - float(_5451));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9449 = false;\n    float _9450 = 1.0;\n    float _9451 = 1.0;\n    float _9452 = 1.0;\n    float _9453 = 0.0;\n    float _9454 = 0.0;\n    float _9455 = 0.0;\n    float _9456 = 0.0;\n    float _9458 = 1.0;\n    bool _9459 = false;\n    vec3 _9460 = vec3(0.0);\n    float _9461 = 1.0;\n    float _9462 = 1.0;\n    float _9463 = 1.0;\n    float _9464 = 0.0;\n    float _9465 = 0.0;\n    vec3 _9466 = vec3(1.0, 0.0, 0.0);\n    vec3 _9467 = vec3(0.0, 0.0, 1.0);\n    float _9468 = 1.0;\n    float _9469 = 1.0;\n    bool _9470 = false;\n    float _9471 = 0.0;\n    vec3 _9472 = vec3(1.0, 0.0, 0.0);\n    float _9473 = 0.0;\n    float _9474 = 0.0;\n    vec3 _9475 = vec3(1.0);\n    float _9476 = 0.0;\n    float _5598 = clamp(s.specular, 0.0, 1.0);\n    float _5602 = clamp(s.ior, 1.0, 3.0);\n    bool _5607 = (_5598 != 1.0) || (_5602 != 1.5);\n    bool _5615;\n    if (!_5607)\n    {\n        _5615 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5615 = _5607;\n    }\n    if (_5615)\n    {\n        float _5623 = (_5602 - 1.0) / (_5602 + 1.0);\n        f0 = mix(min(vec3(_5623 * _5623) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5598, s.albedo, vec3(metallic));\n        _9450 = mix(_5598, 1.0, metallic);\n        _9449 = true;\n    }\n    float _5650 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5650 > 0.0)\n    {\n        float _5658 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9453 = _5650;\n        _9454 = _5658;\n        float _5665 = _5658 * _5658;\n        _9455 = _5665;\n        _9456 = _5665 * _5665;\n        float _5677 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9458 = _5677;\n        _9451 = 1.0 - (_5650 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5677, 0.0, 1.0), 5.0))));\n        _9449 = true;\n    }\n    vec3 _5696 = max(s.sheen_color, vec3(0.0));\n    float _5705 = max(_5696.x, max(_5696.y, _5696.z));\n    if (_5705 > 0.0)\n    {\n        float _5713 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9459 = true;\n        _9460 = _5696;\n        _9461 = _5713;\n        _9462 = _5713 * _5713;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5713;\n        float _5730 = fa_sheen_albedo(param, param_1);\n        _9464 = _5730;\n        _9463 = 1.0 - min(_5705 * _5730, 1.0);\n        _9449 = true;\n    }\n    _9452 = _9451 * _9463;\n    float _5749 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5749 != 0.0)\n    {\n        vec3 _5764 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5764;\n        if (dot(_5764, _5764) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5776 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5776.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5776.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5776.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5780 = t;\n        vec3 _5781 = normalize(_5780);\n        t = _5781;\n        vec3 _5806 = normalize((_5781 * cos(s.anisotropy_rotation)) + ((cross(n, _5781) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9466 = _5806;\n        _9467 = cross(n, _5806);\n        float _5816 = roughness * roughness;\n        float _5822 = mix(_5816, 1.0, _5749 * _5749);\n        bool _5824 = _5749 > 0.0;\n        _9468 = _5824 ? _5822 : _5816;\n        _9469 = _5824 ? _5816 : _5822;\n        _9465 = _5749;\n        _9449 = true;\n    }\n    float _5841 = clamp(s.hair, 0.0, 1.0);\n    if (_5841 > 0.0)\n    {\n        vec3 _5856 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5856;\n        if (dot(_5856, _5856) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5867 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5867.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5867.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5867.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5871 = t_1;\n        vec3 _5872 = normalize(_5871);\n        t_1 = _5872;\n        vec3 _5881 = cross(n, _5872) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _9472 = normalize((t_1 * s.hair_flow.x) + (_5881 * s.hair_flow.y));\n        }\n        else\n        {\n            _9472 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5881 * sin(s.anisotropy_rotation)));\n        }\n        _9470 = true;\n        _9471 = _5841;\n        _9473 = clamp(s.hair_shift, -1.0, 1.0);\n        _9474 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _9475 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _9476 = clamp(s.hair_wrap, 0.0, 1.0) * _5841;\n        _9449 = true;\n    }\n    return FaLayers(_9449, _9450, _9451, _9452, _9453, _9454, _9455, _9456, i.world_normal, _9458, _9459, _9460, _9461, _9462, _9463, _9464, _9465, _9466, _9467, _9468, _9469, _9470, _9471, _9472, _9473, _9474, _9475, _9476);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5404 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5407 = _5404.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5407 * _5407, exp2((-9.27999973297119140625) * ndv)) * _5407) + _5404.y)) + _5404.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4837 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4844 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4851 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4857 = dot(bx.xyz, d);\n    float _4861 = dot(by.xyz, d);\n    float _4865 = dot(bz.xyz, d);\n    float _4871;\n    if (_4857 > 9.9999999747524270787835121154785e-07)\n    {\n        _4871 = (1.0 - _4837) / _4857;\n    }\n    else\n    {\n        float _4885;\n        if (_4857 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4885 = ((-1.0) - _4837) / _4857;\n        }\n        else\n        {\n            _4885 = 1000000015047466219876688855040.0;\n        }\n        _4871 = _4885;\n    }\n    float tx = _4871;\n    float _4902;\n    if (_4861 > 9.9999999747524270787835121154785e-07)\n    {\n        _4902 = (1.0 - _4844) / _4861;\n    }\n    else\n    {\n        float _4915;\n        if (_4861 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4915 = ((-1.0) - _4844) / _4861;\n        }\n        else\n        {\n            _4915 = 1000000015047466219876688855040.0;\n        }\n        _4902 = _4915;\n    }\n    float ty = _4902;\n    float _4931;\n    if (_4865 > 9.9999999747524270787835121154785e-07)\n    {\n        _4931 = (1.0 - _4851) / _4865;\n    }\n    else\n    {\n        float _4944;\n        if (_4865 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4944 = ((-1.0) - _4851) / _4865;\n        }\n        else\n        {\n            _4944 = 1000000015047466219876688855040.0;\n        }\n        _4931 = _4944;\n    }\n    float _4956 = tx;\n    float _4959 = (_4956 > 0.0) ? _4956 : 1000000015047466219876688855040.0;\n    tx = _4959;\n    float _4960 = ty;\n    float _4963 = (_4960 > 0.0) ? _4960 : 1000000015047466219876688855040.0;\n    ty = _4963;\n    float _4973 = min(_4959, min(_4963, (_4931 > 0.0) ? _4931 : 1000000015047466219876688855040.0));\n    if (_4973 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4989 = (fa_world_pos + (d * _4973)) - posw.xyz;\n    vec3 _4994;\n    if (dot(_4989, _4989) > 1.0000000133514319600180897396058e-10)\n    {\n        _4994 = normalize(_4989);\n    }\n    else\n    {\n        _4994 = d;\n    }\n    return _4994;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4670;\n    if (lv == 0)\n    {\n        _4670 = 0.0;\n    }\n    else\n    {\n        _4670 = res + 2.0;\n    }\n    float _4680;\n    if (lv == 0)\n    {\n        _4680 = 0.0;\n    }\n    else\n    {\n        _4680 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4670, _4680)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4726;\n    if (res > 64.5)\n    {\n        _4726 = 5.0;\n    }\n    else\n    {\n        _4726 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4741 = clamp(rough, 0.0, 1.0) * (_4726 - 1.0);\n    int _4748 = int(min(floor(_4741), _4726 - 2.0));\n    float _4753 = _4741 - float(_4748);\n    vec3 param = d;\n    vec2 _4757 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4748;\n    vec2 param_4 = _4757;\n    vec3 _4767 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4753 < 0.00200000009499490261077880859375)\n    {\n        return _4767;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4748 + 1;\n    vec2 param_8 = _4757;\n    return mix(_4767, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4753));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5020 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5024 = _5020 > 0.0005000000237487256526947021484375;\n    bool _5031;\n    if (_5024)\n    {\n        _5031 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5031 = _5024;\n    }\n    if (_5031)\n    {\n        float _5037 = rough * rough;\n        float _5066 = 0.60000002384185791015625 * _5037;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5037)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5066, 0.0500000007450580596923828125 + _5066, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5037 * 0.60000002384185791015625)) * _5020;\n    }\n    vec4 _5130;\n    vec4 _5151;\n    vec4 _5165;\n    vec4 _5179;\n    vec4 _5193;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5020;\n        bool _5120;\n        if (_5024)\n        {\n            _5120 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5120 = _5024;\n        }\n        bool run = _5120;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5130 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5130 = fa_mesh_fs_params[47];\n            }\n            origin = _5130.xy;\n            res = _5130.z;\n            wgt = _5130.w;\n            run = _5130.w > 0.0;\n            if (t == 1)\n            {\n                _5151 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5151 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5165 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5165 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5179 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5179 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5193 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5193 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5151;\n                vec4 param_2 = _5165;\n                vec4 param_3 = _5179;\n                vec4 param_4 = _5193;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5960 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5960, _5960) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5960), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5988;\n            if (L.aniso >= 0.0)\n            {\n                _5988 = L.b;\n            }\n            else\n            {\n                _5988 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5988, v), _5988), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6019 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6019.x) + (vec3(L.f90) * _6019.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6089 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6089.x) + _6089.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6140 = clamp(s.metallic, 0.0, 1.0);\n    float _6144 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6155 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6155;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6140;\n    float param_5 = _6144;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6140));\n    FaLayers _6172 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6172;\n    vec3 param_8 = _6155;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6144;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6466;\n    if (fa_lm.z > 0.5)\n    {\n        _6466 = 0.0;\n    }\n    else\n    {\n        _6466 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6477 = _6466 < 1.0;\n    bool _6483;\n    if (_6477)\n    {\n        int param = li;\n        _6483 = fa_light_baked(param);\n    }\n    else\n    {\n        _6483 = _6477;\n    }\n    return _6483 ? _6466 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _747 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _760 = (c - (ru * hx)) - p;\n        vec3 _766 = ru * (2.0 * hx);\n        float _772 = max(dot(_766, _766), 9.9999999392252902907785028219223e-09);\n        float _776 = dot(_760, _766);\n        float t = clamp((-_776) / _772, 0.0, 1.0);\n        if (_747)\n        {\n            float _791 = dot(r, _766);\n            float _797 = _772 - (_791 * _791);\n            if (abs(_797) > (9.9999997473787516355514526367188e-06 * _772))\n            {\n                t = clamp(((dot(r, _760) * _791) - _776) / _797, 0.0, 1.0);\n            }\n        }\n        return (p + _760) + (_766 * t);\n    }\n    vec3 q = p;\n    float _829 = dot(r, axis);\n    bool _837;\n    if (_747)\n    {\n        _837 = abs(_829) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _837 = _747;\n    }\n    if (_837)\n    {\n        float _847 = dot(c - p, axis) / _829;\n        if (_847 > 0.0)\n        {\n            q = p + (r * _847);\n        }\n    }\n    vec3 _860 = q - c;\n    vec2 xy = vec2(dot(_860, ru), dot(_860, uu));\n    if (shape > 0.5)\n    {\n        float _875 = length(xy);\n        if (_875 > hx)\n        {\n            xy *= (hx / _875);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _667 = dot(d, right);\n    float _671 = dot(d, up);\n    float _682;\n    if (((_667 * _667) + (_671 * _671)) > 1.0000000133514319600180897396058e-10)\n    {\n        _682 = atan(_671, _667) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _682 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_682 - floor(_682)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _518 = abs(d);\n    float _520 = _518.x;\n    float _522 = _518.y;\n    bool _523 = _520 >= _522;\n    bool _531;\n    if (_523)\n    {\n        _531 = _520 >= _518.z;\n    }\n    else\n    {\n        _531 = _523;\n    }\n    int _532;\n    if (_531)\n    {\n        _532 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _546;\n        if (_522 >= _518.z)\n        {\n            _546 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _546 = (d.z > 0.0) ? 4 : 5;\n        }\n        _532 = _546;\n    }\n    return _532;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _913 = fa_light_base(param);\n    bool _917 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _913;\n    vec4 _921 = fa_light_texel(param_1);\n    int param_2 = _913 + 1;\n    vec4 _926 = fa_light_texel(param_2);\n    float _929 = _926.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _941 = _917 && (_929 > 2.5);\n    fa_light_is_area = _941;\n    bool _943 = _929 < 0.5;\n    vec3 l;\n    if (_943)\n    {\n        l = normalize(_921.xyz);\n        if (_917)\n        {\n            int param_3 = _913 + 6;\n            vec4 _957 = fa_light_texel(param_3);\n            if (_957.z > 0.5)\n            {\n                int param_4 = _913 + 4;\n                vec4 _967 = fa_light_texel(param_4);\n                int param_5 = _913 + 5;\n                vec4 _972 = fa_light_texel(param_5);\n                vec2 param_6 = _957.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _967.xyz) * _967.w, (-dot(world_pos, _972.xyz)) * _972.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1002 = _921.xyz;\n        vec3 _1004 = _1002 - world_pos;\n        vec3 to_light = _1004;\n        float _1007 = length(_1004);\n        float reach = _1007;\n        bool front = true;\n        if (_941)\n        {\n            int param_8 = _913 + 7;\n            reach = max(_1007 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _913 + 4;\n            vec4 _1031 = fa_light_texel(param_9);\n            int param_10 = _913 + 5;\n            vec4 _1036 = fa_light_texel(param_10);\n            int param_11 = _913 + 6;\n            vec4 _1041 = fa_light_texel(param_11);\n            float _1042 = _1041.w;\n            int param_12 = _913 + 2;\n            vec3 _1049 = normalize(fa_light_texel(param_12).xyz);\n            bool _1051 = _1042 > 1.5;\n            bool _1059;\n            if (!_1051)\n            {\n                _1059 = dot(_1049, to_light) < 0.0;\n            }\n            else\n            {\n                _1059 = _1051;\n            }\n            front = _1059;\n            vec3 r = vec3(0.0);\n            bool _1066 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1077;\n            if (_1066)\n            {\n                _1077 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1077 = _1066;\n            }\n            vec4 _1078;\n            if (_1077)\n            {\n                _1078 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1078 = fa_mesh_fs_params[0];\n            }\n            vec3 _1091 = _1078.xyz - world_pos;\n            bool _1095 = dot(n, n) > 0.5;\n            bool _1103;\n            if (_1095)\n            {\n                _1103 = dot(_1091, _1091) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1103 = _1095;\n            }\n            if (_1103)\n            {\n                r = reflect(-normalize(_1091), normalize(n));\n            }\n            vec3 param_13 = _1002;\n            vec3 param_14 = _1049;\n            vec3 param_15 = _1031.xyz;\n            vec3 param_16 = _1036.xyz;\n            float param_17 = _1031.w;\n            float param_18 = _1036.w;\n            float param_19 = _1042;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1139 = length(to_light);\n        dist = _1139;\n        l = to_light / vec3(max(_1139, 9.9999997473787516355514526367188e-05));\n        float _1153 = reach / max(_921.w, 0.001000000047497451305389404296875);\n        float _1159 = clamp(1.0 - (_1153 * _1153), 0.0, 1.0);\n        float _1161;\n        if (front)\n        {\n            _1161 = _1159 * _1159;\n        }\n        else\n        {\n            _1161 = 0.0;\n        }\n        atten = _1161;\n        bool _1172 = _929 < 2.5;\n        if ((_929 > 1.5) && _1172)\n        {\n            int param_22 = _913 + 2;\n            vec4 _1180 = fa_light_texel(param_22);\n            float _1190 = _1180.w;\n            int param_23 = _913 + 3;\n            vec4 _1195 = fa_light_texel(param_23);\n            float _1196 = _1195.x;\n            float cos_inner = _1196;\n            if (_1196 > 1.5)\n            {\n                cos_inner = mix(_1190, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1190, cos_inner, dot(-l, normalize(_1180.xyz)));\n        }\n        if (_917 && (_929 < 1.5))\n        {\n            int param_24 = _913 + 6;\n            vec4 _1220 = fa_light_texel(param_24);\n            if (_1220.z > 0.5)\n            {\n                vec3 _1228 = -to_light;\n                int param_25 = _913 + 4;\n                int param_26 = _913 + 5;\n                vec3 _1242 = fa_light_texel(param_25).xyz;\n                vec3 _1246 = fa_light_texel(param_26).xyz;\n                vec3 _1255 = vec3(dot(_1228, _1242), dot(_1228, _1246), dot(_1228, cross(_1242, _1246)));\n                vec3 param_27 = _1255;\n                int _1259 = fa_cube_face(param_27);\n                int param_28 = _1259;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1286 = vec2(dot(_1255, cross(param_29, param_30)), dot(_1255, param_30)) / vec2(max(dot(_1255, param_29), 9.9999997473787516355514526367188e-05));\n                int _1290 = _1259 / 3;\n                vec2 param_31 = _1220.xy + (vec2(float(_1259 - (_1290 * 3)), float(_1290)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1286.x), 0.5 - (0.5 * _1286.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _913 + 7;\n            vec4 _1320 = fa_light_texel(param_33);\n            if (_1320.z > 0.5)\n            {\n                int param_34 = _913 + 2;\n                int param_35 = _913 + 4;\n                int param_36 = _913 + 5;\n                vec2 param_37 = _1320.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_917 && _1172)\n            {\n                int param_42 = _913 + 6;\n                vec4 _1367 = fa_light_texel(param_42);\n                int param_43 = _913 + 7;\n                vec4 _1372 = fa_light_texel(param_43);\n                bool _1375 = _1367.z > 0.5;\n                bool _1382;\n                if (!_1375)\n                {\n                    _1382 = _1372.z > 0.5;\n                }\n                else\n                {\n                    _1382 = _1375;\n                }\n                if (_1382)\n                {\n                    int param_44 = _913 + 2;\n                    vec4 _1389 = fa_light_texel(param_44);\n                    vec3 _1393 = normalize(_1389.xyz);\n                    int param_45 = _913 + 4;\n                    vec4 _1398 = fa_light_texel(param_45);\n                    int param_46 = _913 + 5;\n                    vec4 _1403 = fa_light_texel(param_46);\n                    if (_1375)\n                    {\n                        vec3 _1411 = -to_light;\n                        float _1418 = _1389.w;\n                        float _1434 = 0.5 / max(dot(_1411, _1393) * (sqrt(max(1.0 - (_1418 * _1418), 0.0)) / max(_1418, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1367.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1411, _1398.xyz) * _1434), 0.5 - (dot(_1411, _1403.xyz) * _1434));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1372.z > 0.5)\n                    {\n                        vec2 param_49 = _1372.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1393;\n                        vec3 param_52 = _1398.xyz;\n                        vec3 param_53 = _1403.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9437 = _926.xyz * atten;\n    if (_917)\n    {\n        _9437 *= fa_light_tint;\n    }\n    int _1502;\n    if (_943)\n    {\n        _1502 = 0;\n    }\n    else\n    {\n        _1502 = ((_929 > 1.5) && (_929 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9437, atten, 1.0, dist, _1502);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4141 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4144 = _4141.w > 0.5;\n    bool _4154;\n    if (_4144)\n    {\n        _4154 = abs(d - _4141.x) <= tol;\n    }\n    else\n    {\n        _4154 = _4144;\n    }\n    if (_4154)\n    {\n        best = min(best, mod(floor(_4141.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2303 = fa_shadow_depth(param, param_1);\n    float _2307;\n    if (conv.x < 0.5)\n    {\n        _2307 = _2303;\n    }\n    else\n    {\n        _2307 = (conv.y * conv.z) / (conv.z - (_2303 * (conv.z - conv.y)));\n    }\n    return _2307;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2207;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2207 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2207 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2207, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2353 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2359 = vec2(cos(_2353), sin(_2353));\n    vec2 dir = _2359;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2368;\n        if (k < 0.0)\n        {\n            _2368 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2368 = k;\n        }\n        float _2391 = clamp((_2368 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2409 = sqrt((float(i) + 0.5) * 0.0625) * _2391;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2409));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2423 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2423 < (zr - (_2409 * plane)))\n            {\n                sum += _2423;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2451 = sum / cnt;\n        float _2461;\n        if (k < 0.0)\n        {\n            _2461 = (-k) / max(_2451, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2461 = k;\n        }\n        fa_shadow_want = ((max(zr - _2451, 0.0) * unit) * _2461) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2359;\n    }\n    float lit = 0.0;\n    int _2489 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2489; i_1++)\n    {\n        float _2508 = sqrt((float(i_1) + 0.5) / float(_2489)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2508));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2508 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2489);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3287 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3307 = fa_light_texel(param);\n    float _3308 = _3307.x;\n    if (_3308 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3317 = int(_3308 + 0.5);\n    int param_1 = _3317;\n    vec4 _3321 = fa_light_texel(param_1);\n    int param_2 = _3317 + 1;\n    vec4 _3326 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3329 = _3321.y;\n    if (_3329 > 0.0)\n    {\n        float _3346 = 1.0 - smoothstep(0.75 * _3329, _3329, length(world - fa_shadows[27].xyz));\n        fade = _3346;\n        if (_3346 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3321.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3370 = (_3317 + 2) + (face * 6);\n    int param_4 = _3370;\n    int param_5 = _3370 + 1;\n    int param_6 = _3370 + 3;\n    vec4 _3384 = fa_light_texel(param_6);\n    int param_7 = _3370 + 4;\n    vec4 _3389 = fa_light_texel(param_7);\n    int param_8 = _3370 + 5;\n    vec4 _3394 = fa_light_texel(param_8);\n    float _3406 = _3394.x * max(dot(_3384, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3411 = clamp(dot(n, l), 0.0, 1.0);\n    float _3434 = clamp(dot(n, _3384.xyz), -1.0, 1.0);\n    float _3453 = min(sqrt(1.0 - (_3434 * _3434)) / max(abs(dot(n, world - lpos)) / max(dot(_3384, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3456 = _3326.y;\n    float _3458;\n    if (_3456 > 0.0)\n    {\n        _3458 = _3456;\n    }\n    else\n    {\n        _3458 = 1.5 * _3406;\n    }\n    vec4 _3478 = vec4(world + (n * (_3458 * sqrt(1.0 - (_3411 * _3411)))), 1.0);\n    float _3482 = dot(_3384, _3478);\n    float _3485 = _3394.y;\n    if (_3482 < _3485)\n    {\n        return 1.0;\n    }\n    vec2 _3500 = vec2(dot(fa_light_texel(param_4), _3478), dot(fa_light_texel(param_5), _3478)) / vec2(_3482);\n    float _3502 = _3500.x;\n    bool _3505 = _3502 < _3389.x;\n    bool _3514;\n    if (!_3505)\n    {\n        _3514 = _3502 > _3389.z;\n    }\n    else\n    {\n        _3514 = _3505;\n    }\n    bool _3523;\n    if (!_3514)\n    {\n        _3523 = _3500.y < _3389.y;\n    }\n    else\n    {\n        _3523 = _3514;\n    }\n    bool _3532;\n    if (!_3523)\n    {\n        _3532 = _3500.y > _3389.w;\n    }\n    else\n    {\n        _3532 = _3523;\n    }\n    if (_3532)\n    {\n        return 1.0;\n    }\n    float _3538 = _3326.x;\n    float _3540;\n    if (_3538 > 0.0)\n    {\n        _3540 = _3538;\n    }\n    else\n    {\n        _3540 = 1.5 * _3406;\n    }\n    vec2 param_9 = _3500;\n    vec4 param_10 = _3389;\n    float param_11 = _3482 - (_3540 * (1.0 + (0.5 * _3453)));\n    float param_12 = _3406;\n    float param_13 = 1.0;\n    float param_14 = _3394.z * 0.25;\n    float param_15 = (_3406 * min(_3453, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3485, _3394.z);\n    int param_17 = int(_3321.z + 0.5);\n    float param_18 = _3321.w;\n    float _3591 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3591, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4174 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4180;\n    if (_4174)\n    {\n        _4180 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4180 = _4174;\n    }\n    bool _4186;\n    if (_4180)\n    {\n        _4186 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4186 = _4180;\n    }\n    if (_4186)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4198 = fa_light_texel(param);\n        float _4199 = _4198.z;\n        if (_4199 > 0.5)\n        {\n            traced = true;\n            float _4212 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4218 = ((0.00200000009499490261077880859375 * _4212) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4224 = vec4(world, 1.0);\n            float _4229 = dot(fa_mesh_fs_params[28], _4224);\n            if (_4229 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4246 = vec2(dot(fa_mesh_fs_params[26], _4224), dot(fa_mesh_fs_params[27], _4224)) / vec2(_4229);\n                float _4251 = (_4246.x * 0.5) + 0.5;\n                float _4255;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4255 = (_4246.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4255 = 0.5 - (_4246.y * 0.5);\n                }\n                bool _4271 = _4251 >= 0.0;\n                bool _4277;\n                if (_4271)\n                {\n                    _4277 = _4251 < 1.0;\n                }\n                else\n                {\n                    _4277 = _4271;\n                }\n                bool _4283;\n                if (_4277)\n                {\n                    _4283 = _4255 >= 0.0;\n                }\n                else\n                {\n                    _4283 = _4277;\n                }\n                bool _4289;\n                if (_4283)\n                {\n                    _4289 = _4255 < 1.0;\n                }\n                else\n                {\n                    _4289 = _4283;\n                }\n                if (_4289)\n                {\n                    ivec2 _4296 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4307 = clamp(ivec2(vec2(_4251, _4255) * fa_mesh_fs_params[24].zw), ivec2(0), _4296 - ivec2(1));\n                    float _4311;\n                    if (_4199 < 1.5)\n                    {\n                        _4311 = 1.0;\n                    }\n                    else\n                    {\n                        _4311 = (_4199 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4326 = texelFetch(fa_screen_tex_fa_shadow_smp, _4307, 0);\n                    bool _4329 = _4326.w > 0.5;\n                    bool _4339;\n                    if (_4329)\n                    {\n                        _4339 = abs(_4212 - _4326.x) <= _4218;\n                    }\n                    else\n                    {\n                        _4339 = _4329;\n                    }\n                    if (_4339)\n                    {\n                        best = mod(floor(_4326.z / _4311), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4307 + ivec2(-1);\n                        ivec2 param_2 = _4296;\n                        float param_3 = _4212;\n                        float param_4 = _4218;\n                        float param_5 = _4311;\n                        float param_6 = best;\n                        float _4364 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4364;\n                        ivec2 param_7 = _4307 + ivec2(0, -1);\n                        ivec2 param_8 = _4296;\n                        float param_9 = _4212;\n                        float param_10 = _4218;\n                        float param_11 = _4311;\n                        float param_12 = _4364;\n                        float _4379 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4379;\n                        ivec2 param_13 = _4307 + ivec2(1, -1);\n                        ivec2 param_14 = _4296;\n                        float param_15 = _4212;\n                        float param_16 = _4218;\n                        float param_17 = _4311;\n                        float param_18 = _4379;\n                        float _4394 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4394;\n                        ivec2 param_19 = _4307 + ivec2(-1, 0);\n                        ivec2 param_20 = _4296;\n                        float param_21 = _4212;\n                        float param_22 = _4218;\n                        float param_23 = _4311;\n                        float param_24 = _4394;\n                        float _4409 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4409;\n                        ivec2 param_25 = _4307 + ivec2(1, 0);\n                        ivec2 param_26 = _4296;\n                        float param_27 = _4212;\n                        float param_28 = _4218;\n                        float param_29 = _4311;\n                        float param_30 = _4409;\n                        float _4424 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4424;\n                        ivec2 param_31 = _4307 + ivec2(-1, 1);\n                        ivec2 param_32 = _4296;\n                        float param_33 = _4212;\n                        float param_34 = _4218;\n                        float param_35 = _4311;\n                        float param_36 = _4424;\n                        float _4439 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4439;\n                        ivec2 param_37 = _4307 + ivec2(0, 1);\n                        ivec2 param_38 = _4296;\n                        float param_39 = _4212;\n                        float param_40 = _4218;\n                        float param_41 = _4311;\n                        float param_42 = _4439;\n                        float _4454 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4454;\n                        ivec2 param_43 = _4307 + ivec2(1);\n                        ivec2 param_44 = _4296;\n                        float param_45 = _4212;\n                        float param_46 = _4218;\n                        float param_47 = _4311;\n                        float param_48 = _4454;\n                        float _4469 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4469;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4472 = !traced;\n    bool _4479;\n    if (!_4472)\n    {\n        _4479 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4479 = _4472;\n    }\n    if (_4479)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4492 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4492;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_sample(int level, vec3 world, vec3 n, vec3 l)\n{\n    int param = level;\n    vec4 _2725 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _2729 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _2733 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _2736 = fa_vsm_texel(param_3);\n    float _2741 = exp2(float(level));\n    vec3 _2746 = _2729.xyz;\n    vec3 _2750 = _2733.xyz;\n    vec2 _2754 = _2725.xy;\n    vec2 _2757 = vec2(0.125 * _2741);\n    vec2 _2759 = floor((vec2(dot(world, _2746), dot(world, _2750)) - _2754) / _2757);\n    float _2761 = _2759.x;\n    bool _2762 = _2761 < 0.0;\n    bool _2769;\n    if (!_2762)\n    {\n        _2769 = _2759.y < 0.0;\n    }\n    else\n    {\n        _2769 = _2762;\n    }\n    bool _2776;\n    if (!_2769)\n    {\n        _2776 = _2761 >= 64.0;\n    }\n    else\n    {\n        _2776 = _2769;\n    }\n    bool _2783;\n    if (!_2776)\n    {\n        _2783 = _2759.y >= 64.0;\n    }\n    else\n    {\n        _2783 = _2776;\n    }\n    if (_2783)\n    {\n        return -1.0;\n    }\n    ivec2 _2797 = (ivec2(_2725.zw + vec2(0.5)) + ivec2(_2759)) & ivec2(63);\n    int _2805 = (_2797.y * 64) + _2797.x;\n    int param_4 = (1024 * (1 + level)) + (_2805 >> 2);\n    vec4 _2815 = fa_vsm_texel(param_4);\n    int _2818 = _2805 & 3;\n    float _2822;\n    if (_2818 == 0)\n    {\n        _2822 = _2815.x;\n    }\n    else\n    {\n        float _2830;\n        if (_2818 == 1)\n        {\n            _2830 = _2815.y;\n        }\n        else\n        {\n            float _2838;\n            if (_2818 == 2)\n            {\n                _2838 = _2815.z;\n            }\n            else\n            {\n                _2838 = _2815.w;\n            }\n            _2830 = _2838;\n        }\n        _2822 = _2830;\n    }\n    if (_2822 < 0.5)\n    {\n        return -1.0;\n    }\n    float _2858 = float(_2822 > 8191.5);\n    int _2867 = int((_2822 - (_2858 * 8192.0)) + 0.5) - 1;\n    int _2872 = int(_2736.w + 0.5);\n    int param_5 = 16;\n    vec4 _2875 = fa_vsm_texel(param_5);\n    float _2879 = _2741 * 0.0009765625;\n    float _2884 = clamp(dot(n, l), 0.0, 1.0);\n    float _2890 = sqrt(1.0 - (_2884 * _2884));\n    float _2896 = min(_2890 / max(_2884, 0.20000000298023223876953125), 4.0);\n    float _2901;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2901 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2901 = _2741 * 0.00146484375;\n    }\n    vec3 _2917 = world + (n * (_2901 * _2890));\n    int _2947 = _2867 / _2872;\n    vec2 _2963 = (vec2(float(_2867 - (_2947 * _2872)), float(_2947)) * 136.0) + vec2(4.0, 4.0 + _2875.w);\n    vec2 _2969 = _2875.xy;\n    float _2994 = max(_2875.z, 0.001000000047497451305389404296875);\n    float _2999;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2999 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2999 = _2741 * 0.00146484375;\n    }\n    fa_vsm_fresh = _2858;\n    vec2 param_6 = (_2963 + clamp((((vec2(dot(_2917, _2746), dot(_2917, _2750)) - _2754) / _2757) - _2759) * 128.0, vec2(-4.0), vec2(132.0))) / _2969;\n    vec4 param_7 = vec4((_2963 - vec2(3.5)) / _2969, (_2963 + vec2(131.5)) / _2969);\n    float param_8 = clamp((dot(_2917, _2736.xyz) - _2729.w) * _2733.w, 0.0, 1.0) - ((_2999 * (1.0 + (0.5 * _2896))) / _2994);\n    float param_9 = _2879;\n    float param_10 = _2994;\n    float param_11 = _2994 * 0.25;\n    float param_12 = ((_2879 * min(_2896, 3.0)) * 0.5) / _2994;\n    vec3 param_13 = vec3(0.0);\n    int param_14 = int(fa_shadows[25].z + 0.5);\n    float param_15 = fa_shadows[25].w;\n    float _3061 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _3061;\n}\n\nfloat fa_vsm_sun(vec3 world, vec3 n, vec3 l)\n{\n    float _3073 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    if (_3073 > fa_shadows[24].x)\n    {\n        return 1.0;\n    }\n    int param = 15;\n    vec4 _3085 = fa_vsm_texel(param);\n    int _3090 = int(_3085.w + 0.5);\n    float _3105 = log2(max(((_3085.x * _3073) + _3085.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3085.z;\n    int _3111 = clamp(int(floor(_3105)), 0, _3090);\n    bool _3123 = _3111 < _3090;\n    float _3125;\n    if (((fa_shadows[25].y > 0.0) && (_3105 > 0.0)) && _3123)\n    {\n        _3125 = clamp((fract(_3105) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n    }\n    else\n    {\n        _3125 = 0.0;\n    }\n    bool _3147 = (int(fa_shadows[25].z + 0.5) == 2) && _3123;\n    bool wide = _3147;\n    int _3150;\n    if (_3147)\n    {\n        _3150 = min((_3111 + 2), _3090);\n    }\n    else\n    {\n        _3150 = _3111;\n    }\n    int level = _3150;\n    fa_shadow_rmax = 3.5;\n    float s = -1.0;\n    float s2 = -1.0;\n    int shown = -1;\n    float shown_fresh = 0.0;\n    int _3166 = _3090 + 3;\n    for (int i = 0; i < _3166; i++)\n    {\n        if (level > _3090)\n        {\n            break;\n        }\n        int param_1 = level;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3191 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _3201 = (_3191 >= 0.0) && (_3191 < 1.0);\n            bool _3212;\n            if (_3201)\n            {\n                _3212 = (fa_shadow_want * exp2(float(level - _3111))) > 3.5;\n            }\n            else\n            {\n                _3212 = _3201;\n            }\n            if (!_3212)\n            {\n                level = _3111;\n                continue;\n            }\n            s = _3191;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            level++;\n            continue;\n        }\n        s = _3191;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3125 <= 0.0) || (level != _3111))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (s2 >= 0.0)\n    {\n        s = mix(s, s2, _3125);\n    }\n    float _3272 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n    return mix(s, 1.0, clamp((_3073 - (fa_shadows[24].x - _3272)) / _3272, 0.0, 1.0));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2246;\n    if (i == 0)\n    {\n        _2246 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2262;\n        if (i == 1)\n        {\n            _2262 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2270;\n            if (i == 2)\n            {\n                _2270 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2270 = fa_shadows[24].w;\n            }\n            _2262 = _2270;\n        }\n        _2246 = _2262;\n    }\n    return _2246;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2554 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2559 = clamp(dot(n, l), 0.0, 1.0);\n    float _2565 = sqrt(1.0 - (_2559 * _2559));\n    float _2573 = min(_2565 / max(_2559, 0.20000000298023223876953125), 4.0);\n    float _2578;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2578 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2578 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2603 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2578 * _2565)), 1.0);\n    float _2610 = _2603.x;\n    bool _2613 = _2610 < fa_shadows[ci * 1 + 16].x;\n    bool _2622;\n    if (!_2613)\n    {\n        _2622 = _2610 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2622 = _2613;\n    }\n    bool _2631;\n    if (!_2622)\n    {\n        _2631 = _2603.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2631 = _2622;\n    }\n    bool _2640;\n    if (!_2631)\n    {\n        _2640 = _2603.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2640 = _2631;\n    }\n    bool _2647;\n    if (!_2640)\n    {\n        _2647 = _2603.z > 1.0;\n    }\n    else\n    {\n        _2647 = _2640;\n    }\n    if (_2647)\n    {\n        return -1.0;\n    }\n    float _2655;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2655 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2655 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2603.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2603.z - ((_2655 * (1.0 + (0.5 * _2573))) / _2554);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2554;\n    float param_5 = _2554 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2573, 3.0)) * 0.5) / _2554;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    float _2708 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _2708;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3607 = int(fa_shadows[25].x + 0.5);\n    if (_3607 < 1)\n    {\n        return 1.0;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 param = world;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _3624 = fa_vsm_sun(param, param_1, param_2);\n        return _3624;\n    }\n    float _3635 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param_3 = _3607 - 1;\n    if (_3635 > fa_shadow_split_at(param_3))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3647 = _3607 > 1;\n    bool _3654;\n    if (_3647)\n    {\n        _3654 = _3635 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3654 = _3647;\n    }\n    if (_3654)\n    {\n        ci = 1;\n    }\n    bool _3658 = _3607 > 2;\n    bool _3665;\n    if (_3658)\n    {\n        _3665 = _3635 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3665 = _3658;\n    }\n    if (_3665)\n    {\n        ci = 2;\n    }\n    bool _3669 = _3607 > 3;\n    bool _3676;\n    if (_3669)\n    {\n        _3676 = _3635 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3687 = min(_3607, 4);\n    float _3728;\n    for (int c = ci; c < _3687; c++)\n    {\n        int param_4 = c;\n        vec3 param_5 = world;\n        vec3 param_6 = n;\n        vec3 param_7 = l;\n        float _3707 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0)\n        {\n            s2 = _3707;\n            break;\n        }\n        if (_3707 < 0.0)\n        {\n            continue;\n        }\n        s = _3707;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3728 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _3728 = fa_shadows[28].w;\n            }\n            int param_9 = ci;\n            float _3747 = fa_shadows[25].y * max(fa_shadow_split_at(param_9) - _3728, 9.9999997473787516355514526367188e-05);\n            int param_10 = ci;\n            t = clamp((_3635 - (fa_shadow_split_at(param_10) - _3747)) / _3747, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3779;\n        if ((ci + 1) < _3607)\n        {\n            _3779 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3779 = 1.0;\n        }\n        s = mix(s, _3779, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3948 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3954;\n    if (_3948)\n    {\n        _3954 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3954 = _3948;\n    }\n    if (_3954)\n    {\n        float _3968 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3976 = vec4(fa_world_pos, 1.0);\n        float _3982 = dot(fa_mesh_fs_params[28], _3976);\n        if (_3982 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4001 = vec2(dot(fa_mesh_fs_params[26], _3976), dot(fa_mesh_fs_params[27], _3976)) / vec2(_3982);\n            float _4006 = (_4001.x * 0.5) + 0.5;\n            float _4010;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4010 = (_4001.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4010 = 0.5 - (_4001.y * 0.5);\n            }\n            bool _4026 = _4006 >= 0.0;\n            bool _4032;\n            if (_4026)\n            {\n                _4032 = _4006 < 1.0;\n            }\n            else\n            {\n                _4032 = _4026;\n            }\n            bool _4038;\n            if (_4032)\n            {\n                _4038 = _4010 >= 0.0;\n            }\n            else\n            {\n                _4038 = _4032;\n            }\n            bool _4044;\n            if (_4038)\n            {\n                _4044 = _4010 < 1.0;\n            }\n            else\n            {\n                _4044 = _4038;\n            }\n            if (_4044)\n            {\n                vec4 _4069 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4006, _4010) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4072 = _4069.w > 0.5;\n                bool _4088;\n                if (_4072)\n                {\n                    _4088 = abs(_3968 - _4069.x) <= (((0.00200000009499490261077880859375 * _3968) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4088 = _4072;\n                }\n                if (_4088)\n                {\n                    rt_hit = true;\n                    rt_vis = _4069.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4095 = !rt_hit;\n    bool _4102;\n    if (!_4095)\n    {\n        _4102 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4102 = _4095;\n    }\n    if (_4102)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4111 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4111;\n    }\n    if (rt_hit)\n    {\n        float _4118;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4118 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4118 = rt_vis;\n        }\n        return _4118;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6193 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6200;\n    if (!_6193)\n    {\n        _6200 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6200 = _6193;\n    }\n    if (_6200)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6213 = fa_light_texel(param);\n    float _6214 = _6213.y;\n    float len = _6214;\n    if (_6214 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6224 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6232;\n    if (_6224)\n    {\n        _6232 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6232 = _6224;\n    }\n    vec4 _6233;\n    if (_6232)\n    {\n        _6233 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6233 = fa_mesh_fs_params[0];\n    }\n    float _6244 = length(world - _6233.xyz);\n    float _6253 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6244);\n    if (_6253 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6259 = len;\n    float _6262 = min(_6259, 0.89999997615814208984375 * dist);\n    len = _6262;\n    float _6267 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6244);\n    float _6272 = _6267 + (0.5 * _6262);\n    vec3 _6278 = world + (gn * _6267);\n    float _6280 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6341;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6295 = (float(k) + _6280) * 0.083333335816860198974609375;\n        vec3 _6303 = _6278 + (l * (_6295 * len));\n        vec4 _6309 = vec4(_6303, 1.0);\n        float _6314 = dot(fa_mesh_fs_params[28], _6309);\n        if (_6314 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6332 = vec2(dot(fa_mesh_fs_params[26], _6309), dot(fa_mesh_fs_params[27], _6309)) / vec2(_6314);\n        float _6336 = _6332.x * 0.5;\n        float _6337 = _6336 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6341 = (_6332.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6341 = 0.5 - (_6332.y * 0.5);\n        }\n        bool _6357 = _6337 < 0.0;\n        bool _6364;\n        if (!_6357)\n        {\n            _6364 = _6337 >= 1.0;\n        }\n        else\n        {\n            _6364 = _6357;\n        }\n        bool _6371;\n        if (!_6364)\n        {\n            _6371 = _6341 < 0.0;\n        }\n        else\n        {\n            _6371 = _6364;\n        }\n        bool _6378;\n        if (!_6371)\n        {\n            _6378 = _6341 >= 1.0;\n        }\n        else\n        {\n            _6378 = _6371;\n        }\n        if (_6378)\n        {\n            break;\n        }\n        vec4 _6402 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6337, _6341) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6402.w < 0.5)\n        {\n            continue;\n        }\n        float _6420 = (dot(fa_mesh_fs_params[29].xyz, _6303) + fa_mesh_fs_params[29].w) - _6402.x;\n        if ((_6420 > _6267) && (_6420 < _6272))\n        {\n            occ = max(occ, (1.0 - (_6295 * _6295)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6337, 0.5 - _6336), min(_6341, 1.0 - _6341))));\n        }\n    }\n    return 1.0 - (occ * _6253);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6550 = fa_baked_keep(param);\n    if (_6550 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6576 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9605 = _6576.color;\n    float _9606 = _6576.attenuation;\n    float _9607 = _6576.shadow;\n    bool _6579 = _6576.type == 0;\n    if (_6579 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6576.direction;\n        float _6590 = fa_shadow_factor(param_5, param_6);\n        _9607 = _6590;\n        _9605 *= _6590;\n    }\n    else\n    {\n        bool _6601 = _6576.type != 0;\n        bool _6607;\n        if (_6601)\n        {\n            _6607 = _9606 > 0.0;\n        }\n        else\n        {\n            _6607 = _6601;\n        }\n        if (_6607)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6576.direction;\n            float _6626 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9607 = _6626;\n            _9605 *= _6626;\n        }\n    }\n    bool _6636 = fa_mesh_fs_params[24].x > 0.5;\n    bool _6642;\n    if (_6636)\n    {\n        _6642 = _9606 > 0.0;\n    }\n    else\n    {\n        _6642 = _6636;\n    }\n    if (_6642)\n    {\n        float _6649;\n        if (_6579)\n        {\n            _6649 = 1000000000.0;\n        }\n        else\n        {\n            _6649 = _6576._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6576.direction;\n        float param_18 = _6649;\n        float _6667 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9607 *= _6667;\n        _9605 *= _6667;\n    }\n    float _6680 = _9606;\n    float _6681 = _6680 * _6550;\n    _9606 = _6681;\n    vec3 _6685 = _9605;\n    vec3 _6686 = _6685 * _6550;\n    _9605 = _6686;\n    return LightSample(_6576.direction, _6686, _6681, _9607, _6576._distance, _6576.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3820 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _3823;\n            if (_3820 == 0)\n            {\n                _3823 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _3831;\n                if (_3820 == 1)\n                {\n                    _3831 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _3839;\n                    if (_3820 == 2)\n                    {\n                        _3839 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _3847;\n                        if (_3820 == 3)\n                        {\n                            _3847 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _3857 = bvec3(_3820 == 4);\n                            _3847 = vec3(_3857.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _3857.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _3857.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _3839 = _3847;\n                    }\n                    _3831 = _3839;\n                }\n                _3823 = _3831;\n            }\n            paint = mix(_3823, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _3879 = int(fa_shadows[25].x + 0.5);\n    float _3889 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3892 = _3879 > 0;\n    bool _3901;\n    if (_3892)\n    {\n        int param = _3879 - 1;\n        _3901 = _3889 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3901 = _3892;\n    }\n    if (_3901)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3905 = _3879 > 1;\n        bool _3912;\n        if (_3905)\n        {\n            _3912 = _3889 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3912 = _3905;\n        }\n        if (_3912)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3916 = _3879 > 2;\n        bool _3923;\n        if (_3916)\n        {\n            _3923 = _3889 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3923 = _3916;\n        }\n        if (_3923)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3927 = _3879 > 3;\n        bool _3934;\n        if (_3927)\n        {\n            _3934 = _3889 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3934 = _3927;\n        }\n        if (_3934)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6768 = ivec2(frag) & ivec2(3);\n    int _6771 = _6768.x;\n    int _6774 = _6768.y;\n    int _6775 = _6774 & 1;\n    int _6788 = _6774 >> 1;\n    return (float((4 * ((2 * ((_6771 & 1) ^ _6775)) + _6775)) + ((2 * ((_6771 >> 1) ^ _6788)) + _6788)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6811 = fa_mesh_fs_params[54].z > 0.5;\n    if (_6811)\n    {\n        vec3 param = c;\n        vec3 _6816 = fa_linear_to_srgb(param);\n        c = _6816;\n    }\n    float _6821 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _6826;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _6836;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _6836 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _6836 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6836, 0.0);\n        _6826 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6826 = 0.5;\n    }\n    c = floor((c * _6821) + vec3(_6826)) / vec3(_6821);\n    if (_6811)\n    {\n        vec3 param_2 = c;\n        vec3 _6866 = fa_srgb_to_linear(param_2);\n        c = _6866;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9166 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9166 = -_9166;\n    }\n    vec2 param = fa_uv;\n    vec2 _8687 = fa_retro_uv(param);\n    bool _8694 = fa_mesh_fs_params[65].x > 0.0;\n    bool _8702;\n    if (_8694)\n    {\n        _8702 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _8702 = _8694;\n    }\n    vec4 _8703;\n    if (_8702)\n    {\n        _8703 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _8703 = fa_mesh_fs_params[0];\n    }\n    vec3 _8715 = normalize(_8703.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9166, fa_world_tangent, _8687, fa_vertex_color, _8715, gl_FrontFacing);\n    Surface _8723 = fa_standard_surface(param_2);\n    vec3 _9205 = _8723.albedo;\n    float _9206 = _8723.alpha;\n    vec3 _9207 = _8723.normal;\n    float _9208 = _8723.metallic;\n    float _9209 = _8723.roughness;\n    float _9210 = _8723.occlusion;\n    vec3 _9211 = _8723.emission;\n    float _9212 = _8723.clearcoat;\n    float _9213 = _8723.clearcoat_roughness;\n    vec3 _9214 = _8723.sheen_color;\n    float _9215 = _8723.sheen_roughness;\n    float _9216 = _8723.anisotropy;\n    float _9217 = _8723.anisotropy_rotation;\n    float _9218 = _8723.specular;\n    float _9219 = _8723.ior;\n    vec3 _9220 = _8723.specular_color;\n    float _9221 = _8723.transmission;\n    float _9222 = _8723.thickness;\n    vec3 _9223 = _8723.attenuation_color;\n    float _9224 = _8723.attenuation_distance;\n    float _9225 = _8723.hair;\n    float _9226 = _8723.hair_shift;\n    float _9227 = _8723.hair_secondary_shift;\n    vec3 _9228 = _8723.hair_secondary_color;\n    float _9229 = _8723.hair_wrap;\n    vec2 _9230 = _8723.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9166, fa_world_tangent, _8687, fa_vertex_color, _8715, gl_FrontFacing);\n    Surface param_4 = _8723;\n    surface(param_3, param_4);\n    _9205 = param_4.albedo;\n    _9206 = param_4.alpha;\n    _9207 = param_4.normal;\n    _9208 = param_4.metallic;\n    _9209 = param_4.roughness;\n    _9210 = param_4.occlusion;\n    _9211 = param_4.emission;\n    _9212 = param_4.clearcoat;\n    _9213 = param_4.clearcoat_roughness;\n    _9214 = param_4.sheen_color;\n    _9215 = param_4.sheen_roughness;\n    _9216 = param_4.anisotropy;\n    _9217 = param_4.anisotropy_rotation;\n    _9218 = param_4.specular;\n    _9219 = param_4.ior;\n    _9220 = param_4.specular_color;\n    _9221 = param_4.transmission;\n    _9222 = param_4.thickness;\n    _9223 = param_4.attenuation_color;\n    _9224 = param_4.attenuation_distance;\n    _9225 = param_4.hair;\n    _9226 = param_4.hair_shift;\n    _9227 = param_4.hair_secondary_shift;\n    _9228 = param_4.hair_secondary_color;\n    _9229 = param_4.hair_wrap;\n    _9230 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9166;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9205 = param_7;\n    _9207 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230);\n        vec3 param_10 = _9166;\n        fa_apply_weather(param_9, param_10);\n        _9205 = param_9.albedo;\n        _9206 = param_9.alpha;\n        _9207 = param_9.normal;\n        _9208 = param_9.metallic;\n        _9209 = param_9.roughness;\n        _9210 = param_9.occlusion;\n        _9211 = param_9.emission;\n        _9212 = param_9.clearcoat;\n        _9213 = param_9.clearcoat_roughness;\n        _9214 = param_9.sheen_color;\n        _9215 = param_9.sheen_roughness;\n        _9216 = param_9.anisotropy;\n        _9217 = param_9.anisotropy_rotation;\n        _9218 = param_9.specular;\n        _9219 = param_9.ior;\n        _9220 = param_9.specular_color;\n        _9221 = param_9.transmission;\n        _9222 = param_9.thickness;\n        _9223 = param_9.attenuation_color;\n        _9224 = param_9.attenuation_distance;\n        _9225 = param_9.hair;\n        _9226 = param_9.hair_shift;\n        _9227 = param_9.hair_secondary_shift;\n        _9228 = param_9.hair_secondary_color;\n        _9229 = param_9.hair_wrap;\n        _9230 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9205;\n    }\n    else\n    {\n        vec3 _8774 = _9207;\n        vec3 _8775 = normalize(_8774);\n        _9207 = _8775;\n        vec3 param_11 = _8775;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _9166, fa_world_tangent, _8687, fa_vertex_color, _8715, gl_FrontFacing);\n        Surface param_13 = Surface(_9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230);\n        vec3 param_14 = fa_indirect_diffuse(param_11);\n        vec3 lit = ambient(param_12, param_13, param_14);\n        int _8794 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8794; ln++)\n        {\n            int param_15 = ln;\n            int _8807 = fa_cl_light(param_15);\n            int param_16 = _8807;\n            if (fa_baked_keep(param_16) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8807;\n            vec3 param_18 = fa_world_pos;\n            vec3 param_19 = _9166;\n            LightSample _8823 = fa_light_shadowed(param_17, param_18, param_19);\n            SurfaceInput param_20 = SurfaceInput(fa_world_pos, _9166, fa_world_tangent, _8687, fa_vertex_color, _8715, gl_FrontFacing);\n            Surface param_21 = Surface(_9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230);\n            LightSample param_22 = _8823;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    vec3 _8838 = result;\n    vec3 _8839 = _8838 + _9211;\n    result = _8839;\n    vec3 param_23 = _8839;\n    vec3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _8848 = fa_mesh_fs_params[7].w > 0.0;\n    bool _8855;\n    if (!_8848)\n    {\n        _8855 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _8855 = _8848;\n    }\n    if (_8855)\n    {\n        bool _8871;\n        if (_8694)\n        {\n            _8871 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8871 = _8694;\n        }\n        vec4 _8872;\n        if (_8871)\n        {\n            _8872 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _8872 = fa_mesh_fs_params[0];\n        }\n        vec3 _8882 = fa_world_pos - _8872.xyz;\n        float _8888 = dot(_8882, fa_mesh_fs_params[9].xyz);\n        bool _8892 = fa_mesh_fs_params[9].w > 0.5;\n        float _8893;\n        if (_8892)\n        {\n            _8893 = _8888;\n        }\n        else\n        {\n            _8893 = length(_8882);\n        }\n        float _8905 = _8893 - fa_mesh_fs_params[8].x;\n        if (_8905 > 0.0)\n        {\n            float _8914 = fa_mesh_fs_params[7].w * _8905;\n            float tau = _8914 * _8914;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _8930;\n                if (_8892)\n                {\n                    _8930 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _8888);\n                }\n                else\n                {\n                    bool _8950;\n                    if (_8694)\n                    {\n                        _8950 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _8950 = _8694;\n                    }\n                    vec4 _8951;\n                    if (_8950)\n                    {\n                        _8951 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _8951 = fa_mesh_fs_params[0];\n                    }\n                    _8930 = _8951.y;\n                }\n                float _8970 = mix(_8930, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _8893, 0.0, 1.0));\n                float _8974 = fa_world_pos.y - _8970;\n                float _8979 = _8970 - fa_mesh_fs_params[8].z;\n                float _8984 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _8987 = _8979 <= 0.0;\n                bool _8988 = !_8987;\n                bool _8994;\n                if (_8988)\n                {\n                    _8994 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8994 = _8987;\n                }\n                float _8995;\n                if (_8994)\n                {\n                    _8995 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _8995 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _8979, 80.0));\n                }\n                bool _9022;\n                if (_8988)\n                {\n                    _9022 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9022 = _8987;\n                }\n                float _9023;\n                if (_9022)\n                {\n                    _9023 = fa_mesh_fs_params[8].y * _8979;\n                }\n                else\n                {\n                    _9023 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8979, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9048 = _8984 <= 0.0;\n                bool _9055;\n                if (!_9048)\n                {\n                    _9055 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9055 = _9048;\n                }\n                float _9056;\n                if (_9055)\n                {\n                    _9056 = fa_mesh_fs_params[8].y * _8984;\n                }\n                else\n                {\n                    _9056 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8984, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9083;\n                if (abs(_8974) < 0.001000000047497451305389404296875)\n                {\n                    _9083 = _8995;\n                }\n                else\n                {\n                    _9083 = (_9056 - _9023) / _8974;\n                }\n                tau += (_8905 * max(_9083, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_8893 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_25 = result;\n        vec3 _9153 = fa_retro_depth(param_25);\n        result = _9153;\n    }\n    fa_frag_color = vec4(result, _9206);\n}\n\n",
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
            "inst_name": "_569",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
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
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    vec4 _274 = (_1020 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _963 = i.world_normal;\n    vec2 _986 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = fa_mesh_fs_params[20].x;\n    float _969 = fa_mesh_fs_params[20].y;\n    float _972 = fa_mesh_fs_params[20].z;\n    float _971 = fa_mesh_fs_params[21].w;\n    float _974 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _963, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _968, _969, fa_mesh_fs_params[21].xyz, _971, _972, fa_mesh_fs_params[20].w, _974, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _986);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _834 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
    }
  }
}
