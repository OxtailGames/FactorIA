{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6089[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7550;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7550 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7550 = uv;\n    }\n    return _7550;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1648 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1663;\n    if (!_1655)\n    {\n        _1663 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1663 = _1655;\n    }\n    bool _1670;\n    if (!_1663)\n    {\n        _1670 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1687 = vec4(world_pos, 1.0);\n    float _1693 = dot(fa_mesh_fs_params[16], _1687);\n    if (!(_1693 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1715 = vec2(dot(fa_mesh_fs_params[14], _1687), dot(fa_mesh_fs_params[15], _1687)) / vec2(_1693);\n    int _1719 = int(fa_mesh_fs_params[18].x);\n    int _1723 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1723) + clamp(int(floor(((_1715.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1723 - 1)) * _1719)) + clamp(int(floor(((_1715.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1719 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1799 = fa_cluster_texel(param);\n    return ivec2(int(_1799.x), int(_1799.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7082 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7085 = fwidth(_7082);\n    bool _7088 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7095;\n    if (!_7088)\n    {\n        _7095 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7095 = _7088;\n    }\n    if (_7095)\n    {\n        fa_rt_slope = min(1.5 * _7085, 0.100000001490116119384765625 * _7082);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7110 = fa_cluster_lookup(param);\n    fa_cl_slot = _7110.x;\n    fa_cl_local = _7110.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7534 = fa_linear_to_srgb(param);\n        c = _7534;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7542 = fa_srgb_to_linear(param_1);\n            c = _7542;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _504;\n    if (i.front_facing)\n    {\n        _504 = i.world_normal;\n    }\n    else\n    {\n        _504 = -i.world_normal;\n    }\n    vec3 _528 = normalize(i.world_tangent.xyz - (_504 * dot(_504, i.world_tangent.xyz)));\n    vec3 _556 = normalize(((_528 * m.x) + ((cross(_504, _528) * i.world_tangent.w) * m.y)) + (_504 * m.z));\n    vec3 _559;\n    if (i.front_facing)\n    {\n        _559 = _556;\n    }\n    else\n    {\n        _559 = -_556;\n    }\n    return _559;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7696 = fa_tex_fix(param_2, param_3);\n    vec4 _11170 = base_t;\n    _11170.x = _7696.x;\n    _11170.y = _7696.y;\n    _11170.z = _7696.z;\n    base_t = _11170;\n    vec4 _7710 = (_11170 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10878 = i.world_normal;\n    vec2 _10901 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7745 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7745 * 2.0) - vec3(1.0);\n        bool _7752 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7759;\n        if (_7752)\n        {\n            _7759 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7759 = _7752;\n        }\n        if (_7759)\n        {\n            _10901 = m.xy;\n        }\n        else\n        {\n            vec3 _7768 = m;\n            vec2 _7770 = _7768.xy * fa_mesh_fs_params[6].x;\n            vec3 _11178 = _7768;\n            _11178.x = _7770.x;\n            _11178.y = _7770.y;\n            m = _11178;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11178;\n            _10878 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7800 = fa_tex_fix(param_12, param_13);\n    vec4 _11181 = mrt;\n    _11181.x = _7800.x;\n    _11181.y = _7800.y;\n    _11181.z = _7800.z;\n    mrt = _11181;\n    vec4 _7830 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7830.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7841 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7873 = fa_tex_fix(param_20, param_21);\n    float _10883 = fa_mesh_fs_params[20].x;\n    float _10884 = fa_mesh_fs_params[20].y;\n    float _10887 = fa_mesh_fs_params[20].z;\n    float _10886 = fa_mesh_fs_params[21].w;\n    float _10889 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10883 *= _7841.y;\n            _10884 *= _7841.z;\n            _10886 *= _7830.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10887 *= mrt.x;\n            _10889 *= mrt.w;\n        }\n    }\n    return Surface(_7710.xyz, _7710.w, _10878, clamp(fa_mesh_fs_params[5].x * _7800.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7800.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7841.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7873), _10883, _10884, fa_mesh_fs_params[21].xyz, _10886, _10887, fa_mesh_fs_params[20].w, _10889, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10901);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1879 = rect.zw - rect.xy;\n    vec2 _1883 = _1879 * atlas;\n    vec2 _1887 = ddx * _1883;\n    vec2 _1891 = ddy * _1883;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1879), clamp(0.5 * log2(max(max(dot(_1887, _1887), dot(_1891, _1891)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1924 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    if (_1931)\n    {\n        return;\n    }\n    vec3 _1937 = dFdx(world_pos);\n    vec3 _1940 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1944 = fa_cluster_texel(param);\n    int _1948 = int(_1944.w);\n    if (_1948 < 1)\n    {\n        return;\n    }\n    int _1958 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1958;\n    vec4 _1962 = fa_light_texel(param_1);\n    vec2 _1965 = _1962.yz;\n    int _1969 = int(_1962.w);\n    int param_2 = _1958 + 1;\n    vec4 _1974 = fa_light_texel(param_2);\n    float _1975 = _1974.x;\n    int _1981 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1985 = int(_1944.z);\n    vec3 _2250;\n    for (int k = 0; k < _1948; k++)\n    {\n        int _1998 = _1985 + k;\n        int param_3 = _1969 + (_1998 >> 2);\n        int _2015 = (_1958 + 2) + (int(fa_light_texel(param_3)[_1998 & 3]) * 7);\n        int param_4 = _2015 + 6;\n        vec4 _2020 = fa_light_texel(param_4);\n        if (((int(_2020.w + 0.5) >> _1981) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2015;\n        vec4 _2035 = fa_light_texel(param_5);\n        int param_6 = _2015 + 1;\n        vec4 _2040 = fa_light_texel(param_6);\n        int param_7 = _2015 + 2;\n        vec4 _2045 = fa_light_texel(param_7);\n        vec3 _2048 = _2035.xyz;\n        float _2053 = dot(_2048, world_pos) + _2035.w;\n        vec3 _2055 = _2040.xyz;\n        float _2060 = dot(_2055, world_pos) + _2040.w;\n        vec3 _2062 = _2045.xyz;\n        float _2067 = dot(_2062, world_pos) + _2045.w;\n        bool _2072 = abs(_2053) > 0.5;\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2060) > 0.5;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        bool _2088;\n        if (!_2080)\n        {\n            _2088 = abs(_2067) > 0.5;\n        }\n        else\n        {\n            _2088 = _2080;\n        }\n        if (_2088)\n        {\n            continue;\n        }\n        float _2103 = clamp(dot(geo_normal, normalize(_2062)) * _2020.z, 0.0, 1.0);\n        if (_2103 <= 0.0)\n        {\n            continue;\n        }\n        float _2123 = (clamp((0.5 - abs(_2067)) * 10.0, 0.0, 1.0) * _2103) * _2020.x;\n        vec2 _2131 = vec2(_2053 + 0.5, 0.5 - _2060);\n        vec2 _2141 = vec2(dot(_2048, _1937), dot(_2055, _1937));\n        vec2 _2151 = vec2(dot(_2048, _1940), dot(_2055, _1940));\n        int param_8 = _2015 + 5;\n        vec4 _2156 = fa_light_texel(param_8);\n        int param_9 = _2015 + 3;\n        vec4 _2161 = fa_light_texel(param_9);\n        int param_10 = _2015 + 4;\n        vec4 _2166 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2156.xyz;\n        bool _2176 = _2161.z > _2161.x;\n        if (_2176)\n        {\n            vec4 param_11 = _2161;\n            vec2 param_12 = _2131;\n            vec2 param_13 = _1965;\n            vec2 param_14 = _2141;\n            vec2 param_15 = _2151;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1975 > 0.5) && (_1975 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2202 = fa_dc_to_linear(param_16);\n                vec4 _10979 = tx;\n                _10979.x = _2202.x;\n                _10979.y = _2202.y;\n                _10979.z = _2202.z;\n                tx = _10979;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2123 * tex_a) * _2156.w, 0.0, 1.0)));\n        if (_2166.z > _2166.x)\n        {\n            vec4 param_17 = _2166;\n            vec2 param_18 = _2131;\n            vec2 param_19 = _1965;\n            vec2 param_20 = _2141;\n            vec2 param_21 = _2151;\n            vec4 _2246 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1975 > 1.5)\n            {\n                vec3 param_22 = _2246.xyz;\n                vec3 _2256 = fa_dc_to_srgb(param_22);\n                _2250 = _2256;\n            }\n            else\n            {\n                _2250 = _2246.xyz;\n            }\n            vec3 _2265 = (_2250 * 2.0) - vec3(1.0);\n            vec2 _2270 = _2265.xy * _2020.y;\n            vec3 _2292 = (normalize(_2048) * _2270.x) + (normalize(_2055) * _2270.y);\n            vec3 _2295 = normalize(normal);\n            normal = normalize(mix(_2295, normalize((_2295 * max(_2265.z, 0.0500000007450580596923828125)) + (_2292 - (_2295 * dot(_2295, _2292)))), vec3(clamp(_2123 * (_2176 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8204 = ix < org.x;\n    bool _8213;\n    if (!_8204)\n    {\n        _8213 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8213 = _8204;\n    }\n    bool _8221;\n    if (!_8213)\n    {\n        _8221 = iz < org.y;\n    }\n    else\n    {\n        _8221 = _8213;\n    }\n    bool _8230;\n    if (!_8221)\n    {\n        _8230 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8230 = _8221;\n    }\n    if (_8230)\n    {\n        return 0.0;\n    }\n    int _8240 = ((ix & 31) * 32) + (iz & 31);\n    int _8245 = base + (_8240 >> 2);\n    vec4 _8256 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8245 & 1023, _8245 >> 10), 0);\n    int _8259 = _8240 & 3;\n    float _8263;\n    if (_8259 == 0)\n    {\n        _8263 = _8256.x;\n    }\n    else\n    {\n        float _8271;\n        if (_8259 == 1)\n        {\n            _8271 = _8256.y;\n        }\n        else\n        {\n            float _8279;\n            if (_8259 == 2)\n            {\n                _8279 = _8256.z;\n            }\n            else\n            {\n                _8279 = _8256.w;\n            }\n            _8271 = _8279;\n        }\n        _8263 = _8271;\n    }\n    return float(y < (_8263 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8309 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8314 = _8309.xz - vec2(0.5);\n    vec2 _8317 = floor(_8314);\n    vec2 _8321 = _8314 - _8317;\n    int _8325 = int(_8317.x);\n    int _8329 = int(_8317.y);\n    int _8333 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8341 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8325;\n    int param_1 = _8329;\n    float _8349 = _8309.y;\n    float param_2 = _8349;\n    int param_3 = _8333;\n    ivec2 param_4 = _8341;\n    int _8357 = _8325 + 1;\n    int param_5 = _8357;\n    int param_6 = _8329;\n    float param_7 = _8349;\n    int param_8 = _8333;\n    ivec2 param_9 = _8341;\n    int _8371 = _8329 + 1;\n    int param_10 = _8325;\n    int param_11 = _8371;\n    float param_12 = _8349;\n    int param_13 = _8333;\n    ivec2 param_14 = _8341;\n    int param_15 = _8357;\n    int param_16 = _8371;\n    float param_17 = _8349;\n    int param_18 = _8333;\n    ivec2 param_19 = _8341;\n    float _8401 = _8321.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8401), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8401), _8321.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7991 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8001 = _7991 + vec3(dot(_7991, _7991.yzx + vec3(33.3300018310546875)));\n    return fract((_8001.x + _8001.y) * _8001.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8015 = floor(p);\n    vec2 _8018 = fract(p);\n    vec2 _8026 = (_8018 * _8018) * (vec2(3.0) - (_8018 * 2.0));\n    vec2 _8031 = mod(_8015, vec2(period));\n    vec2 _8038 = mod(_8015 + vec2(1.0), vec2(period));\n    vec2 param = _8031;\n    vec2 param_1 = vec2(_8038.x, _8031.y);\n    float _8050 = _8026.x;\n    vec2 param_2 = vec2(_8031.x, _8038.y);\n    vec2 param_3 = _8038;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8050), mix(fa_hash21(param_2), fa_hash21(param_3), _8050), _8026.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8093 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8093 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8101 = xz * 3.0;\n    vec2 _8107 = mod(floor(_8101), vec2(3840.0));\n    vec2 param = _8107 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8125 = fract(_8101) - vec2(0.5);\n    vec2 param_1 = _8107 + vec2(3.0);\n    vec2 param_2 = _8107 + vec2(29.0);\n    vec2 _8143 = _8125 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8107 + vec2(17.0);\n    float _8155 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8158 = length(_8143);\n    float _8163 = _8158 - (_8155 * 0.3499999940395355224609375);\n    return (_8143 / vec2(max(_8158, 9.9999997473787516355514526367188e-05))) * ((sin(_8163 * 70.0) * (((1.0 - _8155) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8163)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8125.x), abs(_8125.y))))) * _8093);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8417 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8417;\n    float _8421 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8421;\n    float _8425 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8425;\n    if (((_8417 <= 0.0) && (_8421 <= 0.0)) && (_8425 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8443 = 1.0 - fa_shelter(param);\n    float _8445 = wet;\n    float _8446 = _8445 * _8443;\n    wet = _8446;\n    float _8448 = snow;\n    float _8449 = _8448 * _8443;\n    snow = _8449;\n    float _8451 = pud;\n    float _8452 = _8451 * _8443;\n    pud = _8452;\n    if (((_8446 <= 0.0) && (_8449 <= 0.0)) && (_8452 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8467 = s.normal;\n    float _8471 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8467).y);\n    float _8474 = s.metallic;\n    float _8476 = 1.0 - clamp(_8474, 0.0, 1.0);\n    float _8480 = 1.0 - _8471;\n    float _8481 = wet * _8480;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8481) * _8476));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8481);\n    float _8504 = (0.300000011920928955078125 * _8481) * _8476;\n    if (_8504 > s.clearcoat)\n    {\n        s.clearcoat = _8504;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8517;\n    if (pud > 0.0)\n    {\n        _8517 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8517 = 0.0;\n    }\n    if (_8517 > 0.0)\n    {\n        vec2 _8535 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8535 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8535 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8569 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8517) * _8480;\n        if (_8569 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8569));\n            float _8584 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8584 > 0.0)\n            {\n                vec2 param_5 = _8535;\n                float param_6 = _8584;\n                float param_7 = fa_footprint;\n                vec2 _8596 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8596.x, 0.0, _8596.y) * _8569);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8569));\n            s.metallic *= (1.0 - _8569);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8569);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8569);\n            s.clearcoat = max(s.clearcoat, _8569);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8471 * 0.949999988079071044921875));\n    s.metallic *= _8480;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8471);\n    s.clearcoat *= _8480;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8685 = float(3 << rootLevel);\n    float span = _8685;\n    vec3 _8691 = floor(rel / vec3(_8685));\n    bool _8694 = any(lessThan(_8691, vec3(0.0)));\n    bool _8702;\n    if (!_8694)\n    {\n        _8702 = any(greaterThanEqual(_8691, dims));\n    }\n    else\n    {\n        _8702 = _8694;\n    }\n    if (_8702)\n    {\n        return 0;\n    }\n    int _8722 = int((_8691.x + (dims.x * (_8691.y + (dims.y * _8691.z)))) + 0.5);\n    int param = base + (_8722 / 4);\n    int code = int(fa_light_texel(param)[_8722 & 3]);\n    vec3 org = _8691 * span;\n    int _8740 = rootLevel + 2;\n    for (int k = 0; (k < _8740) && (code > 0); k++)\n    {\n        float _8753 = span;\n        float _8754 = _8753 * 0.5;\n        span = _8754;\n        vec3 _8756 = org;\n        vec3 _8761 = step(_8756 + vec3(_8754), rel);\n        org = _8756 + (_8761 * _8754);\n        int _8779 = int(((_8761.x + (2.0 * _8761.y)) + (4.0 * _8761.z)) + 0.5);\n        int param_1 = (base + code) + (_8779 / 4);\n        code = int(fa_light_texel(param_1)[_8779 & 3]);\n    }\n    int _8796;\n    if (code < 0)\n    {\n        _8796 = -code;\n    }\n    else\n    {\n        _8796 = 0;\n    }\n    return _8796;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5373 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5376 = _5373.x;\n    float _5378 = _5373.z;\n    vec2 e = vec2(_5376, _5378);\n    if (_5373.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5378)) * ((_5376 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5376)) * ((_5378 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8811 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8819 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8827 = fa_light_texel(param_2);\n    float _8831 = max(_8811.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8839 = (fa_world_pos - _8811.xyz) / vec3(_8831);\n    int _8846 = region + int(_8827.x + 0.5);\n    int param_3 = _8846;\n    vec3 param_4 = _8839;\n    vec3 param_5 = _8819.xyz;\n    int param_6 = int(_8819.w + 0.5);\n    int _8860 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8860 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8874 = _8839 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8878 = _8846 + _8860;\n    int param_7 = _8878;\n    vec4 _8880 = fa_light_texel(param_7);\n    bool _8884 = _8880.x < 0.0;\n    int _8887;\n    if (_8884)\n    {\n        _8887 = min(int(_8880.y + 0.5), 8);\n    }\n    else\n    {\n        _8887 = 1;\n    }\n    float _8903 = 0.3257350027561187744140625 * n.y;\n    float _8907 = 0.3257350027561187744140625 * n.z;\n    float _8911 = 0.3257350027561187744140625 * n.x;\n    float _8919 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8926 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8936 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8943 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8957 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8967 = 8 + int(_8827.w);\n    int _8979;\n    float _9136;\n    float _9149;\n    float _9163;\n    for (int i = 0; i < _8887; i++)\n    {\n        if (_8884)\n        {\n            int param_8 = (_8878 + 1) + (i / 4);\n            _8979 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8979 = _8860;\n        }\n        vec4 brick = _8880;\n        if (_8884)\n        {\n            int param_9 = _8846 + _8979;\n            brick = fa_light_texel(param_9);\n        }\n        int _9012 = int(brick.x + 0.5);\n        int _9015 = _9012 & 15;\n        float _9019 = float(1 << _9015);\n        bool _9022 = !_8884;\n        bool _9028;\n        if (_9022)\n        {\n            _9028 = (_9012 & 16) != 0;\n        }\n        else\n        {\n            _9028 = _9022;\n        }\n        bool _9032 = (_9012 & 32) != 0;\n        vec3 spot = _8839;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8884)\n        {\n            vec3 _9041 = spot;\n            vec3 _9050 = clamp(_9041, brick.yzw, brick.yzw + vec3(3.0 * _9019));\n            float _9057 = 1.0 - (length(_9041 - _9050) / _9019);\n            within = _9057;\n            spot = _9050;\n            if (!(_9057 > 0.0))\n            {\n                continue;\n            }\n            float _9067 = 1.0 - within;\n            pull = within / max(_9067 * _9067, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8831 * _9019;\n            info.x = float(_9015);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9094 = (spot - brick.yzw) / vec3(_9019);\n        vec3 _9097 = floor(_9094);\n        vec3 _9099 = clamp(_9097, vec3(0.0), vec3(2.0));\n        vec3 _9104 = clamp(_9094 - _9099, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8967; k++)\n        {\n            float _9122 = float(k & 1);\n            float _9126 = float((k >> 1) & 1);\n            float _9130 = float((k >> 2) & 1);\n            if (_9122 > 0.5)\n            {\n                _9136 = _9104.x;\n            }\n            else\n            {\n                _9136 = 1.0 - _9104.x;\n            }\n            if (_9126 > 0.5)\n            {\n                _9149 = _9104.y;\n            }\n            else\n            {\n                _9149 = 1.0 - _9104.y;\n            }\n            if (_9130 > 0.5)\n            {\n                _9163 = _9104.z;\n            }\n            else\n            {\n                _9163 = 1.0 - _9104.z;\n            }\n            float w = (_9136 * _9149) * _9163;\n            vec3 _9177 = _9099 + vec3(_9122, _9126, _9130);\n            int _9190 = int(((_9177.x + (4.0 * _9177.y)) + (16.0 * _9177.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8846 + _8979) + 1) + (_9190 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9210 = int(blocks[_9190 & 3]);\n            if (_9210 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9210 < 0))\n            {\n                continue;\n            }\n            vec2 _9238 = vec2(float(_9210 % 102) * 10.0, 1024.0 + (float(_9210 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9032)\n            {\n                vec2 param_11 = _9238 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9264 = ((_8874 - (brick.yzw + (_9177 * _9019))) * _8831) - moved;\n            float _9267 = length(_9264);\n            if (_9267 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9276 = _9264 / vec3(_9267);\n                float _9283 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9276, n)) * 0.5);\n                w *= (_9283 * _9283);\n                if (!_9028)\n                {\n                    vec3 param_12 = _9276;\n                    vec2 param_13 = (_9238 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9304 = fa_gi_fetch(param_13);\n                    float _9311 = min(_9267 / _8827.y, 1.0);\n                    float _9314 = _9304.x;\n                    if (_9311 > _9314)\n                    {\n                        float _9327 = max(_9304.y - (_9314 * _9314), 0.0);\n                        float _9332 = _9311 - _9314;\n                        float _9341 = _9327 / max(_9327 + (_9332 * _9332), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9341 * _9341) * _9341);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9238 + vec2(0.5, 10.5);\n            vec4 _9362 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9238 + vec2(1.5, 10.5);\n            vec4 _9368 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9238 + vec2(2.5, 10.5);\n            vec4 _9374 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9238 + vec2(3.5, 10.5);\n            vec4 _9380 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9238 + vec2(4.5, 10.5);\n            vec4 _9386 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9238 + vec2(5.5, 10.5);\n            vec4 _9392 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9238 + vec2(6.5, 10.5);\n            here += ((((((((((_9362.xyz * 0.2820948064327239990234375) + (vec3(_9362.w, _9368.xy) * _8903)) + (vec3(_9368.zw, _9374.x) * _8907)) + (_9374.yzw * _8911)) + (_9380.xyz * _8919)) + (vec3(_9380.w, _9386.xy) * _8926)) + (vec3(_9386.zw, _9392.x) * _8936)) + (_9392.yzw * _8943)) + (fa_gi_fetch(param_20).xyz * _8957)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9484 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9484 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9484 / total));\n        weights += _9484;\n        if (_9022 || (_9484 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9097, vec3(1.0)), 2.0);\n        }\n        if (_8884 && (_9484 > strongest))\n        {\n            strongest = _9484;\n            spacing = _8831 * _9019;\n            info.x = float(_9015);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8827.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9558 = !moving;\n    bool _9565;\n    if (_9558)\n    {\n        _9565 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9565 = _9558;\n    }\n    if (_9565)\n    {\n        return;\n    }\n    vec4 _9570 = slot;\n    float _9572 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9570;\n    spacing = _9572;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9581 = left * layer.w;\n    bool _9584 = !(left > 0.001000000047497451305389404296875);\n    bool _9591;\n    if (!_9584)\n    {\n        _9591 = !(_9581 > 0.0);\n    }\n    else\n    {\n        _9591 = _9584;\n    }\n    if (_9591)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9581);\n    left -= _9581;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9609 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _9614 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9614) && (i < 8); i++)\n    {\n        int param = _9609;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9656 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9656;\n        if (!(_9656.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9614 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7050;\n    if (fa_lm.z > 0.5)\n    {\n        _7050 = 0.0;\n    }\n    else\n    {\n        _7050 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7063 = _7050 < 1.0;\n    bool _7069;\n    if (_7063)\n    {\n        int param = li;\n        _7069 = fa_light_baked(param);\n    }\n    else\n    {\n        _7069 = _7063;\n    }\n    return _7069 ? _7050 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _876 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _889 = (c - (ru * hx)) - p;\n        vec3 _895 = ru * (2.0 * hx);\n        float _901 = max(dot(_895, _895), 9.9999999392252902907785028219223e-09);\n        float _905 = dot(_889, _895);\n        float t = clamp((-_905) / _901, 0.0, 1.0);\n        if (_876)\n        {\n            float _920 = dot(r, _895);\n            float _926 = _901 - (_920 * _920);\n            if (abs(_926) > (9.9999997473787516355514526367188e-06 * _901))\n            {\n                t = clamp(((dot(r, _889) * _920) - _905) / _926, 0.0, 1.0);\n            }\n        }\n        return (p + _889) + (_895 * t);\n    }\n    vec3 q = p;\n    float _958 = dot(r, axis);\n    bool _966;\n    if (_876)\n    {\n        _966 = abs(_958) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _966 = _876;\n    }\n    if (_966)\n    {\n        float _976 = dot(c - p, axis) / _958;\n        if (_976 > 0.0)\n        {\n            q = p + (r * _976);\n        }\n    }\n    vec3 _989 = q - c;\n    vec2 xy = vec2(dot(_989, ru), dot(_989, uu));\n    if (shape > 0.5)\n    {\n        float _1004 = length(xy);\n        if (_1004 > hx)\n        {\n            xy *= (hx / _1004);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _796 = dot(d, right);\n    float _800 = dot(d, up);\n    float _811;\n    if (((_796 * _796) + (_800 * _800)) > 1.0000000133514319600180897396058e-10)\n    {\n        _811 = atan(_800, _796) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _811 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_811 - floor(_811)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _571 = abs(d);\n    float _573 = _571.x;\n    float _575 = _571.y;\n    bool _576 = _573 >= _575;\n    bool _584;\n    if (_576)\n    {\n        _584 = _573 >= _571.z;\n    }\n    else\n    {\n        _584 = _576;\n    }\n    int _585;\n    if (_584)\n    {\n        _585 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _599;\n        if (_575 >= _571.z)\n        {\n            _599 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _599 = (d.z > 0.0) ? 4 : 5;\n        }\n        _585 = _599;\n    }\n    return _585;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1042 = fa_light_base(param);\n    bool _1046 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1042;\n    vec4 _1050 = fa_light_texel(param_1);\n    int param_2 = _1042 + 1;\n    vec4 _1055 = fa_light_texel(param_2);\n    float _1058 = _1055.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1069 = _1046 && (_1058 > 2.5);\n    fa_light_is_area = _1069;\n    bool _1071 = _1058 < 0.5;\n    vec3 l;\n    if (_1071)\n    {\n        l = normalize(_1050.xyz);\n        if (_1046)\n        {\n            int param_3 = _1042 + 6;\n            vec4 _1085 = fa_light_texel(param_3);\n            if (_1085.z > 0.5)\n            {\n                int param_4 = _1042 + 4;\n                vec4 _1095 = fa_light_texel(param_4);\n                int param_5 = _1042 + 5;\n                vec4 _1100 = fa_light_texel(param_5);\n                vec2 param_6 = _1085.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1095.xyz) * _1095.w, (-dot(world_pos, _1100.xyz)) * _1100.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1130 = _1050.xyz;\n        vec3 _1132 = _1130 - world_pos;\n        vec3 to_light = _1132;\n        float _1135 = length(_1132);\n        float reach = _1135;\n        bool front = true;\n        if (_1069)\n        {\n            int param_8 = _1042 + 7;\n            reach = max(_1135 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1042 + 4;\n            vec4 _1159 = fa_light_texel(param_9);\n            int param_10 = _1042 + 5;\n            vec4 _1164 = fa_light_texel(param_10);\n            int param_11 = _1042 + 6;\n            vec4 _1169 = fa_light_texel(param_11);\n            float _1170 = _1169.w;\n            int param_12 = _1042 + 2;\n            vec3 _1177 = normalize(fa_light_texel(param_12).xyz);\n            bool _1179 = _1170 > 1.5;\n            bool _1187;\n            if (!_1179)\n            {\n                _1187 = dot(_1177, to_light) < 0.0;\n            }\n            else\n            {\n                _1187 = _1179;\n            }\n            front = _1187;\n            vec3 r = vec3(0.0);\n            bool _1193 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1204;\n            if (_1193)\n            {\n                _1204 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1204 = _1193;\n            }\n            vec4 _1205;\n            if (_1204)\n            {\n                _1205 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1205 = fa_mesh_fs_params[0];\n            }\n            vec3 _1218 = _1205.xyz - world_pos;\n            bool _1222 = dot(n, n) > 0.5;\n            bool _1230;\n            if (_1222)\n            {\n                _1230 = dot(_1218, _1218) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1230 = _1222;\n            }\n            if (_1230)\n            {\n                r = reflect(-normalize(_1218), normalize(n));\n            }\n            vec3 param_13 = _1130;\n            vec3 param_14 = _1177;\n            vec3 param_15 = _1159.xyz;\n            vec3 param_16 = _1164.xyz;\n            float param_17 = _1159.w;\n            float param_18 = _1164.w;\n            float param_19 = _1170;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1266 = length(to_light);\n        dist = _1266;\n        l = to_light / vec3(max(_1266, 9.9999997473787516355514526367188e-05));\n        float _1280 = reach / max(_1050.w, 0.001000000047497451305389404296875);\n        float _1286 = clamp(1.0 - (_1280 * _1280), 0.0, 1.0);\n        float _1288;\n        if (front)\n        {\n            _1288 = _1286 * _1286;\n        }\n        else\n        {\n            _1288 = 0.0;\n        }\n        atten = _1288;\n        bool _1299 = _1058 < 2.5;\n        if ((_1058 > 1.5) && _1299)\n        {\n            int param_22 = _1042 + 2;\n            vec4 _1307 = fa_light_texel(param_22);\n            float _1317 = _1307.w;\n            int param_23 = _1042 + 3;\n            vec4 _1322 = fa_light_texel(param_23);\n            float _1323 = _1322.x;\n            float cos_inner = _1323;\n            if (_1323 > 1.5)\n            {\n                cos_inner = mix(_1317, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1317, cos_inner, dot(-l, normalize(_1307.xyz)));\n        }\n        if (_1046 && (_1058 < 1.5))\n        {\n            int param_24 = _1042 + 6;\n            vec4 _1347 = fa_light_texel(param_24);\n            if (_1347.z > 0.5)\n            {\n                vec3 _1355 = -to_light;\n                int param_25 = _1042 + 4;\n                int param_26 = _1042 + 5;\n                vec3 _1369 = fa_light_texel(param_25).xyz;\n                vec3 _1373 = fa_light_texel(param_26).xyz;\n                vec3 _1382 = vec3(dot(_1355, _1369), dot(_1355, _1373), dot(_1355, cross(_1369, _1373)));\n                vec3 param_27 = _1382;\n                int _1386 = fa_cube_face(param_27);\n                int param_28 = _1386;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1413 = vec2(dot(_1382, cross(param_29, param_30)), dot(_1382, param_30)) / vec2(max(dot(_1382, param_29), 9.9999997473787516355514526367188e-05));\n                int _1417 = _1386 / 3;\n                vec2 param_31 = _1347.xy + (vec2(float(_1386 - (_1417 * 3)), float(_1417)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1413.x), 0.5 - (0.5 * _1413.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1042 + 7;\n            vec4 _1447 = fa_light_texel(param_33);\n            if (_1447.z > 0.5)\n            {\n                int param_34 = _1042 + 2;\n                int param_35 = _1042 + 4;\n                int param_36 = _1042 + 5;\n                vec2 param_37 = _1447.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1046 && _1299)\n            {\n                int param_42 = _1042 + 6;\n                vec4 _1494 = fa_light_texel(param_42);\n                int param_43 = _1042 + 7;\n                vec4 _1499 = fa_light_texel(param_43);\n                bool _1502 = _1494.z > 0.5;\n                bool _1509;\n                if (!_1502)\n                {\n                    _1509 = _1499.z > 0.5;\n                }\n                else\n                {\n                    _1509 = _1502;\n                }\n                if (_1509)\n                {\n                    int param_44 = _1042 + 2;\n                    vec4 _1516 = fa_light_texel(param_44);\n                    vec3 _1520 = normalize(_1516.xyz);\n                    int param_45 = _1042 + 4;\n                    vec4 _1525 = fa_light_texel(param_45);\n                    int param_46 = _1042 + 5;\n                    vec4 _1530 = fa_light_texel(param_46);\n                    if (_1502)\n                    {\n                        vec3 _1538 = -to_light;\n                        float _1545 = _1516.w;\n                        float _1561 = 0.5 / max(dot(_1538, _1520) * (sqrt(max(1.0 - (_1545 * _1545), 0.0)) / max(_1545, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1494.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1538, _1525.xyz) * _1561), 0.5 - (dot(_1538, _1530.xyz) * _1561));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1499.z > 0.5)\n                    {\n                        vec2 param_49 = _1499.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1520;\n                        vec3 param_52 = _1525.xyz;\n                        vec3 param_53 = _1530.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10649 = _1055.xyz * atten;\n    if (_1046)\n    {\n        _10649 *= fa_light_tint;\n    }\n    int _1630;\n    if (_1071)\n    {\n        _1630 = 0;\n    }\n    else\n    {\n        _1630 = ((_1058 > 1.5) && (_1058 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10649, atten, 1.0, dist, _1630);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7357 = n < 0;\n    bool _7364;\n    if (!_7357)\n    {\n        _7364 = n >= fa_light_count();\n    }\n    else\n    {\n        _7364 = _7357;\n    }\n    if (_7364)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7372 = fa_cl_light(param);\n    int param_1 = _7372;\n    float _7376 = fa_baked_keep(param_1);\n    if (_7376 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7372;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7392 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7392.direction, _7392.color * _7376, _7392.attenuation * _7376, _7392.shadow, _7392._distance, _7392.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4991 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4994 = _4991.w > 0.5;\n    bool _5004;\n    if (_4994)\n    {\n        _5004 = abs(d - _4991.x) <= tol;\n    }\n    else\n    {\n        _5004 = _4994;\n    }\n    if (_5004)\n    {\n        best = min(best, mod(floor(_4991.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3221 = int(face.y + 0.5);\n    int _3232 = 32 >> _3221;\n    int _3235 = 32 >> ((want < _3221) ? _3221 : want);\n    int n = _3235;\n    vec2 _3247 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3259 = ivec2(clamp(floor(_3247 * float(_3235)), vec2(0.0), vec2(float(_3235 - 1))));\n    ivec2 page = _3259;\n    int _3277 = (((((_3232 * _3232) - (_3235 * _3235)) * 4) / 3) + (_3259.y * _3235)) + _3259.x;\n    int param = int(face.x + 0.5) + (_3277 >> 2);\n    vec4 _3287 = fa_light_texel(param);\n    int _3290 = _3277 & 3;\n    float _3294;\n    if (_3290 == 0)\n    {\n        _3294 = _3287.x;\n    }\n    else\n    {\n        float _3302;\n        if (_3290 == 1)\n        {\n            _3302 = _3287.y;\n        }\n        else\n        {\n            float _3310;\n            if (_3290 == 2)\n            {\n                _3310 = _3287.z;\n            }\n            else\n            {\n                _3310 = _3287.w;\n            }\n            _3302 = _3310;\n        }\n        _3294 = _3302;\n    }\n    if (_3294 < 0.5)\n    {\n        return -1;\n    }\n    int _3329 = int(_3294 + 0.5);\n    int _3333 = (_3329 >> 14) & 15;\n    int _3335 = 32 >> _3333;\n    n = _3335;\n    float _3338 = float(_3335);\n    page = ivec2(clamp(floor(_3247 * _3338), vec2(0.0), vec2(float(_3335 - 1))));\n    int _3350 = (_3329 & 16383) - 1;\n    int _3355 = int(fa_shadows[44].w + 0.5);\n    float _3366 = ((2.0 * face.z) * q.z) / (_3338 * 128.0);\n    float _3371;\n    if (biases.y > 0.0)\n    {\n        _3371 = biases.y;\n    }\n    else\n    {\n        _3371 = 1.5 * _3366;\n    }\n    vec3 _3385 = q + (dq * _3371);\n    float _3393 = _3385.z;\n    int _3413 = _3350 / _3355;\n    vec2 _3423 = vec2(float(_3350 - (_3413 * _3355)), float(_3413)) * 136.0;\n    uv = ((_3423 + vec2(4.0)) + clamp(((((_3385.xy / vec2((2.0 * face.z) * max(_3393, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3423 + vec2(0.5)) / fa_shadows[46].xy, (_3423 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3453;\n    if (biases.x > 0.0)\n    {\n        _3453 = biases.x;\n    }\n    else\n    {\n        _3453 = 1.5 * _3366;\n    }\n    z = vec4(_3393 - (_3453 * (1.0 + (0.5 * biases.z))), _3366, (_3366 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return _3333;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2433 = fa_shadow_depth(param, param_1);\n    float _2437;\n    if (conv.x < 0.5)\n    {\n        _2437 = _2433;\n    }\n    else\n    {\n        _2437 = (conv.y * conv.z) / (conv.z - (_2433 * (conv.z - conv.y)));\n    }\n    return _2437;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2335;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2335 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2335 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2335, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2483 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2489 = vec2(cos(_2483), sin(_2483));\n    vec2 dir = _2489;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2498;\n        if (k < 0.0)\n        {\n            _2498 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2498 = k;\n        }\n        float _2521 = clamp((_2498 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2539 = sqrt((float(i) + 0.5) * 0.0625) * _2521;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2539));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2553 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2553 < (zr - (_2539 * plane)))\n            {\n                sum += _2553;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2581 = sum / cnt;\n        float _2591;\n        if (k < 0.0)\n        {\n            _2591 = (-k) / max(_2581, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2591 = k;\n        }\n        fa_shadow_want = ((max(zr - _2581, 0.0) * unit) * _2591) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2489;\n    }\n    float lit = 0.0;\n    int _2625 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2625; i_1++)\n    {\n        float _2644 = sqrt((float(i_1) + 0.5) / float(_2625)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2644));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2644 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2625);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3487 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3494;\n    if (!_3487)\n    {\n        _3494 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3494 = _3487;\n    }\n    if (_3494)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3507 = fa_light_texel(param);\n    float _3508 = _3507.x;\n    if (_3508 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3517 = int(_3508 + 0.5);\n    int param_1 = _3517;\n    vec4 _3521 = fa_light_texel(param_1);\n    int param_2 = _3517 + 1;\n    vec4 _3526 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3529 = _3521.y;\n    if (_3529 > 0.0)\n    {\n        float _3546 = 1.0 - smoothstep(0.75 * _3529, _3529, length(world - fa_shadows[27].xyz));\n        fade = _3546;\n        if (_3546 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3554 = _3521.x;\n    bool _3555 = _3554 > 2.5;\n    int face = 0;\n    bool _3559 = _3554 > 3.5;\n    bool _3571;\n    if (!_3559)\n    {\n        bool _3564 = !_3555;\n        bool _3570;\n        if (_3564)\n        {\n            _3570 = _3554 > 1.5;\n        }\n        else\n        {\n            _3570 = _3564;\n        }\n        _3571 = _3570;\n    }\n    else\n    {\n        _3571 = _3559;\n    }\n    if (_3571)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3585 = clamp(dot(n, l), 0.0, 1.0);\n    float _3591 = sqrt(1.0 - (_3585 * _3585));\n    int _3596 = int(_3521.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3555)\n    {\n        int param_4 = _3517 + 2;\n        vec4 _3615 = fa_light_texel(param_4);\n        int param_5 = (_3517 + 3) + face;\n        vec4 _3622 = fa_light_texel(param_5);\n        if (_3622.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3633 = world - lpos;\n        vec3 axis;\n        if (_3559)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3633;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3591;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3517 + 4;\n            vec3 _3663 = fa_light_texel(param_12).xyz;\n            int param_13 = _3517 + 5;\n            vec3 _3669 = fa_light_texel(param_13).xyz;\n            int param_14 = _3517 + 6;\n            vec3 _3675 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3633, _3663), dot(_3633, _3669), dot(_3633, _3675));\n            vec3 _3695 = vec3(dot(n, _3663), dot(n, _3669), dot(n, _3675));\n            axis = _3695;\n            dq = _3695 * _3591;\n        }\n        planes = _3615.xy;\n        bool _3705 = q.z < _3615.x;\n        bool _3714;\n        if (!_3705)\n        {\n            _3714 = q.z > planes.y;\n        }\n        else\n        {\n            _3714 = _3705;\n        }\n        bool _3727;\n        if (!_3714)\n        {\n            _3727 = abs(q.x) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3727 = _3714;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.y) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        if (_3740)\n        {\n            return 1.0;\n        }\n        float _3747 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3526.xy, min(sqrt(1.0 - (_3747 * _3747)) / max(abs(dot(n, _3633)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3622.xy, _3615.w, 0.0);\n        int _3820 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3615.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3526.z)), int(_3622.z + 0.5), 5);\n        own = _3820;\n        bool _3825 = (_3596 == 2) && (_3820 < 5);\n        wide = _3825;\n        tries = _3825 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3834 = (_3517 + 2) + (face * 6);\n        int param_15 = _3834;\n        int param_16 = _3834 + 1;\n        int param_17 = _3834 + 3;\n        vec4 _3848 = fa_light_texel(param_17);\n        int param_18 = _3834 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3834 + 5;\n        vec4 _3857 = fa_light_texel(param_19);\n        float _3869 = _3857.x * max(dot(_3848, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3886 = clamp(dot(n, _3848.xyz), -1.0, 1.0);\n        float _3905 = min(sqrt(1.0 - (_3886 * _3886)) / max(abs(dot(n, world - lpos)) / max(dot(_3848, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3908 = _3526.y;\n        float _3910;\n        if (_3908 > 0.0)\n        {\n            _3910 = _3908;\n        }\n        else\n        {\n            _3910 = 1.5 * _3869;\n        }\n        vec4 _3930 = vec4(world + (n * (_3910 * _3591)), 1.0);\n        float _3934 = dot(_3848, _3930);\n        if (_3934 < _3857.y)\n        {\n            return 1.0;\n        }\n        vec2 _3951 = vec2(dot(fa_light_texel(param_15), _3930), dot(fa_light_texel(param_16), _3930)) / vec2(_3934);\n        uv = _3951;\n        bool _3956 = _3951.x < rect.x;\n        bool _3965;\n        if (!_3956)\n        {\n            _3965 = uv.x > rect.z;\n        }\n        else\n        {\n            _3965 = _3956;\n        }\n        bool _3974;\n        if (!_3965)\n        {\n            _3974 = uv.y < rect.y;\n        }\n        else\n        {\n            _3974 = _3965;\n        }\n        bool _3983;\n        if (!_3974)\n        {\n            _3983 = uv.y > rect.w;\n        }\n        else\n        {\n            _3983 = _3974;\n        }\n        if (_3983)\n        {\n            return 1.0;\n        }\n        float _3989 = _3526.x;\n        float _3991;\n        if (_3989 > 0.0)\n        {\n            _3991 = _3989;\n        }\n        else\n        {\n            _3991 = 1.5 * _3869;\n        }\n        z = vec4(_3934 - (_3991 * (1.0 + (0.5 * _3905))), _3869, (_3869 * min(_3905, 3.0)) * 0.5, 0.0);\n        planes = _3857.yz;\n    }\n    float s = -1.0;\n    int _4031;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4063;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3555)\n        {\n            if (wide)\n            {\n                _4031 = min((own + 2), 5);\n            }\n            else\n            {\n                _4031 = own;\n            }\n            int param_20 = _4031;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4052 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4052;\n            if (_4052 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4063 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4063 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3596;\n        float param_37 = _3521.w;\n        float param_38 = _4063;\n        float _4106 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4106 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4106;\n        if (_3555)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4126;\n    if (s < 0.0)\n    {\n        _4126 = 1.0;\n    }\n    else\n    {\n        _4126 = mix(1.0, s, fade);\n    }\n    return _4126;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5024 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5030;\n    if (_5024)\n    {\n        _5030 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5030 = _5024;\n    }\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    if (_5036)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5048 = fa_light_texel(param);\n        float _5049 = _5048.z;\n        if (_5049 > 0.5)\n        {\n            traced = true;\n            float _5062 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5068 = ((0.00200000009499490261077880859375 * _5062) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5074 = vec4(world, 1.0);\n            float _5079 = dot(fa_mesh_fs_params[28], _5074);\n            if (_5079 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5096 = vec2(dot(fa_mesh_fs_params[26], _5074), dot(fa_mesh_fs_params[27], _5074)) / vec2(_5079);\n                float _5101 = (_5096.x * 0.5) + 0.5;\n                float _5105;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5105 = (_5096.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5105 = 0.5 - (_5096.y * 0.5);\n                }\n                bool _5121 = _5101 >= 0.0;\n                bool _5127;\n                if (_5121)\n                {\n                    _5127 = _5101 < 1.0;\n                }\n                else\n                {\n                    _5127 = _5121;\n                }\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5105 >= 0.0;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5105 < 1.0;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                if (_5139)\n                {\n                    ivec2 _5146 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5157 = clamp(ivec2(vec2(_5101, _5105) * fa_mesh_fs_params[24].zw), ivec2(0), _5146 - ivec2(1));\n                    float _5161;\n                    if (_5049 < 1.5)\n                    {\n                        _5161 = 1.0;\n                    }\n                    else\n                    {\n                        _5161 = (_5049 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5176 = texelFetch(fa_screen_tex_fa_shadow_smp, _5157, 0);\n                    bool _5179 = _5176.w > 0.5;\n                    bool _5189;\n                    if (_5179)\n                    {\n                        _5189 = abs(_5062 - _5176.x) <= _5068;\n                    }\n                    else\n                    {\n                        _5189 = _5179;\n                    }\n                    if (_5189)\n                    {\n                        best = mod(floor(_5176.z / _5161), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5157 + ivec2(-1);\n                        ivec2 param_2 = _5146;\n                        float param_3 = _5062;\n                        float param_4 = _5068;\n                        float param_5 = _5161;\n                        float param_6 = best;\n                        float _5214 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5214;\n                        ivec2 param_7 = _5157 + ivec2(0, -1);\n                        ivec2 param_8 = _5146;\n                        float param_9 = _5062;\n                        float param_10 = _5068;\n                        float param_11 = _5161;\n                        float param_12 = _5214;\n                        float _5229 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5229;\n                        ivec2 param_13 = _5157 + ivec2(1, -1);\n                        ivec2 param_14 = _5146;\n                        float param_15 = _5062;\n                        float param_16 = _5068;\n                        float param_17 = _5161;\n                        float param_18 = _5229;\n                        float _5244 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5244;\n                        ivec2 param_19 = _5157 + ivec2(-1, 0);\n                        ivec2 param_20 = _5146;\n                        float param_21 = _5062;\n                        float param_22 = _5068;\n                        float param_23 = _5161;\n                        float param_24 = _5244;\n                        float _5259 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5259;\n                        ivec2 param_25 = _5157 + ivec2(1, 0);\n                        ivec2 param_26 = _5146;\n                        float param_27 = _5062;\n                        float param_28 = _5068;\n                        float param_29 = _5161;\n                        float param_30 = _5259;\n                        float _5274 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5274;\n                        ivec2 param_31 = _5157 + ivec2(-1, 1);\n                        ivec2 param_32 = _5146;\n                        float param_33 = _5062;\n                        float param_34 = _5068;\n                        float param_35 = _5161;\n                        float param_36 = _5274;\n                        float _5289 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5289;\n                        ivec2 param_37 = _5157 + ivec2(0, 1);\n                        ivec2 param_38 = _5146;\n                        float param_39 = _5062;\n                        float param_40 = _5068;\n                        float param_41 = _5161;\n                        float param_42 = _5289;\n                        float _5304 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5304;\n                        ivec2 param_43 = _5157 + ivec2(1);\n                        ivec2 param_44 = _5146;\n                        float param_45 = _5062;\n                        float param_46 = _5068;\n                        float param_47 = _5161;\n                        float param_48 = _5304;\n                        float _5319 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5319;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5322 = !traced;\n    bool _5329;\n    if (!_5322)\n    {\n        _5329 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5329 = _5322;\n    }\n    if (_5329)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5342 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5342;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2374;\n    if (i == 0)\n    {\n        _2374 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2392;\n        if (i == 1)\n        {\n            _2392 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2400;\n            if (i == 2)\n            {\n                _2400 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2400 = fa_shadows[24].w;\n            }\n            _2392 = _2400;\n        }\n        _2374 = _2392;\n    }\n    return _2374;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2690 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2695 = clamp(dot(n, l), 0.0, 1.0);\n    float _2701 = sqrt(1.0 - (_2695 * _2695));\n    float _2709 = min(_2701 / max(_2695, 0.20000000298023223876953125), 4.0);\n    float _2714;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2714 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2714 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2739 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2714 * _2701)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2739.xy;\n    z = vec4(0.0);\n    float _2747 = _2739.x;\n    bool _2750 = _2747 < rect.x;\n    bool _2759;\n    if (!_2750)\n    {\n        _2759 = _2747 > rect.z;\n    }\n    else\n    {\n        _2759 = _2750;\n    }\n    bool _2768;\n    if (!_2759)\n    {\n        _2768 = _2739.y < rect.y;\n    }\n    else\n    {\n        _2768 = _2759;\n    }\n    bool _2777;\n    if (!_2768)\n    {\n        _2777 = _2739.y > rect.w;\n    }\n    else\n    {\n        _2777 = _2768;\n    }\n    bool _2784;\n    if (!_2777)\n    {\n        _2784 = _2739.z > 1.0;\n    }\n    else\n    {\n        _2784 = _2777;\n    }\n    if (_2784)\n    {\n        return false;\n    }\n    float _2793;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2793 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2793 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2739.z - ((_2793 * (1.0 + (0.5 * _2709))) / _2690), fa_shadows[ci * 1 + 20].x, _2690, ((fa_shadows[ci * 1 + 20].x * min(_2709, 3.0)) * 0.5) / _2690);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2843 = fa_vsm_texel(param);\n    int _2846 = entry & 3;\n    float _2849;\n    if (_2846 == 0)\n    {\n        _2849 = _2843.x;\n    }\n    else\n    {\n        float _2857;\n        if (_2846 == 1)\n        {\n            _2857 = _2843.y;\n        }\n        else\n        {\n            float _2865;\n            if (_2846 == 2)\n            {\n                _2865 = _2843.z;\n            }\n            else\n            {\n                _2865 = _2843.w;\n            }\n            _2857 = _2865;\n        }\n        _2849 = _2857;\n    }\n    return _2849;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2892 = 0.125 * exp2(float(level));\n    float _2898 = exp2(float(got - level));\n    float _2921 = _2892 * _2898;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2892)) + vec2(0.5))) / vec2(_2898)) * _2921), _2921, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2940 = 0.125 * exp2(float(level));\n    vec2 _2949 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2940));\n    float _2951 = _2949.x;\n    bool _2952 = _2951 < 0.0;\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2949.y < 0.0;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2951 >= 64.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2949.y >= 64.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2989 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2949)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2989.y * 64) + _2989.x;\n    float _3001 = fa_vsm_entry(param, param_1);\n    if (_3001 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3013 = (int(_3001 + 0.5) >> 14) & 15;\n    if (_3013 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3013;\n        vec2 param_4 = _2949;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3001);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2949 * _2940), _2940, _3001);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3050 = int(found.w + 0.5);\n    int _3058 = (_3050 & 16383) - 1;\n    int _3064 = int(fa_shadows[44].w + 0.5);\n    float _3068 = found.z * 0.0078125;\n    float _3073;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3073 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3073 = found.z * 0.01171875;\n    }\n    float _3086 = _3073 * b.z;\n    int _3112 = _3058 / _3064;\n    vec2 _3123 = vec2(float(_3058 - (_3112 * _3064)), float(_3112)) * 136.0;\n    uv = ((_3123 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3086)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3123 + vec2(0.5)) / fa_shadows[46].xy, (_3123 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3157 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3162;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3162 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3162 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3086)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3162 * (1.0 + (0.5 * b.w))) / _3157), _3068, _3157, ((_3068 * min(b.w, 3.0)) * 0.5) / _3157);\n    fa_vsm_fresh = float(_3050 >> 18);\n    return (_3050 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4146 = int(fa_shadows[25].x + 0.5);\n    if (_4146 < 1)\n    {\n        return 1.0;\n    }\n    bool _4155 = fa_shadows[29].y > 0.5;\n    float _4165 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4168;\n    if (_4155)\n    {\n        _4168 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4146 - 1;\n        _4168 = fa_shadow_split_at(param);\n    }\n    if (_4165 > _4168)\n    {\n        return 1.0;\n    }\n    int _4190 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4155)\n    {\n        int _4207 = int(fa_shadows[45].w + 0.5);\n        float _4222 = log2(max(((fa_shadows[45].x * _4165) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4227 = clamp(int(floor(_4222)), 0, _4207);\n        own = _4227;\n        if (((fa_shadows[25].y > 0.0) && (_4222 > 0.0)) && (_4227 < _4207))\n        {\n            t = clamp((fract(_4222) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4252 = (_4190 == 2) && (own < _4207);\n        wide = _4252;\n        int _4254;\n        if (_4252)\n        {\n            _4254 = min((own + 2), _4207);\n        }\n        else\n        {\n            _4254 = own;\n        }\n        m = _4254;\n        end = _4207 + 1;\n        tries = _4207 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4270 = _4146 > 1;\n        bool _4277;\n        if (_4270)\n        {\n            _4277 = _4165 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4277 = _4270;\n        }\n        if (_4277)\n        {\n            m = 1;\n        }\n        bool _4281 = _4146 > 2;\n        bool _4288;\n        if (_4281)\n        {\n            _4288 = _4165 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4288 = _4281;\n        }\n        if (_4288)\n        {\n            m = 2;\n        }\n        bool _4292 = _4146 > 3;\n        bool _4299;\n        if (_4292)\n        {\n            _4299 = _4165 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4299 = _4292;\n        }\n        if (_4299)\n        {\n            m = 3;\n        }\n        int _4303 = min(_4146, 4);\n        end = _4303;\n        tries = _4303;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4155)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4339 = clamp(dot(n, l), 0.0, 1.0);\n        float _4345 = sqrt(1.0 - (_4339 * _4339));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4345, min(_4345 / max(_4339, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4438;\n    int _4509;\n    float _4537;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4155)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4392 = fa_vsm_page_at(param_1, param_2);\n            float _4394 = _4392.w;\n            bool _4395 = _4394 >= 0.0;\n            has = _4395;\n            none = (_4394 > (-1.5)) && (!_4395);\n            if (_4395)\n            {\n                vec4 param_3 = _4392;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4415 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4415;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4431 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4431;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4438 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4438 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4190;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4438;\n            float _4480 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4480;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4509 = end;\n            }\n            else\n            {\n                _4509 = m + 1;\n            }\n            m = _4509;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4155)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4537 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4537 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4556 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4537, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4165 - (fa_shadow_split_at(param_29) - _4556)) / _4556, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4155)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4155)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4605 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4165 - (fa_shadows[24].x - _4605)) / _4605, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4626;\n        if ((found + 1) < _4146)\n        {\n            _4626 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4626 = 1.0;\n        }\n        s = mix(s, _4626, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4798 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4804;\n    if (_4798)\n    {\n        _4804 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4804 = _4798;\n    }\n    if (_4804)\n    {\n        float _4818 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4826 = vec4(fa_world_pos, 1.0);\n        float _4832 = dot(fa_mesh_fs_params[28], _4826);\n        if (_4832 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4851 = vec2(dot(fa_mesh_fs_params[26], _4826), dot(fa_mesh_fs_params[27], _4826)) / vec2(_4832);\n            float _4856 = (_4851.x * 0.5) + 0.5;\n            float _4860;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4860 = (_4851.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4860 = 0.5 - (_4851.y * 0.5);\n            }\n            bool _4876 = _4856 >= 0.0;\n            bool _4882;\n            if (_4876)\n            {\n                _4882 = _4856 < 1.0;\n            }\n            else\n            {\n                _4882 = _4876;\n            }\n            bool _4888;\n            if (_4882)\n            {\n                _4888 = _4860 >= 0.0;\n            }\n            else\n            {\n                _4888 = _4882;\n            }\n            bool _4894;\n            if (_4888)\n            {\n                _4894 = _4860 < 1.0;\n            }\n            else\n            {\n                _4894 = _4888;\n            }\n            if (_4894)\n            {\n                vec4 _4919 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4856, _4860) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4922 = _4919.w > 0.5;\n                bool _4938;\n                if (_4922)\n                {\n                    _4938 = abs(_4818 - _4919.x) <= (((0.00200000009499490261077880859375 * _4818) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4938 = _4922;\n                }\n                if (_4938)\n                {\n                    rt_hit = true;\n                    rt_vis = _4919.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4945 = !rt_hit;\n    bool _4952;\n    if (!_4945)\n    {\n        _4952 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4952 = _4945;\n    }\n    if (_4952)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4961 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4961;\n    }\n    if (rt_hit)\n    {\n        float _4968;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4968 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4968 = rt_vis;\n        }\n        return _4968;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6777 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6784;\n    if (!_6777)\n    {\n        _6784 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6784 = _6777;\n    }\n    if (_6784)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6797 = fa_light_texel(param);\n    float _6798 = _6797.y;\n    float len = _6798;\n    if (_6798 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6808 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6816;\n    if (_6808)\n    {\n        _6816 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6816 = _6808;\n    }\n    vec4 _6817;\n    if (_6816)\n    {\n        _6817 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6817 = fa_mesh_fs_params[0];\n    }\n    float _6828 = length(world - _6817.xyz);\n    float _6837 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6828);\n    if (_6837 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6843 = len;\n    float _6846 = min(_6843, 0.89999997615814208984375 * dist);\n    len = _6846;\n    float _6851 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6828);\n    float _6856 = _6851 + (0.5 * _6846);\n    vec3 _6862 = world + (gn * _6851);\n    float _6864 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6925;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6879 = (float(k) + _6864) * 0.083333335816860198974609375;\n        vec3 _6887 = _6862 + (l * (_6879 * len));\n        vec4 _6893 = vec4(_6887, 1.0);\n        float _6898 = dot(fa_mesh_fs_params[28], _6893);\n        if (_6898 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6916 = vec2(dot(fa_mesh_fs_params[26], _6893), dot(fa_mesh_fs_params[27], _6893)) / vec2(_6898);\n        float _6920 = _6916.x * 0.5;\n        float _6921 = _6920 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6925 = (_6916.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6925 = 0.5 - (_6916.y * 0.5);\n        }\n        bool _6941 = _6921 < 0.0;\n        bool _6948;\n        if (!_6941)\n        {\n            _6948 = _6921 >= 1.0;\n        }\n        else\n        {\n            _6948 = _6941;\n        }\n        bool _6955;\n        if (!_6948)\n        {\n            _6955 = _6925 < 0.0;\n        }\n        else\n        {\n            _6955 = _6948;\n        }\n        bool _6962;\n        if (!_6955)\n        {\n            _6962 = _6925 >= 1.0;\n        }\n        else\n        {\n            _6962 = _6955;\n        }\n        if (_6962)\n        {\n            break;\n        }\n        vec4 _6986 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6921, _6925) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6986.w < 0.5)\n        {\n            continue;\n        }\n        float _7004 = (dot(fa_mesh_fs_params[29].xyz, _6887) + fa_mesh_fs_params[29].w) - _6986.x;\n        if ((_7004 > _6851) && (_7004 < _6856))\n        {\n            occ = max(occ, (1.0 - (_6879 * _6879)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6921, 0.5 - _6920), min(_6925, 1.0 - _6925))));\n        }\n    }\n    return 1.0 - (occ * _6837);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7136 = fa_baked_keep(param);\n    if (_7136 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7162 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10830 = _7162.color;\n    float _10831 = _7162.attenuation;\n    float _10832 = _7162.shadow;\n    bool _7166 = shadow_always || fa_light_is_area;\n    bool _7173;\n    if (!_7166)\n    {\n        _7173 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7173 = _7166;\n    }\n    bool _7182;\n    if (!_7173)\n    {\n        _7182 = dot(seen, _7162.direction) > 0.0;\n    }\n    else\n    {\n        _7182 = _7173;\n    }\n    bool _7191;\n    if (!_7182)\n    {\n        _7191 = dot(coat, _7162.direction) > 0.0;\n    }\n    else\n    {\n        _7191 = _7182;\n    }\n    bool _7198;\n    if (_7191)\n    {\n        _7198 = _7162.type == 0;\n    }\n    else\n    {\n        _7198 = _7191;\n    }\n    if (_7198 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7162.direction;\n        float _7209 = fa_shadow_factor(param_5, param_6);\n        _10832 = _7209;\n        _10830 *= _7209;\n    }\n    else\n    {\n        bool _7224;\n        if (_7191)\n        {\n            _7224 = _7162.type != 0;\n        }\n        else\n        {\n            _7224 = _7191;\n        }\n        bool _7230;\n        if (_7224)\n        {\n            _7230 = _10831 > 0.0;\n        }\n        else\n        {\n            _7230 = _7224;\n        }\n        if (_7230)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7162.direction;\n            float _7249 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10832 = _7249;\n            _10830 *= _7249;\n        }\n    }\n    bool _7263;\n    if (_7191)\n    {\n        _7263 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7263 = _7191;\n    }\n    bool _7269;\n    if (_7263)\n    {\n        _7269 = _10831 > 0.0;\n    }\n    else\n    {\n        _7269 = _7263;\n    }\n    if (_7269)\n    {\n        float _7276;\n        if (_7162.type == 0)\n        {\n            _7276 = 1000000000.0;\n        }\n        else\n        {\n            _7276 = _7162._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7162.direction;\n        float param_18 = _7276;\n        float _7294 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10832 *= _7294;\n        _10830 *= _7294;\n    }\n    float _7307 = _10831;\n    float _7308 = _7307 * _7136;\n    _10831 = _7308;\n    vec3 _7312 = _10830;\n    vec3 _7313 = _7312 * _7136;\n    _10830 = _7313;\n    return LightSample(_7162.direction, _7313, _7308, _10832, _7162._distance, _7162.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7324 = n < 0;\n    bool _7331;\n    if (!_7324)\n    {\n        _7331 = n >= fa_light_count();\n    }\n    else\n    {\n        _7331 = _7324;\n    }\n    if (_7331)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7353 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7353;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6014 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6022 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6025 = int(_6014);\n    int _6028 = int(_6022);\n    float _6038 = _6022 - float(_6028);\n    int _6093 = (_6025 * 9) + _6028;\n    int _6113 = ((_6025 + 1) * 9) + _6028;\n    return mix(mix(_6089[_6093], _6089[_6093 + 1], _6038), mix(_6089[_6113], _6089[_6113 + 1], _6038), _6014 - float(_6025));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10661 = false;\n    float _10662 = 1.0;\n    float _10663 = 1.0;\n    float _10664 = 1.0;\n    float _10665 = 0.0;\n    float _10666 = 0.0;\n    float _10667 = 0.0;\n    float _10668 = 0.0;\n    float _10670 = 1.0;\n    bool _10671 = false;\n    vec3 _10672 = vec3(0.0);\n    float _10673 = 1.0;\n    float _10674 = 1.0;\n    float _10675 = 1.0;\n    float _10676 = 0.0;\n    float _10677 = 0.0;\n    vec3 _10678 = vec3(1.0, 0.0, 0.0);\n    vec3 _10679 = vec3(0.0, 0.0, 1.0);\n    float _10680 = 1.0;\n    float _10681 = 1.0;\n    bool _10682 = false;\n    float _10683 = 0.0;\n    vec3 _10684 = vec3(1.0, 0.0, 0.0);\n    float _10685 = 0.0;\n    float _10686 = 0.0;\n    vec3 _10687 = vec3(1.0);\n    float _10688 = 0.0;\n    float _6172 = clamp(s.specular, 0.0, 1.0);\n    float _6176 = clamp(s.ior, 1.0, 3.0);\n    bool _6181 = (_6172 != 1.0) || (_6176 != 1.5);\n    bool _6189;\n    if (!_6181)\n    {\n        _6189 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6189 = _6181;\n    }\n    if (_6189)\n    {\n        float _6197 = (_6176 - 1.0) / (_6176 + 1.0);\n        f0 = mix(min(vec3(_6197 * _6197) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6172, s.albedo, vec3(metallic));\n        _10662 = mix(_6172, 1.0, metallic);\n        _10661 = true;\n    }\n    float _6224 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6224 > 0.0)\n    {\n        float _6232 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10665 = _6224;\n        _10666 = _6232;\n        float _6239 = _6232 * _6232;\n        _10667 = _6239;\n        _10668 = _6239 * _6239;\n        float _6251 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10670 = _6251;\n        _10663 = 1.0 - (_6224 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6251, 0.0, 1.0), 5.0))));\n        _10661 = true;\n    }\n    vec3 _6270 = max(s.sheen_color, vec3(0.0));\n    float _6279 = max(_6270.x, max(_6270.y, _6270.z));\n    if (_6279 > 0.0)\n    {\n        float _6287 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10671 = true;\n        _10672 = _6270;\n        _10673 = _6287;\n        _10674 = _6287 * _6287;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6287;\n        float _6304 = fa_sheen_albedo(param, param_1);\n        _10676 = _6304;\n        _10675 = 1.0 - min(_6279 * _6304, 1.0);\n        _10661 = true;\n    }\n    _10664 = _10663 * _10675;\n    float _6323 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6323 != 0.0)\n    {\n        vec3 _6338 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6338;\n        if (dot(_6338, _6338) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6350 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6350.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6350.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6350.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6354 = t;\n        vec3 _6355 = normalize(_6354);\n        t = _6355;\n        vec3 _6380 = normalize((_6355 * cos(s.anisotropy_rotation)) + ((cross(n, _6355) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10678 = _6380;\n        _10679 = cross(n, _6380);\n        float _6390 = roughness * roughness;\n        float _6396 = mix(_6390, 1.0, _6323 * _6323);\n        bool _6398 = _6323 > 0.0;\n        _10680 = _6398 ? _6396 : _6390;\n        _10681 = _6398 ? _6390 : _6396;\n        _10677 = _6323;\n        _10661 = true;\n    }\n    float _6415 = clamp(s.hair, 0.0, 1.0);\n    if (_6415 > 0.0)\n    {\n        vec3 _6430 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6430;\n        if (dot(_6430, _6430) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6441 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6441.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6441.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6441.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6445 = t_1;\n        vec3 _6446 = normalize(_6445);\n        t_1 = _6446;\n        vec3 _6455 = cross(n, _6446) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10684 = normalize((t_1 * s.hair_flow.x) + (_6455 * s.hair_flow.y));\n        }\n        else\n        {\n            _10684 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6455 * sin(s.anisotropy_rotation)));\n        }\n        _10682 = true;\n        _10683 = _6415;\n        _10685 = clamp(s.hair_shift, -1.0, 1.0);\n        _10686 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10687 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10688 = clamp(s.hair_wrap, 0.0, 1.0) * _6415;\n        _10661 = true;\n    }\n    return FaLayers(_10661, _10662, _10663, _10664, _10665, _10666, _10667, _10668, i.world_normal, _10670, _10671, _10672, _10673, _10674, _10675, _10676, _10677, _10678, _10679, _10680, _10681, _10682, _10683, _10684, _10685, _10686, _10687, _10688);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5978 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5981 = _5978.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5981 * _5981, exp2((-9.27999973297119140625) * ndv)) * _5981) + _5978.y)) + _5978.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5559 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5566 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5573 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5579 = dot(bx.xyz, d);\n    float _5583 = dot(by.xyz, d);\n    float _5587 = dot(bz.xyz, d);\n    float _5593;\n    if (_5579 > 9.9999999747524270787835121154785e-07)\n    {\n        _5593 = (1.0 - _5559) / _5579;\n    }\n    else\n    {\n        float _5607;\n        if (_5579 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5607 = ((-1.0) - _5559) / _5579;\n        }\n        else\n        {\n            _5607 = 1000000015047466219876688855040.0;\n        }\n        _5593 = _5607;\n    }\n    float tx = _5593;\n    float _5624;\n    if (_5583 > 9.9999999747524270787835121154785e-07)\n    {\n        _5624 = (1.0 - _5566) / _5583;\n    }\n    else\n    {\n        float _5637;\n        if (_5583 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5637 = ((-1.0) - _5566) / _5583;\n        }\n        else\n        {\n            _5637 = 1000000015047466219876688855040.0;\n        }\n        _5624 = _5637;\n    }\n    float ty = _5624;\n    float _5653;\n    if (_5587 > 9.9999999747524270787835121154785e-07)\n    {\n        _5653 = (1.0 - _5573) / _5587;\n    }\n    else\n    {\n        float _5666;\n        if (_5587 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5666 = ((-1.0) - _5573) / _5587;\n        }\n        else\n        {\n            _5666 = 1000000015047466219876688855040.0;\n        }\n        _5653 = _5666;\n    }\n    float _5678 = tx;\n    float _5681 = (_5678 > 0.0) ? _5678 : 1000000015047466219876688855040.0;\n    tx = _5681;\n    float _5682 = ty;\n    float _5685 = (_5682 > 0.0) ? _5682 : 1000000015047466219876688855040.0;\n    ty = _5685;\n    float _5695 = min(_5681, min(_5685, (_5653 > 0.0) ? _5653 : 1000000015047466219876688855040.0));\n    if (_5695 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5711 = (fa_world_pos + (d * _5695)) - posw.xyz;\n    vec3 _5716;\n    if (dot(_5711, _5711) > 1.0000000133514319600180897396058e-10)\n    {\n        _5716 = normalize(_5711);\n    }\n    else\n    {\n        _5716 = d;\n    }\n    return _5716;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5425;\n    if (lv == 0)\n    {\n        _5425 = 0.0;\n    }\n    else\n    {\n        _5425 = res + 2.0;\n    }\n    float _5435;\n    if (lv == 0)\n    {\n        _5435 = 0.0;\n    }\n    else\n    {\n        _5435 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5425, _5435)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5481;\n    if (res > 64.5)\n    {\n        _5481 = 5.0;\n    }\n    else\n    {\n        _5481 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5496 = clamp(rough, 0.0, 1.0) * (_5481 - 1.0);\n    int _5503 = int(min(floor(_5496), _5481 - 2.0));\n    float _5508 = _5496 - float(_5503);\n    vec3 param = d;\n    vec2 _5512 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5503;\n    vec2 param_4 = _5512;\n    vec3 _5522 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5508 < 0.00200000009499490261077880859375)\n    {\n        return _5522;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5503 + 1;\n    vec2 param_8 = _5512;\n    return mix(_5522, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5508));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5742 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5746 = _5742 > 0.0005000000237487256526947021484375;\n    bool _5752;\n    if (_5746)\n    {\n        _5752 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5752 = _5746;\n    }\n    if (_5752)\n    {\n        float _5758 = rough * rough;\n        float _5787 = 0.60000002384185791015625 * _5758;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5758)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5787, 0.0500000007450580596923828125 + _5787, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5758 * 0.60000002384185791015625)) * _5742;\n    }\n    vec4 _5852;\n    vec4 _5873;\n    vec4 _5887;\n    vec4 _5901;\n    vec4 _5915;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5742;\n        bool _5842;\n        if (_5746)\n        {\n            _5842 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5842 = _5746;\n        }\n        bool run = _5842;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5852 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5852 = fa_mesh_fs_params[47];\n            }\n            origin = _5852.xy;\n            res = _5852.z;\n            wgt = _5852.w;\n            run = _5852.w > 0.0;\n            if (t == 1)\n            {\n                _5873 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5873 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5887 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5887 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5901 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5901 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5915 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5915 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5873;\n                vec4 param_2 = _5887;\n                vec4 param_3 = _5901;\n                vec4 param_4 = _5915;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6534 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6534, _6534) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6534), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6562;\n            if (L.aniso >= 0.0)\n            {\n                _6562 = L.b;\n            }\n            else\n            {\n                _6562 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6562, v), _6562), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6593 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6593.x) + (vec3(L.f90) * _6593.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6663 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6663.x) + _6663.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6724 = clamp(s.metallic, 0.0, 1.0);\n    float _6728 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6739 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6739;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6724;\n    float param_5 = _6728;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6724));\n    FaLayers _6756 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6756;\n    vec3 param_8 = _6739;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6728;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7422 = fa_light_unshadowed(param, param_1);\n        float _7430 = dot(_7422.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7430 > bestPower)\n        {\n            bestPower = _7430;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7459 = fa_light(param_2, param_3);\n        float _7467;\n        if (dot(s.normal, _7459.direction) > 0.5)\n        {\n            _7467 = 1.0;\n        }\n        else\n        {\n            _7467 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7459.color) * _7467);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4670 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4673;\n            if (_4670 == 0)\n            {\n                _4673 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4681;\n                if (_4670 == 1)\n                {\n                    _4681 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4689;\n                    if (_4670 == 2)\n                    {\n                        _4689 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4697;\n                        if (_4670 == 3)\n                        {\n                            _4697 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4707 = bvec3(_4670 == 4);\n                            _4697 = vec3(_4707.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4707.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4707.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4689 = _4697;\n                    }\n                    _4681 = _4689;\n                }\n                _4673 = _4681;\n            }\n            paint = mix(_4673, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4729 = int(fa_shadows[25].x + 0.5);\n    float _4739 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4742 = _4729 > 0;\n    bool _4751;\n    if (_4742)\n    {\n        int param = _4729 - 1;\n        _4751 = _4739 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4751 = _4742;\n    }\n    if (_4751)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4755 = _4729 > 1;\n        bool _4762;\n        if (_4755)\n        {\n            _4762 = _4739 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4762 = _4755;\n        }\n        if (_4762)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4766 = _4729 > 2;\n        bool _4773;\n        if (_4766)\n        {\n            _4773 = _4739 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4773 = _4766;\n        }\n        if (_4773)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4777 = _4729 > 3;\n        bool _4784;\n        if (_4777)\n        {\n            _4784 = _4739 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4784 = _4777;\n        }\n        if (_4784)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9905 = int(fa_pv_info.x + 0.5);\n    vec3 _9909;\n    if (_9905 == 0)\n    {\n        _9909 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9916;\n        if (_9905 == 1)\n        {\n            _9916 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9926 = bvec3(_9905 == 2);\n            _9916 = vec3(_9926.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9926.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9926.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9909 = _9916;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9909 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7566 = ivec2(frag) & ivec2(3);\n    int _7569 = _7566.x;\n    int _7572 = _7566.y;\n    int _7573 = _7572 & 1;\n    int _7586 = _7572 >> 1;\n    return (float((4 * ((2 * ((_7569 & 1) ^ _7573)) + _7573)) + ((2 * ((_7569 >> 1) ^ _7586)) + _7586)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7609 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7609)\n    {\n        vec3 param = c;\n        vec3 _7614 = fa_linear_to_srgb(param);\n        c = _7614;\n    }\n    float _7619 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7624;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7634;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7634 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7634 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7634, 0.0);\n        _7624 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7624 = 0.5;\n    }\n    c = floor((c * _7619) + vec3(_7624)) / vec3(_7619);\n    if (_7609)\n    {\n        vec3 param_2 = c;\n        vec3 _7664 = fa_srgb_to_linear(param_2);\n        c = _7664;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10432 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10432 = -_10432;\n    }\n    vec2 param = fa_uv;\n    vec2 _9981 = fa_retro_uv(param);\n    bool _9988 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9996;\n    if (_9988)\n    {\n        _9996 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9996 = _9988;\n    }\n    vec4 _9997;\n    if (_9996)\n    {\n        _9997 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9997 = fa_mesh_fs_params[0];\n    }\n    vec3 _10009 = normalize(_9997.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing);\n    Surface _10017 = fa_standard_surface(param_2);\n    vec3 _10463 = _10017.albedo;\n    float _10464 = _10017.alpha;\n    vec3 _10465 = _10017.normal;\n    float _10466 = _10017.metallic;\n    float _10467 = _10017.roughness;\n    float _10468 = _10017.occlusion;\n    vec3 _10469 = _10017.emission;\n    float _10470 = _10017.clearcoat;\n    float _10471 = _10017.clearcoat_roughness;\n    vec3 _10472 = _10017.sheen_color;\n    float _10473 = _10017.sheen_roughness;\n    float _10474 = _10017.anisotropy;\n    float _10475 = _10017.anisotropy_rotation;\n    float _10476 = _10017.specular;\n    float _10477 = _10017.ior;\n    vec3 _10478 = _10017.specular_color;\n    float _10479 = _10017.transmission;\n    float _10480 = _10017.thickness;\n    vec3 _10481 = _10017.attenuation_color;\n    float _10482 = _10017.attenuation_distance;\n    float _10483 = _10017.hair;\n    float _10484 = _10017.hair_shift;\n    float _10485 = _10017.hair_secondary_shift;\n    vec3 _10486 = _10017.hair_secondary_color;\n    float _10487 = _10017.hair_wrap;\n    vec2 _10488 = _10017.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing);\n    Surface param_4 = _10017;\n    surface(param_3, param_4);\n    _10463 = param_4.albedo;\n    _10464 = param_4.alpha;\n    _10465 = param_4.normal;\n    _10466 = param_4.metallic;\n    _10467 = param_4.roughness;\n    _10468 = param_4.occlusion;\n    _10469 = param_4.emission;\n    _10470 = param_4.clearcoat;\n    _10471 = param_4.clearcoat_roughness;\n    _10472 = param_4.sheen_color;\n    _10473 = param_4.sheen_roughness;\n    _10474 = param_4.anisotropy;\n    _10475 = param_4.anisotropy_rotation;\n    _10476 = param_4.specular;\n    _10477 = param_4.ior;\n    _10478 = param_4.specular_color;\n    _10479 = param_4.transmission;\n    _10480 = param_4.thickness;\n    _10481 = param_4.attenuation_color;\n    _10482 = param_4.attenuation_distance;\n    _10483 = param_4.hair;\n    _10484 = param_4.hair_shift;\n    _10485 = param_4.hair_secondary_shift;\n    _10486 = param_4.hair_secondary_color;\n    _10487 = param_4.hair_wrap;\n    _10488 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10432;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10463 = param_7;\n    _10465 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10463, _10464, _10465, _10466, _10467, _10468, _10469, _10470, _10471, _10472, _10473, _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488);\n        vec3 param_10 = _10432;\n        fa_apply_weather(param_9, param_10);\n        _10463 = param_9.albedo;\n        _10464 = param_9.alpha;\n        _10465 = param_9.normal;\n        _10466 = param_9.metallic;\n        _10467 = param_9.roughness;\n        _10468 = param_9.occlusion;\n        _10469 = param_9.emission;\n        _10470 = param_9.clearcoat;\n        _10471 = param_9.clearcoat_roughness;\n        _10472 = param_9.sheen_color;\n        _10473 = param_9.sheen_roughness;\n        _10474 = param_9.anisotropy;\n        _10475 = param_9.anisotropy_rotation;\n        _10476 = param_9.specular;\n        _10477 = param_9.ior;\n        _10478 = param_9.specular_color;\n        _10479 = param_9.transmission;\n        _10480 = param_9.thickness;\n        _10481 = param_9.attenuation_color;\n        _10482 = param_9.attenuation_distance;\n        _10483 = param_9.hair;\n        _10484 = param_9.hair_shift;\n        _10485 = param_9.hair_secondary_shift;\n        _10486 = param_9.hair_secondary_color;\n        _10487 = param_9.hair_wrap;\n        _10488 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10463;\n    }\n    else\n    {\n        vec3 _10068 = _10465;\n        vec3 _10069 = normalize(_10068);\n        bool _10075 = fa_mesh_fs_params[53].z > 0.5;\n        bool _10081;\n        if (_10075)\n        {\n            _10081 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _10081 = _10075;\n        }\n        if (_10081)\n        {\n            vec3 param_11 = _10069;\n            vec3 param_12 = _10009;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10465 = _10069;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing);\n        Surface param_14 = Surface(_10463, _10464, _10069, _10466, _10467, _10468, _10469, _10470, _10471, _10472, _10473, _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488);\n        vec3 _10096 = lighting(param_13, param_14);\n        result = _10096;\n    }\n    vec3 _10100 = result;\n    vec3 _10101 = _10100 + _10469;\n    result = _10101;\n    vec3 param_15 = _10101;\n    vec3 param_16 = fa_world_pos;\n    vec3 _10107 = fa_shadow_debug(param_15, param_16);\n    result = _10107;\n    vec3 param_17 = _10107;\n    result = fa_pv_debug(param_17);\n    bool _10113 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10120;\n    if (!_10113)\n    {\n        _10120 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10120 = _10113;\n    }\n    if (_10120)\n    {\n        bool _10136;\n        if (_9988)\n        {\n            _10136 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10136 = _9988;\n        }\n        vec4 _10137;\n        if (_10136)\n        {\n            _10137 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10137 = fa_mesh_fs_params[0];\n        }\n        vec3 _10147 = fa_world_pos - _10137.xyz;\n        float _10153 = dot(_10147, fa_mesh_fs_params[9].xyz);\n        bool _10157 = fa_mesh_fs_params[9].w > 0.5;\n        float _10158;\n        if (_10157)\n        {\n            _10158 = _10153;\n        }\n        else\n        {\n            _10158 = length(_10147);\n        }\n        float _10170 = _10158 - fa_mesh_fs_params[8].x;\n        if (_10170 > 0.0)\n        {\n            float _10179 = fa_mesh_fs_params[7].w * _10170;\n            float tau = _10179 * _10179;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10195;\n                if (_10157)\n                {\n                    _10195 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10153);\n                }\n                else\n                {\n                    bool _10215;\n                    if (_9988)\n                    {\n                        _10215 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10215 = _9988;\n                    }\n                    vec4 _10216;\n                    if (_10215)\n                    {\n                        _10216 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10216 = fa_mesh_fs_params[0];\n                    }\n                    _10195 = _10216.y;\n                }\n                float _10235 = mix(_10195, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10158, 0.0, 1.0));\n                float _10239 = fa_world_pos.y - _10235;\n                float _10244 = _10235 - fa_mesh_fs_params[8].z;\n                float _10249 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10252 = _10244 <= 0.0;\n                bool _10253 = !_10252;\n                bool _10259;\n                if (_10253)\n                {\n                    _10259 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10259 = _10252;\n                }\n                float _10260;\n                if (_10259)\n                {\n                    _10260 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10260 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10244, 80.0));\n                }\n                bool _10287;\n                if (_10253)\n                {\n                    _10287 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10287 = _10252;\n                }\n                float _10288;\n                if (_10287)\n                {\n                    _10288 = fa_mesh_fs_params[8].y * _10244;\n                }\n                else\n                {\n                    _10288 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10244, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10313 = _10249 <= 0.0;\n                bool _10320;\n                if (!_10313)\n                {\n                    _10320 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10320 = _10313;\n                }\n                float _10321;\n                if (_10320)\n                {\n                    _10321 = fa_mesh_fs_params[8].y * _10249;\n                }\n                else\n                {\n                    _10321 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10249, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10348;\n                if (abs(_10239) < 0.001000000047497451305389404296875)\n                {\n                    _10348 = _10260;\n                }\n                else\n                {\n                    _10348 = (_10321 - _10288) / _10239;\n                }\n                tau += (_10170 * max(_10348, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10158 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_18 = result;\n        vec3 _10418 = fa_retro_depth(param_18);\n        result = _10418;\n    }\n    fa_frag_color = vec4(result, _10464);\n}\n\n",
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
            "inst_name": "_698",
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
            "inst_name": "_2386",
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
            "inst_name": "_7473",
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
            "inst_name": "_698",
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
            "inst_name": "_2386",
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
            "inst_name": "_7473",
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
            "inst_name": "_698",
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
            "inst_name": "_2386",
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
            "inst_name": "_7473",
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
            "inst_name": "_698",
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
            "inst_name": "_2386",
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
            "inst_name": "_7473",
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _209;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    vec3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    vec3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    vec3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _262 = fa_tex_fix(param_2, param_3);\n    vec4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    vec4 _278 = (_1027 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _970 = i.world_normal;\n    vec2 _993 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _317 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_317 * 2.0) - vec3(1.0);\n        bool _325 = fa_mesh_fs_params[57].w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            vec3 _341 = m;\n            vec2 _343 = _341.xy * fa_mesh_fs_params[6].x;\n            vec3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _374 = fa_tex_fix(param_12, param_13);\n    vec4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    vec4 _406 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = fa_mesh_fs_params[20].x;\n    float _976 = fa_mesh_fs_params[20].y;\n    float _979 = fa_mesh_fs_params[20].z;\n    float _978 = fa_mesh_fs_params[21].w;\n    float _981 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    return Surface(_278.xyz, _278.w, _970, clamp(fa_mesh_fs_params[5].x * _374.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_418.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _450), _975, _976, fa_mesh_fs_params[21].xyz, _978, _979, fa_mesh_fs_params[20].w, _981, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _993);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    vec2 param = fa_uv;\n    vec2 _620 = fa_retro_uv(param);\n    bool _628 = fa_mesh_fs_params[65].x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    vec4 _637;\n    if (_636)\n    {\n        _637 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _637 = fa_mesh_fs_params[0];\n    }\n    vec3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _665 = normalize(param_3.normal);\n    vec3 _680 = normalize(vec3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    vec2 e = _680.xy / vec2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_203",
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
            "inst_name": "_203",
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
            "inst_name": "_203",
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
            "inst_name": "_203",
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
