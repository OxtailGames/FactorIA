{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6045[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 9) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7503;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7503 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7503 = uv;\n    }\n    return _7503;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1604 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1611;\n    if (!_1604)\n    {\n        _1611 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1611 = _1604;\n    }\n    bool _1619;\n    if (!_1611)\n    {\n        _1619 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1619 = _1611;\n    }\n    bool _1626;\n    if (!_1619)\n    {\n        _1626 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1626 = _1619;\n    }\n    bool _1633;\n    if (!_1626)\n    {\n        _1633 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1633 = _1626;\n    }\n    if (_1633)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1643 = vec4(world_pos, 1.0);\n    float _1649 = dot(fa_mesh_fs_params[16], _1643);\n    if (!(_1649 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1671 = vec2(dot(fa_mesh_fs_params[14], _1643), dot(fa_mesh_fs_params[15], _1643)) / vec2(_1649);\n    int _1675 = int(fa_mesh_fs_params[18].x);\n    int _1679 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1679) + clamp(int(floor(((_1671.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1679 - 1)) * _1675)) + clamp(int(floor(((_1671.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1675 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1755 = fa_cluster_texel(param);\n    return ivec2(int(_1755.x), int(_1755.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7035 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7038 = fwidth(_7035);\n    bool _7041 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7048;\n    if (!_7041)\n    {\n        _7048 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7048 = _7041;\n    }\n    if (_7048)\n    {\n        fa_rt_slope = min(1.5 * _7038, 0.100000001490116119384765625 * _7035);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7063 = fa_cluster_lookup(param);\n    fa_cl_slot = _7063.x;\n    fa_cl_local = _7063.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7487 = fa_linear_to_srgb(param);\n        c = _7487;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7495 = fa_srgb_to_linear(param_1);\n            c = _7495;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _458;\n    if (i.front_facing)\n    {\n        _458 = i.world_normal;\n    }\n    else\n    {\n        _458 = -i.world_normal;\n    }\n    vec3 _482 = normalize(i.world_tangent.xyz - (_458 * dot(_458, i.world_tangent.xyz)));\n    vec3 _510 = normalize(((_482 * m.x) + ((cross(_458, _482) * i.world_tangent.w) * m.y)) + (_458 * m.z));\n    vec3 _513;\n    if (i.front_facing)\n    {\n        _513 = _510;\n    }\n    else\n    {\n        _513 = -_510;\n    }\n    return _513;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7649 = fa_tex_fix(param_2, param_3);\n    vec4 _9825 = base_t;\n    _9825.x = _7649.x;\n    _9825.y = _7649.y;\n    _9825.z = _7649.z;\n    base_t = _9825;\n    vec4 _7663 = (_9825 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _9533 = i.world_normal;\n    vec2 _9556 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7698 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7698 * 2.0) - vec3(1.0);\n        bool _7705 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7712;\n        if (_7705)\n        {\n            _7712 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7712 = _7705;\n        }\n        if (_7712)\n        {\n            _9556 = m.xy;\n        }\n        else\n        {\n            vec3 _7721 = m;\n            vec2 _7723 = _7721.xy * fa_mesh_fs_params[6].x;\n            vec3 _9833 = _7721;\n            _9833.x = _7723.x;\n            _9833.y = _7723.y;\n            m = _9833;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _9833;\n            _9533 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7753 = fa_tex_fix(param_12, param_13);\n    vec4 _9836 = mrt;\n    _9836.x = _7753.x;\n    _9836.y = _7753.y;\n    _9836.z = _7753.z;\n    mrt = _9836;\n    vec4 _7783 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7783.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7794 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7826 = fa_tex_fix(param_20, param_21);\n    float _9538 = fa_mesh_fs_params[20].x;\n    float _9539 = fa_mesh_fs_params[20].y;\n    float _9542 = fa_mesh_fs_params[20].z;\n    float _9541 = fa_mesh_fs_params[21].w;\n    float _9544 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _9538 *= _7794.y;\n            _9539 *= _7794.z;\n            _9541 *= _7783.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _9542 *= mrt.x;\n            _9544 *= mrt.w;\n        }\n    }\n    return Surface(_7663.xyz, _7663.w, _9533, clamp(fa_mesh_fs_params[5].x * _7753.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7753.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7794.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7826), _9538, _9539, fa_mesh_fs_params[21].xyz, _9541, _9542, fa_mesh_fs_params[20].w, _9544, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _9556);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1835 = rect.zw - rect.xy;\n    vec2 _1839 = _1835 * atlas;\n    vec2 _1843 = ddx * _1839;\n    vec2 _1847 = ddy * _1839;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1835), clamp(0.5 * log2(max(max(dot(_1843, _1843), dot(_1847, _1847)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1880 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1887;\n    if (!_1880)\n    {\n        _1887 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1887 = _1880;\n    }\n    if (_1887)\n    {\n        return;\n    }\n    vec3 _1893 = dFdx(world_pos);\n    vec3 _1896 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1900 = fa_cluster_texel(param);\n    int _1904 = int(_1900.w);\n    if (_1904 < 1)\n    {\n        return;\n    }\n    int _1914 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1914;\n    vec4 _1918 = fa_light_texel(param_1);\n    vec2 _1921 = _1918.yz;\n    int _1925 = int(_1918.w);\n    int param_2 = _1914 + 1;\n    vec4 _1930 = fa_light_texel(param_2);\n    float _1931 = _1930.x;\n    int _1937 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1941 = int(_1900.z);\n    vec3 _2206;\n    for (int k = 0; k < _1904; k++)\n    {\n        int _1954 = _1941 + k;\n        int param_3 = _1925 + (_1954 >> 2);\n        int _1971 = (_1914 + 2) + (int(fa_light_texel(param_3)[_1954 & 3]) * 7);\n        int param_4 = _1971 + 6;\n        vec4 _1976 = fa_light_texel(param_4);\n        if (((int(_1976.w + 0.5) >> _1937) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1971;\n        vec4 _1991 = fa_light_texel(param_5);\n        int param_6 = _1971 + 1;\n        vec4 _1996 = fa_light_texel(param_6);\n        int param_7 = _1971 + 2;\n        vec4 _2001 = fa_light_texel(param_7);\n        vec3 _2004 = _1991.xyz;\n        float _2009 = dot(_2004, world_pos) + _1991.w;\n        vec3 _2011 = _1996.xyz;\n        float _2016 = dot(_2011, world_pos) + _1996.w;\n        vec3 _2018 = _2001.xyz;\n        float _2023 = dot(_2018, world_pos) + _2001.w;\n        bool _2028 = abs(_2009) > 0.5;\n        bool _2036;\n        if (!_2028)\n        {\n            _2036 = abs(_2016) > 0.5;\n        }\n        else\n        {\n            _2036 = _2028;\n        }\n        bool _2044;\n        if (!_2036)\n        {\n            _2044 = abs(_2023) > 0.5;\n        }\n        else\n        {\n            _2044 = _2036;\n        }\n        if (_2044)\n        {\n            continue;\n        }\n        float _2059 = clamp(dot(geo_normal, normalize(_2018)) * _1976.z, 0.0, 1.0);\n        if (_2059 <= 0.0)\n        {\n            continue;\n        }\n        float _2079 = (clamp((0.5 - abs(_2023)) * 10.0, 0.0, 1.0) * _2059) * _1976.x;\n        vec2 _2087 = vec2(_2009 + 0.5, 0.5 - _2016);\n        vec2 _2097 = vec2(dot(_2004, _1893), dot(_2011, _1893));\n        vec2 _2107 = vec2(dot(_2004, _1896), dot(_2011, _1896));\n        int param_8 = _1971 + 5;\n        vec4 _2112 = fa_light_texel(param_8);\n        int param_9 = _1971 + 3;\n        vec4 _2117 = fa_light_texel(param_9);\n        int param_10 = _1971 + 4;\n        vec4 _2122 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2112.xyz;\n        bool _2132 = _2117.z > _2117.x;\n        if (_2132)\n        {\n            vec4 param_11 = _2117;\n            vec2 param_12 = _2087;\n            vec2 param_13 = _1921;\n            vec2 param_14 = _2097;\n            vec2 param_15 = _2107;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1931 > 0.5) && (_1931 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2158 = fa_dc_to_linear(param_16);\n                vec4 _9634 = tx;\n                _9634.x = _2158.x;\n                _9634.y = _2158.y;\n                _9634.z = _2158.z;\n                tx = _9634;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2079 * tex_a) * _2112.w, 0.0, 1.0)));\n        if (_2122.z > _2122.x)\n        {\n            vec4 param_17 = _2122;\n            vec2 param_18 = _2087;\n            vec2 param_19 = _1921;\n            vec2 param_20 = _2097;\n            vec2 param_21 = _2107;\n            vec4 _2202 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1931 > 1.5)\n            {\n                vec3 param_22 = _2202.xyz;\n                vec3 _2212 = fa_dc_to_srgb(param_22);\n                _2206 = _2212;\n            }\n            else\n            {\n                _2206 = _2202.xyz;\n            }\n            vec3 _2221 = (_2206 * 2.0) - vec3(1.0);\n            vec2 _2226 = _2221.xy * _1976.y;\n            vec3 _2248 = (normalize(_2004) * _2226.x) + (normalize(_2011) * _2226.y);\n            vec3 _2251 = normalize(normal);\n            normal = normalize(mix(_2251, normalize((_2251 * max(_2221.z, 0.0500000007450580596923828125)) + (_2248 - (_2251 * dot(_2251, _2248)))), vec3(clamp(_2079 * (_2132 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8157 = ix < org.x;\n    bool _8166;\n    if (!_8157)\n    {\n        _8166 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8166 = _8157;\n    }\n    bool _8174;\n    if (!_8166)\n    {\n        _8174 = iz < org.y;\n    }\n    else\n    {\n        _8174 = _8166;\n    }\n    bool _8183;\n    if (!_8174)\n    {\n        _8183 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8183 = _8174;\n    }\n    if (_8183)\n    {\n        return 0.0;\n    }\n    int _8193 = ((ix & 31) * 32) + (iz & 31);\n    int _8198 = base + (_8193 >> 2);\n    vec4 _8209 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8198 & 1023, _8198 >> 10), 0);\n    int _8212 = _8193 & 3;\n    float _8216;\n    if (_8212 == 0)\n    {\n        _8216 = _8209.x;\n    }\n    else\n    {\n        float _8224;\n        if (_8212 == 1)\n        {\n            _8224 = _8209.y;\n        }\n        else\n        {\n            float _8232;\n            if (_8212 == 2)\n            {\n                _8232 = _8209.z;\n            }\n            else\n            {\n                _8232 = _8209.w;\n            }\n            _8224 = _8232;\n        }\n        _8216 = _8224;\n    }\n    return float(y < (_8216 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8262 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8267 = _8262.xz - vec2(0.5);\n    vec2 _8270 = floor(_8267);\n    vec2 _8274 = _8267 - _8270;\n    int _8278 = int(_8270.x);\n    int _8282 = int(_8270.y);\n    int _8286 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8294 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8278;\n    int param_1 = _8282;\n    float _8302 = _8262.y;\n    float param_2 = _8302;\n    int param_3 = _8286;\n    ivec2 param_4 = _8294;\n    int _8310 = _8278 + 1;\n    int param_5 = _8310;\n    int param_6 = _8282;\n    float param_7 = _8302;\n    int param_8 = _8286;\n    ivec2 param_9 = _8294;\n    int _8324 = _8282 + 1;\n    int param_10 = _8278;\n    int param_11 = _8324;\n    float param_12 = _8302;\n    int param_13 = _8286;\n    ivec2 param_14 = _8294;\n    int param_15 = _8310;\n    int param_16 = _8324;\n    float param_17 = _8302;\n    int param_18 = _8286;\n    ivec2 param_19 = _8294;\n    float _8354 = _8274.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8354), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8354), _8274.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7944 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7954 = _7944 + vec3(dot(_7944, _7944.yzx + vec3(33.3300018310546875)));\n    return fract((_7954.x + _7954.y) * _7954.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7968 = floor(p);\n    vec2 _7971 = fract(p);\n    vec2 _7979 = (_7971 * _7971) * (vec2(3.0) - (_7971 * 2.0));\n    vec2 _7984 = mod(_7968, vec2(period));\n    vec2 _7991 = mod(_7968 + vec2(1.0), vec2(period));\n    vec2 param = _7984;\n    vec2 param_1 = vec2(_7991.x, _7984.y);\n    float _8003 = _7979.x;\n    vec2 param_2 = vec2(_7984.x, _7991.y);\n    vec2 param_3 = _7991;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8003), mix(fa_hash21(param_2), fa_hash21(param_3), _8003), _7979.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8046 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8046 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8054 = xz * 3.0;\n    vec2 _8060 = mod(floor(_8054), vec2(3840.0));\n    vec2 param = _8060 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8078 = fract(_8054) - vec2(0.5);\n    vec2 param_1 = _8060 + vec2(3.0);\n    vec2 param_2 = _8060 + vec2(29.0);\n    vec2 _8096 = _8078 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8060 + vec2(17.0);\n    float _8108 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8111 = length(_8096);\n    float _8116 = _8111 - (_8108 * 0.3499999940395355224609375);\n    return (_8096 / vec2(max(_8111, 9.9999997473787516355514526367188e-05))) * ((sin(_8116 * 70.0) * (((1.0 - _8108) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8116)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8078.x), abs(_8078.y))))) * _8046);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8370 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8370;\n    float _8374 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8374;\n    float _8378 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8378;\n    if (((_8370 <= 0.0) && (_8374 <= 0.0)) && (_8378 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8396 = 1.0 - fa_shelter(param);\n    float _8398 = wet;\n    float _8399 = _8398 * _8396;\n    wet = _8399;\n    float _8401 = snow;\n    float _8402 = _8401 * _8396;\n    snow = _8402;\n    float _8404 = pud;\n    float _8405 = _8404 * _8396;\n    pud = _8405;\n    if (((_8399 <= 0.0) && (_8402 <= 0.0)) && (_8405 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8420 = s.normal;\n    float _8424 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8420).y);\n    float _8427 = s.metallic;\n    float _8429 = 1.0 - clamp(_8427, 0.0, 1.0);\n    float _8433 = 1.0 - _8424;\n    float _8434 = wet * _8433;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8434) * _8429));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8434);\n    float _8457 = (0.300000011920928955078125 * _8434) * _8429;\n    if (_8457 > s.clearcoat)\n    {\n        s.clearcoat = _8457;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8470;\n    if (pud > 0.0)\n    {\n        _8470 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8470 = 0.0;\n    }\n    if (_8470 > 0.0)\n    {\n        vec2 _8488 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8488 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8488 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8522 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8470) * _8433;\n        if (_8522 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8522));\n            float _8537 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8537 > 0.0)\n            {\n                vec2 param_5 = _8488;\n                float param_6 = _8537;\n                float param_7 = fa_footprint;\n                vec2 _8549 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8549.x, 0.0, _8549.y) * _8522);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8522));\n            s.metallic *= (1.0 - _8522);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8522);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8522);\n            s.clearcoat = max(s.clearcoat, _8522);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8424 * 0.949999988079071044921875));\n    s.metallic *= _8433;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8424);\n    s.clearcoat *= _8433;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7006;\n    if (fa_lm.z > 0.5)\n    {\n        _7006 = 0.0;\n    }\n    else\n    {\n        _7006 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7016 = _7006 < 1.0;\n    bool _7022;\n    if (_7016)\n    {\n        int param = li;\n        _7022 = fa_light_baked(param);\n    }\n    else\n    {\n        _7022 = _7016;\n    }\n    return _7022 ? _7006 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _830 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _843 = (c - (ru * hx)) - p;\n        vec3 _849 = ru * (2.0 * hx);\n        float _855 = max(dot(_849, _849), 9.9999999392252902907785028219223e-09);\n        float _859 = dot(_843, _849);\n        float t = clamp((-_859) / _855, 0.0, 1.0);\n        if (_830)\n        {\n            float _874 = dot(r, _849);\n            float _880 = _855 - (_874 * _874);\n            if (abs(_880) > (9.9999997473787516355514526367188e-06 * _855))\n            {\n                t = clamp(((dot(r, _843) * _874) - _859) / _880, 0.0, 1.0);\n            }\n        }\n        return (p + _843) + (_849 * t);\n    }\n    vec3 q = p;\n    float _912 = dot(r, axis);\n    bool _920;\n    if (_830)\n    {\n        _920 = abs(_912) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _920 = _830;\n    }\n    if (_920)\n    {\n        float _930 = dot(c - p, axis) / _912;\n        if (_930 > 0.0)\n        {\n            q = p + (r * _930);\n        }\n    }\n    vec3 _943 = q - c;\n    vec2 xy = vec2(dot(_943, ru), dot(_943, uu));\n    if (shape > 0.5)\n    {\n        float _958 = length(xy);\n        if (_958 > hx)\n        {\n            xy *= (hx / _958);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _750 = dot(d, right);\n    float _754 = dot(d, up);\n    float _765;\n    if (((_750 * _750) + (_754 * _754)) > 1.0000000133514319600180897396058e-10)\n    {\n        _765 = atan(_754, _750) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _765 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_765 - floor(_765)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _525 = abs(d);\n    float _527 = _525.x;\n    float _529 = _525.y;\n    bool _530 = _527 >= _529;\n    bool _538;\n    if (_530)\n    {\n        _538 = _527 >= _525.z;\n    }\n    else\n    {\n        _538 = _530;\n    }\n    int _539;\n    if (_538)\n    {\n        _539 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _553;\n        if (_529 >= _525.z)\n        {\n            _553 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _553 = (d.z > 0.0) ? 4 : 5;\n        }\n        _539 = _553;\n    }\n    return _539;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _996 = fa_light_base(param);\n    bool _1000 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _996;\n    vec4 _1004 = fa_light_texel(param_1);\n    int param_2 = _996 + 1;\n    vec4 _1009 = fa_light_texel(param_2);\n    float _1012 = _1009.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1024 = _1000 && (_1012 > 2.5);\n    fa_light_is_area = _1024;\n    bool _1026 = _1012 < 0.5;\n    vec3 l;\n    if (_1026)\n    {\n        l = normalize(_1004.xyz);\n        if (_1000)\n        {\n            int param_3 = _996 + 6;\n            vec4 _1040 = fa_light_texel(param_3);\n            if (_1040.z > 0.5)\n            {\n                int param_4 = _996 + 4;\n                vec4 _1050 = fa_light_texel(param_4);\n                int param_5 = _996 + 5;\n                vec4 _1055 = fa_light_texel(param_5);\n                vec2 param_6 = _1040.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1050.xyz) * _1050.w, (-dot(world_pos, _1055.xyz)) * _1055.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1085 = _1004.xyz;\n        vec3 _1087 = _1085 - world_pos;\n        vec3 to_light = _1087;\n        float _1090 = length(_1087);\n        float reach = _1090;\n        bool front = true;\n        if (_1024)\n        {\n            int param_8 = _996 + 7;\n            reach = max(_1090 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _996 + 4;\n            vec4 _1114 = fa_light_texel(param_9);\n            int param_10 = _996 + 5;\n            vec4 _1119 = fa_light_texel(param_10);\n            int param_11 = _996 + 6;\n            vec4 _1124 = fa_light_texel(param_11);\n            float _1125 = _1124.w;\n            int param_12 = _996 + 2;\n            vec3 _1132 = normalize(fa_light_texel(param_12).xyz);\n            bool _1134 = _1125 > 1.5;\n            bool _1142;\n            if (!_1134)\n            {\n                _1142 = dot(_1132, to_light) < 0.0;\n            }\n            else\n            {\n                _1142 = _1134;\n            }\n            front = _1142;\n            vec3 r = vec3(0.0);\n            bool _1149 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1160;\n            if (_1149)\n            {\n                _1160 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1160 = _1149;\n            }\n            vec4 _1161;\n            if (_1160)\n            {\n                _1161 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1161 = fa_mesh_fs_params[0];\n            }\n            vec3 _1174 = _1161.xyz - world_pos;\n            bool _1178 = dot(n, n) > 0.5;\n            bool _1186;\n            if (_1178)\n            {\n                _1186 = dot(_1174, _1174) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1186 = _1178;\n            }\n            if (_1186)\n            {\n                r = reflect(-normalize(_1174), normalize(n));\n            }\n            vec3 param_13 = _1085;\n            vec3 param_14 = _1132;\n            vec3 param_15 = _1114.xyz;\n            vec3 param_16 = _1119.xyz;\n            float param_17 = _1114.w;\n            float param_18 = _1119.w;\n            float param_19 = _1125;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1222 = length(to_light);\n        dist = _1222;\n        l = to_light / vec3(max(_1222, 9.9999997473787516355514526367188e-05));\n        float _1236 = reach / max(_1004.w, 0.001000000047497451305389404296875);\n        float _1242 = clamp(1.0 - (_1236 * _1236), 0.0, 1.0);\n        float _1244;\n        if (front)\n        {\n            _1244 = _1242 * _1242;\n        }\n        else\n        {\n            _1244 = 0.0;\n        }\n        atten = _1244;\n        bool _1255 = _1012 < 2.5;\n        if ((_1012 > 1.5) && _1255)\n        {\n            int param_22 = _996 + 2;\n            vec4 _1263 = fa_light_texel(param_22);\n            float _1273 = _1263.w;\n            int param_23 = _996 + 3;\n            vec4 _1278 = fa_light_texel(param_23);\n            float _1279 = _1278.x;\n            float cos_inner = _1279;\n            if (_1279 > 1.5)\n            {\n                cos_inner = mix(_1273, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1273, cos_inner, dot(-l, normalize(_1263.xyz)));\n        }\n        if (_1000 && (_1012 < 1.5))\n        {\n            int param_24 = _996 + 6;\n            vec4 _1303 = fa_light_texel(param_24);\n            if (_1303.z > 0.5)\n            {\n                vec3 _1311 = -to_light;\n                int param_25 = _996 + 4;\n                int param_26 = _996 + 5;\n                vec3 _1325 = fa_light_texel(param_25).xyz;\n                vec3 _1329 = fa_light_texel(param_26).xyz;\n                vec3 _1338 = vec3(dot(_1311, _1325), dot(_1311, _1329), dot(_1311, cross(_1325, _1329)));\n                vec3 param_27 = _1338;\n                int _1342 = fa_cube_face(param_27);\n                int param_28 = _1342;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1369 = vec2(dot(_1338, cross(param_29, param_30)), dot(_1338, param_30)) / vec2(max(dot(_1338, param_29), 9.9999997473787516355514526367188e-05));\n                int _1373 = _1342 / 3;\n                vec2 param_31 = _1303.xy + (vec2(float(_1342 - (_1373 * 3)), float(_1373)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1369.x), 0.5 - (0.5 * _1369.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _996 + 7;\n            vec4 _1403 = fa_light_texel(param_33);\n            if (_1403.z > 0.5)\n            {\n                int param_34 = _996 + 2;\n                int param_35 = _996 + 4;\n                int param_36 = _996 + 5;\n                vec2 param_37 = _1403.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1000 && _1255)\n            {\n                int param_42 = _996 + 6;\n                vec4 _1450 = fa_light_texel(param_42);\n                int param_43 = _996 + 7;\n                vec4 _1455 = fa_light_texel(param_43);\n                bool _1458 = _1450.z > 0.5;\n                bool _1465;\n                if (!_1458)\n                {\n                    _1465 = _1455.z > 0.5;\n                }\n                else\n                {\n                    _1465 = _1458;\n                }\n                if (_1465)\n                {\n                    int param_44 = _996 + 2;\n                    vec4 _1472 = fa_light_texel(param_44);\n                    vec3 _1476 = normalize(_1472.xyz);\n                    int param_45 = _996 + 4;\n                    vec4 _1481 = fa_light_texel(param_45);\n                    int param_46 = _996 + 5;\n                    vec4 _1486 = fa_light_texel(param_46);\n                    if (_1458)\n                    {\n                        vec3 _1494 = -to_light;\n                        float _1501 = _1472.w;\n                        float _1517 = 0.5 / max(dot(_1494, _1476) * (sqrt(max(1.0 - (_1501 * _1501), 0.0)) / max(_1501, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1450.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1494, _1481.xyz) * _1517), 0.5 - (dot(_1494, _1486.xyz) * _1517));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1455.z > 0.5)\n                    {\n                        vec2 param_49 = _1455.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1476;\n                        vec3 param_52 = _1481.xyz;\n                        vec3 param_53 = _1486.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _9304 = _1009.xyz * atten;\n    if (_1000)\n    {\n        _9304 *= fa_light_tint;\n    }\n    int _1586;\n    if (_1026)\n    {\n        _1586 = 0;\n    }\n    else\n    {\n        _1586 = ((_1012 > 1.5) && (_1012 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _9304, atten, 1.0, dist, _1586);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7310 = n < 0;\n    bool _7317;\n    if (!_7310)\n    {\n        _7317 = n >= fa_light_count();\n    }\n    else\n    {\n        _7317 = _7310;\n    }\n    if (_7317)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7325 = fa_cl_light(param);\n    int param_1 = _7325;\n    float _7329 = fa_baked_keep(param_1);\n    if (_7329 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7325;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7345 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7345.direction, _7345.color * _7329, _7345.attenuation * _7329, _7345.shadow, _7345._distance, _7345.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4947 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4950 = _4947.w > 0.5;\n    bool _4960;\n    if (_4950)\n    {\n        _4960 = abs(d - _4947.x) <= tol;\n    }\n    else\n    {\n        _4960 = _4950;\n    }\n    if (_4960)\n    {\n        best = min(best, mod(floor(_4947.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3177 = int(face.y + 0.5);\n    int _3188 = 32 >> _3177;\n    int _3191 = 32 >> ((want < _3177) ? _3177 : want);\n    int n = _3191;\n    vec2 _3203 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3215 = ivec2(clamp(floor(_3203 * float(_3191)), vec2(0.0), vec2(float(_3191 - 1))));\n    ivec2 page = _3215;\n    int _3233 = (((((_3188 * _3188) - (_3191 * _3191)) * 4) / 3) + (_3215.y * _3191)) + _3215.x;\n    int param = int(face.x + 0.5) + (_3233 >> 2);\n    vec4 _3243 = fa_light_texel(param);\n    int _3246 = _3233 & 3;\n    float _3250;\n    if (_3246 == 0)\n    {\n        _3250 = _3243.x;\n    }\n    else\n    {\n        float _3258;\n        if (_3246 == 1)\n        {\n            _3258 = _3243.y;\n        }\n        else\n        {\n            float _3266;\n            if (_3246 == 2)\n            {\n                _3266 = _3243.z;\n            }\n            else\n            {\n                _3266 = _3243.w;\n            }\n            _3258 = _3266;\n        }\n        _3250 = _3258;\n    }\n    if (_3250 < 0.5)\n    {\n        return -1;\n    }\n    int _3285 = int(_3250 + 0.5);\n    int _3289 = (_3285 >> 14) & 15;\n    int _3291 = 32 >> _3289;\n    n = _3291;\n    float _3294 = float(_3291);\n    page = ivec2(clamp(floor(_3203 * _3294), vec2(0.0), vec2(float(_3291 - 1))));\n    int _3306 = (_3285 & 16383) - 1;\n    int _3311 = int(fa_shadows[44].w + 0.5);\n    float _3322 = ((2.0 * face.z) * q.z) / (_3294 * 128.0);\n    float _3327;\n    if (biases.y > 0.0)\n    {\n        _3327 = biases.y;\n    }\n    else\n    {\n        _3327 = 1.5 * _3322;\n    }\n    vec3 _3341 = q + (dq * _3327);\n    float _3349 = _3341.z;\n    int _3369 = _3306 / _3311;\n    vec2 _3379 = vec2(float(_3306 - (_3369 * _3311)), float(_3369)) * 136.0;\n    uv = ((_3379 + vec2(4.0)) + clamp(((((_3341.xy / vec2((2.0 * face.z) * max(_3349, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3379 + vec2(0.5)) / fa_shadows[46].xy, (_3379 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3409;\n    if (biases.x > 0.0)\n    {\n        _3409 = biases.x;\n    }\n    else\n    {\n        _3409 = 1.5 * _3322;\n    }\n    z = vec4(_3349 - (_3409 * (1.0 + (0.5 * biases.z))), _3322, (_3322 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3285 >> 18);\n    return _3289;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2389 = fa_shadow_depth(param, param_1);\n    float _2393;\n    if (conv.x < 0.5)\n    {\n        _2393 = _2389;\n    }\n    else\n    {\n        _2393 = (conv.y * conv.z) / (conv.z - (_2389 * (conv.z - conv.y)));\n    }\n    return _2393;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2291;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2291 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2291 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2291, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2439 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2445 = vec2(cos(_2439), sin(_2439));\n    vec2 dir = _2445;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2454;\n        if (k < 0.0)\n        {\n            _2454 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2454 = k;\n        }\n        float _2477 = clamp((_2454 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2495 = sqrt((float(i) + 0.5) * 0.0625) * _2477;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2495));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2509 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2509 < (zr - (_2495 * plane)))\n            {\n                sum += _2509;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2537 = sum / cnt;\n        float _2547;\n        if (k < 0.0)\n        {\n            _2547 = (-k) / max(_2537, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2547 = k;\n        }\n        fa_shadow_want = ((max(zr - _2537, 0.0) * unit) * _2547) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2445;\n    }\n    float lit = 0.0;\n    int _2581 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2581; i_1++)\n    {\n        float _2600 = sqrt((float(i_1) + 0.5) / float(_2581)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2600));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2600 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2581);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3443 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3450;\n    if (!_3443)\n    {\n        _3450 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3450 = _3443;\n    }\n    if (_3450)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3463 = fa_light_texel(param);\n    float _3464 = _3463.x;\n    if (_3464 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3473 = int(_3464 + 0.5);\n    int param_1 = _3473;\n    vec4 _3477 = fa_light_texel(param_1);\n    int param_2 = _3473 + 1;\n    vec4 _3482 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3485 = _3477.y;\n    if (_3485 > 0.0)\n    {\n        float _3502 = 1.0 - smoothstep(0.75 * _3485, _3485, length(world - fa_shadows[27].xyz));\n        fade = _3502;\n        if (_3502 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3510 = _3477.x;\n    bool _3511 = _3510 > 2.5;\n    int face = 0;\n    bool _3515 = _3510 > 3.5;\n    bool _3527;\n    if (!_3515)\n    {\n        bool _3520 = !_3511;\n        bool _3526;\n        if (_3520)\n        {\n            _3526 = _3510 > 1.5;\n        }\n        else\n        {\n            _3526 = _3520;\n        }\n        _3527 = _3526;\n    }\n    else\n    {\n        _3527 = _3515;\n    }\n    if (_3527)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3541 = clamp(dot(n, l), 0.0, 1.0);\n    float _3547 = sqrt(1.0 - (_3541 * _3541));\n    int _3552 = int(_3477.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3511)\n    {\n        int param_4 = _3473 + 2;\n        vec4 _3571 = fa_light_texel(param_4);\n        int param_5 = (_3473 + 3) + face;\n        vec4 _3578 = fa_light_texel(param_5);\n        if (_3578.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3589 = world - lpos;\n        vec3 axis;\n        if (_3515)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3589;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3547;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3473 + 4;\n            vec3 _3619 = fa_light_texel(param_12).xyz;\n            int param_13 = _3473 + 5;\n            vec3 _3625 = fa_light_texel(param_13).xyz;\n            int param_14 = _3473 + 6;\n            vec3 _3631 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3589, _3619), dot(_3589, _3625), dot(_3589, _3631));\n            vec3 _3651 = vec3(dot(n, _3619), dot(n, _3625), dot(n, _3631));\n            axis = _3651;\n            dq = _3651 * _3547;\n        }\n        planes = _3571.xy;\n        bool _3661 = q.z < _3571.x;\n        bool _3670;\n        if (!_3661)\n        {\n            _3670 = q.z > planes.y;\n        }\n        else\n        {\n            _3670 = _3661;\n        }\n        bool _3683;\n        if (!_3670)\n        {\n            _3683 = abs(q.x) > (_3571.w * q.z);\n        }\n        else\n        {\n            _3683 = _3670;\n        }\n        bool _3696;\n        if (!_3683)\n        {\n            _3696 = abs(q.y) > (_3571.w * q.z);\n        }\n        else\n        {\n            _3696 = _3683;\n        }\n        if (_3696)\n        {\n            return 1.0;\n        }\n        float _3703 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3482.xy, min(sqrt(1.0 - (_3703 * _3703)) / max(abs(dot(n, _3589)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3578.xy, _3571.w, 0.0);\n        int _3776 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3571.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3482.z)), int(_3578.z + 0.5), 5);\n        own = _3776;\n        bool _3781 = (_3552 == 2) && (_3776 < 5);\n        wide = _3781;\n        tries = _3781 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3790 = (_3473 + 2) + (face * 6);\n        int param_15 = _3790;\n        int param_16 = _3790 + 1;\n        int param_17 = _3790 + 3;\n        vec4 _3804 = fa_light_texel(param_17);\n        int param_18 = _3790 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3790 + 5;\n        vec4 _3813 = fa_light_texel(param_19);\n        float _3825 = _3813.x * max(dot(_3804, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3842 = clamp(dot(n, _3804.xyz), -1.0, 1.0);\n        float _3861 = min(sqrt(1.0 - (_3842 * _3842)) / max(abs(dot(n, world - lpos)) / max(dot(_3804, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3864 = _3482.y;\n        float _3866;\n        if (_3864 > 0.0)\n        {\n            _3866 = _3864;\n        }\n        else\n        {\n            _3866 = 1.5 * _3825;\n        }\n        vec4 _3886 = vec4(world + (n * (_3866 * _3547)), 1.0);\n        float _3890 = dot(_3804, _3886);\n        if (_3890 < _3813.y)\n        {\n            return 1.0;\n        }\n        vec2 _3907 = vec2(dot(fa_light_texel(param_15), _3886), dot(fa_light_texel(param_16), _3886)) / vec2(_3890);\n        uv = _3907;\n        bool _3912 = _3907.x < rect.x;\n        bool _3921;\n        if (!_3912)\n        {\n            _3921 = uv.x > rect.z;\n        }\n        else\n        {\n            _3921 = _3912;\n        }\n        bool _3930;\n        if (!_3921)\n        {\n            _3930 = uv.y < rect.y;\n        }\n        else\n        {\n            _3930 = _3921;\n        }\n        bool _3939;\n        if (!_3930)\n        {\n            _3939 = uv.y > rect.w;\n        }\n        else\n        {\n            _3939 = _3930;\n        }\n        if (_3939)\n        {\n            return 1.0;\n        }\n        float _3945 = _3482.x;\n        float _3947;\n        if (_3945 > 0.0)\n        {\n            _3947 = _3945;\n        }\n        else\n        {\n            _3947 = 1.5 * _3825;\n        }\n        z = vec4(_3890 - (_3947 * (1.0 + (0.5 * _3861))), _3825, (_3825 * min(_3861, 3.0)) * 0.5, 0.0);\n        planes = _3813.yz;\n    }\n    float s = -1.0;\n    int _3987;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4019;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3511)\n        {\n            if (wide)\n            {\n                _3987 = min((own + 2), 5);\n            }\n            else\n            {\n                _3987 = own;\n            }\n            int param_20 = _3987;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4008 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4008;\n            if (_4008 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4019 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4019 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3552;\n        float param_37 = _3477.w;\n        float param_38 = _4019;\n        float _4062 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4062 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4062;\n        if (_3511)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4082;\n    if (s < 0.0)\n    {\n        _4082 = 1.0;\n    }\n    else\n    {\n        _4082 = mix(1.0, s, fade);\n    }\n    return _4082;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4980 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    bool _4992;\n    if (_4986)\n    {\n        _4992 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4992 = _4986;\n    }\n    if (_4992)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5004 = fa_light_texel(param);\n        float _5005 = _5004.z;\n        if (_5005 > 0.5)\n        {\n            traced = true;\n            float _5018 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5024 = ((0.00200000009499490261077880859375 * _5018) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5030 = vec4(world, 1.0);\n            float _5035 = dot(fa_mesh_fs_params[28], _5030);\n            if (_5035 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5052 = vec2(dot(fa_mesh_fs_params[26], _5030), dot(fa_mesh_fs_params[27], _5030)) / vec2(_5035);\n                float _5057 = (_5052.x * 0.5) + 0.5;\n                float _5061;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5061 = (_5052.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5061 = 0.5 - (_5052.y * 0.5);\n                }\n                bool _5077 = _5057 >= 0.0;\n                bool _5083;\n                if (_5077)\n                {\n                    _5083 = _5057 < 1.0;\n                }\n                else\n                {\n                    _5083 = _5077;\n                }\n                bool _5089;\n                if (_5083)\n                {\n                    _5089 = _5061 >= 0.0;\n                }\n                else\n                {\n                    _5089 = _5083;\n                }\n                bool _5095;\n                if (_5089)\n                {\n                    _5095 = _5061 < 1.0;\n                }\n                else\n                {\n                    _5095 = _5089;\n                }\n                if (_5095)\n                {\n                    ivec2 _5102 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5113 = clamp(ivec2(vec2(_5057, _5061) * fa_mesh_fs_params[24].zw), ivec2(0), _5102 - ivec2(1));\n                    float _5117;\n                    if (_5005 < 1.5)\n                    {\n                        _5117 = 1.0;\n                    }\n                    else\n                    {\n                        _5117 = (_5005 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5132 = texelFetch(fa_screen_tex_fa_shadow_smp, _5113, 0);\n                    bool _5135 = _5132.w > 0.5;\n                    bool _5145;\n                    if (_5135)\n                    {\n                        _5145 = abs(_5018 - _5132.x) <= _5024;\n                    }\n                    else\n                    {\n                        _5145 = _5135;\n                    }\n                    if (_5145)\n                    {\n                        best = mod(floor(_5132.z / _5117), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5113 + ivec2(-1);\n                        ivec2 param_2 = _5102;\n                        float param_3 = _5018;\n                        float param_4 = _5024;\n                        float param_5 = _5117;\n                        float param_6 = best;\n                        float _5170 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5170;\n                        ivec2 param_7 = _5113 + ivec2(0, -1);\n                        ivec2 param_8 = _5102;\n                        float param_9 = _5018;\n                        float param_10 = _5024;\n                        float param_11 = _5117;\n                        float param_12 = _5170;\n                        float _5185 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5185;\n                        ivec2 param_13 = _5113 + ivec2(1, -1);\n                        ivec2 param_14 = _5102;\n                        float param_15 = _5018;\n                        float param_16 = _5024;\n                        float param_17 = _5117;\n                        float param_18 = _5185;\n                        float _5200 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5200;\n                        ivec2 param_19 = _5113 + ivec2(-1, 0);\n                        ivec2 param_20 = _5102;\n                        float param_21 = _5018;\n                        float param_22 = _5024;\n                        float param_23 = _5117;\n                        float param_24 = _5200;\n                        float _5215 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5215;\n                        ivec2 param_25 = _5113 + ivec2(1, 0);\n                        ivec2 param_26 = _5102;\n                        float param_27 = _5018;\n                        float param_28 = _5024;\n                        float param_29 = _5117;\n                        float param_30 = _5215;\n                        float _5230 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5230;\n                        ivec2 param_31 = _5113 + ivec2(-1, 1);\n                        ivec2 param_32 = _5102;\n                        float param_33 = _5018;\n                        float param_34 = _5024;\n                        float param_35 = _5117;\n                        float param_36 = _5230;\n                        float _5245 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5245;\n                        ivec2 param_37 = _5113 + ivec2(0, 1);\n                        ivec2 param_38 = _5102;\n                        float param_39 = _5018;\n                        float param_40 = _5024;\n                        float param_41 = _5117;\n                        float param_42 = _5245;\n                        float _5260 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5260;\n                        ivec2 param_43 = _5113 + ivec2(1);\n                        ivec2 param_44 = _5102;\n                        float param_45 = _5018;\n                        float param_46 = _5024;\n                        float param_47 = _5117;\n                        float param_48 = _5260;\n                        float _5275 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5275;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5278 = !traced;\n    bool _5285;\n    if (!_5278)\n    {\n        _5285 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5285 = _5278;\n    }\n    if (_5285)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5298 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5298;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2330;\n    if (i == 0)\n    {\n        _2330 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2348;\n        if (i == 1)\n        {\n            _2348 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2356;\n            if (i == 2)\n            {\n                _2356 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2356 = fa_shadows[24].w;\n            }\n            _2348 = _2356;\n        }\n        _2330 = _2348;\n    }\n    return _2330;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2646 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2651 = clamp(dot(n, l), 0.0, 1.0);\n    float _2657 = sqrt(1.0 - (_2651 * _2651));\n    float _2665 = min(_2657 / max(_2651, 0.20000000298023223876953125), 4.0);\n    float _2670;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2670 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2670 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2695 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2670 * _2657)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2695.xy;\n    z = vec4(0.0);\n    float _2703 = _2695.x;\n    bool _2706 = _2703 < rect.x;\n    bool _2715;\n    if (!_2706)\n    {\n        _2715 = _2703 > rect.z;\n    }\n    else\n    {\n        _2715 = _2706;\n    }\n    bool _2724;\n    if (!_2715)\n    {\n        _2724 = _2695.y < rect.y;\n    }\n    else\n    {\n        _2724 = _2715;\n    }\n    bool _2733;\n    if (!_2724)\n    {\n        _2733 = _2695.y > rect.w;\n    }\n    else\n    {\n        _2733 = _2724;\n    }\n    bool _2740;\n    if (!_2733)\n    {\n        _2740 = _2695.z > 1.0;\n    }\n    else\n    {\n        _2740 = _2733;\n    }\n    if (_2740)\n    {\n        return false;\n    }\n    float _2749;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2749 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2749 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2695.z - ((_2749 * (1.0 + (0.5 * _2665))) / _2646), fa_shadows[ci * 1 + 20].x, _2646, ((fa_shadows[ci * 1 + 20].x * min(_2665, 3.0)) * 0.5) / _2646);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2799 = fa_vsm_texel(param);\n    int _2802 = entry & 3;\n    float _2805;\n    if (_2802 == 0)\n    {\n        _2805 = _2799.x;\n    }\n    else\n    {\n        float _2813;\n        if (_2802 == 1)\n        {\n            _2813 = _2799.y;\n        }\n        else\n        {\n            float _2821;\n            if (_2802 == 2)\n            {\n                _2821 = _2799.z;\n            }\n            else\n            {\n                _2821 = _2799.w;\n            }\n            _2813 = _2821;\n        }\n        _2805 = _2813;\n    }\n    return _2805;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2848 = 0.125 * exp2(float(level));\n    float _2854 = exp2(float(got - level));\n    float _2877 = _2848 * _2854;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2848)) + vec2(0.5))) / vec2(_2854)) * _2877), _2877, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2896 = 0.125 * exp2(float(level));\n    vec2 _2905 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2896));\n    float _2907 = _2905.x;\n    bool _2908 = _2907 < 0.0;\n    bool _2915;\n    if (!_2908)\n    {\n        _2915 = _2905.y < 0.0;\n    }\n    else\n    {\n        _2915 = _2908;\n    }\n    bool _2922;\n    if (!_2915)\n    {\n        _2922 = _2907 >= 64.0;\n    }\n    else\n    {\n        _2922 = _2915;\n    }\n    bool _2929;\n    if (!_2922)\n    {\n        _2929 = _2905.y >= 64.0;\n    }\n    else\n    {\n        _2929 = _2922;\n    }\n    if (_2929)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2945 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2905)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2945.y * 64) + _2945.x;\n    float _2957 = fa_vsm_entry(param, param_1);\n    if (_2957 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2969 = (int(_2957 + 0.5) >> 14) & 15;\n    if (_2969 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2969;\n        vec2 param_4 = _2905;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2957);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2905 * _2896), _2896, _2957);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3006 = int(found.w + 0.5);\n    int _3014 = (_3006 & 16383) - 1;\n    int _3020 = int(fa_shadows[44].w + 0.5);\n    float _3024 = found.z * 0.0078125;\n    float _3029;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3029 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3029 = found.z * 0.01171875;\n    }\n    float _3042 = _3029 * b.z;\n    int _3068 = _3014 / _3020;\n    vec2 _3079 = vec2(float(_3014 - (_3068 * _3020)), float(_3068)) * 136.0;\n    uv = ((_3079 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3042)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3079 + vec2(0.5)) / fa_shadows[46].xy, (_3079 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3113 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3118;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3118 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3118 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3042)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3118 * (1.0 + (0.5 * b.w))) / _3113), _3024, _3113, ((_3024 * min(b.w, 3.0)) * 0.5) / _3113);\n    fa_vsm_fresh = float(_3006 >> 18);\n    return (_3006 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4102 = int(fa_shadows[25].x + 0.5);\n    if (_4102 < 1)\n    {\n        return 1.0;\n    }\n    bool _4111 = fa_shadows[29].y > 0.5;\n    float _4121 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4124;\n    if (_4111)\n    {\n        _4124 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4102 - 1;\n        _4124 = fa_shadow_split_at(param);\n    }\n    if (_4121 > _4124)\n    {\n        return 1.0;\n    }\n    int _4146 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4111)\n    {\n        int _4163 = int(fa_shadows[45].w + 0.5);\n        float _4178 = log2(max(((fa_shadows[45].x * _4121) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4183 = clamp(int(floor(_4178)), 0, _4163);\n        own = _4183;\n        if (((fa_shadows[25].y > 0.0) && (_4178 > 0.0)) && (_4183 < _4163))\n        {\n            t = clamp((fract(_4178) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4208 = (_4146 == 2) && (own < _4163);\n        wide = _4208;\n        int _4210;\n        if (_4208)\n        {\n            _4210 = min((own + 2), _4163);\n        }\n        else\n        {\n            _4210 = own;\n        }\n        m = _4210;\n        end = _4163 + 1;\n        tries = _4163 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4226 = _4102 > 1;\n        bool _4233;\n        if (_4226)\n        {\n            _4233 = _4121 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4233 = _4226;\n        }\n        if (_4233)\n        {\n            m = 1;\n        }\n        bool _4237 = _4102 > 2;\n        bool _4244;\n        if (_4237)\n        {\n            _4244 = _4121 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4244 = _4237;\n        }\n        if (_4244)\n        {\n            m = 2;\n        }\n        bool _4248 = _4102 > 3;\n        bool _4255;\n        if (_4248)\n        {\n            _4255 = _4121 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4255 = _4248;\n        }\n        if (_4255)\n        {\n            m = 3;\n        }\n        int _4259 = min(_4102, 4);\n        end = _4259;\n        tries = _4259;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4111)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4295 = clamp(dot(n, l), 0.0, 1.0);\n        float _4301 = sqrt(1.0 - (_4295 * _4295));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4301, min(_4301 / max(_4295, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4394;\n    int _4465;\n    float _4493;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4111)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4348 = fa_vsm_page_at(param_1, param_2);\n            float _4350 = _4348.w;\n            bool _4351 = _4350 >= 0.0;\n            has = _4351;\n            none = (_4350 > (-1.5)) && (!_4351);\n            if (_4351)\n            {\n                vec4 param_3 = _4348;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4371 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4371;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4387 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4387;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4394 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4394 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4146;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4394;\n            float _4436 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4436;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4465 = end;\n            }\n            else\n            {\n                _4465 = m + 1;\n            }\n            m = _4465;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4111)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4493 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4493 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4512 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4493, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4121 - (fa_shadow_split_at(param_29) - _4512)) / _4512, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4111)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4111)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4561 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4121 - (fa_shadows[24].x - _4561)) / _4561, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4582;\n        if ((found + 1) < _4102)\n        {\n            _4582 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4582 = 1.0;\n        }\n        s = mix(s, _4582, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4754 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4760;\n    if (_4754)\n    {\n        _4760 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4760 = _4754;\n    }\n    if (_4760)\n    {\n        float _4774 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4782 = vec4(fa_world_pos, 1.0);\n        float _4788 = dot(fa_mesh_fs_params[28], _4782);\n        if (_4788 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4807 = vec2(dot(fa_mesh_fs_params[26], _4782), dot(fa_mesh_fs_params[27], _4782)) / vec2(_4788);\n            float _4812 = (_4807.x * 0.5) + 0.5;\n            float _4816;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4816 = (_4807.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4816 = 0.5 - (_4807.y * 0.5);\n            }\n            bool _4832 = _4812 >= 0.0;\n            bool _4838;\n            if (_4832)\n            {\n                _4838 = _4812 < 1.0;\n            }\n            else\n            {\n                _4838 = _4832;\n            }\n            bool _4844;\n            if (_4838)\n            {\n                _4844 = _4816 >= 0.0;\n            }\n            else\n            {\n                _4844 = _4838;\n            }\n            bool _4850;\n            if (_4844)\n            {\n                _4850 = _4816 < 1.0;\n            }\n            else\n            {\n                _4850 = _4844;\n            }\n            if (_4850)\n            {\n                vec4 _4875 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4812, _4816) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4878 = _4875.w > 0.5;\n                bool _4894;\n                if (_4878)\n                {\n                    _4894 = abs(_4774 - _4875.x) <= (((0.00200000009499490261077880859375 * _4774) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4894 = _4878;\n                }\n                if (_4894)\n                {\n                    rt_hit = true;\n                    rt_vis = _4875.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4901 = !rt_hit;\n    bool _4908;\n    if (!_4901)\n    {\n        _4908 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4908 = _4901;\n    }\n    if (_4908)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4917 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4917;\n    }\n    if (rt_hit)\n    {\n        float _4924;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4924 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4924 = rt_vis;\n        }\n        return _4924;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6733 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6740;\n    if (!_6733)\n    {\n        _6740 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6740 = _6733;\n    }\n    if (_6740)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6753 = fa_light_texel(param);\n    float _6754 = _6753.y;\n    float len = _6754;\n    if (_6754 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6764 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6772;\n    if (_6764)\n    {\n        _6772 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6772 = _6764;\n    }\n    vec4 _6773;\n    if (_6772)\n    {\n        _6773 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6773 = fa_mesh_fs_params[0];\n    }\n    float _6784 = length(world - _6773.xyz);\n    float _6793 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6784);\n    if (_6793 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6799 = len;\n    float _6802 = min(_6799, 0.89999997615814208984375 * dist);\n    len = _6802;\n    float _6807 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6784);\n    float _6812 = _6807 + (0.5 * _6802);\n    vec3 _6818 = world + (gn * _6807);\n    float _6820 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6881;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6835 = (float(k) + _6820) * 0.083333335816860198974609375;\n        vec3 _6843 = _6818 + (l * (_6835 * len));\n        vec4 _6849 = vec4(_6843, 1.0);\n        float _6854 = dot(fa_mesh_fs_params[28], _6849);\n        if (_6854 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6872 = vec2(dot(fa_mesh_fs_params[26], _6849), dot(fa_mesh_fs_params[27], _6849)) / vec2(_6854);\n        float _6876 = _6872.x * 0.5;\n        float _6877 = _6876 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6881 = (_6872.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6881 = 0.5 - (_6872.y * 0.5);\n        }\n        bool _6897 = _6877 < 0.0;\n        bool _6904;\n        if (!_6897)\n        {\n            _6904 = _6877 >= 1.0;\n        }\n        else\n        {\n            _6904 = _6897;\n        }\n        bool _6911;\n        if (!_6904)\n        {\n            _6911 = _6881 < 0.0;\n        }\n        else\n        {\n            _6911 = _6904;\n        }\n        bool _6918;\n        if (!_6911)\n        {\n            _6918 = _6881 >= 1.0;\n        }\n        else\n        {\n            _6918 = _6911;\n        }\n        if (_6918)\n        {\n            break;\n        }\n        vec4 _6942 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6877, _6881) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6942.w < 0.5)\n        {\n            continue;\n        }\n        float _6960 = (dot(fa_mesh_fs_params[29].xyz, _6843) + fa_mesh_fs_params[29].w) - _6942.x;\n        if ((_6960 > _6807) && (_6960 < _6812))\n        {\n            occ = max(occ, (1.0 - (_6835 * _6835)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6877, 0.5 - _6876), min(_6881, 1.0 - _6881))));\n        }\n    }\n    return 1.0 - (occ * _6793);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7089 = fa_baked_keep(param);\n    if (_7089 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7115 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _9485 = _7115.color;\n    float _9486 = _7115.attenuation;\n    float _9487 = _7115.shadow;\n    bool _7119 = shadow_always || fa_light_is_area;\n    bool _7126;\n    if (!_7119)\n    {\n        _7126 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7126 = _7119;\n    }\n    bool _7135;\n    if (!_7126)\n    {\n        _7135 = dot(seen, _7115.direction) > 0.0;\n    }\n    else\n    {\n        _7135 = _7126;\n    }\n    bool _7144;\n    if (!_7135)\n    {\n        _7144 = dot(coat, _7115.direction) > 0.0;\n    }\n    else\n    {\n        _7144 = _7135;\n    }\n    bool _7151;\n    if (_7144)\n    {\n        _7151 = _7115.type == 0;\n    }\n    else\n    {\n        _7151 = _7144;\n    }\n    if (_7151 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7115.direction;\n        float _7162 = fa_shadow_factor(param_5, param_6);\n        _9487 = _7162;\n        _9485 *= _7162;\n    }\n    else\n    {\n        bool _7177;\n        if (_7144)\n        {\n            _7177 = _7115.type != 0;\n        }\n        else\n        {\n            _7177 = _7144;\n        }\n        bool _7183;\n        if (_7177)\n        {\n            _7183 = _9486 > 0.0;\n        }\n        else\n        {\n            _7183 = _7177;\n        }\n        if (_7183)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7115.direction;\n            float _7202 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9487 = _7202;\n            _9485 *= _7202;\n        }\n    }\n    bool _7216;\n    if (_7144)\n    {\n        _7216 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7216 = _7144;\n    }\n    bool _7222;\n    if (_7216)\n    {\n        _7222 = _9486 > 0.0;\n    }\n    else\n    {\n        _7222 = _7216;\n    }\n    if (_7222)\n    {\n        float _7229;\n        if (_7115.type == 0)\n        {\n            _7229 = 1000000000.0;\n        }\n        else\n        {\n            _7229 = _7115._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7115.direction;\n        float param_18 = _7229;\n        float _7247 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9487 *= _7247;\n        _9485 *= _7247;\n    }\n    float _7260 = _9486;\n    float _7261 = _7260 * _7089;\n    _9486 = _7261;\n    vec3 _7265 = _9485;\n    vec3 _7266 = _7265 * _7089;\n    _9485 = _7266;\n    return LightSample(_7115.direction, _7266, _7261, _9487, _7115._distance, _7115.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7277 = n < 0;\n    bool _7284;\n    if (!_7277)\n    {\n        _7284 = n >= fa_light_count();\n    }\n    else\n    {\n        _7284 = _7277;\n    }\n    if (_7284)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7306 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7306;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5970 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5978 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5981 = int(_5970);\n    int _5984 = int(_5978);\n    float _5994 = _5978 - float(_5984);\n    int _6049 = (_5981 * 9) + _5984;\n    int _6069 = ((_5981 + 1) * 9) + _5984;\n    return mix(mix(_6045[_6049], _6045[_6049 + 1], _5994), mix(_6045[_6069], _6045[_6069 + 1], _5994), _5970 - float(_5981));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _9316 = false;\n    float _9317 = 1.0;\n    float _9318 = 1.0;\n    float _9319 = 1.0;\n    float _9320 = 0.0;\n    float _9321 = 0.0;\n    float _9322 = 0.0;\n    float _9323 = 0.0;\n    float _9325 = 1.0;\n    bool _9326 = false;\n    vec3 _9327 = vec3(0.0);\n    float _9328 = 1.0;\n    float _9329 = 1.0;\n    float _9330 = 1.0;\n    float _9331 = 0.0;\n    float _9332 = 0.0;\n    vec3 _9333 = vec3(1.0, 0.0, 0.0);\n    vec3 _9334 = vec3(0.0, 0.0, 1.0);\n    float _9335 = 1.0;\n    float _9336 = 1.0;\n    bool _9337 = false;\n    float _9338 = 0.0;\n    vec3 _9339 = vec3(1.0, 0.0, 0.0);\n    float _9340 = 0.0;\n    float _9341 = 0.0;\n    vec3 _9342 = vec3(1.0);\n    float _9343 = 0.0;\n    float _6128 = clamp(s.specular, 0.0, 1.0);\n    float _6132 = clamp(s.ior, 1.0, 3.0);\n    bool _6137 = (_6128 != 1.0) || (_6132 != 1.5);\n    bool _6145;\n    if (!_6137)\n    {\n        _6145 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6145 = _6137;\n    }\n    if (_6145)\n    {\n        float _6153 = (_6132 - 1.0) / (_6132 + 1.0);\n        f0 = mix(min(vec3(_6153 * _6153) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6128, s.albedo, vec3(metallic));\n        _9317 = mix(_6128, 1.0, metallic);\n        _9316 = true;\n    }\n    float _6180 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6180 > 0.0)\n    {\n        float _6188 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9320 = _6180;\n        _9321 = _6188;\n        float _6195 = _6188 * _6188;\n        _9322 = _6195;\n        _9323 = _6195 * _6195;\n        float _6207 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9325 = _6207;\n        _9318 = 1.0 - (_6180 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6207, 0.0, 1.0), 5.0))));\n        _9316 = true;\n    }\n    vec3 _6226 = max(s.sheen_color, vec3(0.0));\n    float _6235 = max(_6226.x, max(_6226.y, _6226.z));\n    if (_6235 > 0.0)\n    {\n        float _6243 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9326 = true;\n        _9327 = _6226;\n        _9328 = _6243;\n        _9329 = _6243 * _6243;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6243;\n        float _6260 = fa_sheen_albedo(param, param_1);\n        _9331 = _6260;\n        _9330 = 1.0 - min(_6235 * _6260, 1.0);\n        _9316 = true;\n    }\n    _9319 = _9318 * _9330;\n    float _6279 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6279 != 0.0)\n    {\n        vec3 _6294 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6294;\n        if (dot(_6294, _6294) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6306 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6306.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6306.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6306.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6310 = t;\n        vec3 _6311 = normalize(_6310);\n        t = _6311;\n        vec3 _6336 = normalize((_6311 * cos(s.anisotropy_rotation)) + ((cross(n, _6311) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9333 = _6336;\n        _9334 = cross(n, _6336);\n        float _6346 = roughness * roughness;\n        float _6352 = mix(_6346, 1.0, _6279 * _6279);\n        bool _6354 = _6279 > 0.0;\n        _9335 = _6354 ? _6352 : _6346;\n        _9336 = _6354 ? _6346 : _6352;\n        _9332 = _6279;\n        _9316 = true;\n    }\n    float _6371 = clamp(s.hair, 0.0, 1.0);\n    if (_6371 > 0.0)\n    {\n        vec3 _6386 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6386;\n        if (dot(_6386, _6386) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6397 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6397.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6397.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6397.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6401 = t_1;\n        vec3 _6402 = normalize(_6401);\n        t_1 = _6402;\n        vec3 _6411 = cross(n, _6402) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _9339 = normalize((t_1 * s.hair_flow.x) + (_6411 * s.hair_flow.y));\n        }\n        else\n        {\n            _9339 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6411 * sin(s.anisotropy_rotation)));\n        }\n        _9337 = true;\n        _9338 = _6371;\n        _9340 = clamp(s.hair_shift, -1.0, 1.0);\n        _9341 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _9342 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _9343 = clamp(s.hair_wrap, 0.0, 1.0) * _6371;\n        _9316 = true;\n    }\n    return FaLayers(_9316, _9317, _9318, _9319, _9320, _9321, _9322, _9323, i.world_normal, _9325, _9326, _9327, _9328, _9329, _9330, _9331, _9332, _9333, _9334, _9335, _9336, _9337, _9338, _9339, _9340, _9341, _9342, _9343);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5934 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5937 = _5934.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5937 * _5937, exp2((-9.27999973297119140625) * ndv)) * _5937) + _5934.y)) + _5934.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5515 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5522 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5529 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5535 = dot(bx.xyz, d);\n    float _5539 = dot(by.xyz, d);\n    float _5543 = dot(bz.xyz, d);\n    float _5549;\n    if (_5535 > 9.9999999747524270787835121154785e-07)\n    {\n        _5549 = (1.0 - _5515) / _5535;\n    }\n    else\n    {\n        float _5563;\n        if (_5535 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5563 = ((-1.0) - _5515) / _5535;\n        }\n        else\n        {\n            _5563 = 1000000015047466219876688855040.0;\n        }\n        _5549 = _5563;\n    }\n    float tx = _5549;\n    float _5580;\n    if (_5539 > 9.9999999747524270787835121154785e-07)\n    {\n        _5580 = (1.0 - _5522) / _5539;\n    }\n    else\n    {\n        float _5593;\n        if (_5539 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5593 = ((-1.0) - _5522) / _5539;\n        }\n        else\n        {\n            _5593 = 1000000015047466219876688855040.0;\n        }\n        _5580 = _5593;\n    }\n    float ty = _5580;\n    float _5609;\n    if (_5543 > 9.9999999747524270787835121154785e-07)\n    {\n        _5609 = (1.0 - _5529) / _5543;\n    }\n    else\n    {\n        float _5622;\n        if (_5543 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5622 = ((-1.0) - _5529) / _5543;\n        }\n        else\n        {\n            _5622 = 1000000015047466219876688855040.0;\n        }\n        _5609 = _5622;\n    }\n    float _5634 = tx;\n    float _5637 = (_5634 > 0.0) ? _5634 : 1000000015047466219876688855040.0;\n    tx = _5637;\n    float _5638 = ty;\n    float _5641 = (_5638 > 0.0) ? _5638 : 1000000015047466219876688855040.0;\n    ty = _5641;\n    float _5651 = min(_5637, min(_5641, (_5609 > 0.0) ? _5609 : 1000000015047466219876688855040.0));\n    if (_5651 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5667 = (fa_world_pos + (d * _5651)) - posw.xyz;\n    vec3 _5672;\n    if (dot(_5667, _5667) > 1.0000000133514319600180897396058e-10)\n    {\n        _5672 = normalize(_5667);\n    }\n    else\n    {\n        _5672 = d;\n    }\n    return _5672;\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5329 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5332 = _5329.x;\n    float _5334 = _5329.z;\n    vec2 e = vec2(_5332, _5334);\n    if (_5329.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5334)) * ((_5332 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5332)) * ((_5334 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5381;\n    if (lv == 0)\n    {\n        _5381 = 0.0;\n    }\n    else\n    {\n        _5381 = res + 2.0;\n    }\n    float _5391;\n    if (lv == 0)\n    {\n        _5391 = 0.0;\n    }\n    else\n    {\n        _5391 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5381, _5391)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5437;\n    if (res > 64.5)\n    {\n        _5437 = 5.0;\n    }\n    else\n    {\n        _5437 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5452 = clamp(rough, 0.0, 1.0) * (_5437 - 1.0);\n    int _5459 = int(min(floor(_5452), _5437 - 2.0));\n    float _5464 = _5452 - float(_5459);\n    vec3 param = d;\n    vec2 _5468 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5459;\n    vec2 param_4 = _5468;\n    vec3 _5478 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5464 < 0.00200000009499490261077880859375)\n    {\n        return _5478;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5459 + 1;\n    vec2 param_8 = _5468;\n    return mix(_5478, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5464));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5698 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5702 = _5698 > 0.0005000000237487256526947021484375;\n    bool _5708;\n    if (_5702)\n    {\n        _5708 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5708 = _5702;\n    }\n    if (_5708)\n    {\n        float _5714 = rough * rough;\n        float _5743 = 0.60000002384185791015625 * _5714;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5714)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5743, 0.0500000007450580596923828125 + _5743, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5714 * 0.60000002384185791015625)) * _5698;\n    }\n    vec4 _5808;\n    vec4 _5829;\n    vec4 _5843;\n    vec4 _5857;\n    vec4 _5871;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5698;\n        bool _5798;\n        if (_5702)\n        {\n            _5798 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5798 = _5702;\n        }\n        bool run = _5798;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5808 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5808 = fa_mesh_fs_params[47];\n            }\n            origin = _5808.xy;\n            res = _5808.z;\n            wgt = _5808.w;\n            run = _5808.w > 0.0;\n            if (t == 1)\n            {\n                _5829 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5829 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5843 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5843 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5857 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5857 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5871 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5871 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5829;\n                vec4 param_2 = _5843;\n                vec4 param_3 = _5857;\n                vec4 param_4 = _5871;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6490 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6490, _6490) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6490), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6518;\n            if (L.aniso >= 0.0)\n            {\n                _6518 = L.b;\n            }\n            else\n            {\n                _6518 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6518, v), _6518), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6549 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6549.x) + (vec3(L.f90) * _6549.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6619 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6619.x) + _6619.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6680 = clamp(s.metallic, 0.0, 1.0);\n    float _6684 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6695 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6695;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6680;\n    float param_5 = _6684;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6680));\n    FaLayers _6712 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6712;\n    vec3 param_8 = _6695;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6684;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7375 = fa_light_unshadowed(param, param_1);\n        float _7383 = dot(_7375.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7383 > bestPower)\n        {\n            bestPower = _7383;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7412 = fa_light(param_2, param_3);\n        float _7420;\n        if (dot(s.normal, _7412.direction) > 0.5)\n        {\n            _7420 = 1.0;\n        }\n        else\n        {\n            _7420 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7412.color) * _7420);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4626 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4629;\n            if (_4626 == 0)\n            {\n                _4629 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4637;\n                if (_4626 == 1)\n                {\n                    _4637 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4645;\n                    if (_4626 == 2)\n                    {\n                        _4645 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4653;\n                        if (_4626 == 3)\n                        {\n                            _4653 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4663 = bvec3(_4626 == 4);\n                            _4653 = vec3(_4663.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4663.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4663.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4645 = _4653;\n                    }\n                    _4637 = _4645;\n                }\n                _4629 = _4637;\n            }\n            paint = mix(_4629, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4685 = int(fa_shadows[25].x + 0.5);\n    float _4695 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4698 = _4685 > 0;\n    bool _4707;\n    if (_4698)\n    {\n        int param = _4685 - 1;\n        _4707 = _4695 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4707 = _4698;\n    }\n    if (_4707)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4711 = _4685 > 1;\n        bool _4718;\n        if (_4711)\n        {\n            _4718 = _4695 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4718 = _4711;\n        }\n        if (_4718)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4722 = _4685 > 2;\n        bool _4729;\n        if (_4722)\n        {\n            _4729 = _4695 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4729 = _4722;\n        }\n        if (_4729)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4733 = _4685 > 3;\n        bool _4740;\n        if (_4733)\n        {\n            _4740 = _4695 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4740 = _4733;\n        }\n        if (_4740)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7519 = ivec2(frag) & ivec2(3);\n    int _7522 = _7519.x;\n    int _7525 = _7519.y;\n    int _7526 = _7525 & 1;\n    int _7539 = _7525 >> 1;\n    return (float((4 * ((2 * ((_7522 & 1) ^ _7526)) + _7526)) + ((2 * ((_7522 >> 1) ^ _7539)) + _7539)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7562 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7562)\n    {\n        vec3 param = c;\n        vec3 _7567 = fa_linear_to_srgb(param);\n        c = _7567;\n    }\n    float _7572 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7577;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7587;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7587 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7587 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7587, 0.0);\n        _7577 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7577 = 0.5;\n    }\n    c = floor((c * _7572) + vec3(_7577)) / vec3(_7572);\n    if (_7562)\n    {\n        vec3 param_2 = c;\n        vec3 _7617 = fa_srgb_to_linear(param_2);\n        c = _7617;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _9087 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9087 = -_9087;\n    }\n    vec2 param = fa_uv;\n    vec2 _8655 = fa_retro_uv(param);\n    bool _8662 = fa_mesh_fs_params[65].x > 0.0;\n    bool _8670;\n    if (_8662)\n    {\n        _8670 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _8670 = _8662;\n    }\n    vec4 _8671;\n    if (_8670)\n    {\n        _8671 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _8671 = fa_mesh_fs_params[0];\n    }\n    vec3 _8683 = normalize(_8671.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _9087, fa_world_tangent, _8655, fa_vertex_color, _8683, gl_FrontFacing);\n    Surface _8691 = fa_standard_surface(param_2);\n    vec3 _9118 = _8691.albedo;\n    float _9119 = _8691.alpha;\n    vec3 _9120 = _8691.normal;\n    float _9121 = _8691.metallic;\n    float _9122 = _8691.roughness;\n    float _9123 = _8691.occlusion;\n    vec3 _9124 = _8691.emission;\n    float _9125 = _8691.clearcoat;\n    float _9126 = _8691.clearcoat_roughness;\n    vec3 _9127 = _8691.sheen_color;\n    float _9128 = _8691.sheen_roughness;\n    float _9129 = _8691.anisotropy;\n    float _9130 = _8691.anisotropy_rotation;\n    float _9131 = _8691.specular;\n    float _9132 = _8691.ior;\n    vec3 _9133 = _8691.specular_color;\n    float _9134 = _8691.transmission;\n    float _9135 = _8691.thickness;\n    vec3 _9136 = _8691.attenuation_color;\n    float _9137 = _8691.attenuation_distance;\n    float _9138 = _8691.hair;\n    float _9139 = _8691.hair_shift;\n    float _9140 = _8691.hair_secondary_shift;\n    vec3 _9141 = _8691.hair_secondary_color;\n    float _9142 = _8691.hair_wrap;\n    vec2 _9143 = _8691.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _9087, fa_world_tangent, _8655, fa_vertex_color, _8683, gl_FrontFacing);\n    Surface param_4 = _8691;\n    surface(param_3, param_4);\n    _9118 = param_4.albedo;\n    _9119 = param_4.alpha;\n    _9120 = param_4.normal;\n    _9121 = param_4.metallic;\n    _9122 = param_4.roughness;\n    _9123 = param_4.occlusion;\n    _9124 = param_4.emission;\n    _9125 = param_4.clearcoat;\n    _9126 = param_4.clearcoat_roughness;\n    _9127 = param_4.sheen_color;\n    _9128 = param_4.sheen_roughness;\n    _9129 = param_4.anisotropy;\n    _9130 = param_4.anisotropy_rotation;\n    _9131 = param_4.specular;\n    _9132 = param_4.ior;\n    _9133 = param_4.specular_color;\n    _9134 = param_4.transmission;\n    _9135 = param_4.thickness;\n    _9136 = param_4.attenuation_color;\n    _9137 = param_4.attenuation_distance;\n    _9138 = param_4.hair;\n    _9139 = param_4.hair_shift;\n    _9140 = param_4.hair_secondary_shift;\n    _9141 = param_4.hair_secondary_color;\n    _9142 = param_4.hair_wrap;\n    _9143 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _9087;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9118 = param_7;\n    _9120 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_9118, _9119, _9120, _9121, _9122, _9123, _9124, _9125, _9126, _9127, _9128, _9129, _9130, _9131, _9132, _9133, _9134, _9135, _9136, _9137, _9138, _9139, _9140, _9141, _9142, _9143);\n        vec3 param_10 = _9087;\n        fa_apply_weather(param_9, param_10);\n        _9118 = param_9.albedo;\n        _9119 = param_9.alpha;\n        _9120 = param_9.normal;\n        _9121 = param_9.metallic;\n        _9122 = param_9.roughness;\n        _9123 = param_9.occlusion;\n        _9124 = param_9.emission;\n        _9125 = param_9.clearcoat;\n        _9126 = param_9.clearcoat_roughness;\n        _9127 = param_9.sheen_color;\n        _9128 = param_9.sheen_roughness;\n        _9129 = param_9.anisotropy;\n        _9130 = param_9.anisotropy_rotation;\n        _9131 = param_9.specular;\n        _9132 = param_9.ior;\n        _9133 = param_9.specular_color;\n        _9134 = param_9.transmission;\n        _9135 = param_9.thickness;\n        _9136 = param_9.attenuation_color;\n        _9137 = param_9.attenuation_distance;\n        _9138 = param_9.hair;\n        _9139 = param_9.hair_shift;\n        _9140 = param_9.hair_secondary_shift;\n        _9141 = param_9.hair_secondary_color;\n        _9142 = param_9.hair_wrap;\n        _9143 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _9118;\n    }\n    else\n    {\n        vec3 _8742 = _9120;\n        vec3 _8743 = normalize(_8742);\n        _9120 = _8743;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _9087, fa_world_tangent, _8655, fa_vertex_color, _8683, gl_FrontFacing);\n        Surface param_12 = Surface(_9118, _9119, _8743, _9121, _9122, _9123, _9124, _9125, _9126, _9127, _9128, _9129, _9130, _9131, _9132, _9133, _9134, _9135, _9136, _9137, _9138, _9139, _9140, _9141, _9142, _9143);\n        vec3 _8754 = lighting(param_11, param_12);\n        result = _8754;\n    }\n    vec3 _8758 = result;\n    vec3 _8759 = _8758 + _9124;\n    result = _8759;\n    vec3 param_13 = _8759;\n    vec3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _8768 = fa_mesh_fs_params[7].w > 0.0;\n    bool _8775;\n    if (!_8768)\n    {\n        _8775 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _8775 = _8768;\n    }\n    if (_8775)\n    {\n        bool _8791;\n        if (_8662)\n        {\n            _8791 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8791 = _8662;\n        }\n        vec4 _8792;\n        if (_8791)\n        {\n            _8792 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _8792 = fa_mesh_fs_params[0];\n        }\n        vec3 _8802 = fa_world_pos - _8792.xyz;\n        float _8808 = dot(_8802, fa_mesh_fs_params[9].xyz);\n        bool _8812 = fa_mesh_fs_params[9].w > 0.5;\n        float _8813;\n        if (_8812)\n        {\n            _8813 = _8808;\n        }\n        else\n        {\n            _8813 = length(_8802);\n        }\n        float _8825 = _8813 - fa_mesh_fs_params[8].x;\n        if (_8825 > 0.0)\n        {\n            float _8834 = fa_mesh_fs_params[7].w * _8825;\n            float tau = _8834 * _8834;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _8850;\n                if (_8812)\n                {\n                    _8850 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _8808);\n                }\n                else\n                {\n                    bool _8870;\n                    if (_8662)\n                    {\n                        _8870 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _8870 = _8662;\n                    }\n                    vec4 _8871;\n                    if (_8870)\n                    {\n                        _8871 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _8871 = fa_mesh_fs_params[0];\n                    }\n                    _8850 = _8871.y;\n                }\n                float _8890 = mix(_8850, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _8813, 0.0, 1.0));\n                float _8894 = fa_world_pos.y - _8890;\n                float _8899 = _8890 - fa_mesh_fs_params[8].z;\n                float _8904 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _8907 = _8899 <= 0.0;\n                bool _8908 = !_8907;\n                bool _8914;\n                if (_8908)\n                {\n                    _8914 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8914 = _8907;\n                }\n                float _8915;\n                if (_8914)\n                {\n                    _8915 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _8915 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _8899, 80.0));\n                }\n                bool _8942;\n                if (_8908)\n                {\n                    _8942 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8942 = _8907;\n                }\n                float _8943;\n                if (_8942)\n                {\n                    _8943 = fa_mesh_fs_params[8].y * _8899;\n                }\n                else\n                {\n                    _8943 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8899, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _8968 = _8904 <= 0.0;\n                bool _8975;\n                if (!_8968)\n                {\n                    _8975 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8975 = _8968;\n                }\n                float _8976;\n                if (_8975)\n                {\n                    _8976 = fa_mesh_fs_params[8].y * _8904;\n                }\n                else\n                {\n                    _8976 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _8904, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9003;\n                if (abs(_8894) < 0.001000000047497451305389404296875)\n                {\n                    _9003 = _8915;\n                }\n                else\n                {\n                    _9003 = (_8976 - _8943) / _8894;\n                }\n                tau += (_8825 * max(_9003, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_8813 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_15 = result;\n        vec3 _9073 = fa_retro_depth(param_15);\n        result = _9073;\n    }\n    fa_frag_color = vec4(result, _9119);\n}\n\n",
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
            "inst_name": "_652",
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
            "inst_name": "_2342",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7426",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
            "inst_name": "_652",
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
            "inst_name": "_2342",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7426",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_652",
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
            "inst_name": "_2342",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7426",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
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
            "inst_name": "_652",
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
            "inst_name": "_2342",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7426",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    vec4 _274 = (_1023 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _966 = i.world_normal;\n    vec2 _989 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = fa_mesh_fs_params[20].x;\n    float _972 = fa_mesh_fs_params[20].y;\n    float _975 = fa_mesh_fs_params[20].z;\n    float _974 = fa_mesh_fs_params[21].w;\n    float _977 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _966, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _971, _972, fa_mesh_fs_params[21].xyz, _974, _975, fa_mesh_fs_params[20].w, _977, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _989);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _837 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
